import Testing
@testable import QuietLineCore

@Test func nasdaqInputSelectsActualBinancePerpetualInsteadOfStockOrSpot() throws {
    let qqq = try Instrument.custom("QQQ")
    #expect(qqq.symbol == "QQQUSDT")
    #expect(qqq.venue == .perpetual)
    #expect(Instrument.presets.contains { $0.symbol == "QQQUSDT" && $0.venue == .perpetual })
}

@Test func stockPerpetualsAndCryptoSpotStayDistinct() throws {
    #expect(try Instrument.custom("NVDAUSDT").venue == .perpetual)
    #expect(try Instrument.custom("BTC").venue == .spot)
}

@Test(arguments: [("XAU", "黄金"), ("XAG", "白银")])
func preciousMetalsResolveToTheirOwnBinancePerpetual(_ code: String, _ name: String) throws {
    let metal = try Instrument.custom(code)
    #expect(metal.symbol == code + "USDT")
    #expect(metal.venue == .perpetual)
    #expect(metal.name.contains(name))
    #expect(Instrument.presets.contains(metal))
    #expect(try Instrument.custom(code + "/USDT", venue: .perpetual) == metal)
}
