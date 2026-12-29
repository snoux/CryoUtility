import Foundation

/// 字符串金额转换。 Convert monetary text.
public extension String {
    /// 金额单位互转（同币种内部，不涉及汇率）。 Change denomination within a currency.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    /// - Returns: 转换后的金额。 Amount in the target unit.
    /// - Throws: `ConversionError.invalidNumber`、`ConversionError.invalidMoneyUnit`
    func convertMoney(from: MoneyUnit, to: MoneyUnit, currency: CurrencyCode = .cny) throws -> Decimal {
        let value = try DecimalParser.parse(self)
        return try MoneyConversion.convert(value, from: from, to: to, currency: currency)
    }

    /// 金额单位互转并返回字符串。 Convert monetary units to text.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 转换后的金额字符串。 Formatted amount.
    /// - Throws: `ConversionError.invalidNumber`、`ConversionError.invalidMoneyUnit`
    func convertMoneyString(
        from: MoneyUnit,
        to: MoneyUnit,
        currency: CurrencyCode = .cny,
        scale: Int? = nil,
        useGrouping: Bool = false,
        locale: Locale = .current
    ) throws -> String {
        let converted = try convertMoney(from: from, to: to, currency: currency)
        return MoneyConversion.format(converted, scale: scale, useGrouping: useGrouping, locale: locale)
    }

    /// 金额字符串格式化（仅用于展示，不做换算）。 Format amount text without changing units.
    ///
    /// - Parameters:
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 格式化后的金额字符串。 Formatted amount.
    /// - Throws: `ConversionError.invalidNumber`
    func formattedMoney(scale: Int? = nil, useGrouping: Bool = true, locale: Locale = .current) throws -> String {
        MoneyConversion.format(try DecimalParser.parse(self), scale: scale, useGrouping: useGrouping, locale: locale)
    }
}

/// 数字金额转换（整数）。 Money operations on integers.
public extension BinaryInteger {
    /// 金额单位互转（同币种内部，不涉及汇率）。 Change denomination within a currency.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    /// - Returns: 转换后的金额。 Amount in the target unit.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoney(from: MoneyUnit, to: MoneyUnit, currency: CurrencyCode = .cny) throws -> Decimal {
        try MoneyConversion.convert(utilityDecimal, from: from, to: to, currency: currency)
    }

    /// 金额单位互转并返回字符串。 Convert monetary units to text.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 转换后的金额字符串。 Formatted amount.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoneyString(
        from: MoneyUnit,
        to: MoneyUnit,
        currency: CurrencyCode = .cny,
        scale: Int? = nil,
        useGrouping: Bool = false,
        locale: Locale = .current
    ) throws -> String {
        let converted = try convertMoney(from: from, to: to, currency: currency)
        return MoneyConversion.format(converted, scale: scale, useGrouping: useGrouping, locale: locale)
    }

    /// 金额格式化（仅用于展示，不做换算）。 Format an amount without changing units.
    ///
    /// - Parameters:
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 格式化后的金额字符串。 Formatted amount.
    func formattedMoney(scale: Int? = nil, useGrouping: Bool = true, locale: Locale = .current) -> String {
        MoneyConversion.format(utilityDecimal, scale: scale, useGrouping: useGrouping, locale: locale)
    }
}

/// 数字金额转换（浮点）。 Money operations on floating-point values.
public extension BinaryFloatingPoint {
    /// 金额单位互转（同币种内部，不涉及汇率）。 Change denomination within a currency.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    /// - Returns: 转换后的金额。 Amount in the target unit.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoney(from: MoneyUnit, to: MoneyUnit, currency: CurrencyCode = .cny) throws -> Decimal {
        try MoneyConversion.convert(utilityDecimal, from: from, to: to, currency: currency)
    }

    /// 金额单位互转并返回字符串。 Convert monetary units to text.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 转换后的金额字符串。 Formatted amount.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoneyString(
        from: MoneyUnit,
        to: MoneyUnit,
        currency: CurrencyCode = .cny,
        scale: Int? = nil,
        useGrouping: Bool = false,
        locale: Locale = .current
    ) throws -> String {
        let converted = try convertMoney(from: from, to: to, currency: currency)
        return MoneyConversion.format(converted, scale: scale, useGrouping: useGrouping, locale: locale)
    }

    /// 金额格式化（仅用于展示，不做换算）。 Format an amount without changing units.
    ///
    /// - Parameters:
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 格式化后的金额字符串。 Formatted amount.
    func formattedMoney(scale: Int? = nil, useGrouping: Bool = true, locale: Locale = .current) -> String {
        MoneyConversion.format(utilityDecimal, scale: scale, useGrouping: useGrouping, locale: locale)
    }
}

/// 金额转换（Decimal）。 Decimal money operations.
public extension Decimal {
    /// 金额单位互转（同币种内部，不涉及汇率）。 Change denomination within a currency.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    /// - Returns: 转换后的金额。 Amount in the target unit.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoney(from: MoneyUnit, to: MoneyUnit, currency: CurrencyCode = .cny) throws -> Decimal {
        try MoneyConversion.convert(self, from: from, to: to, currency: currency)
    }

    /// 金额单位互转并返回字符串。 Convert monetary units to text.
    ///
    /// - Parameters:
    ///   - from: 源金额单位。 Source currency unit.
    ///   - to: 目标金额单位。 Target currency unit.
    ///   - currency: 币种，默认人民币。 Currency, default CNY.
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 转换后的金额字符串。 Formatted amount.
    /// - Throws: `ConversionError.invalidMoneyUnit`
    func convertMoneyString(
        from: MoneyUnit,
        to: MoneyUnit,
        currency: CurrencyCode = .cny,
        scale: Int? = nil,
        useGrouping: Bool = false,
        locale: Locale = .current
    ) throws -> String {
        let converted = try convertMoney(from: from, to: to, currency: currency)
        return MoneyConversion.format(converted, scale: scale, useGrouping: useGrouping, locale: locale)
    }

    /// 金额格式化（仅用于展示，不做换算）。 Format an amount without changing units.
    ///
    /// - Parameters:
    ///   - scale: 小数位（可选）。 Optional decimal places.
    ///   - useGrouping: 是否启用千分位分组。 Group thousands.
    ///   - locale: 地区格式，默认使用当前系统设置。 Formatting locale, default system.
    /// - Returns: 格式化后的金额字符串。 Formatted amount.
    func formattedMoney(scale: Int? = nil, useGrouping: Bool = true, locale: Locale = .current) -> String {
        MoneyConversion.format(self, scale: scale, useGrouping: useGrouping, locale: locale)
    }

    /// 将人民币主单位金额四舍五入到分后拆分。 Round to fen before splitting yuan.
    /// - Returns: 保留正负号的元角分 Signed yuan, jiao and fen.
    func splitCNY() -> CNYParts {
        MoneyConversion.splitCNY(self)
    }

    /// 按指定策略拆分元角分。 Split CNY with the selected rounding rule.
    ///
    /// - Parameter rounding: 分以下的处理规则 Sub-fen rounding policy.
    /// - Returns: 保留正负号的元角分 Signed yuan, jiao and fen.
    func splitCNY(rounding: CNYRounding) throws -> CNYParts {
        try MoneyConversion.splitCNY(self, rounding: rounding)
    }
}

/// 人民币元角分工具。 Split and combine yuan, jiao and fen.
public extension CNYParts {
    /// 元角分合并为人民币主单位金额。 Combine components into yuan.
    /// - Returns: 带符号的元金额 Signed amount in yuan.
    func toDecimalYuan() -> Decimal {
        MoneyConversion.mergeCNY(self)
    }
}
