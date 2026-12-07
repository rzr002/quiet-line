import Foundation
import Testing
import QuietLineCore
@testable import QuietLine

@MainActor
@Suite struct DesktopTests {
    private func preferences() -> (UserDefaults, String) {
        let name = "quietline-tests-" + UUID().uuidString
        return (UserDefaults(suiteName: name)!, name)
    }

    @Test func combinesGoldSilverAndCryptoWithoutReplacingAnotherCurve() throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("spot:BTCUSDT", forKey: "cryptoSelected")
        let model = AppModel(defaults: defaults)
        let gold = try Instrument.custom("XAU")
        let silver = try Instrument.custom("XAG")
        model.setIncluded(gold, true)
        model.setIncluded(silver, true)
        model.setIncluded(gold, true)
        #expect(model.curves.map(\.selected.id) == ["spot:BTCUSDT", gold.id, silver.id])
        model.selectCurve(silver)
        #expect(model.selectedCurve.selected == silver)
        model.setIncluded(gold, false)
        #expect(model.curves.map(\.selected.id) == ["spot:BTCUSDT", silver.id])
        model.stop()
    }

    @Test func savesTheCombinationAndKeepsEachCurvesAppearanceSeparate() throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        let model = AppModel(defaults: defaults)
        let gold = try Instrument.custom("XAU")
        let silver = try Instrument.custom("XAG")
        model.setIncluded(gold, true)
        model.setIncluded(silver, true)
        model.selectCurve(gold)
        model.selectedCurve.width = 480
        model.selectedCurve.ink = .amber
        model.selectedCurve.textContent = "一川烟草，满城风絮，梅子黄时雨。"
        model.selectCurve(silver)
        model.selectedCurve.width = 240
        model.selectedCurve.ink = .sage
        model.selectedCurve.visible = false
        let restored = AppModel(defaults: defaults)
        #expect(restored.curves.map(\.selected.id) == model.curves.map(\.selected.id))
        restored.selectCurve(gold)
        #expect(restored.selectedCurve.width == 480)
        #expect(restored.selectedCurve.ink == .amber)
        #expect(restored.selectedCurve.textContent.contains("梅子黄时雨"))
        restored.selectCurve(silver)
        #expect(restored.selectedCurve.width == 240)
        #expect(restored.selectedCurve.ink == .sage)
        #expect(!restored.selectedCurve.visible)
        model.stop(); restored.stop()
    }

    @Test func migratesExistingTextAppearanceAndWindowPosition() throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("perpetual:XAUUSDT", forKey: "cryptoSelected")
        defaults.set("梅子黄时雨。", forKey: "textContent")
        defaults.set("text", forKey: "curveMode")
        defaults.set(292.0, forKey: "width")
        defaults.set("{220, 180}", forKey: "overlayOrigin")
        let model = AppModel(defaults: defaults)
        #expect(model.curves.count == 1)
        #expect(model.selectedCurve.selected.id == "perpetual:XAUUSDT")
        #expect(model.selectedCurve.textContent == "梅子黄时雨。")
        #expect(model.selectedCurve.curveMode == .text)
        #expect(model.selectedCurve.width == 292)
        #expect(model.selectedCurve.savedOrigin?.x == 220)
        let silver = try Instrument.custom("XAG")
        model.setIncluded(silver, true)
        model.selectCurve(silver)
        #expect(model.selectedCurve.savedOrigin == nil)
        model.selectedCurve.saveOrigin(.init(x: 330, y: 140))
        model.selectCurve(try Instrument.custom("XAU"))
        #expect(model.selectedCurve.savedOrigin?.x == 220)
        model.stop()
    }

    @Test func emptyCombinationStaysEmptyAndCustomVenuesRemainDistinct() throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        let model = AppModel(defaults: defaults)
        for curve in model.curves { model.setIncluded(curve.selected, false) }
        model.toggleAll()
        #expect(model.curves.isEmpty)
        let restored = AppModel(defaults: defaults)
        #expect(restored.curves.isEmpty)
        try restored.add("BTC", venue: .spot)
        try restored.add("BTC", venue: .perpetual)
        #expect(restored.curves.map(\.selected.id) == ["spot:BTCUSDT", "perpetual:BTCUSDT"])
        model.stop(); restored.stop()
    }

    @Test func oneFailedFeedAndOneHiddenCurveDoNotStopTheOthers() async throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(["perpetual:XAUUSDT", "perpetual:XAGUSDT", "spot:BTCUSDT"], forKey: "desktopCurves")
        let feed = DesktopTestFeed(failing: ["perpetual:XAUUSDT"])
        let model = AppModel(defaults: defaults, feed: feed)
        defer { model.stop() }
        model.start()
        for _ in 0..<100 {
            if model.curves.allSatisfy({ !$0.loading && ($0.series != nil || $0.error != nil) }) { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let gold = model.curves[0], silver = model.curves[1], bitcoin = model.curves[2]
        #expect(gold.error != nil)
        #expect(gold.series == nil)
        #expect(silver.series?.points.first?.price == 30)
        #expect(bitcoin.series?.points.first?.price == 90_000)
        silver.visible = false
        #expect(!silver.visible && bitcoin.visible)
        #expect(bitcoin.series != nil)
        model.toggleAll()
        #expect(model.curves.allSatisfy { !$0.visible })
        model.toggleAll()
        #expect(model.curves.allSatisfy { $0.visible })
    }

    @Test func removingACurveDiscardsItsLateResponse() async throws {
        let (defaults, name) = preferences()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(["perpetual:XAUUSDT", "perpetual:XAGUSDT"], forKey: "desktopCurves")
        let feed = DesktopTestFeed(holding: ["perpetual:XAUUSDT"])
        let model = AppModel(defaults: defaults, feed: feed)
        defer { model.stop() }
        model.start()
        for _ in 0..<100 {
            if await feed.waiting("perpetual:XAUUSDT"), model.curves[1].series != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        let gold = model.curves[0]
        #expect(await feed.waiting(gold.selected.id))
        model.setIncluded(gold.selected, false)
        await feed.release(gold.selected.id)
        try await Task.sleep(for: .milliseconds(30))
        #expect(gold.series == nil)
        #expect(!gold.loading)
        #expect(model.curves.count == 1)
        #expect(model.curves[0].selected.symbol == "XAGUSDT")
        #expect(model.curves[0].series != nil)
    }
}

private actor DesktopTestFeed: MarketFeed {
    let failing: Set<String>
    let holding: Set<String>
    private var pending: [String: CheckedContinuation<Void, Never>] = [:]
    init(failing: Set<String> = [], holding: Set<String> = []) { self.failing = failing; self.holding = holding }
    func waiting(_ id: String) -> Bool { pending[id] != nil }
    func release(_ id: String) { pending.removeValue(forKey: id)?.resume() }
    func fetch(_ instrument: Instrument, range: HistoryRange) async throws -> PriceSeries {
        if failing.contains(instrument.id) { throw FeedError.invalidResponse }
        if holding.contains(instrument.id) {
            await withCheckedContinuation { pending[instrument.id] = $0 }
        }
        let base = price(instrument)
        return PriceSeries(points: [Observation(time: Date().addingTimeInterval(-60), price: base),
                                    Observation(time: Date(), price: base + 1)], source: instrument.id)
    }
    func latest(_ instrument: Instrument) async throws -> Observation { Observation(time: Date(), price: price(instrument) + 2) }
    private func price(_ instrument: Instrument) -> Double {
        instrument.symbol == "XAGUSDT" ? 30 : (instrument.symbol == "XAUUSDT" ? 3_000 : 90_000)
    }
}
