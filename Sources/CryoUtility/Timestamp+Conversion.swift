import Foundation

/// 时间戳转换（整数）。 Integer timestamp operations.
public extension BinaryInteger {
    /// 时间戳单位互转。 Convert between seconds and milliseconds.
    ///
    /// - Parameters:
    ///   - from: 源时间戳单位。 Source timestamp unit.
    ///   - to: 目标时间戳单位。 Target timestamp unit.
    /// - Returns: 转换后的时间戳。 Timestamp in the target unit.
    func convertTimestamp(from: DateConversion.TimestampUnit, to: DateConversion.TimestampUnit) -> Decimal {
        DateConversion.convertTimestamp(utilityDecimal, from: from, to: to)
    }

    /// 时间戳转日期。 Read a date from a timestamp.
    ///
    /// - Parameter unit: 当前时间戳单位。 Source timestamp unit.
    /// - Returns: 转换后的 `Date`。 Date at the specified instant.
    func toDate(unit: DateConversion.TimestampUnit = .second) -> Date {
        let value = utilityDecimal
        return DateConversion.date(from: value, unit: unit)
    }
}

/// 时间戳转换（浮点）。 Floating-point timestamp operations.
public extension BinaryFloatingPoint {
    /// 时间戳单位互转。 Convert between seconds and milliseconds.
    ///
    /// - Parameters:
    ///   - from: 源时间戳单位。 Source timestamp unit.
    ///   - to: 目标时间戳单位。 Target timestamp unit.
    /// - Returns: 转换后的时间戳。 Timestamp in the target unit.
    func convertTimestamp(from: DateConversion.TimestampUnit, to: DateConversion.TimestampUnit) -> Decimal {
        DateConversion.convertTimestamp(utilityDecimal, from: from, to: to)
    }

    /// 时间戳转日期。 Read a date from a timestamp.
    ///
    /// - Parameter unit: 当前时间戳单位。 Source timestamp unit.
    /// - Returns: 转换后的 `Date`。 Date at the specified instant.
    func toDate(unit: DateConversion.TimestampUnit = .second) -> Date {
        let value = utilityDecimal
        return DateConversion.date(from: value, unit: unit)
    }
}

/// 时间戳转换（Decimal）。 Decimal timestamp operations.
public extension Decimal {
    /// 时间戳单位互转。 Convert between seconds and milliseconds.
    ///
    /// - Parameters:
    ///   - from: 源时间戳单位。 Source timestamp unit.
    ///   - to: 目标时间戳单位。 Target timestamp unit.
    /// - Returns: 转换后的时间戳。 Timestamp in the target unit.
    func convertTimestamp(from: DateConversion.TimestampUnit, to: DateConversion.TimestampUnit) -> Decimal {
        DateConversion.convertTimestamp(self, from: from, to: to)
    }

    /// 时间戳转日期。 Read a date from a timestamp.
    ///
    /// - Parameter unit: 当前时间戳单位。 Source timestamp unit.
    /// - Returns: 转换后的 `Date`。 Date at the specified instant.
    func toDate(unit: DateConversion.TimestampUnit = .second) -> Date {
        DateConversion.date(from: self, unit: unit)
    }
}
