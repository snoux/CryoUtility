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

/// 仅在调用方主动取值时转换标量。缺失、空值和不支持的类型均返回 nil。
public struct CryoField: Sendable, Decodable {
    /// 保留原始字符串，避免金额经浮点数中转。
    public let string: String?

    /// 接收 JSON 中的字符串、数字或布尔值。
    public init(_ value: Any?) {
        if let text = value as? String {
            string = text
        } else if let number = value as? NSNumber, number.doubleValue.isFinite {
            string = CFGetTypeID(number) == CFBooleanGetTypeID() ? String(number.boolValue) : number.stringValue
        } else {
            string = nil
        }
    }

    /// 先读取字符串与布尔值，再按十进制数读取原生数字。
    public init(from decoder: Decoder) throws {
        let value = try decoder.singleValueContainer()
        if let text = try? value.decode(String.self) { self.init(text) }
        else if let flag = try? value.decode(Bool.self) { self.init(flag) }
        else if let number = try? value.decode(Decimal.self) { self.init(number) }
        else { self.init(try value.decode(Double.self)) }
    }

    /// 仅接受完整且未溢出的整数。
    public var int: Int? { string.flatMap(Int.init) }
    /// 读取有符号 64 位整数。
    public var int64: Int64? { string.flatMap(Int64.init) }
    /// 排除无穷大和 NaN。
    public var float: Float? { string.flatMap(Float.init).flatMap { $0.isFinite ? $0 : nil } }
    /// 排除无穷大和 NaN。
    public var double: Double? { string.flatMap(Double.init).flatMap { $0.isFinite ? $0 : nil } }
    /// 只接受布尔值、0、1 及对应文字。
    public var bool: Bool? {
        switch string?.lowercased() {
        case "true", "1": true
        case "false", "0": false
        default: nil
        }
    }

    /// 只接受普通十进制记法，最多 38 位有效数字，拒绝尾随字符及下溢。
    public var decimal: Decimal? {
        guard let string, string.wholeMatch(of: /[+-]?[0-9]+(?:\.[0-9]+)?/) != nil else { return nil }
        let digits = string.filter(\.isNumber).drop(while: { $0 == "0" })
        guard digits.count <= 38,
              let value = Decimal(string: string, locale: Locale(identifier: "en_US_POSIX")),
              value.isFinite, value != 0 || digits.isEmpty else { return nil }
        return value
    }

    /// 按指定格式解析，格式无效或日期超出公历常用范围时返回 nil。
    public func date(format: CryoDateFormat) -> Date? {
        guard let string else { return nil }
        switch format {
        case .seconds, .milliseconds:
            guard var seconds = double else { return nil }
            if case .milliseconds = format { seconds /= 1000 }
            guard (-62135596800..<253402300800.0).contains(seconds) else { return nil }
            return Date(timeIntervalSince1970: seconds)
        case .iso8601:
            let parser = ISO8601DateFormatter()
            if let date = parser.date(from: string) { return date }
            parser.formatOptions.insert(.withFractionalSeconds)
            return parser.date(from: string)
        case let .custom(pattern, zone):
            let parser = DateFormatter()
            parser.locale = Locale(identifier: "en_US_POSIX")
            parser.timeZone = zone
            parser.dateFormat = pattern
            return parser.date(from: string)
        }
    }
}
