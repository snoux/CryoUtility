import Foundation

extension String: _CryoScalar {
    /// 保留原文，包括空字符串。 Keep even an empty string.
    public var string: String? { self }

    /// 只接受完整整数，溢出时返回 nil。 Read a complete integer or return nil on overflow.
    public var int: Int? { Int(self) }

    /// 读取有符号 64 位整数。 Read a signed 64-bit integer.
    public var int64: Int64? { Int64(self) }

    /// 读取有限单精度数。 Read a finite Float.
    public var float: Float? {
        guard let value = Float(self), value.isFinite else { return nil }
        return value
    }

    /// 读取有限双精度数。 Read a finite Double.
    public var double: Double? {
        guard let value = Double(self), value.isFinite else { return nil }
        return value
    }

    /// 只接受布尔值、0、1 及对应文字。 Accept only booleans and zero or one in numeric or text form.
    public var bool: Bool? {
        switch lowercased() {
        case "true", "1": true
        case "false", "0": false
        default: nil
        }
    }

    /// 只接受普通十进制记法，最多 38 位有效数字，拒绝尾随字符及下溢。 Plain decimal with up to 38 significant digits. Reject suffixes and underflow.
    public var decimal: Decimal? {
        guard wholeMatch(of: /[+-]?[0-9]+(?:\.[0-9]+)?/) != nil else { return nil }
        let digits = filter(\.isNumber).drop(while: { $0 == "0" })
        guard digits.count <= 38,
              let value = Decimal(string: self, locale: Locale(identifier: "en_US_POSIX")),
              value.isFinite, value != 0 || digits.isEmpty else { return nil }
        return value
    }
}
