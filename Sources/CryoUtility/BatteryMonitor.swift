#if canImport(Darwin) && canImport(Observation)
import Dispatch
import Foundation
import Observation
#if canImport(UIKit) && (os(iOS) || os(visionOS))
import UIKit
#endif

/// 持续监听电量、充电状态、低电量模式和温度压力等级。 Observe battery level, charging, low power mode and thermal pressure.
///
/// SwiftUI 中使用 `@State` 持有。支持 macOS 内置电池和 UIKit 电池接口。 Keep in SwiftUI @State for Mac or UIKit battery readings.
/// 电池数据不可用时仍监听低电量模式和温度状态。 Keep observing low power mode and thermal state without battery readings.
@MainActor
@Observable
public final class BatteryMonitor {
    /// 最近一次采样，停止后重置 Latest sample, reset on stop.
    public private(set) var snapshot: BatterySnapshot = .unknown
    /// 是否正在接收系统更新 Whether monitoring is active.
    public private(set) var isMonitoring = false

    /// 电量比例，未知时为空 Charge fraction or nil.
    public var batteryLevel: Float? { snapshot.level }
    /// 电量百分数，未知时为空 Charge percentage or nil.
    public var batteryPercentage: Double? { snapshot.percentage }
    /// 本地化电量百分比 Localized charge percentage.
    public var batteryPercentageText: String { snapshot.percentageText }
    /// 当前充电状态 Current battery state.
    public var batteryState: BatteryState { snapshot.state }
    /// 本地化充电状态 Localized battery state.
    public var batteryStateText: String { snapshot.stateText }
    /// 低电量模式标志，未知时为空 Low power mode flag or nil.
    public var isLowPowerModeEnabled: Bool? { snapshot.isLowPowerModeEnabled }
    /// 系统温度压力级别 System thermal pressure level.
    public var thermalState: DeviceThermalState { snapshot.thermalState }

    @ObservationIgnored private var source: (any BatteryStateSource)?
    @ObservationIgnored private var generation: UInt64 = 0
    @ObservationIgnored private let makeSource: () -> any BatteryStateSource

    /// 创建尚未开始监听的实例 Create an idle monitor.
    public convenience init() {
        self.init(makeSource: { SystemBatteryStateSource() })
    }

    init(makeSource: @escaping () -> any BatteryStateSource) {
        self.makeSource = makeSource
    }

    /// 开始监听并立即读取当前值；重复调用安全。 Start and read immediately. Repeated calls are safe.
    public func start() {
        guard !isMonitoring else { return }
        generation &+= 1
        let currentGeneration = generation
        let source = makeSource()
        self.source = source
        isMonitoring = true
        source.start { [weak self] in
            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.isMonitoring,
                      self.generation == currentGeneration,
                      let snapshot = self.source?.snapshot,
                      self.snapshot != snapshot else { return }
                self.snapshot = snapshot
            }
        }
        snapshot = source.snapshot
    }

    /// 停止监听并清除快照，之后可重新启动。 Stop updates and discard the snapshot until restarted.
    public func stop() {
        guard isMonitoring else { return }
        generation &+= 1
        isMonitoring = false
        source?.stop()
        source = nil
        snapshot = .unknown
    }

    isolated deinit {
        source?.stop()
    }
}

@MainActor
protocol BatteryStateSource: AnyObject {
    var snapshot: BatterySnapshot { get }
    func start(handler: @escaping @Sendable () -> Void)
    func stop()
}

@MainActor
final class SystemBatteryStateSource: BatteryStateSource {
    private let center: NotificationCenter
    private var observers: [any NSObjectProtocol] = []
    private var isActive = false
    #if os(macOS)
    private var powerSourceObservation: MacBatteryPowerObservation?
    #endif

    init(center: NotificationCenter = .default) {
        self.center = center
    }

    var snapshot: BatterySnapshot { BatterySnapshot.capture() }

    func start(handler: @escaping @Sendable () -> Void) {
        guard !isActive else { return }
        isActive = true
        #if canImport(UIKit) && (os(iOS) || os(visionOS))
        BatteryMonitoringLeasePool.shared.acquire()
        #endif

        // Access thermalState before registering, as required by ProcessInfo. 按系统要求先读取温度状态，再注册通知。
        _ = ProcessInfo.processInfo.thermalState
        var names: [Notification.Name] = [
            .NSProcessInfoPowerStateDidChange,
            ProcessInfo.thermalStateDidChangeNotification
        ]
        #if canImport(UIKit) && (os(iOS) || os(visionOS))
        names += [UIDevice.batteryLevelDidChangeNotification, UIDevice.batteryStateDidChangeNotification]
        #endif
        observers = names.map { name in
            center.addObserver(forName: name, object: nil, queue: nil) { _ in handler() }
        }
        #if os(macOS)
        powerSourceObservation = MacBatteryPowerObservation(handler: handler)
        #endif
    }

    func stop() {
        guard isActive else { return }
        isActive = false
        observers.forEach { center.removeObserver($0) }
        observers.removeAll()
        #if os(macOS)
        powerSourceObservation = nil
        #endif
        #if canImport(UIKit) && (os(iOS) || os(visionOS))
        BatteryMonitoringLeasePool.shared.release()
        #endif
    }

    isolated deinit {
        stop()
    }
}

/// Coordinates the process-wide UIDevice flag across readers and monitor instances. 协调多个读取者和监听实例共享的设备开关。
@MainActor
final class BatteryMonitoringLeasePool {
    private let getEnabled: () -> Bool
    private let setEnabled: (Bool) -> Void
    private var count = 0
    private var originalState = false

    #if canImport(UIKit) && (os(iOS) || os(visionOS))
    static let shared = BatteryMonitoringLeasePool(
        getEnabled: { UIDevice.current.isBatteryMonitoringEnabled },
        setEnabled: { UIDevice.current.isBatteryMonitoringEnabled = $0 }
    )
    #endif

    init(getEnabled: @escaping () -> Bool, setEnabled: @escaping (Bool) -> Void) {
        self.getEnabled = getEnabled
        self.setEnabled = setEnabled
    }

    func acquire() {
        if count == 0 {
            originalState = getEnabled()
            if !originalState { setEnabled(true) }
        }
        count += 1
    }

    func release() {
        guard count > 0 else { return }
        count -= 1
        if count == 0 && getEnabled() != originalState {
            setEnabled(originalState)
        }
    }
}

extension BatterySnapshot {
    @MainActor
    static func capture() -> BatterySnapshot {
        let process = ProcessInfo.processInfo
        let thermalState: DeviceThermalState
        switch process.thermalState {
        case .nominal: thermalState = .nominal
        case .fair: thermalState = .fair
        case .serious: thermalState = .serious
        case .critical: thermalState = .critical
        @unknown default: thermalState = .unknown
        }

        #if os(macOS)
        return MacBatteryPower.snapshot(isLowPowerModeEnabled: process.isLowPowerModeEnabled, thermalState: thermalState)
        #elseif canImport(UIKit) && (os(iOS) || os(visionOS))
        BatteryMonitoringLeasePool.shared.acquire()
        defer { BatteryMonitoringLeasePool.shared.release() }
        let device = UIDevice.current
        let state: BatteryState
        switch device.batteryState {
        case .unknown: state = .unknown
        case .unplugged: state = .unplugged
        case .charging: state = .charging
        case .full: state = .full
        @unknown default: state = .unknown
        }
        return BatterySnapshot(
            level: device.batteryLevel,
            state: state,
            isLowPowerModeEnabled: process.isLowPowerModeEnabled,
            thermalState: thermalState
        )
        #else
        return BatterySnapshot(
            isLowPowerModeEnabled: process.isLowPowerModeEnabled,
            thermalState: thermalState
        )
        #endif
    }
}
#endif
