import Foundation

/// 体积单位（以升 `liter` 为基准单位）。 Volume units based on liters.
public enum VolumeUnit: String, CaseIterable {
    /// 毫升（mL） Milliliter.
    case milliliter
    /// 升（L） Liter.
    case liter
    /// 立方米（m³） Cubic meter.
    case cubicMeter
    /// 茶匙（tsp） Teaspoon.
    case teaspoon
    /// 汤匙（tbsp） Tablespoon.
    case tablespoon
    /// 杯（cup） Cup.
    case cup
    /// 品脱（pt） Pint.
    case pint
    /// 加仑（gal） Gallon.
    case gallon
    /// 立方厘米（cm³） Cubic centimeter.
    case cubicCentimeter
    /// 立方英寸（in³） Cubic inch.
    case cubicInch
    /// 微升（μL） Microliter.
    case microliter
    /// 立方毫米（mm³） Cubic millimeter.
    case cubicMillimeter
    /// 立方分米（dm³） Cubic decimeter.
    case cubicDecimeter
    /// 立方英尺（ft³） Cubic foot.
    case cubicFoot
    /// 立方码（yd³） Cubic yard.
    case cubicYard
}

public extension VolumeUnit {
    /// 获取单位的本地化名称。 Look up the localized unit name.
    ///
    /// - Parameter locale: 传入 nil 时使用系统首选语言。 Use system preferences when nil.
    /// - Returns: 本地化后的单位名称。 Localized unit name.
    /// - Example: `VolumeUnit.liter.localizedName()`
    func localizedName(locale: Locale? = nil) -> String {
        SDKLocalization(locale: locale).text("unit.volume.\(rawValue)")
    }
}

extension VolumeUnit: FactorUnit {
    var factorToBase: Decimal {
        switch self {
        case .milliliter: return .literal("0.001")
        case .liter: return 1
        case .cubicMeter: return .literal("1000")
        case .teaspoon: return .literal("0.00492892159375")
        case .tablespoon: return .literal("0.01478676478125")
        case .cup: return .literal("0.2365882365")
        case .pint: return .literal("0.473176473")
        case .gallon: return .literal("3.785411784")
        case .cubicCentimeter: return VolumeUnit.milliliter.factorToBase
        case .cubicInch: return .literal("0.016387064")
        case .microliter, .cubicMillimeter: return .literal("0.000001")
        case .cubicDecimeter: return VolumeUnit.liter.factorToBase
        case .cubicFoot: return .literal("28.316846592")
        case .cubicYard: return .literal("764.554857984")
        }
    }
}
