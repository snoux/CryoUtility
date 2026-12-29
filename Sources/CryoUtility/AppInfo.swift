import Foundation

/// 可跨平台保存、编码的应用信息。 Encodable app metadata across platforms.
public struct AppSnapshot: Codable, Equatable, Sendable {
    /// 应用显示名 App display name.
    public let name: String
    /// 应用包标识 Bundle identifier.
    public let bundleIdentifier: String
    /// 发布版本 Release version.
    public let version: String
    /// 构建编号 Build number.
    public let build: String

    /// 版本和构建号，省略空项 Version and build with empty fields omitted.
    public var versionWithBuild: String {
        if version.isEmpty { return build }
        if build.isEmpty { return version }
        return "\(version)(\(build))"
    }

    /// 使用应用包信息创建快照 Capture app metadata.
    ///
    /// - Parameter name: 应用显示名 App display name.
    /// - Parameter bundleIdentifier: 应用包标识 Bundle identifier.
    /// - Parameter version: 发布版本 Release version.
    /// - Parameter build: 构建编号 Build number.
    public init(name: String, bundleIdentifier: String, version: String, build: String) {
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.version = version
        self.build = build
    }

    init(infoDictionary: [String: Any], bundleIdentifier: String? = nil) {
        let displayName = infoDictionary["CFBundleDisplayName"] as? String ?? ""
        self.init(
            name: displayName.isEmpty ? infoDictionary["CFBundleName"] as? String ?? "" : displayName,
            bundleIdentifier: bundleIdentifier ?? infoDictionary["CFBundleIdentifier"] as? String ?? "",
            version: infoDictionary["CFBundleShortVersionString"] as? String ?? "",
            build: infoDictionary["CFBundleVersion"] as? String ?? ""
        )
    }
}

/// 仅依赖 Foundation 的应用信息入口，支持 iOS、macOS 等平台。 Cross-platform app metadata using Foundation.
public enum AppInfo {
    /// 本地化显示名称，缺失时回退到 `CFBundleName`。 Localized display name falling back to CFBundleName.
    public static var name: String { snapshot().name }
    /// 应用包标识 Bundle identifier.
    public static var bundleIdentifier: String { snapshot().bundleIdentifier }
    /// 发布版本 Release version.
    public static var version: String { snapshot().version }
    /// 构建编号 Build number.
    public static var build: String { snapshot().build }
    /// 版本和构建号，省略空项 Version and build with empty fields omitted.
    public static var versionWithBuild: String { snapshot().versionWithBuild }

    /// 读取指定 Bundle，字段缺失时返回空字符串。 Read a bundle using empty strings for missing fields.
    ///
    /// - Parameter bundle: 应用资源包 App bundle.
    /// - Returns: 本次读取的不可变快照 Immutable snapshot of the current readings.
    public static func snapshot(bundle: Bundle = .main) -> AppSnapshot {
        var values = bundle.infoDictionary ?? [:]
        values.merge(bundle.localizedInfoDictionary ?? [:]) { _, localized in localized }
        return AppSnapshot(infoDictionary: values, bundleIdentifier: bundle.bundleIdentifier)
    }
}
