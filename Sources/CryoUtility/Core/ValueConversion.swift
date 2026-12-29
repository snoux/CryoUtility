import Foundation

/// 各类型数值转换入口。 Numeric conversion operations.
public enum ValueConversion {
    // MARK: - Length · 长度

    /// 长度单位互转。 Convert lengths.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源长度单位。 Source length unit.
    ///   - to: 目标长度单位。 Target length unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.length(1200, from: .meter, to: .kilometer)`
    public static func length(_ value: Decimal, from: LengthUnit, to: LengthUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    // MARK: - Weight · 重量

    /// 重量单位互转。 Convert weights.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源重量单位。 Source weight unit.
    ///   - to: 目标重量单位。 Target weight unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.weight(500, from: .gram, to: .jin)`
    public static func weight(_ value: Decimal, from: WeightUnit, to: WeightUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    // MARK: - Area · 面积

    /// 面积单位互转。 Convert areas.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源面积单位。 Source area unit.
    ///   - to: 目标面积单位。 Target area unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.area(1, from: .hectare, to: .squareMeter)`
    public static func area(_ value: Decimal, from: AreaUnit, to: AreaUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    // MARK: - Volume · 体积

    /// 体积单位互转。 Convert volume units.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源体积单位。 Source volume unit.
    ///   - to: 目标体积单位。 Target volume unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.volume(2, from: .liter, to: .milliliter)`
    public static func volume(_ value: Decimal, from: VolumeUnit, to: VolumeUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    // MARK: - Time · 时间

    /// 时间单位互转。 Convert durations.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源时间单位。 Source duration unit.
    ///   - to: 目标时间单位。 Target duration unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.time(5, from: .minute, to: .second)`
    public static func time(_ value: Decimal, from: TimeUnit, to: TimeUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    /// 比较两个时间值大小。 Compare durations.
    ///
    /// - Parameters:
    ///   - lhs: 左侧时间值。 Left duration.
    ///   - lhsUnit: 左侧时间单位。 Left duration unit.
    ///   - rhs: 右侧时间值。 Right duration.
    ///   - rhsUnit: 右侧时间单位。 Right duration unit.
    /// - Returns: 比较结果。 Ordering of the operands.
    /// - Example: `ValueConversion.compareTime(1, lhsUnit: .hour, 30, rhsUnit: .minute)`
    public static func compareTime(_ lhs: Decimal, lhsUnit: TimeUnit, _ rhs: Decimal, rhsUnit: TimeUnit) -> ComparisonResult {
        let left = time(lhs, from: lhsUnit, to: .second)
        let right = time(rhs, from: rhsUnit, to: .second)
        if left == right { return .orderedSame }
        return left < right ? .orderedAscending : .orderedDescending
    }

    /// 计算两个时间值差值。 Subtract durations.
    ///
    /// - Parameters:
    ///   - lhs: 左侧时间值。 Left duration.
    ///   - lhsUnit: 左侧时间单位。 Left duration unit.
    ///   - rhs: 右侧时间值。 Right duration.
    ///   - rhsUnit: 右侧时间单位。 Right duration unit.
    ///   - resultUnit: 差值输出单位。 Unit of the difference.
    /// - Returns: `rhs - lhs` 的差值。 Right minus left.
    /// - Example: `ValueConversion.timeDifference(10, lhsUnit: .minute, 1, rhsUnit: .hour, resultUnit: .minute)`
    public static func timeDifference(
        _ lhs: Decimal,
        lhsUnit: TimeUnit,
        _ rhs: Decimal,
        rhsUnit: TimeUnit,
        resultUnit: TimeUnit
    ) -> Decimal {
        let left = time(lhs, from: lhsUnit, to: .second)
        let right = time(rhs, from: rhsUnit, to: .second)
        return time(right - left, from: .second, to: resultUnit)
    }

    // MARK: - Temperature · 温度

    /// 温度单位互转（摄氏/华氏/开尔文）。 Convert Celsius, Fahrenheit or Kelvin.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源温度单位。 Source temperature unit.
    ///   - to: 目标温度单位。 Target temperature unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.temperature(100, from: .celsius, to: .fahrenheit)`
    public static func temperature(_ value: Decimal, from: TemperatureUnit, to: TemperatureUnit) -> Decimal {
        if from == to {
            return value
        }

        let celsius: Decimal
        switch from {
        case .celsius:
            celsius = value
        case .fahrenheit:
            celsius = (value - 32) * 5 / 9
        case .kelvin:
            celsius = value - .literal("273.15")
        }

        switch to {
        case .celsius:
            return celsius
        case .fahrenheit:
            return celsius * 9 / 5 + 32
        case .kelvin:
            return celsius + .literal("273.15")
        }
    }

    // MARK: - Speed · 速度

    /// 速度单位互转。 Convert speeds.
    ///
    /// - Parameters:
    ///   - value: 待转换的数值。 Number to convert.
    ///   - from: 源速度单位。 Source speed unit.
    ///   - to: 目标速度单位。 Target speed unit.
    /// - Returns: 转换后的结果。 Value in the target unit.
    /// - Example: `ValueConversion.speed(120, from: .kilometerPerHour, to: .meterPerSecond)`
    public static func speed(_ value: Decimal, from: SpeedUnit, to: SpeedUnit) -> Decimal {
        FactorUnitConverter.convert(value, from: from, to: to)
    }

    /// 使用指定介质和条件下的声速换算马赫数或声速倍数。 Convert Mach using the local speed of sound.
    /// 声速必须为正数，单位为米每秒。输入或结果超出数值范围时返回 `nil`。 Supply a positive speed in m/s. Out-of-range values return nil.
    ///
    /// - Parameter value: 原始速度 Source speed.
    /// - Parameter from: 原速度单位 Source speed unit.
    /// - Parameter to: 目标速度单位 Target speed unit.
    /// - Parameter soundSpeedInMetersPerSecond: 当地声速，米每秒 Local sound speed in m/s.
    /// - Returns: 目标单位的速度，声速或数值无效时为 nil Converted speed or nil for invalid inputs.
    public static func speed(
        _ value: Decimal,
        from: SpeedUnit,
        to: SpeedUnit,
        soundSpeedInMetersPerSecond: Decimal
    ) -> Decimal? {
        guard value.isFinite, soundSpeedInMetersPerSecond.isFinite, soundSpeedInMetersPerSecond > 0 else {
            return nil
        }
        if from == to { return value }

        let sourceFactor = from == .mach || from == .speedOfSound ? soundSpeedInMetersPerSecond : from.factorToBase
        let targetFactor = to == .mach || to == .speedOfSound ? soundSpeedInMetersPerSecond : to.factorToBase
        if sourceFactor == targetFactor { return value }

        let result = value * sourceFactor / targetFactor
        return result.isFinite ? result : nil
    }

    // MARK: - BMI · 体质指数

    /// 计算 BMI（kg/m²），默认体重为千克、身高为米。 Compute BMI in kg/m² using kilograms and meters by default.
    /// 身高和体重必须为正数，输入或结果超出数值范围时返回 `nil`。 Both measurements must be positive. Return nil for out-of-range inputs or results.
    ///
    /// - Parameter weight: 正体重 Positive body weight.
    /// - Parameter weightUnit: 体重单位 Weight unit.
    /// - Parameter height: 正身高 Positive height.
    /// - Parameter heightUnit: 身高单位 Height unit.
    /// - Returns: 以 kg/m² 表示的指数，输入无效时为 nil BMI in kg/m² or nil for invalid measurements.
    public static func bmi(
        weight: Decimal,
        weightUnit: WeightUnit = .kilogram,
        height: Decimal,
        heightUnit: LengthUnit = .meter
    ) -> Decimal? {
        guard weight.isFinite, weight > 0, height.isFinite, height > 0 else { return nil }

        let kilograms = Self.weight(weight, from: weightUnit, to: .kilogram)
        let meters = length(height, from: heightUnit, to: .meter)
        guard kilograms.isFinite, kilograms > 0, meters.isFinite, meters > 0 else { return nil }

        let result = kilograms / meters / meters
        return result.isFinite && result > 0 ? result : nil
    }
}
