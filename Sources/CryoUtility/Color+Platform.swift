import Foundation
#if canImport(CoreGraphics)
import CoreGraphics

public extension ColorRGBA {
    /// 使用 0...1 范围的浮点通道创建颜色。 Build a color from components in 0...1.
    ///
    /// - Parameters:
    ///   - red: 红色通道（0...1）。 Red from 0 to 1.
    ///   - green: 绿色通道（0...1）。 Green from 0 to 1.
    ///   - blue: 蓝色通道（0...1）。 Blue from 0 to 1.
    ///   - alpha: 透明度（0...1）。 Opacity from 0 to 1.
    /// - Throws: `ConversionError.invalidColor`
    init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1.0) throws {
        guard [red, green, blue, alpha].allSatisfy({ (0...1).contains($0) }) else {
            throw ConversionError.invalidColor("(\(red),\(green),\(blue),\(alpha))")
        }
        self.init(normalizedRed: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
    }

    /// 快速通过十六进制字符串创建颜色。 Build a color from hex.
    ///
    /// - Parameter hex: HEX 颜色字符串。 Hex color text.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    static func fromHex(_ hex: String) throws -> ColorRGBA {
        try parse(hex)
    }

    /// 快速通过 RGB/RGBA 字符串创建颜色。 Build a color from RGB or RGBA text.
    ///
    /// 例如 `rgb(255,102,0)`、`rgba(255,102,0,0.5)` 或 `(255,102,0,0.5)`。 Accepts RGB and RGBA tuples with optional function names.
    ///
    /// - Parameter text: RGB/RGBA 颜色字符串。 RGB or RGBA text.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    static func fromRGBString(_ text: String) throws -> ColorRGBA {
        try parse(text)
    }

    /// 转为 `CGColor`。 Create a CGColor.
    var cgColor: CGColor {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let components: [CGFloat] = [
            CGFloat(red) / 255,
            CGFloat(green) / 255,
            CGFloat(blue) / 255,
            CGFloat(alpha) / 255
        ]
        return CGColor(colorSpace: colorSpace, components: components)
            ?? CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: components)!
    }

    /// 从 `CGColor` 创建 `ColorRGBA`。 Extract channels from CGColor.
    ///
    /// - Parameter cgColor: 输入 `CGColor`。 Source CGColor.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    init(cgColor: CGColor) throws {
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let converted = cgColor.converted(to: space, intent: .defaultIntent, options: nil) else {
            throw ConversionError.invalidColor("cgColor")
        }
        guard let components = converted.components else {
            throw ConversionError.invalidColor("cgColor")
        }

        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        let a: CGFloat

        if components.count >= 4 {
            r = components[0]
            g = components[1]
            b = components[2]
            a = components[3]
        } else if components.count == 2 {
            r = components[0]
            g = components[0]
            b = components[0]
            a = components[1]
        } else {
            throw ConversionError.invalidColor("cgColor")
        }

        try self.init(red: r, green: g, blue: b, alpha: a)
    }
}

public extension CGColor {
    /// 导出为 8 位 sRGB，无法转换时使用全局回退色。 Export sRGB bytes or the shared fallback.
    var rgba: ColorRGBA { (try? ColorRGBA(cgColor: self)) ?? .fallbackColor }
}

#if canImport(UIKit)
import UIKit

public extension ColorRGBA {
    /// 转为 `UIColor`。 Create a UIColor.
    var uiColor: UIColor { UIColor(self) }

    /// 从 `UIColor` 创建 `ColorRGBA`。 Extract channels from UIColor.
    ///
    /// - Parameter uiColor: 输入 `UIColor`。 Source UIColor.
    /// - Returns: 解析后的颜色。 Parsed color.
    /// - Throws: `ConversionError.invalidColor`
    init(uiColor: UIColor) throws {
        var redValue: CGFloat = 0
        var greenValue: CGFloat = 0
        var blueValue: CGFloat = 0
        var alphaValue: CGFloat = 0

        if uiColor.getRed(&redValue, green: &greenValue, blue: &blueValue, alpha: &alphaValue) {
            try self.init(red: redValue, green: greenValue, blue: blueValue, alpha: alphaValue)
        } else {
            try self.init(cgColor: uiColor.cgColor)
        }
    }
}

public extension UIColor {
    /// 从 `ColorRGBA` 创建 `UIColor`。 Create UIColor from RGBA bytes.
    /// - Parameter color: 原始通道值 RGBA channels.
    convenience init(_ color: ColorRGBA) {
        self.init(
            red: CGFloat(color.red) / 255,
            green: CGFloat(color.green) / 255,
            blue: CGFloat(color.blue) / 255,
            alpha: CGFloat(color.alpha) / 255
        )
    }

    /// 从打包的 RGB 整数创建颜色（`0xRRGGBB`）。 Unpack 0xRRGGBB.
    /// - Parameter rgb: 低 24 位 RGB Low 24 RGB bits.
    convenience init(rgb: UInt32) { self.init(ColorRGBA(rgb: rgb)) }

    /// 从打包的 RGBA 整数创建颜色（`0xRRGGBBAA`）。 Unpack 0xRRGGBBAA.
    /// - Parameter rgba: 打包的四通道颜色 Packed RGBA bytes.
    convenience init(rgba: UInt32) { self.init(ColorRGBA(rgba: rgba)) }

    /// 从 HEX 或 RGB/RGBA 文本创建颜色，解析失败时使用全局回退色。 Read hex or RGB(A) text, falling back on failure.
    /// - Parameter colorText: 颜色文本，解析失败时回退 Color text with fallback on failure.
    convenience init(colorText: String) { self.init(ColorRGBA(colorText)) }

    /// 导出为 8 位 RGBA，无法转换时使用全局回退色。 Export RGBA bytes or the shared fallback.
    var rgba: ColorRGBA { (try? toColorRGBA()) ?? .fallbackColor }

    /// 转为 `ColorRGBA`。 Extract RGBA channels.
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Returns: 转换后的颜色 Converted ColorRGBA.
    func toColorRGBA() throws -> ColorRGBA {
        try ColorRGBA(uiColor: self)
    }

    /// 通过 HEX 字符串创建 `UIColor`。 Build UIColor from hex.
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Parameter hex: 十六进制颜色 Hex color text.
    convenience init(hex: String) throws {
        self.init(try ColorRGBA.fromHex(hex))
    }

    /// 通过 RGB/RGBA 字符串创建 `UIColor`。 Build UIColor from RGB(A) text.
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Parameter rgbString: 通道文本 RGB or RGBA text.
    convenience init(rgbString: String) throws {
        self.init(try ColorRGBA.fromRGBString(rgbString))
    }

    /// 通过颜色字符串创建 `UIColor`（支持 HEX/RGB/RGBA）。 Read UIColor from hex or RGB(A).
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Parameter colorString: 十六进制或通道文本 Hex or RGB(A) text.
    convenience init(colorString: String) throws {
        self.init(try ColorRGBA.parse(colorString))
    }
}
#endif

public extension String {
    /// 颜色字符串转 `CGColor`（支持 HEX/RGB/RGBA）。 Decode CGColor from hex or RGB(A).
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Returns: 解析出的 Core Graphics 颜色 Parsed Core Graphics color.
    func toCGColor() throws -> CGColor {
        try ColorRGBA.parse(self).cgColor
    }
}

#if canImport(SwiftUI)
import SwiftUI

public extension ColorRGBA {
    /// 转为 `SwiftUI.Color`。 Create a SwiftUI color.
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    var swiftUIColor: Color { Color(self) }
}

public extension Color {
    /// 从 8 位 sRGB 通道创建 SwiftUI 颜色。 Build a SwiftUI color from sRGB bytes.
    ///
    /// - Parameter color: 原始颜色 Source color.
    init(_ color: ColorRGBA) {
        self.init(
            .sRGB,
            red: Double(color.red) / 255,
            green: Double(color.green) / 255,
            blue: Double(color.blue) / 255,
            opacity: Double(color.alpha) / 255
        )
    }

    /// 从打包的 RGB 整数创建颜色（`0xRRGGBB`）。 Unpack 0xRRGGBB.
    ///
    /// - Parameter rgb: 低 24 位 RGB Low 24 RGB bits.
    init(rgb: UInt32) { self.init(ColorRGBA(rgb: rgb)) }

    /// 从打包的 RGBA 整数创建颜色（`0xRRGGBBAA`）。 Unpack 0xRRGGBBAA.
    ///
    /// - Parameter rgba: 按红绿蓝透明度排列的四字节 Packed RGBA bytes.
    init(rgba: UInt32) { self.init(ColorRGBA(rgba: rgba)) }

    /// 从 HEX 创建颜色，可省略 #。解析失败时使用全局回退色。 Read hex with an optional hash, falling back on failure.
    ///
    /// - Parameter hex: 可省略井号的十六进制文本 Hex with optional hash.
    init(hex: String) { self.init(ColorRGBA(hex: hex)) }

    /// 从带 # 的 HEX 或 RGB/RGBA 文本创建颜色，解析失败时使用全局回退色。 Read hash-prefixed hex or RGB(A) text, falling back on failure.
    ///
    /// - Parameter colorText: 十六进制或通道文本 Hex or channel text.
    init(colorText: String) { self.init(ColorRGBA(colorText)) }

    /// 导出指定 SwiftUI 环境下的 8 位 sRGB，无法转换时使用全局回退色。 Resolve in the supplied SwiftUI environment to sRGB bytes or the shared fallback.
    ///
    /// - Parameter environment: 解析动态颜色的环境 Environment for resolving dynamic colors.
    /// - Returns: 解析后的 sRGB 通道，失败时返回回退色 Resolved sRGB channels or fallback color.
    func rgba(in environment: EnvironmentValues = EnvironmentValues()) -> ColorRGBA {
        resolve(in: environment).cgColor.rgba
    }
}

#if canImport(UIKit)
public extension String {
    /// 颜色字符串转 `UIColor`（支持 HEX/RGB/RGBA）。 Decode UIColor from hex or RGB(A).
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Returns: 转换后的颜色 Converted UIColor.
    func toUIColor() throws -> UIColor {
        try UIColor(colorString: self)
    }
}

@available(iOS 14.0, tvOS 14.0, watchOS 7.0, *)
public extension Color {
    /// 转为 `ColorRGBA`（iOS/tvOS/watchOS 通过 UIKit 桥接）。 Extract RGBA channels via UIKit on iOS, tvOS and watchOS.
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Returns: 转换后的颜色 Converted ColorRGBA.
    func toColorRGBA() throws -> ColorRGBA {
        try UIColor(self).toColorRGBA()
    }
}
#endif

@available(iOS 13.0, tvOS 13.0, watchOS 6.0, *)
public extension String {
    /// 颜色字符串转 `SwiftUI.Color`（支持 HEX/RGB/RGBA）。 Decode SwiftUI color from hex or RGB(A).
    ///
    /// - Throws: `ConversionError.invalidColor`
    /// - Returns: 解析出的 SwiftUI 颜色 Parsed SwiftUI color.
    func toSwiftUIColor() throws -> Color {
        try ColorRGBA.parse(self).swiftUIColor
    }
}
#endif
#endif
