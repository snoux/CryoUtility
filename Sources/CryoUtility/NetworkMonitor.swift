#if canImport(Network) && canImport(Observation)
import Dispatch
import Network
import Observation

/// 系统网络路径状态，不表示某个互联网服务一定可以访问。 Network path state without a guarantee of service reachability.
public enum NetworkStatus: Equatable, Sendable {
    /// 尚无可用读数 Reading unavailable.
    case unknown
    /// 存在可用路径 Path available.
    case satisfied
    /// 暂无可用路径 Path unavailable.
    case unsatisfied
    /// 需先建立连接 Connection required.
    case requiresConnection
}

/// 当前可用网络路径使用的接口类型。 Interface used by the current path.
public enum NetworkInterfaceType: Hashable, Sendable {
    /// 无线局域网 Wi-Fi interface.
    case wifi
    /// 蜂窝移动数据 Cellular data.
    case cellular
    /// 有线以太网 Wired Ethernet.
    case wiredEthernet
    /// 比较日期文本 Comparison date text.
    case other
}

/// 当前网络类型；多种接口同时可用时为 `multiple`。 Connection type or multiple for concurrent interfaces.
public enum NetworkConnectionType: Equatable, Sendable {
    /// 尚无可用读数 Reading unavailable.
    case unknown
    /// 当前无可用连接 No usable connection.
    case none
    /// 无线局域网 Wi-Fi interface.
    case wifi
    /// 蜂窝移动数据 Cellular data.
    case cellular
    /// 有线以太网 Wired Ethernet.
    case wiredEthernet
    /// 比较日期文本 Comparison date text.
    case other
    /// 同时使用多种接口 Multiple active interfaces.
    case multiple
}

/// 一次完整的网络状态快照。 Network state at one instant.
public struct NetworkSnapshot: Equatable, Sendable {
    /// 系统网络路径状态 Network path status.
    public let status: NetworkStatus
    /// 路径使用的接口集合 Interfaces used by this path.
    public let interfaces: Set<NetworkInterfaceType>

    /// 是否存在可用网络路径；首次检测前或停止监听后为 `nil`。 Available network path, nil before detection or after stopping.
    ///
    /// `true` 不保证互联网或业务服务器可访问，仍应以实际请求结果为准。 A usable path does not guarantee server reachability. Check the request result.
    public var isConnected: Bool? {
        switch status {
        case .unknown: nil
        case .satisfied: true
        case .unsatisfied, .requiresConnection: false
        }
    }

    /// 按可用路径汇总的连接类型 Connection type derived from path status and interfaces.
    public var connectionType: NetworkConnectionType {
        switch status {
        case .unknown:
            return .unknown
        case .unsatisfied, .requiresConnection:
            return .none
        case .satisfied:
            guard interfaces.count <= 1 else { return .multiple }
            switch interfaces.first {
            case .wifi: return .wifi
            case .cellular: return .cellular
            case .wiredEthernet: return .wiredEthernet
            case .other, nil: return .other
            }
        }
    }

    static let unknown = NetworkSnapshot(status: .unknown, interfaces: [])

    init(status: NetworkStatus, interfaces: Set<NetworkInterfaceType>) {
        self.status = status
        self.interfaces = status == .satisfied ? interfaces : []
    }

    init(pathStatus: NWPath.Status, usesInterfaceType: (NWInterface.InterfaceType) -> Bool) {
        let status: NetworkStatus
        switch pathStatus {
        case .satisfied: status = .satisfied
        case .unsatisfied: status = .unsatisfied
        case .requiresConnection: status = .requiresConnection
        @unknown default: status = .unknown
        }

        let mappings: [(NWInterface.InterfaceType, NetworkInterfaceType)] = [
            (.wifi, .wifi),
            (.cellular, .cellular),
            (.wiredEthernet, .wiredEthernet),
            (.loopback, .other),
            (.other, .other)
        ]
        let interfaces = Set(mappings.compactMap { systemType, interfaceType in
            usesInterfaceType(systemType) ? interfaceType : nil
        })
        self.init(status: status, interfaces: interfaces)
    }
}

/// 基于系统网络路径的状态监听，不依赖 UIKit 或 Combine。 Monitor network paths without UIKit or Combine.
///
/// SwiftUI 中使用 `@State` 持有实例，调用 `start()` 后读取属性即可自动刷新。 Store in @State and call start() to observe changes.
/// 全 App 共享时应在根部持有，通过 `.environment(monitor)` 注入。 Own the shared instance at the root and inject with .environment(monitor).
@MainActor
@Observable
public final class NetworkMonitor {
    /// 最近一次采样，停止后重置 Latest sample, reset on stop.
    public private(set) var snapshot: NetworkSnapshot = .unknown
    /// 是否正在接收系统更新 Whether monitoring is active.
    public private(set) var isMonitoring = false

    /// 系统网络路径状态 Network path status.
    public var status: NetworkStatus { snapshot.status }
    /// 路径可用性，尚未检测时为空 Path availability or nil before detection.
    public var isConnected: Bool? { snapshot.isConnected }
    /// 按可用路径汇总的连接类型 Connection type derived from path status and interfaces.
    public var connectionType: NetworkConnectionType { snapshot.connectionType }
    /// 路径使用的接口集合 Interfaces used by this path.
    public var interfaces: Set<NetworkInterfaceType> { snapshot.interfaces }

    @ObservationIgnored private var pathMonitor: (any NetworkPathMonitoring)?
    @ObservationIgnored private var generation: UInt64 = 0
    @ObservationIgnored private let makeMonitor: () -> any NetworkPathMonitoring

    /// 创建实例；不会自动开始监听。 Create an idle monitor.
    public convenience init() {
        self.init(makeMonitor: { SystemNetworkPathMonitor() })
    }

    init(makeMonitor: @escaping () -> any NetworkPathMonitoring) {
        self.makeMonitor = makeMonitor
    }

    /// 开始监听，重复调用不会创建多个底层监视器。 Start once even if called repeatedly.
    public func start() {
        guard !isMonitoring else { return }
        generation &+= 1
        let currentGeneration = generation
        let monitor = makeMonitor()
        pathMonitor = monitor
        isMonitoring = true

        monitor.start { [weak self] snapshot in
            // Serial path callbacks enter the main queue in the same order. 路径回调按原顺序进入主队列。
            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.isMonitoring,
                      self.generation == currentGeneration,
                      self.snapshot != snapshot else { return }
                self.snapshot = snapshot
            }
        }
    }

    /// 停止监听并清除快照；之后可再次调用 `start()`。 Stop and clear the snapshot. Call start() to resume.
    public func stop() {
        guard isMonitoring else { return }
        generation &+= 1
        isMonitoring = false
        pathMonitor?.cancel()
        pathMonitor = nil
        snapshot = .unknown
    }

    isolated deinit {
        pathMonitor?.cancel()
    }
}

@MainActor
protocol NetworkPathMonitoring: AnyObject {
    func start(handler: @escaping @Sendable (NetworkSnapshot) -> Void)
    func cancel()
}

@MainActor
private final class SystemNetworkPathMonitor: NetworkPathMonitoring {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "CryoUtility.NetworkMonitor")

    func start(handler: @escaping @Sendable (NetworkSnapshot) -> Void) {
        monitor.pathUpdateHandler = { path in
            handler(NetworkSnapshot(pathStatus: path.status, usesInterfaceType: path.usesInterfaceType))
        }
        monitor.start(queue: queue)
    }

    func cancel() {
        monitor.pathUpdateHandler = nil
        monitor.cancel()
    }
}
#endif
