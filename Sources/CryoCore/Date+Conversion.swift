import Foundation

/// 明确指定时间戳单位或字符串格式，不根据位数猜测。 Specify the unit or pattern explicitly regardless of digit count.
public enum CryoDateFormat: Sendable {
    /// Unix 秒。 Unix seconds.
    case seconds
    /// Unix 毫秒。 Unix milliseconds.
    case milliseconds
    /// 支持含小数秒的 ISO 8601 时间。 ISO 8601 with optional fractional seconds.
    case iso8601
    /// 固定格式，默认按 UTC 读取。 Fixed pattern interpreted in UTC by default.
    case custom(String, timeZone: TimeZone = .gmt)
}

public extension String {
    /// 按指定格式解析，格式无效或日期超出公历常用范围时返回 nil。 Parse using the specified format, returning nil for invalid input or out-of-range timestamps.
    ///
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Returns: 解析成功的日期，格式或范围无效时为 nil Parsed date or nil for invalid input.
    func date(format: CryoDateFormat) -> Date? {
        switch format {
        case .seconds, .milliseconds:
            guard var seconds = double else { return nil }
            if case .milliseconds = format { seconds /= 1000 }
            guard (-62135596800..<253402300800.0).contains(seconds) else { return nil }
            return Date(timeIntervalSince1970: seconds)
        case .iso8601:
            // Foundation may normalize invalid dates or accept a prefix. 先排除日期溢出和尾随字符。
            guard let match = wholeMatch(of: /([0-9]{4})-([0-9]{2})-([0-9]{2})[Tt]([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9](\.[0-9]+)?(?:[Zz]|[+-](?:[01][0-9]|2[0-3]):?[0-5][0-9])/),
                  let year = Int(match.1), year > 0,
                  DateComponents(year: year, month: Int(match.2), day: Int(match.3))
                    .isValidDate(in: Calendar(identifier: .gregorian)) else { return nil }
            let parser = ISO8601DateFormatter()
            if match.5 != nil { parser.formatOptions.insert(.withFractionalSeconds) }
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
