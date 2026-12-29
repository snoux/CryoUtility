import Foundation

extension BinaryInteger {
    var utilityDecimal: Decimal {
        Decimal(string: String(self)) ?? 0
    }
}

extension BinaryFloatingPoint {
    var utilityDecimal: Decimal {
        // Preserve Float’s shortest decimal spelling. 直接使用 Float 的最短十进制表示。
        Decimal(string: String(describing: self)) ?? 0
    }
}

/// 数字类型转换扩展（整数）。 Integer conversions.
public extension BinaryInteger {
    // MARK: - Length · 长度

    /// 长度单位互转。 Convert lengths.
    ///
    /// - Parameters:
    ///   - from: 源长度单位。 Source length unit.
    ///   - to: 目标长度单位。 Target length unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertLength(from: LengthUnit, to: LengthUnit) -> Decimal {
        ValueConversion.length(utilityDecimal, from: from, to: to)
    }

    // MARK: - Weight · 重量

    /// 重量单位互转。 Convert weights.
    ///
    /// - Parameters:
    ///   - from: 源重量单位。 Source weight unit.
    ///   - to: 目标重量单位。 Target weight unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertWeight(from: WeightUnit, to: WeightUnit) -> Decimal {
        ValueConversion.weight(utilityDecimal, from: from, to: to)
    }

    // MARK: - Area · 面积

    /// 面积单位互转。 Convert areas.
    ///
    /// - Parameters:
    ///   - from: 源面积单位。 Source area unit.
    ///   - to: 目标面积单位。 Target area unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertArea(from: AreaUnit, to: AreaUnit) -> Decimal {
        ValueConversion.area(utilityDecimal, from: from, to: to)
    }

    // MARK: - Volume · 体积

    /// 体积单位互转。 Convert volume units.
    ///
    /// - Parameters:
    ///   - from: 源体积单位。 Source volume unit.
    ///   - to: 目标体积单位。 Target volume unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertVolume(from: VolumeUnit, to: VolumeUnit) -> Decimal {
        ValueConversion.volume(utilityDecimal, from: from, to: to)
    }

    // MARK: - Time · 时间

    /// 时间单位互转。 Convert durations.
    ///
    /// - Parameters:
    ///   - from: 源时间单位。 Source duration unit.
    ///   - to: 目标时间单位。 Target duration unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTime(from: TimeUnit, to: TimeUnit) -> Decimal {
        ValueConversion.time(utilityDecimal, from: from, to: to)
    }

    /// 比较两个时间值大小。 Compare durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    /// - Returns: 比较结果。 Ordering of the operands.
    func compareTime<T: BinaryInteger>(with other: T, selfUnit: TimeUnit, otherUnit: TimeUnit) -> ComparisonResult {
        ValueConversion.compareTime(utilityDecimal, lhsUnit: selfUnit, other.utilityDecimal, rhsUnit: otherUnit)
    }

    /// 计算两个时间值差值。 Subtract durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    ///   - resultUnit: 差值输出单位。 Unit of the difference.
    /// - Returns: `other - self` 的差值。 Difference from self to other.
    func timeDifference<T: BinaryInteger>(
        to other: T,
        selfUnit: TimeUnit,
        otherUnit: TimeUnit,
        resultUnit: TimeUnit
    ) -> Decimal {
        ValueConversion.timeDifference(utilityDecimal, lhsUnit: selfUnit, other.utilityDecimal, rhsUnit: otherUnit, resultUnit: resultUnit)
    }

    // MARK: - Temperature · 温度

    /// 温度单位互转。 Convert temperature scales.
    ///
    /// - Parameters:
    ///   - from: 源温度单位。 Source temperature unit.
    ///   - to: 目标温度单位。 Target temperature unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTemperature(from: TemperatureUnit, to: TemperatureUnit) -> Decimal {
        ValueConversion.temperature(utilityDecimal, from: from, to: to)
    }

    // MARK: - Speed · 速度

    /// 速度单位互转。 Convert speeds.
    ///
    /// - Parameters:
    ///   - from: 源速度单位。 Source speed unit.
    ///   - to: 目标速度单位。 Target speed unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertSpeed(from: SpeedUnit, to: SpeedUnit) -> Decimal {
        ValueConversion.speed(utilityDecimal, from: from, to: to)
    }

    // MARK: - Radix · 进制

    /// 数字转目标进制字符串。 Write digits in the requested base.
    ///
    /// - Parameters:
    ///   - to: 目标进制（2...36）。 Target base from 2 to 36.
    ///   - uppercase: 字母是否大写。 Use capital letters.
    /// - Returns: 转换后的进制字符串。 Digits in the target base.
    /// - Throws: `ConversionError.invalidBase`、`ConversionError.overflow`。
    func convertRadix(to: Int, uppercase: Bool = true) throws -> String {
        guard (2...36).contains(to) else {
            throw ConversionError.invalidBase(to)
        }

        guard let value = Int64(exactly: self) else {
            throw ConversionError.overflow
        }

        return String(value, radix: to, uppercase: uppercase)
    }

    // MARK: - Chinese Numerals · 中文数字

    /// 普通数字转中文大写数字。 Spell a number in financial Chinese.
    ///
    /// - Returns: 中文大写数字字符串。 Financial Chinese numeral.
    func toChineseUppercaseNumber() -> String {
        ChineseUppercaseConverter.toUppercaseNumber(utilityDecimal)
    }

    /// 普通数字转中文金额大写。 Spell an amount in financial Chinese.
    ///
    /// - Returns: 中文金额大写字符串。 Chinese currency in words.
    func toChineseUppercaseCurrency() -> String {
        ChineseUppercaseConverter.toUppercaseCurrency(utilityDecimal)
    }

    // MARK: - Color · 颜色

    /// 将数字解析为颜色。 Decode a packed color.
    ///
    /// - Parameter hasAlpha: 是否按 `0xRRGGBBAA` 解析。 Read as 0xRRGGBBAA.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.overflow`、`ConversionError.invalidColor`
    func toColorRGBA(hasAlpha: Bool = false) throws -> ColorRGBA {
        guard let packed = Int(exactly: self) else {
            throw ConversionError.overflow
        }
        return try ColorRGBA.fromPackedInt(packed, hasAlpha: hasAlpha)
    }

    /// 将数字颜色值输出为十六进制字符串。 Format packed channels as hex.
    ///
    /// - Parameters:
    ///   - hasAlpha: 是否按 `0xRRGGBBAA` 解析。 Read as 0xRRGGBBAA.
    ///   - prefixHash: 是否输出 `#`。 Write leading hash.
    /// - Returns: 十六进制颜色字符串。 Hex color text.
    /// - Throws: `ConversionError.overflow`、`ConversionError.invalidColor`
    func toColorHex(hasAlpha: Bool = false, prefixHash: Bool = true) throws -> String {
        try toColorRGBA(hasAlpha: hasAlpha).hexString(includeAlpha: hasAlpha, prefixHash: prefixHash)
    }
}

/// 数字类型转换扩展（浮点）。 Floating-point conversions.
public extension BinaryFloatingPoint {
    // MARK: - Length · 长度

    /// 长度单位互转。 Convert lengths.
    ///
    /// - Parameters:
    ///   - from: 源长度单位。 Source length unit.
    ///   - to: 目标长度单位。 Target length unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertLength(from: LengthUnit, to: LengthUnit) -> Decimal {
        ValueConversion.length(utilityDecimal, from: from, to: to)
    }

    // MARK: - Weight · 重量

    /// 重量单位互转。 Convert weights.
    ///
    /// - Parameters:
    ///   - from: 源重量单位。 Source weight unit.
    ///   - to: 目标重量单位。 Target weight unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertWeight(from: WeightUnit, to: WeightUnit) -> Decimal {
        ValueConversion.weight(utilityDecimal, from: from, to: to)
    }

    // MARK: - Area · 面积

    /// 面积单位互转。 Convert areas.
    ///
    /// - Parameters:
    ///   - from: 源面积单位。 Source area unit.
    ///   - to: 目标面积单位。 Target area unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertArea(from: AreaUnit, to: AreaUnit) -> Decimal {
        ValueConversion.area(utilityDecimal, from: from, to: to)
    }

    // MARK: - Volume · 体积

    /// 体积单位互转。 Convert volume units.
    ///
    /// - Parameters:
    ///   - from: 源体积单位。 Source volume unit.
    ///   - to: 目标体积单位。 Target volume unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertVolume(from: VolumeUnit, to: VolumeUnit) -> Decimal {
        ValueConversion.volume(utilityDecimal, from: from, to: to)
    }

    // MARK: - Time · 时间

    /// 时间单位互转。 Convert durations.
    ///
    /// - Parameters:
    ///   - from: 源时间单位。 Source duration unit.
    ///   - to: 目标时间单位。 Target duration unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTime(from: TimeUnit, to: TimeUnit) -> Decimal {
        ValueConversion.time(utilityDecimal, from: from, to: to)
    }

    /// 比较两个时间值大小。 Compare durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    /// - Returns: 比较结果。 Ordering of the operands.
    func compareTime<T: BinaryFloatingPoint>(with other: T, selfUnit: TimeUnit, otherUnit: TimeUnit) -> ComparisonResult {
        ValueConversion.compareTime(utilityDecimal, lhsUnit: selfUnit, other.utilityDecimal, rhsUnit: otherUnit)
    }

    /// 计算两个时间值差值。 Subtract durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    ///   - resultUnit: 差值输出单位。 Unit of the difference.
    /// - Returns: `other - self` 的差值。 Difference from self to other.
    func timeDifference<T: BinaryFloatingPoint>(
        to other: T,
        selfUnit: TimeUnit,
        otherUnit: TimeUnit,
        resultUnit: TimeUnit
    ) -> Decimal {
        ValueConversion.timeDifference(utilityDecimal, lhsUnit: selfUnit, other.utilityDecimal, rhsUnit: otherUnit, resultUnit: resultUnit)
    }

    // MARK: - Temperature · 温度

    /// 温度单位互转。 Convert temperature scales.
    ///
    /// - Parameters:
    ///   - from: 源温度单位。 Source temperature unit.
    ///   - to: 目标温度单位。 Target temperature unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTemperature(from: TemperatureUnit, to: TemperatureUnit) -> Decimal {
        ValueConversion.temperature(utilityDecimal, from: from, to: to)
    }

    // MARK: - Speed · 速度

    /// 速度单位互转。 Convert speeds.
    ///
    /// - Parameters:
    ///   - from: 源速度单位。 Source speed unit.
    ///   - to: 目标速度单位。 Target speed unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertSpeed(from: SpeedUnit, to: SpeedUnit) -> Decimal {
        ValueConversion.speed(utilityDecimal, from: from, to: to)
    }

    // MARK: - Chinese Numerals · 中文数字

    /// 普通数字转中文大写数字。 Spell a number in financial Chinese.
    ///
    /// - Returns: 中文大写数字字符串。 Financial Chinese numeral.
    func toChineseUppercaseNumber() -> String {
        ChineseUppercaseConverter.toUppercaseNumber(utilityDecimal)
    }

    /// 普通数字转中文金额大写。 Spell an amount in financial Chinese.
    ///
    /// - Returns: 中文金额大写字符串。 Chinese currency in words.
    func toChineseUppercaseCurrency() -> String {
        ChineseUppercaseConverter.toUppercaseCurrency(utilityDecimal)
    }
}

/// 数字类型转换扩展（Decimal）。 Decimal conversions.
public extension Decimal {
    // MARK: - Length · 长度

    /// 长度单位互转。 Convert lengths.
    ///
    /// - Parameters:
    ///   - from: 源长度单位。 Source length unit.
    ///   - to: 目标长度单位。 Target length unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertLength(from: LengthUnit, to: LengthUnit) -> Decimal {
        ValueConversion.length(self, from: from, to: to)
    }

    // MARK: - Weight · 重量

    /// 重量单位互转。 Convert weights.
    ///
    /// - Parameters:
    ///   - from: 源重量单位。 Source weight unit.
    ///   - to: 目标重量单位。 Target weight unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertWeight(from: WeightUnit, to: WeightUnit) -> Decimal {
        ValueConversion.weight(self, from: from, to: to)
    }

    // MARK: - Area · 面积

    /// 面积单位互转。 Convert areas.
    ///
    /// - Parameters:
    ///   - from: 源面积单位。 Source area unit.
    ///   - to: 目标面积单位。 Target area unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertArea(from: AreaUnit, to: AreaUnit) -> Decimal {
        ValueConversion.area(self, from: from, to: to)
    }

    // MARK: - Volume · 体积

    /// 体积单位互转。 Convert volume units.
    ///
    /// - Parameters:
    ///   - from: 源体积单位。 Source volume unit.
    ///   - to: 目标体积单位。 Target volume unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertVolume(from: VolumeUnit, to: VolumeUnit) -> Decimal {
        ValueConversion.volume(self, from: from, to: to)
    }

    // MARK: - Time · 时间

    /// 时间单位互转。 Convert durations.
    ///
    /// - Parameters:
    ///   - from: 源时间单位。 Source duration unit.
    ///   - to: 目标时间单位。 Target duration unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTime(from: TimeUnit, to: TimeUnit) -> Decimal {
        ValueConversion.time(self, from: from, to: to)
    }

    /// 比较两个时间值大小。 Compare durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    /// - Returns: 比较结果。 Ordering of the operands.
    func compareTime(with other: Decimal, selfUnit: TimeUnit, otherUnit: TimeUnit) -> ComparisonResult {
        ValueConversion.compareTime(self, lhsUnit: selfUnit, other, rhsUnit: otherUnit)
    }

    /// 计算两个时间值差值。 Subtract durations.
    ///
    /// - Parameters:
    ///   - other: 另一时间值。 Second duration.
    ///   - selfUnit: 当前值时间单位。 Unit of this duration.
    ///   - otherUnit: 另一值时间单位。 Second duration unit.
    ///   - resultUnit: 差值输出单位。 Unit of the difference.
    /// - Returns: `other - self` 的差值。 Difference from self to other.
    func timeDifference(to other: Decimal, selfUnit: TimeUnit, otherUnit: TimeUnit, resultUnit: TimeUnit) -> Decimal {
        ValueConversion.timeDifference(self, lhsUnit: selfUnit, other, rhsUnit: otherUnit, resultUnit: resultUnit)
    }

    // MARK: - Temperature · 温度

    /// 温度单位互转。 Convert temperature scales.
    ///
    /// - Parameters:
    ///   - from: 源温度单位。 Source temperature unit.
    ///   - to: 目标温度单位。 Target temperature unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertTemperature(from: TemperatureUnit, to: TemperatureUnit) -> Decimal {
        ValueConversion.temperature(self, from: from, to: to)
    }

    // MARK: - Speed · 速度

    /// 速度单位互转。 Convert speeds.
    ///
    /// - Parameters:
    ///   - from: 源速度单位。 Source speed unit.
    ///   - to: 目标速度单位。 Target speed unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    func convertSpeed(from: SpeedUnit, to: SpeedUnit) -> Decimal {
        ValueConversion.speed(self, from: from, to: to)
    }

    // MARK: - Chinese Numerals · 中文数字

    /// 普通数字转中文大写数字。 Spell a number in financial Chinese.
    ///
    /// - Returns: 中文大写数字字符串。 Financial Chinese numeral.
    func toChineseUppercaseNumber() -> String {
        ChineseUppercaseConverter.toUppercaseNumber(self)
    }

    /// 普通数字转中文金额大写。 Spell an amount in financial Chinese.
    ///
    /// - Returns: 中文金额大写字符串。 Chinese currency in words.
    func toChineseUppercaseCurrency() -> String {
        ChineseUppercaseConverter.toUppercaseCurrency(self)
    }
}
