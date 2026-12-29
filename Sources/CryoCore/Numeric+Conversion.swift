import Foundation

/// 仅用于共享系统标量的取值实现，无需在业务类型中声明遵循。 Shares scalar conversions across standard types. Apps need no conformance.
public protocol _CryoScalar {}

extension Int: _CryoScalar {}
extension Int8: _CryoScalar {}
extension Int16: _CryoScalar {}
extension Int32: _CryoScalar {}
extension Int64: _CryoScalar {}
extension UInt: _CryoScalar {}
extension UInt8: _CryoScalar {}
extension UInt16: _CryoScalar {}
extension UInt32: _CryoScalar {}
extension UInt64: _CryoScalar {}
extension Float: _CryoScalar {}
extension Double: _CryoScalar {}
extension Decimal: _CryoScalar {}
extension NSNumber: _CryoScalar {}

public extension _CryoScalar {
    /// 保留原始文本，数值不加分隔符，布尔值转为 true 或 false，非有限数返回 nil。 Keep text verbatim, omit grouping, spell booleans and reject nonfinite numbers.
    var string: String? {
        // 泛型调用保留字符串原文。NSNumber 同时承载布尔值和数字，须区分真实类型。 Preserve raw strings and distinguish boxed booleans from numbers.
        if let text = self as? String { return text }
        guard let number = self as? NSNumber, number.doubleValue.isFinite else { return nil }
        if CFGetTypeID(number) == CFBooleanGetTypeID() { return number.boolValue.string }
        return number.stringValue
    }

    /// 转换完整整数，不截断小数，超出 Int 范围时返回 nil。 Read a whole Int without truncation or overflow, returning nil on failure.
    var int: Int? { string?.int }
    /// 读取有符号 64 位整数，越界时返回 nil。 Read a signed 64-bit integer or return nil on overflow.
    var int64: Int64? { string?.int64 }
    /// 转为单精度数，拒绝无穷和 NaN。 Read a Float excluding infinity and NaN.
    var float: Float? { string?.float }
    /// 转为双精度数，拒绝无穷和 NaN。 Read a Double excluding infinity and NaN.
    var double: Double? { string?.double }
    /// 接受 true、false、1、0 和对应字符串，不区分大小写。 Accept true and false ignoring case, or zero and one.
    var bool: Bool? { string?.bool }
    /// 按普通十进制读取，最多 38 位有效数字。金额优先使用原始字符串。 Read up to 38 significant decimal digits. Prefer original text for money.
    var decimal: Decimal? { string?.decimal }
    /// 将时间戳或文本转为日期。调用方指定秒、毫秒或文本格式，无法解析时返回 nil。 Parse a timestamp or date using the specified format, returning nil on failure.
    ///
    /// - Parameter format: 日期格式或时间戳单位 Date pattern or timestamp unit.
    /// - Returns: 解析成功的日期，格式或范围无效时为 nil Parsed date or nil for invalid input.
    func date(format: CryoDateFormat) -> Date? { string?.date(format: format) }
}

/// 整数直接转换，避免先桥接 NSNumber 再解析字符串。 Convert integers directly without NSNumber or a string round trip.
public extension _CryoScalar where Self: BinaryInteger {
    /// 保留全部整数位，不使用科学计数法。 All integer digits without an exponent.
    var string: String? { String(self) }
    /// 超出平台 Int 范围时返回 nil。 Return nil outside the platform Int range.
    var int: Int? { Int(exactly: self) }
    /// 超出有符号 64 位范围时返回 nil。 Return nil outside the signed 64-bit range.
    var int64: Int64? { Int64(exactly: self) }
    /// 只有 0 和 1 能转换成布尔值。 Only zero and one map to booleans.
    var bool: Bool? {
        switch self {
        case 0: false
        case 1: true
        default: nil
        }
    }
}
