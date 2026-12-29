import Foundation

/// 日期转换与比较工具。 Convert and compare dates.
public enum DateConversion {
    /// 时间戳单位。 Unix timestamp unit.
    public enum TimestampUnit: String, CaseIterable {
        /// 秒级时间戳（如 `1704067200`）。 Unix timestamp in seconds.
        case second
        /// 毫秒级时间戳（如 `1704067200000`）。 Unix timestamp in milliseconds.
        case millisecond

        var factor: Decimal {
            switch self {
            case .second: return 1
            case .millisecond: return 1000
            }
        }
    }

    /// 日期差值单位。 Unit of a date difference.
    public enum DateDifferenceUnit: String, CaseIterable {
        /// 秒。 Second.
        case second
        /// 分钟。 Minute.
        case minute
        /// 小时。 Hour.
        case hour
        /// 天（按 24 小时）。 Fixed 24-hour day.
        case day

        var factor: Decimal {
            switch self {
            case .second: return 1
            case .minute: return 60
            case .hour: return 3600
            case .day: return 86400
            }
        }
    }

    /// 相对时间标签。 Relative calendar label.
    public enum RelativeDateTag: String, CaseIterable {
        /// 前天。 Two days ago.
        case dayBeforeYesterday
        /// 昨天。 Yesterday.
        case yesterday
        /// 今天。 Today.
        case today
        /// 明天。 Tomorrow.
        case tomorrow
        /// 上周。 Previous week.
        case lastWeek
        /// 下周。 Following week.
        case nextWeek
        /// 去年。 Previous year.
        case lastYear
        /// 明年。 Next year.
        case nextYear
    }

    /// 将字符串解析为 `Date`。 Parse date text.
    ///
    /// - Parameters:
    ///   - text: 输入日期字符串。 Date text.
    ///   - format: 输入格式。 Input format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 解析后的 `Date`。 Parsed Date.
    /// - Throws: `ConversionError.invalidDate`
    public static func parse(
        _ text: String,
        format: String,
        context: DateKit.Context = DateKit.defaultContext
    ) throws -> Date {
        let formatter = DateFormatter()
        formatter.locale = context.locale
        formatter.timeZone = context.timeZone
        formatter.dateFormat = format

        guard let date = formatter.date(from: text.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw ConversionError.invalidDate(text)
        }

        return date
    }

    /// 将 `Date` 格式化为字符串。 Format a Date as text.
    ///
    /// - Parameters:
    ///   - date: 输入日期。 Input date.
    ///   - format: 输出格式。 Output format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 格式化后的日期字符串。 Formatted date.
    public static func format(
        _ date: Date,
        format: String,
        context: DateKit.Context = DateKit.defaultContext
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = context.locale
        formatter.timeZone = context.timeZone
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    /// 比较两个日期字符串。 Compare two dates in text form.
    ///
    /// - Parameters:
    ///   - lhs: 左侧日期字符串。 Left date text.
    ///   - rhs: 右侧日期字符串。 Right date text.
    ///   - format: 输入格式。 Input format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 比较结果。 Ordering of the operands.
    /// - Throws: `ConversionError.invalidDate`
    public static func compare(
        _ lhs: String,
        _ rhs: String,
        format: String,
        context: DateKit.Context = DateKit.defaultContext
    ) throws -> ComparisonResult {
        let left = try parse(lhs, format: format, context: context)
        let right = try parse(rhs, format: format, context: context)
        return left.compare(right)
    }

    /// 计算两个日期字符串的差值。 Find the difference between date strings.
    ///
    /// - Parameters:
    ///   - lhs: 左侧日期字符串。 Left date text.
    ///   - rhs: 右侧日期字符串。 Right date text.
    ///   - unit: 差值单位。 Unit of the difference.
    ///   - format: 输入格式。 Input format.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: `rhs - lhs` 的差值。 Right minus left.
    /// - Throws: `ConversionError.invalidDate`
    public static func difference(
        _ lhs: String,
        _ rhs: String,
        unit: DateDifferenceUnit,
        format: String,
        context: DateKit.Context = DateKit.defaultContext
    ) throws -> Decimal {
        let left = try parse(lhs, format: format, context: context)
        let right = try parse(rhs, format: format, context: context)

        let seconds = Decimal(right.timeIntervalSince1970 - left.timeIntervalSince1970)
        return seconds / unit.factor
    }

    /// 时间戳转 `Date`。 Read a Date from a timestamp.
    ///
    /// - Parameters:
    ///   - timestamp: 时间戳值。 Unix timestamp.
    ///   - unit: 时间戳单位（秒或毫秒）。 Seconds or milliseconds.
    /// - Returns: 转换后的日期。 Converted date.
    public static func date(from timestamp: Decimal, unit: TimestampUnit = .second) -> Date {
        let seconds = timestamp / unit.factor
        return Date(timeIntervalSince1970: NSDecimalNumber(decimal: seconds).doubleValue)
    }

    /// `Date` 转时间戳。 Convert Date to a Unix timestamp.
    ///
    /// - Parameters:
    ///   - date: 输入日期。 Input date.
    ///   - unit: 时间戳单位（秒或毫秒）。 Seconds or milliseconds.
    /// - Returns: 时间戳值。 Unix timestamp.
    public static func timestamp(from date: Date, unit: TimestampUnit = .second) -> Decimal {
        Decimal(date.timeIntervalSince1970) * unit.factor
    }

    /// 时间戳单位转换。 Change timestamp units.
    ///
    /// - Parameters:
    ///   - value: 原始时间戳。 Original timestamp.
    ///   - from: 源时间戳单位。 Source timestamp unit.
    ///   - to: 目标时间戳单位。 Target timestamp unit.
    /// - Returns: 转换后的时间戳。 Timestamp in the target unit.
    public static func convertTimestamp(_ value: Decimal, from: TimestampUnit, to: TimestampUnit) -> Decimal {
        let seconds = value / from.factor
        return seconds * to.factor
    }

    /// 判断目标时间是否在“参考时间往前指定区间”内。 Check the target against the lookback window.
    ///
    /// - Parameters:
    ///   - target: 目标时间。 Target instant.
    ///   - value: 范围值（例如 `7`）。 Window size such as 7.
    ///   - component: 时间粒度（如 `.day`、`.month`）。 Granularity such as day or month.
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否落在指定区间内。 True for a date in range.
    public static func isWithinPastRange(
        _ target: Date,
        value: Int,
        component: Calendar.Component,
        reference: Date = Date(),
        context: DateKit.Context = DateKit.defaultContext,
        inclusive: Bool = true
    ) -> Bool {
        guard value >= 0 else { return false }
        guard let start = context.calendar.date(byAdding: component, value: -value, to: reference) else {
            return false
        }

        if inclusive {
            return target >= start && target <= reference
        }
        return target > start && target < reference
    }

    /// 判断目标时间是否处于指定起止时间区间。 Check the target against both endpoints.
    ///
    /// - Parameters:
    ///   - target: 目标时间。 Target instant.
    ///   - start: 起始时间。 Start instant.
    ///   - end: 结束时间。 End instant.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否处于指定区间内。 True for a date in range.
    public static func isInRange(_ target: Date, from start: Date, to end: Date, inclusive: Bool = true) -> Bool {
        let lower = min(start, end)
        let upper = max(start, end)
        if inclusive {
            return target >= lower && target <= upper
        }
        return target > lower && target < upper
    }

    /// 判断目标时间是否符合“昨天/今天/明天/上周/下周/去年/明年”等相对标签。 Match a relative day, week or year.
    ///
    /// - Parameters:
    ///   - target: 目标时间。 Target instant.
    ///   - tag: 相对时间标签。 Relative time label.
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    /// - Returns: 是否匹配指定相对时间标签。 True for a matching relative label.
    public static func isRelative(
        _ target: Date,
        as tag: RelativeDateTag,
        reference: Date = Date(),
        context: DateKit.Context = DateKit.defaultContext
    ) -> Bool {
        let calendar = context.calendar

        switch tag {
        case .today:
            return calendar.isDate(target, inSameDayAs: reference)
        case .yesterday:
            guard let expected = calendar.date(byAdding: .day, value: -1, to: reference) else { return false }
            return calendar.isDate(target, inSameDayAs: expected)
        case .tomorrow:
            guard let expected = calendar.date(byAdding: .day, value: 1, to: reference) else { return false }
            return calendar.isDate(target, inSameDayAs: expected)
        case .dayBeforeYesterday:
            guard let expected = calendar.date(byAdding: .day, value: -2, to: reference) else { return false }
            return calendar.isDate(target, inSameDayAs: expected)
        case .lastWeek:
            guard let expected = calendar.date(byAdding: .weekOfYear, value: -1, to: reference) else { return false }
            return calendar.isDate(target, equalTo: expected, toGranularity: .weekOfYear)
        case .nextWeek:
            guard let expected = calendar.date(byAdding: .weekOfYear, value: 1, to: reference) else { return false }
            return calendar.isDate(target, equalTo: expected, toGranularity: .weekOfYear)
        case .lastYear:
            guard let expected = calendar.date(byAdding: .year, value: -1, to: reference) else { return false }
            return calendar.isDate(target, equalTo: expected, toGranularity: .year)
        case .nextYear:
            guard let expected = calendar.date(byAdding: .year, value: 1, to: reference) else { return false }
            return calendar.isDate(target, equalTo: expected, toGranularity: .year)
        }
    }
}
