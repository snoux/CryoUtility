import Foundation

/// 转换与解析相关错误。 Parsing and conversion failures.
public enum ConversionError: Error, LocalizedError {
    /// 输入文本无法解析为有效数字。 Invalid numeric text.
    case invalidNumber(String)
    /// 进制超出支持范围。 Unsupported numeric base.
    case invalidBase(Int)
    /// 指定进制下的值非法。 Invalid digits for the specified base.
    case invalidRadixValue(String, base: Int)
    /// 转换结果超出支持数值范围。 Result outside the supported numeric range.
    case overflow
    /// 中文数字文本无法解析。 Unrecognized Chinese numeral.
    case invalidChineseNumeral(String)
    /// 颜色文本无法解析。 Invalid color text.
    case invalidColor(String)
    /// 日期文本无法解析。 Unrecognized date text.
    case invalidDate(String)
    /// 坐标文本无法解析或坐标超出范围。 Malformed or out-of-range coordinates.
    case invalidCoordinate(String)
    /// 货币单位与币种不匹配。 Unsupported denomination for this currency.
    case invalidMoneyUnit(currency: String, unit: String)
    /// 金额包含分以下的尾数，无法精确拆分。 Fractional fen prevent exact splitting.
    case inexactCNYAmount

    /// 按系统首选语言返回错误描述。 Error description in the preferred language.
    public var errorDescription: String? {
        localizedDescription(locale: nil)
    }

    /// 返回指定语言的错误描述。传入 nil 时使用系统首选语言。 Error in the requested language or the system language for nil.
    ///
    /// - Parameter locale: 语言和地区，空值跟随系统 Locale or nil for system preferences.
    /// - Returns: 所选语言的错误消息 Error message in the selected language.
    public func localizedDescription(locale: Locale?) -> String {
        let localization = SDKLocalization(locale: locale)
        switch self {
        case .invalidNumber(let raw):
            return localization.format("error.invalidNumber", raw)
        case .invalidBase(let base):
            return localization.format("error.invalidBase", String(base))
        case .invalidRadixValue(let raw, let base):
            return localization.format("error.invalidRadixValue", raw, String(base))
        case .overflow:
            return localization.text("error.overflow")
        case .invalidChineseNumeral(let raw):
            return localization.format("error.invalidChineseNumeral", raw)
        case .invalidColor(let raw):
            return localization.format("error.invalidColor", raw)
        case .invalidDate(let raw):
            return localization.format("error.invalidDate", raw)
        case .invalidCoordinate(let raw):
            return localization.format("error.invalidCoordinate", raw)
        case .invalidMoneyUnit(let currency, let unit):
            return localization.format("error.invalidMoneyUnit", currency, unit)
        case .inexactCNYAmount:
            return localization.text("error.inexactCNYAmount")
        }
    }
}
