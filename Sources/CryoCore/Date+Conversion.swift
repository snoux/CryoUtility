import Foundation

/// 明确指定时间戳单位或字符串格式，不根据位数猜测。
public enum CryoDateFormat: Sendable {
    /// Unix 秒。
    case seconds
    /// Unix 毫秒。
    case milliseconds
    /// 支持含小数秒的 ISO 8601 时间。
    case iso8601
    /// 固定格式，默认按 UTC 读取。
    case custom(String, timeZone: TimeZone = .gmt)
}

public extension String {
    /// 按指定格式解析，格式无效或日期超出公历常用范围时返回 nil。
    func date(format: CryoDateFormat) -> Date? {
        switch format {
        case .seconds, .milliseconds:
            guard var seconds = double else { return nil }
            if case .milliseconds = format { seconds /= 1000 }
            guard (-62135596800..<253402300800.0).contains(seconds) else { return nil }
            return Date(timeIntervalSince1970: seconds)
        case .iso8601:
            let parser = ISO8601DateFormatter()
            if let date = parser.date(from: self) { return date }
            parser.formatOptions.insert(.withFractionalSeconds)
            return parser.date(from: self)
        case let .custom(pattern, zone):
            let parser = DateFormatter()
            parser.locale = Locale(identifier: "en_US_POSIX")
            parser.timeZone = zone
            parser.dateFormat = pattern
            return parser.date(from: self)
        }
    }
}
