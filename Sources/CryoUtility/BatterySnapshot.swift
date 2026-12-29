import Foundation

/// 电池充电状态 Battery charging state.
public enum BatteryState: String, Codable, Sendable {
    /// 尚无可用读数 Reading unavailable.
    case unknown
    /// 未接入外部电源 Running on battery.
    case unplugged
    /// 正在充电 Charging.
    case charging
    /// 已充满 Fully charged.
    case full

    /// 按系统首选语言显示电池状态。 Battery status in the preferred language.
    public var text: String { localizedName() }

    /// 返回指定语言的状态标签，默认使用系统首选语言。 Localized status label using system preferences by default.
    ///
    /// - Parameter locale: 语言和地区，空值跟随系统 Locale or nil for system preferences.
    /// - Returns: 对应语言的状态名称 Localized state label.
    public func localizedName(locale: Locale? = nil) -> String {
        let key = self == .unknown ? "common.unknown" : "battery.\(rawValue)"
        return SDKLocalization(locale: locale).text(key)
    }
}

/// 系统报告的温度压力等级，不是摄氏温度。 System thermal pressure level, independent of temperature units.
public enum DeviceThermalState: String, Codable, Sendable {
    /// 尚无可用读数 Reading unavailable.
    case unknown
    /// 温度压力正常 Normal thermal conditions.
    case nominal
    /// 温度压力略高 Elevated thermal pressure.
    case fair
    /// 温度压力较高，应减少负载 High pressure, reduce workload.
    case serious
    /// 温度压力严重，应暂停非必要工作 Critical pressure, suspend optional work.
    case critical
}

/// 电池和设备功耗状态；不可获取的值保留为 `nil` / `unknown`。 Power readings with nil or unknown for unavailable values.
public struct BatterySnapshot: Codable, Equatable, Sendable {
    /// 电量比例，超出 0...1 时置空 Charge fraction, nil outside 0...1.
    public let level: Float?
    /// 采样时的电池状态 Battery state at capture.
    public let state: BatteryState
    /// 低电量模式标志，未知时为空 Low power mode flag or nil.
    public let isLowPowerModeEnabled: Bool?
    /// 系统温度压力级别 System thermal pressure level.
    public let thermalState: DeviceThermalState
    /// 系统报告内置电池是否接入外部电源。无法读取时为 `nil`。 External power flag or nil if unavailable.
    public let isConnectedToPower: Bool?
    /// 系统报告内置电池是否正在充电。无法读取时为 `nil`。 Charging flag or nil if unavailable.
    public let isCharging: Bool?

    /// 电量百分数，范围 0...100 Charge percentage from 0 to 100.
    public var percentage: Double? { level.map { Double($0 * 100) } }
    /// 系统地区格式的百分比 Percentage in system format.
    public var percentageText: String { percentageText(locale: nil) }
    /// 本地化电源状态 Localized power status.
    public var stateText: String { stateText(locale: nil) }

    /// 格式化电量。默认使用系统地区格式和首选语言。 Format charge using system region and language by default.
    ///
    /// - Parameter locale: 语言和地区，空值跟随系统 Locale or nil for system preferences.
    /// - Returns: 取整后的百分比或未知状态 Rounded percentage or an unknown label.
    public func percentageText(locale: Locale?) -> String {
        guard let percentage else { return SDKLocalization(locale: locale).text("common.unknown") }
        return (percentage / 100).formatted(.percent.precision(.fractionLength(0)).locale(locale ?? .current))
    }

    /// 返回指定语言的电池状态。传入 nil 时使用系统首选语言。 Battery state in the requested language or the system language for nil.
    ///
    /// - Parameter locale: 语言和地区，空值跟随系统 Locale or nil for system preferences.
    /// - Returns: 本地化充电状态 Localized charging state.
    public func stateText(locale: Locale?) -> String {
        if state == .unknown, isConnectedToPower == true, isCharging == false {
            return SDKLocalization(locale: locale).text("battery.connectedNotCharging")
        }
        return state.localizedName(locale: locale)
    }

    /// 记录电量、充电和温度状态 Capture battery and thermal readings.
    ///
    /// - Parameter level: 电量比例，超出 0...1 时置空 Charge fraction, nil outside 0...1.
    /// - Parameter state: 采样时的电池状态 Battery state at capture.
    /// - Parameter isLowPowerModeEnabled: 低电量模式标志，未知时为空 Low power mode flag or nil.
    /// - Parameter thermalState: 系统温度压力级别 System thermal pressure level.
    public init(
        level: Float? = nil,
        state: BatteryState = .unknown,
        isLowPowerModeEnabled: Bool? = nil,
        thermalState: DeviceThermalState = .unknown
    ) {
        self.init(
            level: level, state: state, isLowPowerModeEnabled: isLowPowerModeEnabled,
            thermalState: thermalState, isConnectedToPower: nil, isCharging: nil
        )
    }

    /// 记录电量、充电和温度状态 Capture battery and thermal readings.
    ///
    /// - Parameter level: 电量比例，超出 0...1 时置空 Charge fraction, nil outside 0...1.
    /// - Parameter state: 采样时的电池状态 Battery state at capture.
    /// - Parameter isLowPowerModeEnabled: 低电量模式标志，未知时为空 Low power mode flag or nil.
    /// - Parameter thermalState: 系统温度压力级别 System thermal pressure level.
    /// - Parameter isConnectedToPower: 是否接入外部电源，未知时为空 External power flag or nil.
    /// - Parameter isCharging: 是否正在充电，未知时为空 Charging flag or nil.
    public init(
        level: Float? = nil,
        state: BatteryState = .unknown,
        isLowPowerModeEnabled: Bool? = nil,
        thermalState: DeviceThermalState = .unknown,
        isConnectedToPower: Bool?,
        isCharging: Bool?
    ) {
        self.level = level.flatMap { $0.isFinite && (0...1).contains($0) ? $0 : nil }
        self.state = state
        self.isLowPowerModeEnabled = isLowPowerModeEnabled
        self.thermalState = thermalState
        self.isConnectedToPower = isConnectedToPower
        self.isCharging = isCharging
    }

    private enum CodingKeys: String, CodingKey {
        case level, state, isLowPowerModeEnabled, thermalState
        case isConnectedToPower, isCharging
    }

    /// 解码并沿用初始化时的范围检查。 Decode using the same bounds checks as initial construction.
    /// - Parameter decoder: 提供快照字段的解码器 Decoder supplying snapshot fields.
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            level: try values.decodeIfPresent(Float.self, forKey: .level),
            state: try values.decode(BatteryState.self, forKey: .state),
            isLowPowerModeEnabled: try values.decodeIfPresent(Bool.self, forKey: .isLowPowerModeEnabled),
            thermalState: try values.decode(DeviceThermalState.self, forKey: .thermalState),
            isConnectedToPower: try values.decodeIfPresent(Bool.self, forKey: .isConnectedToPower),
            isCharging: try values.decodeIfPresent(Bool.self, forKey: .isCharging)
        )
    }

    static let unknown = BatterySnapshot()
}
