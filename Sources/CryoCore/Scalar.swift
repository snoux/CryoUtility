import Foundation

/// 仅用于共享系统标量的取值实现，无需在业务类型中声明遵循。
public protocol _CryoScalar {}

extension String: _CryoScalar {}
extension Bool: _CryoScalar {}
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
    /// 保留原始文本，数值不加分隔符，布尔值转为 true 或 false，非有限数返回 nil。
    var string: String? { CryoField(self).string }
    /// 转换完整整数，不截断小数，超出 Int 范围时返回 nil。
    var int: Int? { CryoField(self).int }
    /// 读取有符号 64 位整数，越界时返回 nil。
    var int64: Int64? { CryoField(self).int64 }
    /// 转为单精度数，拒绝无穷和 NaN。
    var float: Float? { CryoField(self).float }
    /// 转为双精度数，拒绝无穷和 NaN。
    var double: Double? { CryoField(self).double }
    /// 接受 true、false、1、0 和对应字符串，不区分大小写。
    var bool: Bool? { CryoField(self).bool }
    /// 按普通十进制读取，最多 38 位有效数字。金额优先使用原始字符串。
    var decimal: Decimal? { CryoField(self).decimal }
    /// 将时间戳或文本转为日期。调用方指定秒、毫秒或文本格式，无法解析时返回 nil。
    func date(format: CryoDateFormat) -> Date? { CryoField(self).date(format: format) }
}
