import Foundation
import Testing
@testable import QuietLineCore

@Test func decodesKlineVolumeForTheSamePriceBucket() throws {
    let data = Data(#"[[60000,"99","102","98","101","12.5",119999,"1250",10],[120000,"101","104","100","103","25",179999,"2550",20]]"#.utf8)
    let series = try SeriesDecoder.binance(data)
    #expect(series.points.map(\.volume) == [12.5, 25])
    #expect(series.points.map(\.price) == [101, 103])
    #expect(series.points.first?.time == Date(timeIntervalSince1970: 60))
    let trade = try SeriesDecoder.binanceTrade(Data(#"[{"p":"104","q":"9999","T":145000}]"#.utf8))
    #expect(trade.volume == nil) // One aggregate trade cannot represent a whole candle.
}

@Test func latestPriceKeepsKnownBucketVolumeWithoutCountingTheSameTradeTwice() {
    let initial = PriceSeries(points: [.init(time: Date(timeIntervalSince1970: 60), price: 100, volume: 10),
                                       .init(time: Date(timeIntervalSince1970: 120), price: 101, volume: 20)], source: "test")
    let tick = Observation(time: Date(timeIntervalSince1970: 145), price: 102)
    let updated = initial.applying(tick, bucketSeconds: 60, limit: 60).applying(tick, bucketSeconds: 60, limit: 60)
    #expect(updated.points.last?.volume == 20)
    let next = updated.applying(.init(time: Date(timeIntervalSince1970: 185), price: 103), bucketSeconds: 60, limit: 60)
    #expect(next.points.last?.volume == nil)
    #expect(next.points.dropLast().last?.volume == 20)
}

@Test func overlappingCandleSnapshotsReplaceTotalsAndFinishClosedBuckets() {
    let old = PriceSeries(points: [.init(time: Date(timeIntervalSince1970: 85), price: 100, volume: 8),
                                   .init(time: Date(timeIntervalSince1970: 145), price: 101, volume: 10)], source: "test")
    let snapshot = PriceSeries(points: [.init(time: Date(timeIntervalSince1970: 60), price: 102, volume: 12),
                                        .init(time: Date(timeIntervalSince1970: 120), price: 103, volume: 15),
                                        .init(time: Date(timeIntervalSince1970: 180), price: 104, volume: 2)], source: "new")
    let merged = old.merging(snapshot, bucketSeconds: 60, limit: 60)
    let repeated = merged.merging(snapshot, bucketSeconds: 60, limit: 60)
    #expect(merged.points.map(\.volume) == [12, 15, 2])
    #expect(merged.points.map(\.price) == [102, 103, 104])
    #expect(repeated.points == merged.points)
    #expect(merged.source == "test")
}

@Test func aVolumeSnapshotCannotRewindTheCurrentLivePrice() {
    let old = PriceSeries(points: [.init(time: Date(timeIntervalSince1970: 60), price: 100, volume: 12),
                                   .init(time: Date(timeIntervalSince1970: 145), price: 104, volume: 15)], source: "test")
    let snapshot = PriceSeries(points: [.init(time: Date(timeIntervalSince1970: 60), price: 100, volume: 12),
                                        .init(time: Date(timeIntervalSince1970: 120), price: 103, volume: 20)], source: "new")
    let updated = old.merging(snapshot, bucketSeconds: 60, limit: 60)
    #expect(updated.points.last?.price == 104)
    #expect(updated.points.last?.time == Date(timeIntervalSince1970: 145))
    #expect(updated.points.last?.volume == 20)
    #expect(updated.applying(.init(time: Date(timeIntervalSince1970: 140), price: 99), bucketSeconds: 60, limit: 60).points == updated.points)
}

@Test func volumeWidthsAreRelativeMonotonicAndBoundedDespiteAnOutlier() {
    let volumes: [Double?] = [0, 5, 10, 10, 10, 10, 40, 1_000_000, nil]
    let widths = VolumeLineWidth.widths(volumes: volumes, base: 2, strength: 1, enabled: true)
    #expect(widths[0] < widths[1] && widths[1] < widths[2])
    #expect(widths[2] == 2)
    #expect(widths[6] > widths[2] && widths[7] >= widths[6])
    #expect(widths.allSatisfy { $0 >= 1 && $0 <= 7 })
    #expect(widths[8] == 2)
    #expect(VolumeLineWidth.widths(volumes: [nil, .nan, -.infinity, -10, 0, 0], base: 2, strength: 1, enabled: true).allSatisfy { $0.isFinite && $0 > 0 })
}

@Test func turningOffVolumeWidthsOrStrengthKeepsTheOriginalLineWidth() {
    let volumes: [Double?] = [0, 10, 100, nil]
    #expect(VolumeLineWidth.widths(volumes: volumes, base: 1.3, strength: 1, enabled: false) == Array(repeating: 1.3, count: 4))
    #expect(VolumeLineWidth.widths(volumes: volumes, base: 1.3, strength: 0, enabled: true) == Array(repeating: 1.3, count: 4))
}
