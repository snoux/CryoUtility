import Foundation

/// 速度单位（以米每秒 `meterPerSecond` 为基准单位）。 Speed units based on meters per second.
public enum SpeedUnit: String, CaseIterable {
    /// 米每秒（m/s） Meters per second.
    case meterPerSecond
    /// 千米每小时（km/h） Kilometers per hour.
    case kilometerPerHour
    /// 英里每小时（mph） Miles per hour.
    case milePerHour
    /// 节（kn，1 节 = 1 海里每小时） Knot, one nautical mile per hour.
    case knot
    /// 英尺每秒（ft/s） Feet per second.
    case footPerSecond
    /// 英寸每秒（in/s） Inches per second.
    case inchPerSecond
    /// 千米每秒（km/s） Kilometers per second.
    case kilometerPerSecond
    /// 海里每秒（nmi/s） Nautical miles per second.
    case nauticalMilePerSecond
    /// 真空光速（c，精确值 299 792 458 m/s） Speed of light in vacuum, exactly 299792458 m/s.
    case speedOfLight
    /// 20°C 空气中的参考声速，约 343 m/s。 Speed of sound in air at 20°C, about 343 m/s.
    case speedOfSound
    /// 马赫数。默认以 20°C 空气中的近似声速为参考。 Mach using the speed of sound in air at 20°C by default.
    case mach
}

public extension SpeedUnit {
    /// 获取单位的本地化名称。 Look up the localized unit name.
    ///
    /// - Parameter locale: 传入 nil 时使用系统首选语言。 Use system preferences when nil.
    /// - Returns: 本地化后的单位名称。 Localized unit name.
    /// - Example: `SpeedUnit.meterPerSecond.localizedName()`
    func localizedName(locale: Locale? = nil) -> String {
        SDKLocalization(locale: locale).text("unit.speed.\(rawValue)")
    }
}

extension SpeedUnit: FactorUnit {
    var factorToBase: Decimal {
        switch self {
        case .meterPerSecond: return 1
        case .kilometerPerHour: return .literal("0.2777777777777778")
        case .milePerHour: return .literal("0.44704")
        case .knot: return .literal("0.5144444444444444")
        case .footPerSecond: return .literal("0.3048")
        case .inchPerSecond: return LengthUnit.inch.factorToBase
        case .kilometerPerSecond: return LengthUnit.kilometer.factorToBase
        case .nauticalMilePerSecond: return LengthUnit.nauticalMile.factorToBase
        case .speedOfLight: return 299_792_458
        case .speedOfSound, .mach: return 343
        }
    }
}
