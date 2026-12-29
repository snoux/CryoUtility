import Foundation

/// 字符串常用工具扩展。 Common string operations.
public extension String {
    // MARK: - Text · 文本

    /// 判断是否为空白字符串（去除空白与换行后为空）。 True for empty or whitespace-only text.
    var isBlank: Bool {
        trimmed().isEmpty
    }

    /// 如果为空白字符串返回 `nil`，否则返回去除首尾空白后的内容。 Trim surrounding whitespace and return nil for blank text.
    /// - Returns: 去掉两端空白的文本，空白输入为 nil Trimmed text or nil for blank input.
    func nilIfBlank() -> String? {
        let value = trimmed()
        return value.isEmpty ? nil : value
    }

    /// 去除首尾空白与换行。 Trim surrounding whitespace and line breaks.
    /// - Returns: 移除首尾空白及换行的文本 Text without surrounding whitespace or line breaks.
    func trimmed() -> String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 去除所有空白与换行。 Remove all whitespace and line breaks.
    /// - Returns: 移除所有空白与换行的文本 Text without whitespace or line breaks.
    func removingWhitespacesAndNewlines() -> String {
        components(separatedBy: .whitespacesAndNewlines).joined()
    }

    /// 判断是否为整数。 Test for integer notation.
    var isIntegerNumber: Bool {
        Int(trimmed()) != nil
    }

    /// 判断是否为十进制数字。 Test for decimal notation.
    var isDecimalNumber: Bool {
        Decimal(string: trimmed()) != nil
    }

    /// 仅保留数字字符。 Keep digits only.
    /// - Returns: 所有满足 isNumber 的字符，保留原序 Numeric characters in their original order.
    func digitsOnly() -> String {
        filter { $0.isNumber }
    }

    /// 数字字符串千分位格式化。 Group digits by thousands.
    ///
    /// - Parameters:
    ///   - maximumFractionDigits: 最大小数位。 Maximum decimal places.
    ///   - minimumFractionDigits: 最小小数位。 Minimum decimal places.
    /// - Returns: 千分位格式化后的字符串。 Grouped digits.
    /// - Throws: `ConversionError.invalidNumber`
    func formattedWithGrouping(maximumFractionDigits: Int = 6, minimumFractionDigits: Int = 0) throws -> String {
        let value = try DecimalParser.parse(self)

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = maximumFractionDigits
        formatter.minimumFractionDigits = minimumFractionDigits

        guard let formatted = formatter.string(from: NSDecimalNumber(decimal: value)) else {
            throw ConversionError.invalidNumber(self)
        }

        return formatted
    }

    /// 安全截取子串。 Extract a substring with bounds checking.
    ///
    /// - Parameters:
    ///   - start: 起始索引（从 0 开始）。 Zero-based character offset.
    ///   - length: 截取长度。 Character count.
    /// - Returns: 截取结果；参数越界时返回 `nil`。 Substring or nil for invalid bounds.
    func safeSubstring(start: Int, length: Int) -> String? {
        guard start >= 0, length >= 0 else {
            return nil
        }
        guard start < count else {
            return nil
        }

        let begin = index(startIndex, offsetBy: start)
        guard let end = index(begin, offsetBy: length, limitedBy: endIndex) else {
            return nil
        }

        return String(self[begin..<end])
    }

    /// URL 编码（用于 query/path 场景）。 Percent-encode query or path text.
    /// - Returns: 按 URL 查询字符集编码的文本，失败时保留原文 Query-encoded text or the original on failure.
    func urlEncoded() -> String {
        addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? self
    }

    /// URL 解码。 Remove URL percent encoding.
    /// - Returns: 解码结果，失败时保留原文 Decoded text or the original on failure.
    func urlDecoded() -> String {
        removingPercentEncoding ?? self
    }

    /// Base64 编码（UTF-8）。 Encode UTF-8 as Base64.
    /// - Returns: UTF-8 数据的 Base64 文本，编码失败时为 nil Base64 of UTF-8 bytes or nil on failure.
    func base64Encoded() -> String? {
        data(using: .utf8)?.base64EncodedString()
    }

    /// Base64 解码（UTF-8）。 Decode Base64 as UTF-8.
    /// - Returns: 解码得到的文本，Base64 或 UTF-8 无效时为 nil Text or nil for invalid Base64 or UTF-8.
    func base64Decoded() -> String? {
        guard let data = Data(base64Encoded: self) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    // MARK: - Date DSL · 日期表达式

    /// 按给定格式解析为 `Date`。 Parse a date using the given format.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 解析后的日期。 Parsed date.
    /// - Throws: `ConversionError.invalidDate`
    func date(_ format: String, in context: DateKit.Context = DateKit.defaultContext) throws -> Date {
        try DateConversion.parse(self, format: format, context: context)
    }

    /// 按内置日期模式解析为 `Date`。 Parse with a built-in pattern.
    ///
    /// - Parameters:
    ///   - pattern: 输入日期模式。 Source date pattern.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 解析后的日期。 Parsed date.
    /// - Throws: `ConversionError.invalidDate`
    func date(_ pattern: DateKit.Pattern = .dateTime, in context: DateKit.Context = DateKit.defaultContext) throws -> Date {
        try date(pattern.rawValue, in: context)
    }

    /// 按候选格式列表解析为 `Date`（依次尝试，成功即返回）。 Return the first date matching a candidate format.
    ///
    /// 适用于“后端返回日期格式不固定”的场景： Use when the server varies its date format.
    /// 例如同一字段可能返回 `yyyy-MM-dd HH:mm:ss` 或 `yyyy/MM/dd HH:mm`。 A field may use either dashed or slashed dates.
    /// 通过候选格式列表可以避免业务层写多重 if/else 判断。 Use candidate formats to avoid branching at the call site.
    ///
    /// - Parameters:
    ///   - formats: 输入候选格式列表。 Formats to try in order.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 解析后的日期。 Parsed date.
    /// - Throws: `ConversionError.invalidDate`
    func date(_ formats: [String], in context: DateKit.Context = DateKit.defaultContext) throws -> Date {
        for format in formats {
            if let parsed = try? DateConversion.parse(self, format: format, context: context) {
                return parsed
            }
        }
        throw ConversionError.invalidDate(self)
    }

    /// 按候选日期模式列表解析为 `Date`（依次尝试，成功即返回）。 Return the first date matching a candidate pattern.
    ///
    /// 适用于“后端返回日期格式不固定”的场景， Use when the server varies its date format.
    /// 与 `date(_ formats:)` 作用一致，但使用内置 `DateKit.Pattern` 更易维护。 Like date(_ formats:) with typed DateKit patterns.
    ///
    /// - Parameters:
    ///   - patterns: 输入候选日期模式列表。 Input date patterns.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 解析后的日期。 Parsed date.
    /// - Throws: `ConversionError.invalidDate`
    func date(_ patterns: [DateKit.Pattern], in context: DateKit.Context = DateKit.defaultContext) throws -> Date {
        try date(patterns.map(\.rawValue), in: context)
    }

    /// 自动识别常见日期模式并解析为 `Date`。 Parse the first matching common date pattern.
    ///
    /// 适用于“后端返回格式不明确且希望零配置快速解析”的场景。 Detect common server formats without configuration.
    /// 内部会按 `patterns` 的顺序依次尝试。 Try patterns in the supplied order.
    ///
    /// - Parameters:
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - patterns: 自动识别模式列表。 Patterns to try in order.
    /// - Returns: 解析后的日期。 Parsed date.
    /// - Throws: `ConversionError.invalidDate`
    func date(in context: DateKit.Context = DateKit.defaultContext, patterns: [DateKit.Pattern] = DateKit.commonDatePatterns) throws -> Date {
        try date(patterns, in: context)
    }

    /// 日期字符串格式互转。 Reformat date text.
    ///
    /// - Parameters:
    ///   - inputFormat: 输入格式。 Source format.
    ///   - outputFormat: 输出格式。 Output format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 转换后的日期字符串。 Reformatted date.
    /// - Throws: `ConversionError.invalidDate`
    func dateString(from inputFormat: String, to outputFormat: String, in context: DateKit.Context = DateKit.defaultContext) throws -> String {
        let value = try date(inputFormat, in: context)
        return DateConversion.format(value, format: outputFormat, context: context)
    }

    /// 日期模式转换。 Change date patterns.
    ///
    /// - Parameters:
    ///   - inputPattern: 输入模式。 Source pattern.
    ///   - outputPattern: 输出模式。 Output pattern.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 转换后的日期字符串。 Reformatted date.
    /// - Throws: `ConversionError.invalidDate`
    func dateString(from inputPattern: DateKit.Pattern, to outputPattern: DateKit.Pattern, in context: DateKit.Context = DateKit.defaultContext) throws -> String {
        try dateString(from: inputPattern.rawValue, to: outputPattern.rawValue, in: context)
    }

    /// 日期字符串格式转换（自动识别输入格式）。 Detect the input format before reformatting.
    ///
    /// 适用于“输入日期格式不固定，但输出格式固定”的场景， Normalize varying input dates to one output format.
    /// 常用于接口数据统一展示格式。 Normalize service responses for display.
    ///
    /// - Parameters:
    ///   - outputFormat: 输出格式。 Output format.
    ///   - inputFormats: 输入候选格式列表，默认 `DateKit.commonDateFormats`。 Candidate formats, default DateKit.commonDateFormats.
    /// - Throws: `ConversionError.invalidDate`
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Returns: 按目标格式输出的日期 Date in the requested format.
    func dateString(
        to outputFormat: String,
        inputFormats: [String] = DateKit.commonDateFormats,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> String {
        let value = try date(inputFormats, in: context)
        return DateConversion.format(value, format: outputFormat, context: context)
    }

    /// 日期字符串格式转换（自动识别输入模式）。 Detect the input pattern before reformatting.
    ///
    /// 适用于“输入格式不固定，但希望通过 `DateKit.Pattern` 管理格式定义”的场景。 Manage varying date formats with DateKit.Pattern.
    ///
    /// - Throws: `ConversionError.invalidDate`
    ///
    /// - Parameter outputPattern: 目标日期模式 Output date pattern.
    /// - Parameter inputPatterns: 按顺序尝试的日期模式 Ordered input patterns.
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Returns: 按目标格式输出的日期 Date in the requested format.
    func dateString(
        to outputPattern: DateKit.Pattern,
        inputPatterns: [DateKit.Pattern] = DateKit.commonDatePatterns,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> String {
        let value = try date(inputPatterns, in: context)
        return DateConversion.format(value, format: outputPattern.rawValue, context: context)
    }

    /// 比较两个日期字符串。 Compare two dates in text form.
    ///
    /// - Parameters:
    ///   - other: 另一日期字符串。 Comparison date text.
    ///   - format: 输入格式。 Input format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 比较结果。 Ordering of the operands.
    /// - Throws: `ConversionError.invalidDate`
    func dateCompare(with other: String, format: String, in context: DateKit.Context = DateKit.defaultContext) throws -> ComparisonResult {
        try DateConversion.compare(self, other, format: format, context: context)
    }

    /// 计算两个日期字符串差值（`other - self`）。 Subtract this date from the other date.
    ///
    /// - Throws: `ConversionError.invalidDate`
    ///
    /// - Parameter other: 比较日期文本 Comparison date text.
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Parameter unit: 时间单位 Time unit.
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Returns: 以指定单位表示的目标日期减当前日期 Target minus receiver in the requested unit.
    func dateDistance(
        to other: String,
        format: String,
        unit: DateConversion.DateDifferenceUnit,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> Decimal {
        try DateConversion.difference(self, other, unit: unit, format: format, context: context)
    }

    /// 日期字符串转时间戳。 Parse date text into a timestamp.
    ///
    /// - Throws: `ConversionError.invalidDate`
    ///
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Parameter unit: 时间单位 Time unit.
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Returns: 指定单位的 Unix 时间戳 Unix timestamp in the requested unit.
    func timestamp(
        _ format: String,
        unit: DateConversion.TimestampUnit = .second,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> Decimal {
        DateConversion.timestamp(from: try date(format, in: context), unit: unit)
    }

    /// 日期字符串按内置模式转时间戳。 Parse a typed pattern into a timestamp.
    ///
    /// - Throws: `ConversionError.invalidDate`
    ///
    /// - Parameter pattern: 输入日期模式 Input pattern.
    /// - Parameter unit: 时间单位 Time unit.
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Returns: 指定单位的 Unix 时间戳 Unix timestamp in the requested unit.
    func timestamp(
        _ pattern: DateKit.Pattern = .dateTime,
        unit: DateConversion.TimestampUnit = .second,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> Decimal {
        try timestamp(pattern.rawValue, unit: unit, in: context)
    }

    /// 日期字符串按自动识别模式转时间戳。 Detect a pattern and return a timestamp.
    ///
    /// - Throws: `ConversionError.invalidDate`
    ///
    /// - Parameter unit: 时间单位 Time unit.
    /// - Parameter context: 日期运算的日历、地区和时区 Calendar, locale and time zone.
    /// - Parameter patterns: 候选日期模式 Candidate date patterns.
    /// - Returns: 指定单位的 Unix 时间戳 Unix timestamp in the requested unit.
    func timestamp(
        unit: DateConversion.TimestampUnit = .second,
        in context: DateKit.Context = DateKit.defaultContext,
        patterns: [DateKit.Pattern] = DateKit.commonDatePatterns
    ) throws -> Decimal {
        DateConversion.timestamp(from: try date(patterns, in: context), unit: unit)
    }

    /// 日期字符串转时间戳字符串。 Parse date text into timestamp digits.
    ///
    /// - Parameters:
    ///   - format: 输入格式。 Input format.
    ///   - unit: 输出时间戳单位。 Output timestamp unit.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 时间戳字符串。 Unix timestamp text.
    /// - Throws: `ConversionError.invalidDate`
    func timestampString(
        _ format: String,
        unit: DateConversion.TimestampUnit = .second,
        scale: Int? = nil,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> String {
        try timestamp(format, unit: unit, in: context).stringValue(scale: scale)
    }

    /// 当前字符串按时间戳解析并格式化为日期字符串。 Parse a timestamp and format the corresponding date.
    ///
    /// - Parameters:
    ///   - unit: 当前时间戳单位。 Source timestamp unit.
    ///   - format: 输出日期格式。 Output date format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 格式化后的日期字符串。 Formatted date.
    /// - Throws: `ConversionError.invalidNumber`
    func dateStringFromTimestamp(
        unit: DateConversion.TimestampUnit = .second,
        format: String,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> String {
        let value = try DecimalParser.parse(self)
        return Date.fromTimestamp(value, unit: unit).formatted(format, in: context)
    }

    /// 时间戳单位互转并返回字符串。 Convert timestamp units and return text.
    ///
    /// - Parameters:
    ///   - from: 源时间戳单位。 Source timestamp unit.
    ///   - to: 目标时间戳单位。 Target timestamp unit.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    /// - Returns: 转换后的时间戳字符串。 Timestamp text.
    /// - Throws: `ConversionError.invalidNumber`
    func convertTimestamp(
        from: DateConversion.TimestampUnit,
        to: DateConversion.TimestampUnit,
        scale: Int? = nil
    ) throws -> String {
        let value = try DecimalParser.parse(self)
        let converted = DateConversion.convertTimestamp(value, from: from, to: to)
        return converted.stringValue(scale: scale)
    }

    /// 获取相对时间代理。 Bind relative date queries.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 相对时间代理。 Relative date queries.
    /// - Throws: `ConversionError.invalidDate`
    func relative(
        _ format: String,
        to reference: Date = Date(),
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> DateRelativeProxy {
        try date(format, in: context).relative(to: reference, in: context)
    }

    /// 获取相对时间代理（内置模式）。 Bind relative date queries using a built-in pattern.
    ///
    /// - Parameters:
    ///   - pattern: 输入日期模式。 Source date pattern.
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 相对时间代理。 Relative date queries.
    /// - Throws: `ConversionError.invalidDate`
    func relative(
        _ pattern: DateKit.Pattern = .dateTime,
        to reference: Date = Date(),
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> DateRelativeProxy {
        try relative(pattern.rawValue, to: reference, in: context)
    }

    /// 获取相对时间代理（自动识别模式）。 Detect the pattern for relative date queries.
    ///
    /// - Parameters:
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - patterns: 自动识别模式列表。 Patterns to try in order.
    /// - Returns: 相对时间代理。 Relative date queries.
    /// - Throws: `ConversionError.invalidDate`
    func relative(
        to reference: Date = Date(),
        in context: DateKit.Context = DateKit.defaultContext,
        patterns: [DateKit.Pattern] = DateKit.commonDatePatterns
    ) throws -> DateRelativeProxy {
        try date(patterns, in: context).relative(to: reference, in: context)
    }

    /// 判断当前日期字符串是否在 `start...end` 范围。 Check whether the date text falls between the endpoints.
    ///
    /// - Parameters:
    ///   - start: 起始日期字符串。 Start date text.
    ///   - end: 结束日期字符串。 End date text.
    ///   - format: 输入格式。 Input format.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否在区间内。 True for a date in range.
    /// - Throws: `ConversionError.invalidDate`
    func isBetween(
        _ start: String,
        and end: String,
        format: String,
        inclusive: Bool = true,
        in context: DateKit.Context = DateKit.defaultContext
    ) throws -> Bool {
        let target = try date(format, in: context)
        let startDate = try start.date(format, in: context)
        let endDate = try end.date(format, in: context)
        return target.isInRange(from: startDate, to: endDate, inclusive: inclusive)
    }

    /// 判断是否为昨天。 Check for yesterday.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为昨天。 True for yesterday.
    /// - Throws: `ConversionError.invalidDate`
    func isYesterday(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isYesterday
    }

    /// 判断是否为昨天（自动识别模式）。 Detect the format and check for yesterday.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - patterns: 自动识别模式列表。 Patterns to try in order.
    /// - Returns: 是否为昨天。 True for yesterday.
    /// - Throws: `ConversionError.invalidDate`
    func isYesterday(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext, patterns: [DateKit.Pattern] = DateKit.commonDatePatterns) throws -> Bool {
        try relative(to: ref, in: context, patterns: patterns).isYesterday
    }

    /// 判断是否为今天。 Check for today.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为今天。 True for today.
    /// - Throws: `ConversionError.invalidDate`
    func isToday(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isToday
    }

    /// 判断是否为今天（自动识别模式）。 Detect the format and check for today.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - patterns: 自动识别模式列表。 Patterns to try in order.
    /// - Returns: 是否为今天。 True for today.
    /// - Throws: `ConversionError.invalidDate`
    func isToday(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext, patterns: [DateKit.Pattern] = DateKit.commonDatePatterns) throws -> Bool {
        try relative(to: ref, in: context, patterns: patterns).isToday
    }

    /// 判断是否为明天。 Check for tomorrow.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为明天。 True for tomorrow.
    /// - Throws: `ConversionError.invalidDate`
    func isTomorrow(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isTomorrow
    }

    /// 判断是否为明天（自动识别模式）。 Detect the format and check for tomorrow.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - patterns: 自动识别模式列表。 Patterns to try in order.
    /// - Returns: 是否为明天。 True for tomorrow.
    /// - Throws: `ConversionError.invalidDate`
    func isTomorrow(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext, patterns: [DateKit.Pattern] = DateKit.commonDatePatterns) throws -> Bool {
        try relative(to: ref, in: context, patterns: patterns).isTomorrow
    }

    /// 判断是否为前天。 Check for two days ago.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为前天。 True for two days ago.
    /// - Throws: `ConversionError.invalidDate`
    func isDayBeforeYesterday(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isDayBeforeYesterday
    }

    /// 判断是否为上周。 Check for last week.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为上周。 True for last week.
    /// - Throws: `ConversionError.invalidDate`
    func isLastWeek(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isLastWeek
    }

    /// 判断是否为下周。 Check for next week.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为下周。 True for next week.
    /// - Throws: `ConversionError.invalidDate`
    func isNextWeek(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isNextWeek
    }

    /// 判断是否为去年。 Check for last year.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为去年。 True for last year.
    /// - Throws: `ConversionError.invalidDate`
    func isLastYear(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isLastYear
    }

    /// 判断是否为明年。 Check for next year.
    ///
    /// - Parameters:
    ///   - format: 输入日期格式。 Input date format.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否为明年。 True for next year.
    /// - Throws: `ConversionError.invalidDate`
    func isNextYear(_ format: String, ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) throws -> Bool {
        try relative(format, to: ref, in: context).isNextYear
    }
}
