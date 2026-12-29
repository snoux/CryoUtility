import Foundation

/// 设备诊断快照。采集后不随系统状态变化，可用于日志、反馈附件和测试报告。 Point-in-time diagnostics for logs, reports or attachments.
public struct DeviceSnapshot: Codable, Equatable, Sendable {
    /// 屏幕尺寸与缩放 Screen dimensions and scaling.
    public struct Screen: Codable, Equatable, Sendable {
        /// 逻辑宽度，单位为点 Width in points.
        public let logicalWidth: Double
        /// 逻辑高度，单位为点 Height in points.
        public let logicalHeight: Double
        /// 像素宽度 Width in pixels.
        public let pixelWidth: Double
        /// 像素高度 Height in pixels.
        public let pixelHeight: Double
        /// 每点渲染像素数 Rendered pixels per point.
        public let scale: Double
        /// 屏幕原生缩放 Native display scale.
        public let nativeScale: Double

        /// 记录逻辑与像素尺寸 Capture point and pixel dimensions.
        ///
        /// - Parameter logicalWidth: 逻辑宽度，单位为点 Width in points.
        /// - Parameter logicalHeight: 逻辑高度，单位为点 Height in points.
        /// - Parameter pixelWidth: 像素宽度 Width in pixels.
        /// - Parameter pixelHeight: 像素高度 Height in pixels.
        /// - Parameter scale: 每点渲染像素数 Rendered pixels per point.
        /// - Parameter nativeScale: 屏幕原生缩放 Native display scale.
        public init(
            logicalWidth: Double, logicalHeight: Double,
            pixelWidth: Double, pixelHeight: Double,
            scale: Double, nativeScale: Double
        ) {
            self.logicalWidth = logicalWidth
            self.logicalHeight = logicalHeight
            self.pixelWidth = pixelWidth
            self.pixelHeight = pixelHeight
            self.scale = scale
            self.nativeScale = nativeScale
        }
    }

    /// 沙箱所在卷的容量 Sandbox volume capacity.
    public struct Storage: Codable, Equatable, Sendable {
        /// 总字节数，负值置空 Total bytes, nil for negative values.
        public let totalBytes: Int64?
        /// 剩余字节数，负值置空 Available bytes, nil for negative values.
        public let freeBytes: Int64?
        /// 总量减剩余量，最低为零 Used bytes clamped at zero.
        public var usedBytes: Int64? {
            guard let totalBytes, let freeBytes else { return nil }
            return max(totalBytes - freeBytes, 0)
        }

        /// 保存可用容量读数 Store valid capacity readings.
        ///
        /// - Parameter totalBytes: 总字节数，负值置空 Total bytes, nil for negative values.
        /// - Parameter freeBytes: 剩余字节数，负值置空 Available bytes, nil for negative values.
        public init(totalBytes: Int64?, freeBytes: Int64?) {
            self.totalBytes = totalBytes.flatMap { $0 >= 0 ? $0 : nil }
            self.freeBytes = freeBytes.flatMap { $0 >= 0 ? $0 : nil }
        }

        private enum CodingKeys: String, CodingKey {
            case totalBytes, freeBytes
        }

        /// 解码并沿用初始化时的范围检查。 Decode using the same bounds checks as initial construction.
        /// - Parameter decoder: 提供快照字段的解码器 Decoder supplying snapshot fields.
        public init(from decoder: any Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            self.init(
                totalBytes: try values.decodeIfPresent(Int64.self, forKey: .totalBytes),
                freeBytes: try values.decodeIfPresent(Int64.self, forKey: .freeBytes)
            )
        }
    }

    /// 采集时间 Capture instant.
    public let capturedAt: Date
    /// 操作系统名称 OS name.
    public let systemName: String
    /// 操作系统版本 OS version.
    public let systemVersion: String
    /// 硬件机型标识 Hardware identifier.
    public let modelIdentifier: String
    /// 机型显示名称 Device display name.
    public let modelName: String
    /// 应用版本信息 App metadata.
    public let app: AppSnapshot
    /// 屏幕读数，不可用时为空 Screen readings or nil.
    public let screen: Screen?
    /// 电量及功耗状态 Power readings.
    public let battery: BatterySnapshot
    /// 文件系统容量 Volume capacity.
    public let storage: Storage

    /// 根据快照保存的硬件标识解析机型。 Resolve the hardware identifier saved in the snapshot.
    public var model: DeviceModel { DeviceModel(identifier: modelIdentifier) }

    /// 固定采样时刻的诊断信息 Freeze diagnostics at the capture time.
    ///
    /// - Parameter capturedAt: 采集时间 Capture instant.
    /// - Parameter systemName: 操作系统名称 OS name.
    /// - Parameter systemVersion: 操作系统版本 OS version.
    /// - Parameter modelIdentifier: 硬件机型标识 Hardware identifier.
    /// - Parameter modelName: 机型显示名称 Device display name.
    /// - Parameter app: 应用版本信息 App metadata.
    /// - Parameter screen: 屏幕读数，不可用时为空 Screen readings or nil.
    /// - Parameter battery: 电量及功耗状态 Power readings.
    /// - Parameter storage: 文件系统容量 Volume capacity.
    public init(
        capturedAt: Date = Date(), systemName: String, systemVersion: String,
        modelIdentifier: String, modelName: String, app: AppSnapshot,
        screen: Screen? = nil, battery: BatterySnapshot = BatterySnapshot(),
        storage: Storage = Storage(totalBytes: nil, freeBytes: nil)
    ) {
        self.capturedAt = capturedAt
        self.systemName = systemName
        self.systemVersion = systemVersion
        self.modelIdentifier = modelIdentifier
        self.modelName = modelName
        self.app = app
        self.screen = screen
        self.battery = battery
        self.storage = storage
    }

    /// JSON 的采集时间使用 ISO 8601 字符串；缺失的可选值不输出。 JSON uses ISO 8601 capture times and omits missing optional values.
    ///
    /// - Parameter prettyPrinted: 是否缩进 JSON Indent JSON output.
    /// - Returns: 快照的 UTF-8 JSON 数据 UTF-8 JSON snapshot.
    public func jsonData(prettyPrinted: Bool = true) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = prettyPrinted ? [.prettyPrinted, .sortedKeys] : [.sortedKeys]
        return try encoder.encode(self)
    }

    /// 将快照编码为 UTF-8 JSON 文本 Encode the snapshot as UTF-8 JSON.
    ///
    /// - Parameter prettyPrinted: 是否缩进 JSON Indent JSON output.
    /// - Returns: 快照的 JSON 字符串 Snapshot as JSON text.
    public func jsonString(prettyPrinted: Bool = true) throws -> String {
        String(decoding: try jsonData(prettyPrinted: prettyPrinted), as: UTF8.self)
    }

    /// 使用系统首选语言生成日志和反馈页的可读文本。 Readable diagnostics in the system language.
    public var text: String { text(locale: nil) }

    /// 使用指定语言和地区生成诊断文本。传入 nil 时跟随系统设置。 Format diagnostics in the supplied locale or use system preferences for nil.
    ///
    /// - Parameter locale: 语言和地区，空值跟随系统 Locale or nil for system preferences.
    /// - Returns: 适合复制到反馈中的诊断文本 Diagnostic text for feedback.
    public func text(locale: Locale?) -> String {
        let localization = SDKLocalization(locale: locale)
        let unknown = localization.text("common.unknown")
        let byteFormat = ByteCountFormatStyle(style: .file).locale(locale ?? .current)
        func capacity(_ bytes: Int64?) -> String {
            bytes.map { $0.formatted(byteFormat) } ?? unknown
        }
        func line(_ field: String, _ value: String) -> String {
            localization.format("diagnostic.line", localization.text("diagnostic.\(field)"), value)
        }
        let powerMode = battery.isLowPowerModeEnabled.map {
            localization.text($0 ? "common.enabled" : "common.disabled")
        } ?? unknown
        var lines = [
            line("capturedAt", ISO8601DateFormatter().string(from: capturedAt)),
            line("system", "\(systemName) \(systemVersion)"),
            line("model", "\(modelName) (\(modelIdentifier))"),
            line("app", app.name),
            line("bundleID", app.bundleIdentifier),
            line("version", app.versionWithBuild),
            line("batteryLevel", battery.percentageText(locale: locale)),
            line("batteryState", battery.stateText(locale: locale)),
            line("lowPowerMode", powerMode),
            line("thermalState", battery.thermalState.rawValue),
            line("totalStorage", capacity(storage.totalBytes)),
            line("freeStorage", capacity(storage.freeBytes)),
            line("usedStorage", capacity(storage.usedBytes))
        ]
        if let screen {
            lines += [
                line("logicalResolution", "\(screen.logicalWidth)x\(screen.logicalHeight) pt"),
                line("pixelResolution", "\(screen.pixelWidth)x\(screen.pixelHeight) px"),
                line("screenScale", String(screen.scale)),
                line("nativeScale", String(screen.nativeScale))
            ]
        }
        return lines.joined(separator: "\n")
    }
}
