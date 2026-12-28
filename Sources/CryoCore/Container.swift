import Foundation

public extension KeyedDecodingContainer {
    /// 将指定字段转换为 String，缺失、null 或格式错误时返回 nil。
    func stringIfPresent(_ key: Key) -> String? {
        // 优先保留金额字符串和布尔值，再尝试十进制数，最后处理超出 Decimal 范围的浮点数。
        if let text = try? decode(String.self, forKey: key) { return text }
        if let flag = try? decode(Bool.self, forKey: key) { return flag.string }
        if let number = try? decode(Decimal.self, forKey: key) { return number.string }
        return (try? decode(Double.self, forKey: key))?.string
    }

    /// 读取 String，仅在转换失败时使用默认值 ""。
    func string(_ key: Key, default fallback: String = "") -> String {
        stringIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Int，缺失、null 或格式错误时返回 nil。
    func intIfPresent(_ key: Key) -> Int? {
        stringIfPresent(key)?.int
    }

    /// 读取 Int，仅在转换失败时使用默认值 0。
    func int(_ key: Key, default fallback: Int = 0) -> Int {
        intIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Int64，缺失、null 或格式错误时返回 nil。
    func int64IfPresent(_ key: Key) -> Int64? {
        stringIfPresent(key)?.int64
    }

    /// 读取 Int64，仅在转换失败时使用默认值 0。
    func int64(_ key: Key, default fallback: Int64 = 0) -> Int64 {
        int64IfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Float，缺失、null 或格式错误时返回 nil。
    func floatIfPresent(_ key: Key) -> Float? {
        stringIfPresent(key)?.float
    }

    /// 读取 Float，仅在转换失败时使用默认值 0。
    func float(_ key: Key, default fallback: Float = 0) -> Float {
        floatIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Double，缺失、null 或格式错误时返回 nil。
    func doubleIfPresent(_ key: Key) -> Double? {
        stringIfPresent(key)?.double
    }

    /// 读取 Double，仅在转换失败时使用默认值 0。
    func double(_ key: Key, default fallback: Double = 0) -> Double {
        doubleIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Bool，缺失、null 或格式错误时返回 nil。
    func boolIfPresent(_ key: Key) -> Bool? {
        stringIfPresent(key)?.bool
    }

    /// 读取 Bool，仅在转换失败时使用默认值 false。
    func bool(_ key: Key, default fallback: Bool = false) -> Bool {
        boolIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Decimal，缺失、null 或格式错误时返回 nil。
    func decimalIfPresent(_ key: Key) -> Decimal? {
        stringIfPresent(key)?.decimal
    }

    /// 读取 Decimal，仅在转换失败时使用默认值 0。
    func decimal(_ key: Key, default fallback: Decimal = 0) -> Decimal {
        decimalIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Date，缺失、null 或格式错误时返回 nil。
    func dateIfPresent(_ key: Key, format: CryoDateFormat) -> Date? {
        stringIfPresent(key)?.date(format: format)
    }

    /// 读取 Date，仅在转换失败时使用默认值（默认 nil）。
    func date(_ key: Key, format: CryoDateFormat, default fallback: Date? = nil) -> Date? {
        dateIfPresent(key, format: format) ?? fallback
    }

}
