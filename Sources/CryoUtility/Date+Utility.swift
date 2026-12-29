import Foundation

/// 日期相对判断代理。 Relative date predicates.
///
/// 调用链说明： Call sequence.
/// 1. `String` 先通过 `date(_:in:)` 解析为 `Date` Parse the string using date(_:in:).
/// 2. 再通过 `relative(to:in:)` 绑定参考时间与上下文 Bind the reference and context using relative(to:in:).
/// 3. 最后读取 `isYesterday / isToday / ...` 等语义属性 Read predicates such as isYesterday.
///
/// 示例： Example.
/// `try "2026-03-09 12:00:00".relative("yyyy-MM-dd HH:mm:ss", to: ref, in: .cn).isYesterday`
public struct DateRelativeProxy: Sendable {
    /// 待判断的日期 Date being evaluated.
    public let target: Date
    /// 相对日期基准 Reference instant.
    public let reference: Date
    /// 日期运算的日历、地区和时区 Calendar, locale and time zone.
    public let context: DateKit.Context

    /// 初始化相对时间代理。 Bind a reference for relative queries.
    ///
    /// - Parameters:
    ///   - target: 目标时间。 Target instant.
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（语言/时区/日历）。 Locale, zone and calendar.
    public init(target: Date, reference: Date, context: DateKit.Context) {
        self.target = target
        self.reference = reference
        self.context = context
    }

    /// 通用相对时间判断入口。 Evaluate a relative calendar predicate.
    ///
    /// - Parameter tag: 相对时间标签（如昨天、今天、上周等）。 Relative label such as yesterday.
    /// - Returns: 是否匹配指定相对时间标签。 True for a matching relative label.
    public func matches(_ tag: DateConversion.RelativeDateTag) -> Bool {
        DateConversion.isRelative(target, as: tag, reference: reference, context: context)
    }

    /// 目标时间是否为参考时间的前天。 Two days before the reference.
    public var isDayBeforeYesterday: Bool {
        matches(.dayBeforeYesterday)
    }

    /// 目标时间是否为参考时间的昨天。 Day before the reference.
    public var isYesterday: Bool {
        matches(.yesterday)
    }

    /// 目标时间是否与参考时间同一天。 Same day as the reference.
    public var isToday: Bool {
        matches(.today)
    }

    /// 目标时间是否为参考时间的明天。 Day after the reference.
    public var isTomorrow: Bool {
        matches(.tomorrow)
    }

    /// 目标时间是否处于参考时间的上周。 Week before the reference.
    public var isLastWeek: Bool {
        matches(.lastWeek)
    }

    /// 目标时间是否处于参考时间的下周。 Week after the reference.
    public var isNextWeek: Bool {
        matches(.nextWeek)
    }

    /// 目标时间是否处于参考时间的去年。 Year before the reference.
    public var isLastYear: Bool {
        matches(.lastYear)
    }

    /// 目标时间是否处于参考时间的明年。 Year after the reference.
    public var isNextYear: Bool {
        matches(.nextYear)
    }

    /// 判断是否在参考时间往前指定范围内。 Check the lookback window.
    ///
    /// - Parameters:
    ///   - value: 范围值（例如 `7`）。 Window size such as 7.
    ///   - component: 时间粒度（如 `.day`、`.month`）。 Granularity such as day or month.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否落在参考时间往前的指定范围内。 True for a date within the lookback period.
    public func withinPast(_ value: Int, _ component: Calendar.Component, inclusive: Bool = true) -> Bool {
        DateConversion.isWithinPastRange(
            target,
            value: value,
            component: component,
            reference: reference,
            context: context,
            inclusive: inclusive
        )
    }
}

/// 日期工具扩展。 Calendar and date operations.
public extension Date {
    /// 当天起始时间（00:00:00）。 Local midnight.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在天的起始时间。 Start of this day.
    func startOfDay(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.startOfDay(for: self)
    }

    /// 当天结束时间（23:59:59）。 Last whole second of the day.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在天的结束时间。 End of this day.
    func endOfDay(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        let start = calendar.startOfDay(for: self)
        let next = calendar.date(byAdding: .day, value: 1, to: start) ?? self
        return next.addingTimeInterval(-1)
    }

    /// 本周起始时间（按上下文 `Calendar` 的周规则）。 Start of the week using calendar rules.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在周的起始时间。 Start of this week.
    func startOfWeek(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.dateInterval(of: .weekOfYear, for: self)?.start ?? startOfDay(in: context)
    }

    /// 本周结束时间。 End of the week.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在周的结束时间。 End of this week.
    func endOfWeek(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        guard let end = calendar.dateInterval(of: .weekOfYear, for: self)?.end else {
            return endOfDay(in: context)
        }
        return end.addingTimeInterval(-1)
    }

    /// 本月起始时间。 Start of the month.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在月的起始时间。 Start of this month.
    func startOfMonth(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.dateInterval(of: .month, for: self)?.start ?? startOfDay(in: context)
    }

    /// 本月结束时间。 End of the month.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 当前日期所在月的结束时间。 End of this month.
    func endOfMonth(in context: DateKit.Context = DateKit.defaultContext) -> Date {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        guard let end = calendar.dateInterval(of: .month, for: self)?.end else {
            return endOfDay(in: context)
        }
        return end.addingTimeInterval(-1)
    }

    /// 日期加减（例如加 7 天、减 1 月）。 Offset a date by signed calendar units.
    ///
    /// - Parameters:
    ///   - value: 增减值（正数为增加，负数为减少）。 Signed offset, negative to subtract.
    ///   - component: 时间粒度（如 `.day`、`.month`）。 Granularity such as day or month.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 计算后的日期；无法计算时返回 `nil`。 Adjusted date or nil if unavailable.
    func adding(
        _ value: Int,
        _ component: Calendar.Component,
        in context: DateKit.Context = DateKit.defaultContext
    ) -> Date? {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.date(byAdding: component, value: value, to: self)
    }

    /// 是否与另一个时间处于同一天。 Check for the same calendar day.
    ///
    /// - Parameters:
    ///   - other: 对比时间。 Comparison instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为同一天。 True for the same day.
    func isSameDay(as other: Date, in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.isDate(self, inSameDayAs: other)
    }

    /// 是否为周末。 Weekend in this calendar.
    ///
    /// - Parameter context: 日期上下文（默认中文东八区公历）。 Locale, time zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为周末。 True for a weekend.
    func isWeekend(in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        return calendar.isDateInWeekend(self)
    }

    /// 计算到另一个日期的“天数差”（按自然日，不含小数）。 Count whole calendar days to another date.
    ///
    /// - Parameters:
    ///   - other: 目标日期。 Target date.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: `other - self` 的自然日差值。 Calendar days from self to other.
    func days(to other: Date, in context: DateKit.Context = DateKit.defaultContext) -> Int {
        var calendar = context.calendar
        calendar.timeZone = context.timeZone
        let from = calendar.startOfDay(for: self)
        let to = calendar.startOfDay(for: other)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    /// 日期格式化。 Format a date.
    ///
    /// - Parameters:
    ///   - format: 输出日期格式。 Output date format.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 格式化后的日期字符串。 Formatted date.
    func formatted(_ format: String, in context: DateKit.Context = DateKit.defaultContext) -> String {
        DateConversion.format(self, format: format, context: context)
    }

    /// 转换为时间戳。 Produce a Unix timestamp.
    ///
    /// - Parameter unit: 时间戳单位（秒或毫秒）。 Seconds or milliseconds.
    /// - Returns: 时间戳值。 Unix timestamp.
    func timestamp(unit: DateConversion.TimestampUnit = .second) -> Decimal {
        DateConversion.timestamp(from: self, unit: unit)
    }

    /// 相对时间代理（昨天/今天/明天等）。 Query dates relative to a reference.
    ///
    /// - Parameters:
    ///   - reference: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 绑定参考时间与上下文的相对判断代理。 Queries bound to a reference and context.
    func relative(to reference: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> DateRelativeProxy {
        DateRelativeProxy(target: self, reference: reference, context: context)
    }

    /// 判断是否在指定区间。 Test interval membership.
    ///
    /// - Parameters:
    ///   - start: 起始时间。 Start instant.
    ///   - end: 结束时间。 End instant.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否在区间内。 True for a date in range.
    func isInRange(from start: Date, to end: Date, inclusive: Bool = true) -> Bool {
        DateConversion.isInRange(self, from: start, to: end, inclusive: inclusive)
    }

    /// 判断是否在指定区间（语义化别名）。 Alias for interval membership.
    ///
    /// - Parameters:
    ///   - start: 起始时间。 Start instant.
    ///   - end: 结束时间。 End instant.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否在区间内。 True for a date in range.
    func isBetween(_ start: Date, and end: Date, inclusive: Bool = true) -> Bool {
        isInRange(from: start, to: end, inclusive: inclusive)
    }

    /// 判断是否为前天。 Check for two days ago.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的前天。 True for two days before the reference.
    func isDayBeforeYesterday(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isDayBeforeYesterday
    }

    /// 判断是否为昨天。 Check for yesterday.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的昨天。 True for the preceding day.
    func isYesterday(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isYesterday
    }

    /// 判断是否为今天。 Check for today.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否与参考时间同一天。 True for the same calendar day.
    func isToday(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isToday
    }

    /// 判断是否为明天。 Check for tomorrow.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的明天。 True for the following day.
    func isTomorrow(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isTomorrow
    }

    /// 判断是否为上周。 Check for last week.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的上周。 True for the preceding week.
    func isLastWeek(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isLastWeek
    }

    /// 判断是否为下周。 Check for next week.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的下周。 True for the following week.
    func isNextWeek(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isNextWeek
    }

    /// 判断是否为去年。 Check for last year.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的去年。 True for the preceding year.
    func isLastYear(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isLastYear
    }

    /// 判断是否为明年。 Check for next year.
    ///
    /// - Parameters:
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    /// - Returns: 是否为参考时间的明年。 True for the following year.
    func isNextYear(ref: Date = Date(), in context: DateKit.Context = DateKit.defaultContext) -> Bool {
        relative(to: ref, in: context).isNextYear
    }

    /// 判断是否在参考时间往前指定范围内。 Check the lookback window.
    ///
    /// - Parameters:
    ///   - value: 范围值（例如 `7`）。 Window size such as 7.
    ///   - component: 时间粒度（如 `.day`、`.month`）。 Granularity such as day or month.
    ///   - ref: 参考时间。 Reference instant.
    ///   - context: 日期上下文（默认中文东八区公历）。 Locale, zone and calendar, defaulting to Chinese, Shanghai and Gregorian.
    ///   - inclusive: 是否包含边界。 Include endpoints.
    /// - Returns: 是否落在参考时间往前的指定范围内。 True for a date within the lookback period.
    func isWithinPast(
        _ value: Int,
        _ component: Calendar.Component,
        ref: Date = Date(),
        in context: DateKit.Context = DateKit.defaultContext,
        inclusive: Bool = true
    ) -> Bool {
        relative(to: ref, in: context).withinPast(value, component, inclusive: inclusive)
    }

    /// 时间戳转日期。 Read a date from a timestamp.
    ///
    /// - Parameters:
    ///   - value: 时间戳值。 Unix timestamp.
    ///   - unit: 时间戳单位（秒或毫秒）。 Seconds or milliseconds.
    /// - Returns: 转换后的日期。 Converted date.
    static func fromTimestamp(_ value: Decimal, unit: DateConversion.TimestampUnit = .second) -> Date {
        DateConversion.date(from: value, unit: unit)
    }
}
