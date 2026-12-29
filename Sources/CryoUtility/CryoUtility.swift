@_exported import CryoCore
import Foundation

/// CryoUtility 命名空间。 CryoUtility namespace.
public enum CryoUtility {}

/// RGBA 颜色结构。 RGBA channel values.
public struct ColorRGBA: Equatable, Sendable {
    /// 红色通道（0...255）。 Red byte.
    public let red: Int
    /// 绿色通道（0...255）。 Green byte.
    public let green: Int
    /// 蓝色通道（0...255）。 Blue byte.
    public let blue: Int
    /// 透明度（0...255，255 为不透明）。 Opacity byte, 255 for opaque.
    public let alpha: Int

    /// 全透明颜色。 Fully transparent color.
    public static let clear = ColorRGBA(r: 0, g: 0, b: 0, a: 0)

    /// 便捷颜色接口在解析或转换失败时使用的全局颜色，默认为 `.clear`。 Shared fallback for failed color conversions, initially .clear.
    public static var fallbackColor: ColorRGBA {
        get { fallbackState.color }
        set { fallbackState.color = newValue }
    }

    private static let fallbackState = FallbackState()

    private final class FallbackState: @unchecked Sendable {
        private let lock = NSLock()
        private var value = ColorRGBA.clear

        var color: ColorRGBA {
            get { lock.withLock { value } }
            set { lock.withLock { value = newValue } }
        }
    }

    /// 用 0...255 的通道构造颜色。省略 alpha 时完全不透明。 Use byte channels with full opacity by default.
    ///
    /// - Parameter r: 红色字节 Red byte.
    /// - Parameter g: 绿色字节 Green byte.
    /// - Parameter b: 蓝色字节 Blue byte.
    /// - Parameter a: 不透明度字节 Opacity byte.
    public init(r: UInt8, g: UInt8, b: UInt8, a: UInt8 = 255) {
        red = Int(r)
        green = Int(g)
        blue = Int(b)
        alpha = Int(a)
    }

    /// 用整数的低 24 位构造不透明的 RGB 颜色（`0xRRGGBB`）。 Use the low 24 bits as opaque RGB.
    ///
    /// - Parameter rgb: 低 24 位 RGB Low 24 RGB bits.
    public init(rgb: UInt32) {
        self.init(
            r: UInt8(truncatingIfNeeded: rgb >> 16),
            g: UInt8(truncatingIfNeeded: rgb >> 8),
            b: UInt8(truncatingIfNeeded: rgb)
        )
    }

    /// 用 32 位整数构造颜色（`0xRRGGBBAA`）。 Unpack a 32-bit RGBA value.
    ///
    /// - Parameter rgba: 按红绿蓝透明度排列的四字节 Packed RGBA bytes.
    public init(rgba: UInt32) {
        self.init(
            r: UInt8(truncatingIfNeeded: rgba >> 24),
            g: UInt8(truncatingIfNeeded: rgba >> 16),
            b: UInt8(truncatingIfNeeded: rgba >> 8),
            a: UInt8(truncatingIfNeeded: rgba)
        )
    }

    /// 将归一化通道舍入为 8 位颜色。超范围值限制在 0...1，NaN 按 0 处理。 Clamp to 0...1 and round to bytes, treating NaN as zero.
    ///
    /// - Parameter red: 红色分量 Red fraction.
    /// - Parameter green: 绿色分量 Green fraction.
    /// - Parameter blue: 蓝色分量 Blue fraction.
    /// - Parameter alpha: 不透明度 Opacity fraction.
    public init(normalizedRed red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.init(r: Self.byte(red), g: Self.byte(green), b: Self.byte(blue), a: Self.byte(alpha))
    }

    /// 解析带 # 的 HEX 或 RGB/RGBA 文本。格式无效时使用全局回退色。 Read hash-prefixed hex or RGB(A) text, using the shared fallback on failure.
    ///
    /// - Parameter text: 颜色文本 Color text.
    public init(_ text: String) {
        self = (try? Self.parse(text)) ?? Self.fallbackColor
    }

    /// 解析 HEX，可省略 #。格式无效时使用全局回退色。 Read hex with optional hash or use the shared fallback.
    ///
    /// - Parameter hex: 可省略井号的十六进制文本 Hex with optional hash.
    public init(hex: String) {
        let text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        self = (try? Self.parseHex(text.hasPrefix("#") ? text : "#" + text)) ?? Self.fallbackColor
    }

    private static func byte(_ value: Double) -> UInt8 {
        guard !value.isNaN else { return 0 }
        return UInt8((min(max(value, 0), 1) * 255).rounded())
    }

    /// 初始化颜色。 Create a color from channels.
    ///
    /// - Parameters:
    ///   - red: 红色通道（0...255）。 Red byte.
    ///   - green: 绿色通道（0...255）。 Green byte.
    ///   - blue: 蓝色通道（0...255）。 Blue byte.
    ///   - alpha: 透明度（0...255）。 Opacity byte.
    /// - Throws: `ConversionError.invalidColor`
    public init(red: Int, green: Int, blue: Int, alpha: Int = 255) throws {
        guard (0...255).contains(red), (0...255).contains(green), (0...255).contains(blue), (0...255).contains(alpha) else {
            throw ConversionError.invalidColor("(\(red),\(green),\(blue),\(alpha))")
        }
        self.init(r: UInt8(red), g: UInt8(green), b: UInt8(blue), a: UInt8(alpha))
    }

    /// 从颜色字符串解析 RGBA。 Parse RGBA channels from text.
    ///
    /// 支持 HEX、`rgb(r,g,b)`、`rgba(r,g,b,a)`，以及省略前缀的 `(r,g,b)` 和 `(r,g,b,a)`。 Accept hex and RGB or RGBA tuples with optional function names.
    ///
    /// - Parameter text: 颜色字符串。 Color text.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    public static func parse(_ text: String) throws -> ColorRGBA {
        let raw = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if raw.hasPrefix("#") {
            return try parseHex(raw)
        }
        if raw.hasPrefix("(") || raw.lowercased().hasPrefix("rgb") {
            return try parseRGB(raw)
        }
        throw ConversionError.invalidColor(text)
    }

    /// 从整型颜色值创建 RGBA。 Decode packed color channels.
    ///
    /// - Parameters:
    ///   - value: 颜色整数。 Packed color.
    ///   - hasAlpha: 是否包含 alpha（`0xRRGGBBAA`）。 Read the final byte as alpha.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    public static func fromPackedInt(_ value: Int, hasAlpha: Bool = false) throws -> ColorRGBA {
        if hasAlpha {
            guard (0...0xFFFFFFFF).contains(value) else {
                throw ConversionError.invalidColor(String(value))
            }
            return ColorRGBA(rgba: UInt32(value))
        }

        guard (0...0xFFFFFF).contains(value) else {
            throw ConversionError.invalidColor(String(value))
        }
        return ColorRGBA(rgb: UInt32(value))
    }

    /// 输出十六进制字符串。 Write hexadecimal digits.
    ///
    /// - Parameters:
    ///   - includeAlpha: 是否包含 alpha。 Include alpha.
    ///   - prefixHash: 是否带 `#` 前缀。 Include leading hash.
    /// - Returns: 十六进制颜色字符串。 Hex color text.
    public func hexString(includeAlpha: Bool = false, prefixHash: Bool = true) -> String {
        let prefix = prefixHash ? "#" : ""
        if includeAlpha {
            return String(format: "%@%02X%02X%02X%02X", prefix, red, green, blue, alpha)
        }
        return String(format: "%@%02X%02X%02X", prefix, red, green, blue)
    }

    /// 输出整型颜色值。 Pack color channels into an integer.
    ///
    /// - Parameter includeAlpha: 是否包含 alpha。 Include opacity.
    /// - Returns: 颜色整数。 Packed color.
    public func packedInt(includeAlpha: Bool = false) -> Int {
        if includeAlpha {
            return (red << 24) | (green << 16) | (blue << 8) | alpha
        }
        return (red << 16) | (green << 8) | blue
    }

    /// 解析 HEX 颜色字符串。 Parse hex color text.
    ///
    /// - Parameter text: HEX 颜色字符串。 Hex color text.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    private static func parseHex(_ text: String) throws -> ColorRGBA {
        let hex = String(text.dropFirst())
        switch hex.count {
        case 3:
            let chars = Array(hex)
            let r = try parseHexPair("\(chars[0])\(chars[0])", raw: text)
            let g = try parseHexPair("\(chars[1])\(chars[1])", raw: text)
            let b = try parseHexPair("\(chars[2])\(chars[2])", raw: text)
            return try ColorRGBA(red: r, green: g, blue: b)
        case 4:
            let chars = Array(hex)
            let r = try parseHexPair("\(chars[0])\(chars[0])", raw: text)
            let g = try parseHexPair("\(chars[1])\(chars[1])", raw: text)
            let b = try parseHexPair("\(chars[2])\(chars[2])", raw: text)
            let a = try parseHexPair("\(chars[3])\(chars[3])", raw: text)
            return try ColorRGBA(red: r, green: g, blue: b, alpha: a)
        case 6:
            let r = try parseHexPair(String(hex.prefix(2)), raw: text)
            let g = try parseHexPair(String(hex.dropFirst(2).prefix(2)), raw: text)
            let b = try parseHexPair(String(hex.dropFirst(4).prefix(2)), raw: text)
            return try ColorRGBA(red: r, green: g, blue: b)
        case 8:
            let r = try parseHexPair(String(hex.prefix(2)), raw: text)
            let g = try parseHexPair(String(hex.dropFirst(2).prefix(2)), raw: text)
            let b = try parseHexPair(String(hex.dropFirst(4).prefix(2)), raw: text)
            let a = try parseHexPair(String(hex.dropFirst(6).prefix(2)), raw: text)
            return try ColorRGBA(red: r, green: g, blue: b, alpha: a)
        default:
            throw ConversionError.invalidColor(text)
        }
    }

    /// 解析带括号的 RGB/RGBA 通道。函数前缀可省略。 Read parenthesized RGB(A) with an optional function name.
    private static func parseRGB(_ text: String) throws -> ColorRGBA {
        guard let opening = text.firstIndex(of: "("), text.last == ")" else {
            throw ConversionError.invalidColor(text)
        }

        let prefix = text[..<opening].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let content = text[text.index(after: opening)...].dropLast()
        // 只去掉通道两端的空白，避免将错误输入「2 55」拼成 255。 Trim edges only so embedded spaces cannot join digits.
        let parts = content.split(separator: ",", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let isRGB = parts.count == 3 && (prefix.isEmpty || prefix == "rgb")
        let isRGBA = parts.count == 4 && (prefix.isEmpty || prefix == "rgba")
        guard isRGB || isRGBA,
              let red = Int(parts[0]), let green = Int(parts[1]), let blue = Int(parts[2]) else {
            throw ConversionError.invalidColor(text)
        }

        if isRGB {
            return try ColorRGBA(red: red, green: green, blue: blue)
        }

        let scanner = Scanner(string: parts[3])
        scanner.locale = Locale(identifier: "en_US_POSIX")
        guard let alphaValue = scanner.scanDecimal(), scanner.isAtEnd, alphaValue.isFinite else {
            throw ConversionError.invalidColor(text)
        }
        let alpha = NSDecimalNumber(decimal: min(max(alphaValue, 0), 1) * 255).intValue
        return try ColorRGBA(red: red, green: green, blue: blue, alpha: alpha)
    }

    /// 解析 2 位十六进制通道值。 Read a two-digit hex channel.
    ///
    /// - Parameters:
    ///   - value: 两位十六进制字符串。 Two hex digits.
    ///   - raw: 原始输入文本（用于错误提示）。 Original text for errors.
    /// - Returns: 解析后的通道值。 Channel value.
    /// - Throws: `ConversionError.invalidColor`
    private static func parseHexPair(_ value: String, raw: String) throws -> Int {
        guard value.allSatisfy(\.isHexDigit), let parsed = Int(value, radix: 16) else {
            throw ConversionError.invalidColor(raw)
        }
        return parsed
    }
}
