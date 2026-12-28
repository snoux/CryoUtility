import Foundation
import Testing
import CryoUtility

/// 两个产品共用的标量和日期边界。
@Test func fieldLimits() throws {
    #expect(CryoField("12345678901234567890.123456789012345678").decimal?.description == "12345678901234567890.123456789012345678")
    for text in ["12x", "NaN", "", String(repeating: "9", count: 39), "1e4", " 12"] {
        #expect(CryoField(text).decimal == nil)
    }
    #expect(CryoField("9223372036854775808").int64 == nil)
    #expect(CryoField("1e40").float == nil)
    #expect(CryoField("1e400").double == nil)
    #expect(CryoField(false).bool == false)
    #expect(CryoField(0).int == 0)
    #expect(CryoField(NSNull()).string == nil)
    #expect(CryoField("2").bool == nil)
    let epoch = Date(timeIntervalSince1970: 1)
    #expect(CryoField(1).date(format: .seconds) == epoch)
    #expect(CryoField("1000").date(format: .milliseconds) == epoch)
    #expect(CryoField("1970-01-01T00:00:01Z").date(format: .iso8601) == epoch)
    #expect(CryoField("19700101000001").date(format: .custom("yyyyMMddHHmmss")) == epoch)
    #expect(CryoField("2026-02-31").date(format: .custom("yyyy-MM-dd")) == nil)
}
