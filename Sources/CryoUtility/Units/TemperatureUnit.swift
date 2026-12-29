import Foundation

/// 温度单位。 Temperature scale.
public enum TemperatureUnit: String, CaseIterable {
    /// 摄氏度（°C） Degrees Celsius.
    case celsius
    /// 华氏度（°F） Degrees Fahrenheit.
    case fahrenheit
    /// 开尔文（K） Kelvin.
    case kelvin
}

public extension TemperatureUnit {
    /// 获取单位的本地化名称。 Look up the localized unit name.
    ///
    /// - Parameter locale: 传入 nil 时使用系统首选语言。 Use system preferences when nil.
    /// - Returns: 本地化后的单位名称。 Localized unit name.
    /// - Example: `TemperatureUnit.celsius.localizedName()`
    func localizedName(locale: Locale? = nil) -> String {
        SDKLocalization(locale: locale).text("unit.temperature.\(rawValue)")
    }
}
