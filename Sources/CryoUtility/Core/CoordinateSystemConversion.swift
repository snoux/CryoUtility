import Foundation

#if canImport(CoreLocation)
import CoreLocation

/// 经纬度所属的坐标系。
public enum CoordinateSystem: String, CaseIterable, Sendable {
    /// GPS 原始经纬度。
    case wgs84
    /// 火星坐标，高德、腾讯的国内地图常用。
    case gcj02
    /// 百度经纬度坐标。
    case bd09LL
}

public extension CLLocationCoordinate2D {
    /// 在经纬度坐标系之间离线近似转换。相同坐标系或在算法覆盖矩形外时返回原值。
    ///
    /// 覆盖矩形不代表地图服务的实际适用区域。请根据数据来源和地图产品指定坐标系。
    /// - Throws: `ConversionError.invalidCoordinate`，输入经纬度无效。
    func converted(from source: CoordinateSystem, to target: CoordinateSystem) throws -> CLLocationCoordinate2D {
        guard isValidCoordinate else {
            throw ConversionError.invalidCoordinate("\(latitude),\(longitude)")
        }
        guard source != target, CoordinateOffset.covers(self) else { return self }

        let gcj: CLLocationCoordinate2D
        switch source {
        case .wgs84: gcj = CoordinateOffset.toGCJ(fromWGS: self)
        case .gcj02: gcj = self
        case .bd09LL: gcj = CoordinateOffset.toGCJ(fromBaidu: self)
        }

        switch target {
        case .wgs84: return CoordinateOffset.toWGS(fromGCJ: gcj)
        case .gcj02: return gcj
        case .bd09LL: return CoordinateOffset.toBaidu(fromGCJ: gcj)
        }
    }
}

// Offset formulas adapted from https://github.com/wandergis/coordTransform_py (MIT).
private enum CoordinateOffset {
    static let semiMajorAxis = 6_378_245.0
    static let eccentricitySquared = 0.00669342162296594323
    static let radiansPerDegree = Double.pi / 180
    static let baiduFrequency = Double.pi * 3_000 / 180

    static func covers(_ point: CLLocationCoordinate2D) -> Bool {
        (0.8293...55.8271).contains(point.latitude)
            && (72.004...137.8347).contains(point.longitude)
    }

    static func toGCJ(fromWGS point: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let x = point.longitude - 105
        let y = point.latitude - 35
        let xAngle = x * Double.pi
        let yAngle = y * Double.pi
        let sharedWave = 20 * sin(6 * xAngle) + 20 * sin(2 * xAngle)
        let root = sqrt(abs(x))

        let latitudeWave = 20 * sin(yAngle) + 40 * sin(yAngle / 3)
            + 160 * sin(yAngle / 12) + 320 * sin(yAngle / 30)
        let longitudeWave = 20 * sin(xAngle) + 40 * sin(xAngle / 3)
            + 150 * sin(xAngle / 12) + 300 * sin(xAngle / 30)
        let latitudeOffset = -100 + 2 * x + 3 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * root
            + (sharedWave + latitudeWave) * 2 / 3
        let longitudeOffset = 300 + x + 2 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * root
            + (sharedWave + longitudeWave) * 2 / 3

        let angle = point.latitude * radiansPerDegree
        let sine = sin(angle)
        let factor = 1 - eccentricitySquared * sine * sine
        let primeVerticalRadius = semiMajorAxis / sqrt(factor)
        let meridianRadius = primeVerticalRadius * (1 - eccentricitySquared) / factor
        return CLLocationCoordinate2D(
            latitude: point.latitude + latitudeOffset / (meridianRadius * radiansPerDegree),
            longitude: point.longitude + longitudeOffset / (primeVerticalRadius * cos(angle) * radiansPerDegree)
        )
    }

    static func toWGS(fromGCJ point: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        var estimate = point
        for _ in 0..<8 {
            let projected = toGCJ(fromWGS: estimate)
            let latitudeError = projected.latitude - point.latitude
            let longitudeError = projected.longitude - point.longitude
            estimate.latitude -= latitudeError
            estimate.longitude -= longitudeError
            if max(abs(latitudeError), abs(longitudeError)) < 1e-9 { break }
        }
        return estimate
    }

    static func toBaidu(fromGCJ point: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let x = point.longitude
        let y = point.latitude
        let radius = hypot(x, y) + 0.00002 * sin(y * baiduFrequency)
        let angle = atan2(y, x) + 0.000003 * cos(x * baiduFrequency)
        return CLLocationCoordinate2D(
            latitude: radius * sin(angle) + 0.006,
            longitude: radius * cos(angle) + 0.0065
        )
    }

    static func toGCJ(fromBaidu point: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        let x = point.longitude - 0.0065
        let y = point.latitude - 0.006
        let radius = hypot(x, y) - 0.00002 * sin(y * baiduFrequency)
        let angle = atan2(y, x) - 0.000003 * cos(x * baiduFrequency)
        return CLLocationCoordinate2D(latitude: radius * sin(angle), longitude: radius * cos(angle))
    }
}
#endif
