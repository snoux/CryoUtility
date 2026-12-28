import Foundation
import Testing
import CryoUtility

/// 两个产品共用的标量和日期边界。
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

/// 使用者只导入完整版也能直接使用基础转换，NSNumber 与布尔值区分处理。
@Test func directScalarConversions() {
    #expect("18".int == 18)
    #expect(10086.string == "10086")
    #expect("128.88".decimal == Decimal(string: "128.88"))
    #expect("1".bool == true)
    #expect("3.14".double == 3.14)
    #expect("2.5".float == 2.5)
    #expect(true.string == "true")
    #expect(UInt64.max.int64 == nil)
    #expect(UInt64.max.string == "18446744073709551615")
    #expect(NSNumber(value: 1).string == "1")
    #expect(NSNumber(value: true).string == "true")
    #expect(NSDecimalNumber(string: "1234567890.123456789").decimal?.description == "1234567890.123456789")
    #expect(Double.nan.string == nil)
    #expect(Decimal(8).int == 8)
    #expect(5.5.int == nil)
}
