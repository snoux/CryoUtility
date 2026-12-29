import Foundation

public extension KeyedDecodingContainer {
    /// 将指定字段转换为 String，缺失、null 或格式错误时返回 nil。 Read String at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func stringIfPresent(_ key: Key) -> String? {
        // 优先保留金额字符串和布尔值，再尝试十进制数，最后处理超出 Decimal 范围的浮点数。 Preserve strings and booleans before trying Decimal, then Double for wider exponents.
        if let text = try? decode(String.self, forKey: key) { return text }
        if let flag = try? decode(Bool.self, forKey: key) { return flag.string }
        if let number = try? decode(Decimal.self, forKey: key) { return number.string }
        return (try? decode(Double.self, forKey: key))?.string
    }

    /// 读取 String，仅在转换失败时使用默认值 ""。 Read String at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func string(_ key: Key, default fallback: String = "") -> String {
        stringIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Int，缺失、null 或格式错误时返回 nil。 Read Int at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func intIfPresent(_ key: Key) -> Int? {
        stringIfPresent(key)?.int
    }

    /// 读取 Int，仅在转换失败时使用默认值 0。 Read Int at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func int(_ key: Key, default fallback: Int = 0) -> Int {
        intIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Int64，缺失、null 或格式错误时返回 nil。 Read Int64 at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func int64IfPresent(_ key: Key) -> Int64? {
        stringIfPresent(key)?.int64
    }

    /// 读取 Int64，仅在转换失败时使用默认值 0。 Read Int64 at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func int64(_ key: Key, default fallback: Int64 = 0) -> Int64 {
        int64IfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Float，缺失、null 或格式错误时返回 nil。 Read Float at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func floatIfPresent(_ key: Key) -> Float? {
        stringIfPresent(key)?.float
    }

    /// 读取 Float，仅在转换失败时使用默认值 0。 Read Float at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func float(_ key: Key, default fallback: Float = 0) -> Float {
        floatIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Double，缺失、null 或格式错误时返回 nil。 Read Double at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func doubleIfPresent(_ key: Key) -> Double? {
        stringIfPresent(key)?.double
    }

    /// 读取 Double，仅在转换失败时使用默认值 0。 Read Double at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func double(_ key: Key, default fallback: Double = 0) -> Double {
        doubleIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Bool，缺失、null 或格式错误时返回 nil。 Read Bool at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func boolIfPresent(_ key: Key) -> Bool? {
        stringIfPresent(key)?.bool
    }

    /// 读取 Bool，仅在转换失败时使用默认值 false。 Read Bool at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func bool(_ key: Key, default fallback: Bool = false) -> Bool {
        boolIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Decimal，缺失、null 或格式错误时返回 nil。 Read Decimal at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func decimalIfPresent(_ key: Key) -> Decimal? {
        stringIfPresent(key)?.decimal
    }

    /// 读取 Decimal，仅在转换失败时使用默认值 0。 Read Decimal at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func decimal(_ key: Key, default fallback: Decimal = 0) -> Decimal {
        decimalIfPresent(key) ?? fallback
    }

    /// 将指定字段转换为 Date，缺失、null 或格式错误时返回 nil。 Read Date at key, returning nil for missing, null or invalid input.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Returns: 转换后的字段值，缺失、为空或无效时为 nil Converted field or nil for missing, null or invalid input.
    func dateIfPresent(_ key: Key, format: CryoDateFormat) -> Date? {
        stringIfPresent(key)?.date(format: format)
    }

    /// 读取 Date，仅在转换失败时使用默认值（默认 nil）。 Read Date at key, using the fallback only on failure.
    ///
    /// - Parameter key: 待解码字段 Field to decode.
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Parameter fallback: 仅在转换失败时使用的值 Value used only on failure.
    /// - Returns: 转换后的字段值，失败时使用 fallback Converted field or fallback on failure.
    func date(_ key: Key, format: CryoDateFormat, default fallback: Date? = nil) -> Date? {
        dateIfPresent(key, format: format) ?? fallback
    }

}
