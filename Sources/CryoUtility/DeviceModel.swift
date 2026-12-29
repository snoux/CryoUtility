import Foundation

/// 商品机型。同一商品机型的不同硬件标识共享一个枚举值。 Marketing model shared by equivalent hardware identifiers.
public enum DeviceModel: String, CaseIterable, Sendable {
    /// 未收录或无法读取硬件标识。 Unknown or unavailable hardware identifier.
    case unknown

    // 模拟器 Simulator
    /// 对应硬件标识 Hardware IDs — i386, x86_64, arm64.
    case simulator

    // iPod
    /// 对应硬件标识 Hardware IDs — iPod1,1.
    case iPodTouch
    /// 对应硬件标识 Hardware IDs — iPod2,1.
    case iPodTouchGeneration2
    /// 对应硬件标识 Hardware IDs — iPod3,1.
    case iPodTouchGeneration3
    /// 对应硬件标识 Hardware IDs — iPod4,1.
    case iPodTouchGeneration4
    /// 对应硬件标识 Hardware IDs — iPod5,1.
    case iPodTouchGeneration5
    /// 对应硬件标识 Hardware IDs — iPod7,1.
    case iPodTouchGeneration6
    /// 对应硬件标识 Hardware IDs — iPod9,1.
    case iPodTouchGeneration7

    // iPhone
    /// 对应硬件标识 Hardware IDs — iPhone1,1.
    case iPhone
    /// 对应硬件标识 Hardware IDs — iPhone1,2.
    case iPhone3G
    /// 对应硬件标识 Hardware IDs — iPhone2,1.
    case iPhone3GS
    /// 对应硬件标识 Hardware IDs — iPhone3,1, iPhone3,2, iPhone3,3.
    case iPhone4
    /// 对应硬件标识 Hardware IDs — iPhone4,1.
    case iPhone4s
    /// 对应硬件标识 Hardware IDs — iPhone5,1, iPhone5,2.
    case iPhone5
    /// 对应硬件标识 Hardware IDs — iPhone5,3, iPhone5,4.
    case iPhone5c
    /// 对应硬件标识 Hardware IDs — iPhone6,1, iPhone6,2.
    case iPhone5s
    /// 对应硬件标识 Hardware IDs — iPhone7,1.
    case iPhone6Plus
    /// 对应硬件标识 Hardware IDs — iPhone7,2.
    case iPhone6
    /// 对应硬件标识 Hardware IDs — iPhone8,1.
    case iPhone6s
    /// 对应硬件标识 Hardware IDs — iPhone8,2.
    case iPhone6sPlus
    /// 对应硬件标识 Hardware IDs — iPhone8,4.
    case iPhoneSEGeneration1
    /// 对应硬件标识 Hardware IDs — iPhone9,1, iPhone9,3.
    case iPhone7
    /// 对应硬件标识 Hardware IDs — iPhone9,2, iPhone9,4.
    case iPhone7Plus
    /// 对应硬件标识 Hardware IDs — iPhone10,1, iPhone10,4.
    case iPhone8
    /// 对应硬件标识 Hardware IDs — iPhone10,2, iPhone10,5.
    case iPhone8Plus
    /// 对应硬件标识 Hardware IDs — iPhone10,3, iPhone10,6.
    case iPhoneX
    /// 对应硬件标识 Hardware IDs — iPhone11,2.
    case iPhoneXS
    /// 对应硬件标识 Hardware IDs — iPhone11,4, iPhone11,6.
    case iPhoneXSMax
    /// 对应硬件标识 Hardware IDs — iPhone11,8.
    case iPhoneXR
    /// 对应硬件标识 Hardware IDs — iPhone12,1.
    case iPhone11
    /// 对应硬件标识 Hardware IDs — iPhone12,3.
    case iPhone11Pro
    /// 对应硬件标识 Hardware IDs — iPhone12,5.
    case iPhone11ProMax
    /// 对应硬件标识 Hardware IDs — iPhone12,8.
    case iPhoneSEGeneration2
    /// 对应硬件标识 Hardware IDs — iPhone13,1.
    case iPhone12Mini
    /// 对应硬件标识 Hardware IDs — iPhone13,2.
    case iPhone12
    /// 对应硬件标识 Hardware IDs — iPhone13,3.
    case iPhone12Pro
    /// 对应硬件标识 Hardware IDs — iPhone13,4.
    case iPhone12ProMax
    /// 对应硬件标识 Hardware IDs — iPhone14,2.
    case iPhone13Pro
    /// 对应硬件标识 Hardware IDs — iPhone14,3.
    case iPhone13ProMax
    /// 对应硬件标识 Hardware IDs — iPhone14,4.
    case iPhone13Mini
    /// 对应硬件标识 Hardware IDs — iPhone14,5.
    case iPhone13
    /// 对应硬件标识 Hardware IDs — iPhone14,6.
    case iPhoneSEGeneration3
    /// 对应硬件标识 Hardware IDs — iPhone14,7.
    case iPhone14
    /// 对应硬件标识 Hardware IDs — iPhone14,8.
    case iPhone14Plus
    /// 对应硬件标识 Hardware IDs — iPhone15,2.
    case iPhone14Pro
    /// 对应硬件标识 Hardware IDs — iPhone15,3.
    case iPhone14ProMax
    /// 对应硬件标识 Hardware IDs — iPhone15,4.
    case iPhone15
    /// 对应硬件标识 Hardware IDs — iPhone15,5.
    case iPhone15Plus
    /// 对应硬件标识 Hardware IDs — iPhone16,1.
    case iPhone15Pro
    /// 对应硬件标识 Hardware IDs — iPhone16,2.
    case iPhone15ProMax
    /// 对应硬件标识 Hardware IDs — iPhone17,1.
    case iPhone16Pro
    /// 对应硬件标识 Hardware IDs — iPhone17,2.
    case iPhone16ProMax
    /// 对应硬件标识 Hardware IDs — iPhone17,3.
    case iPhone16
    /// 对应硬件标识 Hardware IDs — iPhone17,4.
    case iPhone16Plus
    /// 对应硬件标识 Hardware IDs — iPhone17,5.
    case iPhone16e
    /// 对应硬件标识 Hardware IDs — iPhone18,1.
    case iPhone17Pro
    /// 对应硬件标识 Hardware IDs — iPhone18,2.
    case iPhone17ProMax
    /// 对应硬件标识 Hardware IDs — iPhone18,3.
    case iPhone17
    /// 对应硬件标识 Hardware IDs — iPhone18,4.
    case iPhoneAir
    /// 对应硬件标识 Hardware IDs — iPhone18,5.
    case iPhone17e
    /// 对应硬件标识 Hardware IDs — iPhone19,2.
    case iPhone18Pro
    /// 对应硬件标识 Hardware IDs — iPhone19,3, iPhone19,7.
    case iPhone18ProMax
    /// 对应硬件标识 Hardware IDs — iPhone19,4.
    case iPhoneDuo

    // iPad
    /// 对应硬件标识 Hardware IDs — iPad1,1.
    case iPad
    /// 对应硬件标识 Hardware IDs — iPad2,1, iPad2,2, iPad2,3, iPad2,4.
    case iPad2
    /// 对应硬件标识 Hardware IDs — iPad2,5, iPad2,6, iPad2,7.
    case iPadMini
    /// 对应硬件标识 Hardware IDs — iPad3,1, iPad3,2, iPad3,3.
    case iPadGeneration3
    /// 对应硬件标识 Hardware IDs — iPad3,4, iPad3,5, iPad3,6.
    case iPadGeneration4
    /// 对应硬件标识 Hardware IDs — iPad4,1, iPad4,2, iPad4,3.
    case iPadAir
    /// 对应硬件标识 Hardware IDs — iPad4,4, iPad4,5, iPad4,6.
    case iPadMini2
    /// 对应硬件标识 Hardware IDs — iPad4,7, iPad4,8, iPad4,9.
    case iPadMini3
    /// 对应硬件标识 Hardware IDs — iPad5,1, iPad5,2.
    case iPadMini4
    /// 对应硬件标识 Hardware IDs — iPad5,3, iPad5,4.
    case iPadAir2
    /// 对应硬件标识 Hardware IDs — iPad6,3, iPad6,4.
    case iPadPro9_7Inch
    /// 对应硬件标识 Hardware IDs — iPad6,7, iPad6,8.
    case iPadPro12_9Inch
    /// 对应硬件标识 Hardware IDs — iPad6,11, iPad6,12.
    case iPadGeneration5
    /// 对应硬件标识 Hardware IDs — iPad7,1, iPad7,2.
    case iPadPro12_9InchGeneration2
    /// 对应硬件标识 Hardware IDs — iPad7,3, iPad7,4.
    case iPadPro10_5Inch
    /// 对应硬件标识 Hardware IDs — iPad7,5, iPad7,6.
    case iPadGeneration6
    /// 对应硬件标识 Hardware IDs — iPad7,11, iPad7,12.
    case iPadGeneration7
    /// 对应硬件标识 Hardware IDs — iPad8,1, iPad8,2, iPad8,3, iPad8,4.
    case iPadPro11Inch
    /// 对应硬件标识 Hardware IDs — iPad8,5, iPad8,6, iPad8,7, iPad8,8.
    case iPadPro12_9InchGeneration3
    /// 对应硬件标识 Hardware IDs — iPad8,9, iPad8,10.
    case iPadPro11InchGeneration2
    /// 对应硬件标识 Hardware IDs — iPad8,11, iPad8,12.
    case iPadPro12_9InchGeneration4
    /// 对应硬件标识 Hardware IDs — iPad11,1, iPad11,2.
    case iPadMiniGeneration5
    /// 对应硬件标识 Hardware IDs — iPad11,3, iPad11,4.
    case iPadAirGeneration3
    /// 对应硬件标识 Hardware IDs — iPad11,6, iPad11,7.
    case iPadGeneration8
    /// 对应硬件标识 Hardware IDs — iPad12,1, iPad12,2.
    case iPadGeneration9
    /// 对应硬件标识 Hardware IDs — iPad13,1, iPad13,2.
    case iPadAirGeneration4
    /// 对应硬件标识 Hardware IDs — iPad13,4, iPad13,5, iPad13,6, iPad13,7.
    case iPadPro11InchGeneration3
    /// 对应硬件标识 Hardware IDs — iPad13,8, iPad13,9, iPad13,10, iPad13,11.
    case iPadPro12_9InchGeneration5
    /// 对应硬件标识 Hardware IDs — iPad13,16, iPad13,17.
    case iPadAirGeneration5
    /// 对应硬件标识 Hardware IDs — iPad13,18, iPad13,19.
    case iPadGeneration10
    /// 对应硬件标识 Hardware IDs — iPad14,1, iPad14,2.
    case iPadMiniGeneration6
    /// 对应硬件标识 Hardware IDs — iPad14,3, iPad14,4.
    case iPadPro11InchGeneration4
    /// 对应硬件标识 Hardware IDs — iPad14,5, iPad14,6.
    case iPadPro12_9InchGeneration6
    /// 对应硬件标识 Hardware IDs — iPad14,8, iPad14,9.
    case iPadAir11InchM2
    /// 对应硬件标识 Hardware IDs — iPad14,10, iPad14,11.
    case iPadAir13InchM2
    /// 对应硬件标识 Hardware IDs — iPad15,3, iPad15,4.
    case iPadAir11InchGeneration7
    /// 对应硬件标识 Hardware IDs — iPad15,5, iPad15,6.
    case iPadAir13InchGeneration7
    /// 对应硬件标识 Hardware IDs — iPad15,7, iPad15,8.
    case iPadGeneration11
    /// 对应硬件标识 Hardware IDs — iPad16,3, iPad16,4.
    case iPadPro11InchM4
    /// 对应硬件标识 Hardware IDs — iPad16,5, iPad16,6.
    case iPadPro13InchM4

    // MacBook Pro
    /// 对应硬件标识 Hardware IDs — MacBookPro14,1.
    case macBookPro13Inch2017TwoPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro14,2.
    case macBookPro13Inch2017FourPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro14,3.
    case macBookPro15Inch2017
    /// 对应硬件标识 Hardware IDs — MacBookPro15,1.
    case macBookPro15Inch2018To2019
    /// 对应硬件标识 Hardware IDs — MacBookPro15,2.
    case macBookPro13Inch2018To2019FourPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro15,3.
    case macBookPro15Inch2019
    /// 对应硬件标识 Hardware IDs — MacBookPro15,4.
    case macBookPro13Inch2019TwoPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro16,1, MacBookPro16,4.
    case macBookPro16Inch2019
    /// 对应硬件标识 Hardware IDs — MacBookPro16,2.
    case macBookPro13Inch2020FourPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro16,3.
    case macBookPro13Inch2020TwoPorts
    /// 对应硬件标识 Hardware IDs — MacBookPro17,1.
    case macBookPro13InchM12020
    /// 对应硬件标识 Hardware IDs — MacBookPro18,1, MacBookPro18,2.
    case macBookPro16Inch2021
    /// 对应硬件标识 Hardware IDs — MacBookPro18,3, MacBookPro18,4.
    case macBookPro14Inch2021
    /// 对应硬件标识 Hardware IDs — Mac14,5, Mac14,9.
    case macBookPro14Inch2023
    /// 对应硬件标识 Hardware IDs — Mac14,6, Mac14,10.
    case macBookPro16Inch2023
    /// 对应硬件标识 Hardware IDs — Mac14,7.
    case macBookPro13InchM22022
    /// 对应硬件标识 Hardware IDs — Mac15,3.
    case macBookPro14InchM3Nov2023
    /// 对应硬件标识 Hardware IDs — Mac15,6, Mac15,8, Mac15,10.
    case macBookPro14InchNov2023
    /// 对应硬件标识 Hardware IDs — Mac15,7, Mac15,9, Mac15,11.
    case macBookPro16InchNov2023
    /// 对应硬件标识 Hardware IDs — Mac16,1.
    case macBookPro14InchM42024
    /// 对应硬件标识 Hardware IDs — Mac16,5, Mac16,7.
    case macBookPro16Inch2024
    /// 对应硬件标识 Hardware IDs — Mac16,6, Mac16,8.
    case macBookPro14Inch2024
    /// 对应硬件标识 Hardware IDs — Mac17,2.
    case macBookPro14InchM52025
    /// 对应硬件标识 Hardware IDs — Mac17,6, Mac17,8.
    case macBookPro16Inch2026
    /// 对应硬件标识 Hardware IDs — Mac17,7, Mac17,9.
    case macBookPro14Inch2026

    // MacBook Air
    /// 对应硬件标识 Hardware IDs — MacBookAir8,1.
    case macBookAirRetina13Inch2018
    /// 对应硬件标识 Hardware IDs — MacBookAir8,2.
    case macBookAirRetina13Inch2019
    /// 对应硬件标识 Hardware IDs — MacBookAir9,1.
    case macBookAirRetina13Inch2020
    /// 对应硬件标识 Hardware IDs — MacBookAir10,1.
    case macBookAirM12020
    /// 对应硬件标识 Hardware IDs — Mac14,2.
    case macBookAirM22022
    /// 对应硬件标识 Hardware IDs — Mac14,15.
    case macBookAir15InchM22023
    /// 对应硬件标识 Hardware IDs — Mac15,12.
    case macBookAir13InchM32024
    /// 对应硬件标识 Hardware IDs — Mac15,13.
    case macBookAir15InchM32024
    /// 对应硬件标识 Hardware IDs — Mac16,12.
    case macBookAir13InchM42025
    /// 对应硬件标识 Hardware IDs — Mac16,13.
    case macBookAir15InchM42025
    /// 对应硬件标识 Hardware IDs — Mac17,3.
    case macBookAir13InchM52026
    /// 对应硬件标识 Hardware IDs — Mac17,4.
    case macBookAir15InchM52026

    // MacBook
    /// 对应硬件标识 Hardware IDs — MacBook8,1.
    case macBookRetina12InchEarly2015
    /// 对应硬件标识 Hardware IDs — MacBook9,1.
    case macBookRetina12InchEarly2016
    /// 对应硬件标识 Hardware IDs — MacBook10,1.
    case macBookRetina12Inch2017

    // iMac / iMac Pro
    /// 对应硬件标识 Hardware IDs — iMac18,1.
    case iMac21_5Inch2017
    /// 对应硬件标识 Hardware IDs — iMac18,2.
    case iMacRetina4K21_5Inch2017
    /// 对应硬件标识 Hardware IDs — iMac18,3.
    case iMacRetina5K27Inch2017
    /// 对应硬件标识 Hardware IDs — iMac19,1.
    case iMacRetina5K27Inch2019
    /// 对应硬件标识 Hardware IDs — iMac19,2.
    case iMacRetina4K21_5Inch2019
    /// 对应硬件标识 Hardware IDs — iMac20,1, iMac20,2.
    case iMacRetina5K27Inch2020
    /// 对应硬件标识 Hardware IDs — iMac21,1, iMac21,2.
    case iMac24InchM12021
    /// 对应硬件标识 Hardware IDs — iMacPro1,1.
    case iMacPro2017
    /// 对应硬件标识 Hardware IDs — Mac15,4.
    case iMac24Inch2023TwoPorts
    /// 对应硬件标识 Hardware IDs — Mac15,5.
    case iMac24Inch2023FourPorts
    /// 对应硬件标识 Hardware IDs — Mac16,2.
    case iMac24Inch2024TwoPorts
    /// 对应硬件标识 Hardware IDs — Mac16,3.
    case iMac24Inch2024FourPorts

    // Mac mini
    /// 对应硬件标识 Hardware IDs — Macmini8,1.
    case macMini2018
    /// 对应硬件标识 Hardware IDs — Macmini9,1.
    case macMiniM12020
    /// 对应硬件标识 Hardware IDs — Mac14,3.
    case macMiniM22023
    /// 对应硬件标识 Hardware IDs — Mac14,12.
    case macMiniM2Pro2023
    /// 对应硬件标识 Hardware IDs — Mac16,10, Mac16,11.
    case macMini2024
    /// 对应硬件标识 Hardware IDs — Mac17,16.
    case macMiniM5Pro2026
    /// 对应硬件标识 Hardware IDs — Mac18,5.
    case macMiniM62026

    // Mac Studio
    /// 对应硬件标识 Hardware IDs — Mac13,1.
    case macStudioM1Max2022
    /// 对应硬件标识 Hardware IDs — Mac13,2.
    case macStudioM1Ultra2022
    /// 对应硬件标识 Hardware IDs — Mac14,13.
    case macStudioM2Max2023
    /// 对应硬件标识 Hardware IDs — Mac14,14.
    case macStudioM2Ultra2023
    /// 对应硬件标识 Hardware IDs — Mac15,14.
    case macStudioM3Ultra2025
    /// 对应硬件标识 Hardware IDs — Mac16,9.
    case macStudioM4Max2025
    /// 对应硬件标识 Hardware IDs — Mac17,14.
    case macStudioM5Max2026
    /// 对应硬件标识 Hardware IDs — Mac17,15.
    case macStudioM5Ultra2026

    // Mac Pro (tower and rack share identifiers) 塔式与机架式共用标识。
    /// 对应硬件标识 Hardware IDs — MacPro7,1.
    case macPro2019
    /// 对应硬件标识 Hardware IDs — Mac14,8.
    case macPro2023

    /// 根据硬件标识查询机型。未收录的标识返回 `.unknown`。 Look up a hardware identifier or return .unknown.
    ///
    /// - Parameter identifier: 设备硬件标识 Hardware identifier.
    public init(identifier: String) {
        self = DeviceModelCatalog.entries[identifier]?.model ?? .unknown
    }

    /// 机型的显示名称。未知机型返回 `nil`。 Display name or nil for unknown models.
    public var displayName: String? {
        guard let identifier = identifiers.first else { return nil }
        return DeviceModelCatalog.entries[identifier]?.name
    }

    /// 此机型对应的所有硬件标识。未知机型返回空数组。 All identifiers for this model or an empty list if unknown.
    public var identifiers: [String] {
        DeviceModelCatalog.identifiersByModel[self] ?? []
    }
}

enum DeviceModelCatalog {
    struct Entry: Sendable {
        let name: String
        let model: DeviceModel
    }

    static let entries: [String: Entry] = loadEntries()
    static let identifiersByModel: [DeviceModel: [String]] = Dictionary(
        grouping: entries.keys.filter { entries[$0]?.model != DeviceModel.unknown }.sorted(),
        by: { entries[$0]?.model ?? .unknown }
    )

    private static func loadEntries() -> [String: Entry] {
        guard let content = loadDeviceListText() else { return [:] }

        var entries: [String: Entry] = [:]
        for rawLine in content.split(whereSeparator: \.isNewline) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty, !line.hasPrefix("#") else { continue }

            let columns = line.split(separator: "|", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard (2...3).contains(columns.count), !columns[0].isEmpty, !columns[1].isEmpty else { continue }

            // Legacy resources with two columns still supply a display name. 旧版两列资源仍可提供显示名称。
            let model = columns.count == 3 ? DeviceModel(rawValue: columns[2]) ?? .unknown : .unknown
            entries[columns[0]] = Entry(name: columns[1], model: model)
        }
        return entries
    }

    /// 从资源中读取设备型号文本。 Load the bundled model table.
    ///
    /// - Returns: 设备型号映射文本；读取失败返回 `nil`。 Model table or nil on failure.
    private static func loadDeviceListText() -> String? {
        let resourceName = "AppleDeviceList"
        let ext = "txt"

        #if SWIFT_PACKAGE
        if let url = Bundle.module.url(forResource: resourceName, withExtension: ext) {
            return try? String(contentsOf: url, encoding: .utf8)
        }
        #endif

        let candidates = [
            Bundle.main,
            Bundle(for: DeviceModelBundleToken.self)
        ]
        for bundle in candidates {
            if let url = bundle.url(forResource: resourceName, withExtension: ext),
               let text = try? String(contentsOf: url, encoding: .utf8) {
                return text
            }
        }
        return nil
    }
}

private final class DeviceModelBundleToken {}
