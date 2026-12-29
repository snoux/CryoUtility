import Foundation

/// 时间单位（以秒 `second` 为基准单位）。 Duration units based on seconds.
public enum TimeUnit: String, CaseIterable {
    /// 纳秒（ns） Nanosecond.
    case nanosecond
    /// 微秒（μs） Microsecond.
    case microsecond
    /// 毫秒（ms） Millisecond.
    case millisecond
    /// 秒（s） Second.
    case second
    /// 分钟（min） Minute.
    case minute
    /// 小时（h） Hour.
    case hour
    /// 天（d） Day.
    case day
    /// 周（week） Week.
    case week
}

public extension TimeUnit {
    /// 获取单位的本地化名称。 Look up the localized unit name.
    ///
    /// - Parameter locale: 传入 nil 时使用系统首选语言。 Use system preferences when nil.
    /// - Returns: 本地化后的单位名称。 Localized unit name.
    /// - Example: `TimeUnit.second.localizedName()`
    func localizedName(locale: Locale? = nil) -> String {
        SDKLocalization(locale: locale).text("unit.time.\(rawValue)")
    }
}

extension TimeUnit: FactorUnit {
    var factorToBase: Decimal {
        switch self {
        case .nanosecond: return .literal("0.000000001")
        case .microsecond: return .literal("0.000001")
        case .millisecond: return .literal("0.001")
        case .second: return 1
        case .minute: return 60
        case .hour: return 3600
        case .day: return 86400
        case .week: return 604800
        }
    }
}
