import Foundation

/// 日期上下文配置。 Date interpretation settings.
public enum DateKit {
    /// 内置日期格式模式。 Built-in date formats.
    public enum Pattern: String, CaseIterable, Sendable {
        /// 精确到秒 Date and time to seconds — `yyyy-MM-dd HH:mm:ss`
        case dateTime = "yyyy-MM-dd HH:mm:ss"
        /// 精确到秒 Date and time to seconds — `yyyy/MM/dd HH:mm:ss`
        case dateTimeSlash = "yyyy/MM/dd HH:mm:ss"
        /// 精确到分钟 Date and time to minutes — `yyyy-MM-dd HH:mm`
        case dateMinute = "yyyy-MM-dd HH:mm"
        /// 精确到分钟 Date and time to minutes — `yyyy/MM/dd HH:mm`
        case dateMinuteSlash = "yyyy/MM/dd HH:mm"
        /// 仅年月日 Calendar date only — `yyyy-MM-dd`
        case date = "yyyy-MM-dd"
        /// 仅年月日 Calendar date only — `yyyy/MM/dd`
        case dateSlash = "yyyy/MM/dd"
        /// 精确到秒 Date and time to seconds — `yyyyMMddHHmmss`
        case compactDateTime = "yyyyMMddHHmmss"
        /// 仅年月日 Calendar date only — `yyyyMMdd`
        case compactDate = "yyyyMMdd"
        /// ISO8601（秒） ISO 8601 with seconds.
        case iso8601 = "yyyy-MM-dd'T'HH:mm:ssZ"
        /// ISO8601（毫秒） ISO 8601 with milliseconds.
        case iso8601Millis = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"

        /// 自动识别常用模式集合（按常见输入优先级排列）。 Common patterns in detection order.
        public static let common: [Pattern] = [
            .dateTime,
            .dateTimeSlash,
            .dateMinute,
            .dateMinuteSlash,
            .date,
            .dateSlash,
            .compactDateTime,
            .compactDate,
            .iso8601,
            .iso8601Millis
        ]
    }

    /// 日期上下文（语言、时区、日历）。 Locale, zone and calendar.
    public struct Context: Sendable {
        /// 语言环境（默认中文上下文为 `zh_CN`）。 Locale, zh_CN in the Chinese context.
        public let locale: Locale
        /// 时区（默认中文上下文为 `Asia/Shanghai`）。 Time zone, Asia/Shanghai in the Chinese context.
        public let timeZone: TimeZone
        /// 日历（默认中文上下文为公历 `gregorian`）。 Calendar, Gregorian in the Chinese context.
        public let calendar: Calendar

        /// 初始化日期上下文。 Configure date interpretation.
        ///
        /// - Parameters:
        ///   - locale: 语言环境。 Language and region.
        ///   - timeZone: 时区。 Time zone for interpretation.
        ///   - calendar: 日历。 Calendar for calculations.
        public init(locale: Locale, timeZone: TimeZone, calendar: Calendar) {
            var configured = calendar
            configured.timeZone = timeZone
            self.locale = locale
            self.timeZone = timeZone
            self.calendar = configured
        }

        /// 中文 + 东八区 + 公历。 Chinese locale, Shanghai time and Gregorian calendar.
        public static var cn: Context {
            let tz = TimeZone(identifier: "Asia/Shanghai") ?? TimeZone(secondsFromGMT: 8 * 3600) ?? .current
            return Context(
                locale: Locale(identifier: "zh_CN"),
                timeZone: tz,
                calendar: Calendar(identifier: .gregorian)
            )
        }
    }

    /// 内置常见输入日期格式（用于自动识别）。 Common formats for date detection.
    public static let commonDateFormats: [String] = Pattern.common.map(\.rawValue)

    /// 内置常见输入日期模式（用于自动识别，顺序即尝试顺序）。 Date patterns in parsing order.
    public static let commonDatePatterns: [Pattern] = [
        .dateTime,
        .dateTimeSlash,
        .dateMinute,
        .dateMinuteSlash,
        .date,
        .dateSlash,
        .compactDateTime,
        .compactDate,
        .iso8601,
        .iso8601Millis
    ]

    /// 默认上下文（全局生效）。 Global default context.
    public static let defaultContext: Context = .cn
}
