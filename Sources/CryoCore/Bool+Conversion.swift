extension Bool: _CryoScalar {
    /// 使用 true 或 false 表示布尔值，避免误读成数字 1 或 0。
    public var string: String? { String(self) }

    /// 保留布尔值本身，false 也表示转换成功。
    public var bool: Bool? { self }
}
