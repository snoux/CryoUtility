import Foundation

/// 百分比转换（字符串）。 Percentages in text.
public extension String {
    /// 百分数转比率，例如 `"12.5" -> 0.125`。 Convert 12.5 percentage points to 0.125.
    ///
    /// - Throws: `ConversionError.invalidNumber`
    /// - Returns: 百分数除以 100 Percentage points divided by 100.
    func percentToRatio() throws -> Decimal {
        PercentageConversion.percentToRatio(try DecimalParser.parse(self))
    }

    /// 比率转百分数，例如 `"0.125" -> 12.5`。 Convert a ratio such as 0.125 to 12.5.
    ///
    /// - Throws: `ConversionError.invalidNumber`
    /// - Returns: 原比率乘以 100 Ratio multiplied by 100.
    func ratioToPercent() throws -> Decimal {
        PercentageConversion.ratioToPercent(try DecimalParser.parse(self))
    }

    /// 百分数转比率并输出字符串。 Return the ratio as text.
    ///
    /// - Parameter scale: 小数位（可选）。 Optional decimal places.
    /// - Returns: 比率字符串。 Ratio text.
    /// - Throws: `ConversionError.invalidNumber`
    func percentToRatioString(scale: Int? = nil) throws -> String {
        try percentToRatio().stringValue(scale: scale)
    }

    /// 比率转百分数并输出字符串。 Format the ratio in percentage points.
    ///
    /// - Parameter scale: 小数位（可选）。 Optional decimal places.
    /// - Returns: 百分数字符串。 Percentage text.
    /// - Throws: `ConversionError.invalidNumber`
    func ratioToPercentString(scale: Int? = nil) throws -> String {
        try ratioToPercent().stringValue(scale: scale)
    }
}

/// 百分比转换（整数）。 Integer percentages.
public extension BinaryInteger {
    /// 百分数转比率。 Divide percentage points by 100.
    /// - Returns: 百分数除以 100 Percentage points divided by 100.
    func percentToRatio() -> Decimal {
        PercentageConversion.percentToRatio(utilityDecimal)
    }

    /// 比率转百分数。 Multiply a ratio by 100.
    /// - Returns: 原比率乘以 100 Ratio multiplied by 100.
    func ratioToPercent() -> Decimal {
        PercentageConversion.ratioToPercent(utilityDecimal)
    }
}

/// 百分比转换（浮点）。 Floating-point percentages.
public extension BinaryFloatingPoint {
    /// 百分数转比率。 Divide percentage points by 100.
    /// - Returns: 百分数除以 100 Percentage points divided by 100.
    func percentToRatio() -> Decimal {
        PercentageConversion.percentToRatio(utilityDecimal)
    }

    /// 比率转百分数。 Multiply a ratio by 100.
    /// - Returns: 原比率乘以 100 Ratio multiplied by 100.
    func ratioToPercent() -> Decimal {
        PercentageConversion.ratioToPercent(utilityDecimal)
    }
}

/// 百分比转换（Decimal）。 Decimal percentages.
public extension Decimal {
    /// 百分数转比率。 Divide percentage points by 100.
    /// - Returns: 百分数除以 100 Percentage points divided by 100.
    func percentToRatio() -> Decimal {
        PercentageConversion.percentToRatio(self)
    }

    /// 比率转百分数。 Multiply a ratio by 100.
    /// - Returns: 原比率乘以 100 Ratio multiplied by 100.
    func ratioToPercent() -> Decimal {
        PercentageConversion.ratioToPercent(self)
    }

    /// 百分数字符串形式。 Percentage as text.
    ///
    /// - Parameter scale: 小数位（可选）。 Optional decimal places.
    /// - Returns: 百分数字符串。 Percentage text.
    func asPercentString(scale: Int? = nil) -> String {
        ratioToPercent().stringValue(scale: scale)
    }
}
