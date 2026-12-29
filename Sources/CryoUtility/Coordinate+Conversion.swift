import Foundation

#if canImport(CoreLocation)
import CoreLocation

/// 坐标排列顺序。 Coordinate field order.
public enum CoordinateOrder: String, CaseIterable, Sendable {
    /// 纬度在前 Latitude first — `latitude,longitude`
    case latitudeLongitude
    /// 经度在前 Longitude first — `longitude,latitude`
    case longitudeLatitude
}

/// 坐标转换扩展。 Coordinate transformations.
public extension CLLocationCoordinate2D {
    /// 坐标是否有效（范围 + CoreLocation 校验）。 Check component bounds and CoreLocation validity.
    var isValidCoordinate: Bool {
        CLLocationCoordinate2DIsValid(self)
            && (-90...90).contains(latitude)
            && (-180...180).contains(longitude)
    }

    /// 从字符串解析坐标。 Parse coordinate text.
    ///
    /// - Parameters:
    ///   - text: 坐标文本，默认格式如 `31.2304,121.4737` Coordinate pair, latitude first by default.
    ///   - separator: 分隔符，默认 `,` Delimiter, default comma.
    ///   - order: 字段顺序，默认 `latitude,longitude` Latitude first by default.
    /// - Throws: `ConversionError.invalidCoordinate`
    /// - Returns: 通过范围校验的坐标 Validated coordinate.
    static func parse(
        _ text: String,
        separator: Character = ",",
        order: CoordinateOrder = .latitudeLongitude
    ) throws -> CLLocationCoordinate2D {
        let parts = text
            .split(separator: separator, omittingEmptySubsequences: false)
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }

        guard parts.count == 2,
              let first = Double(parts[0]),
              let second = Double(parts[1]) else {
            throw ConversionError.invalidCoordinate(text)
        }

        let coordinate: CLLocationCoordinate2D
        switch order {
        case .latitudeLongitude:
            coordinate = CLLocationCoordinate2D(latitude: first, longitude: second)
        case .longitudeLatitude:
            coordinate = CLLocationCoordinate2D(latitude: second, longitude: first)
        }

        guard coordinate.isValidCoordinate else {
            throw ConversionError.invalidCoordinate(text)
        }
        return coordinate
    }

    /// 从元组创建坐标。 Create a coordinate from a pair.
    ///
    /// - Throws: `ConversionError.invalidCoordinate`
    ///
    /// - Parameter tuple: 经纬度数值对 Coordinate pair.
    /// - Parameter order: 经纬度顺序 Coordinate order.
    /// - Returns: 按字段顺序读取的坐标 Coordinate interpreted in the given order.
    static func make(
        _ tuple: (Double, Double),
        order: CoordinateOrder = .latitudeLongitude
    ) throws -> CLLocationCoordinate2D {
        let coordinate: CLLocationCoordinate2D
        switch order {
        case .latitudeLongitude:
            coordinate = CLLocationCoordinate2D(latitude: tuple.0, longitude: tuple.1)
        case .longitudeLatitude:
            coordinate = CLLocationCoordinate2D(latitude: tuple.1, longitude: tuple.0)
        }
        guard coordinate.isValidCoordinate else {
            throw ConversionError.invalidCoordinate("\(tuple.0),\(tuple.1)")
        }
        return coordinate
    }

    /// 从字典创建坐标。 Read coordinate fields from a dictionary.
    ///
    /// 支持键： Recognized keys.
    /// - `latitude` / `longitude`
    /// - `lat` / `lng`
    /// - `lat` / `lon`
    ///
    /// - Parameter dictionary: 坐标字典。 Coordinate fields.
    /// - Returns: 解析后的坐标。 Parsed coordinate.
    /// - Throws: `ConversionError.invalidCoordinate`
    static func make(from dictionary: [String: Double]) throws -> CLLocationCoordinate2D {
        let lat = dictionary["latitude"] ?? dictionary["lat"]
        let lon = dictionary["longitude"] ?? dictionary["lng"] ?? dictionary["lon"]
        guard let latitude = lat, let longitude = lon else {
            throw ConversionError.invalidCoordinate(String(describing: dictionary))
        }

        let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        guard coordinate.isValidCoordinate else {
            throw ConversionError.invalidCoordinate(String(describing: dictionary))
        }
        return coordinate
    }

    /// 坐标转字符串。 Format a coordinate pair.
    ///
    /// - Parameter order: 经纬度顺序 Coordinate order.
    /// - Parameter separator: 字段分隔符 Field delimiter.
    /// - Parameter fractionDigits: 最大小数位 Maximum decimal places.
    /// - Returns: 按指定顺序排列的经纬度文本 Coordinates in the requested order.
    func string(
        order: CoordinateOrder = .latitudeLongitude,
        separator: String = ",",
        fractionDigits: Int = 6
    ) -> String {
        let first: Double
        let second: Double
        switch order {
        case .latitudeLongitude:
            first = latitude
            second = longitude
        case .longitudeLatitude:
            first = longitude
            second = latitude
        }
        return "\(format(first, fractionDigits: fractionDigits))\(separator)\(format(second, fractionDigits: fractionDigits))"
    }

    /// 坐标转元组。 Return a coordinate pair.
    ///
    /// - Parameter order: 输出字段顺序。 Field order.
    /// - Returns: 坐标元组。 Coordinate pair.
    func tuple(order: CoordinateOrder = .latitudeLongitude) -> (Double, Double) {
        switch order {
        case .latitudeLongitude:
            return (latitude, longitude)
        case .longitudeLatitude:
            return (longitude, latitude)
        }
    }

    /// 坐标转字典（固定键 `latitude/longitude`）。 Return latitude and longitude under their full names.
    /// - Returns: 包含 latitude 和 longitude 的字典 Dictionary keyed by latitude and longitude.
    func dictionary() -> [String: Double] {
        ["latitude": latitude, "longitude": longitude]
    }

    /// 交换经纬度（用于字段顺序纠正）。 Swap latitude and longitude.
    /// - Returns: 互换经纬度后的坐标 Coordinate with latitude and longitude exchanged.
    func swappedLatLon() -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: longitude, longitude: latitude)
    }

    /// 数值格式化（用于坐标字符串输出）。 Format a coordinate component.
    ///
    /// - Parameters:
    ///   - value: 原始数值。 Original number.
    ///   - fractionDigits: 最大小数位。 Maximum decimal places.
    /// - Returns: 格式化后的字符串。 Formatted text.
    private func format(_ value: Double, fractionDigits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = max(0, fractionDigits)
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

public extension String {
    /// 字符串转坐标。 Parse a coordinate pair.
    ///
    /// - Throws: `ConversionError.invalidCoordinate`
    ///
    /// - Parameter separator: 字段分隔符 Field delimiter.
    /// - Parameter order: 经纬度顺序 Coordinate order.
    /// - Returns: 通过范围校验的坐标 Validated coordinate.
    func coordinate(
        separator: Character = ",",
        order: CoordinateOrder = .latitudeLongitude
    ) throws -> CLLocationCoordinate2D {
        try CLLocationCoordinate2D.parse(self, separator: separator, order: order)
    }
}
#endif
