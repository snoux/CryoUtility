import Foundation
import Testing
import CryoUtility

/// 两个产品共用的标量和日期边界。 Scalar and date limits apply to both products.
@Test func fieldLimits() throws {
    #expect("12345678901234567890.123456789012345678".decimal?.description == "12345678901234567890.123456789012345678")
    for text in ["12x", "NaN", "", String(repeating: "9", count: 39), "1e4", " 12"] {
        #expect(text.decimal == nil)
    }
    #expect("9223372036854775808".int64 == nil)
    #expect("1e40".float == nil)
    #expect("1e400".double == nil)
    #expect(false.bool == false)
    #expect(0.int == 0)
    #expect("2".bool == nil)
    let epoch = Date(timeIntervalSince1970: 1)
    #expect(1.date(format: .seconds) == epoch)
    #expect("1000".date(format: .milliseconds) == epoch)
    #expect("1970-01-01T00:00:01Z".date(format: .iso8601) == epoch)
    #expect("19700101000001".date(format: .custom("yyyyMMddHHmmss")) == epoch)
    #expect("2026-02-31".date(format: .custom("yyyy-MM-dd")) == nil)
}

/// 使用者只导入完整版也能直接使用基础转换，NSNumber 与布尔值区分处理。 Importing CryoUtility alone exposes core conversions and preserves the distinction between boxed numbers and booleans.
@Test func directScalarConversions() {
    #expect("18".int == 18)
    #expect(10086.string == "10086")
    #expect("128.88".decimal == Decimal(string: "128.88"))
    #expect("1".bool == true)
    #expect("3.14".double == 3.14)
    #expect("2.5".float == 2.5)
    #expect(true.string == "true")
    #expect(UInt64.max.int64 == nil)
    #expect(UInt64.max.int == nil)
    #expect(Int64.min.int64 == Int64.min)
    #expect(0.bool == false)
    #expect(1.bool == true)
    #expect(2.bool == nil)
    #expect(UInt64.max.string == "18446744073709551615")
    #expect(NSNumber(value: 1).string == "1")
    #expect(NSNumber(value: true).string == "true")
    #expect(NSDecimalNumber(string: "1234567890.123456789").decimal?.description == "1234567890.123456789")
    #expect(Double.nan.string == nil)
    #expect(Decimal(8).int == 8)
    #expect(5.5.int == nil)
}

/// 原生解码复用单值规则，缺失、null 和容器不会变成合法标量。 Native decoding follows scalar rules. Missing keys, nulls and containers yield no scalar value.
@Test func nativeContainerConversions() throws {
    struct Profile: Decodable {
        enum Key: String, CodingKey { case id, age, amount, flag, timestamp, empty, invalid, absent, list, nested, ratio, large }
        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: Key.self)
            #expect(values.string(.id) == "9007199254740993")
            #expect(values.int(.age, default: -1) == 0)
            #expect(values.decimalIfPresent(.amount)?.description == "12345678901234567890.123456789012345678")
            #expect(values.bool(.flag, default: true) == false)
            #expect(values.intIfPresent(.flag) == nil)
            #expect(values.date(.timestamp, format: .seconds) == Date(timeIntervalSince1970: 1))
            #expect(values.string(.empty, default: "fallback") == "")
            #expect(values.intIfPresent(.invalid) == nil)
            #expect(values.int(.absent, default: -1) == -1)
            #expect(values.stringIfPresent(.list) == nil)
            #expect(values.stringIfPresent(.nested) == nil)
            #expect(values.floatIfPresent(.ratio) == 1.5)
            #expect(values.double(.ratio) == 1.5)
            #expect(values.int64IfPresent(.large) == Int64.max)
        }
    }
    let data = Data("""
    {"id":9007199254740993,"age":"0","amount":"12345678901234567890.123456789012345678",
     "flag":false,"timestamp":1,"empty":"","invalid":null,"list":[],"nested":{},
     "ratio":1.5,"large":9223372036854775807}
    """.utf8)
    _ = try JSONDecoder().decode(Profile.self, from: data)
}

@Test func floatDecimalPrecision() throws {
    let cents = try Float(0.1).convertMoney(from: .major, to: .minor)
    #expect(cents == 10)
    #expect(Float(0.1).ratioToPercent() == 10)
    #expect(Float(0.1).convertLength(from: .meter, to: .centimeter) == 10)
    #expect(Float(0.1).convertTimestamp(from: .second, to: .millisecond) == 100)
}

@Test func strictDateFields() throws {
    let bad = "2024-02-29T12:00:00Zextra"
    #expect(bad.date(format: .iso8601) == nil)
    #expect("2024-02-30T12:00:00Z".date(format: .iso8601) == nil)
    let leapDay = try #require("2024-02-29T12:00:00.125+08:00".date(format: .iso8601))
    #expect(leapDay == "2024-02-29T04:00:00.125Z".date(format: .iso8601))
    #expect("2023-02-29T12:00:00Z".date(format: .iso8601) == nil)
    #expect("2024-01-01T24:01:00Z".date(format: .iso8601) == nil)
    struct Payload: Decodable {
        enum Key: CodingKey { case date, amount, id }
        init(from decoder: Decoder) throws {
            let fields = try decoder.container(keyedBy: Key.self)
            #expect(fields.date(.date, format: .iso8601, default: .distantPast) == .distantPast)
            #expect(fields.decimalIfPresent(.amount) == nil)
            #expect(fields.int64IfPresent(.id) == nil)
        }
    }
    _ = try JSONDecoder().decode(Payload.self, from: Data("""
    {"date":"\(bad)","amount":"1.23x","id":9223372036854775808}
    """.utf8))
}
