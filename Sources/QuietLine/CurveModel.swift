import AppKit
import Combine
import QuietLineCore

enum Ink: Int, CaseIterable {
    case graphite, chalk, sage, amber
    var name: String { switch self { case .graphite: "石墨"; case .chalk: "白色"; case .sage: "苔绿"; case .amber: "琥珀" } }
    var color: NSColor {
        switch self {
        case .graphite: NSColor(calibratedWhite: 0.34, alpha: 1)
        case .chalk: .white
        case .sage: NSColor(calibratedRed: 0.35, green: 0.49, blue: 0.43, alpha: 1)
        case .amber: NSColor(calibratedRed: 0.70, green: 0.48, blue: 0.24, alpha: 1)
        }
    }
}

@MainActor
final class CurveModel: ObservableObject {
    let selected: Instrument
    @Published private(set) var series: PriceSeries? { didSet { onVisualChange?() } }
    @Published private(set) var loading = false
    @Published private(set) var error: String?
    @Published private(set) var fetchedAt: Date? { didSet { onVisualChange?() } }
    @Published var range: HistoryRange = .hour { didSet { if ready { defaults.set(range.rawValue, forKey: key("range")); resetFeed() } } }
    @Published var visible = true {
        didSet {
            updatePreferences()
            if running && visible { refresh() }
            if !visible { cancelRequest() }
        }
    }
    @Published var width: Double = 360 { didSet { updatePreferences() } }
    @Published var height: Double = 100 { didSet { updatePreferences() } }
    @Published var opacity: Double = 0.72 { didSet { updatePreferences() } }
    @Published var thickness: Double = 1.3 { didSet { updatePreferences() } }
    @Published var ink: Ink = .graphite { didSet { updatePreferences() } }
    @Published var curveMode: CurveMode = .line {
        didSet {
            updatePreferences()
            if ready && running && volumeWidthEnabled { cancelRequest(); load(history: true) }
        }
    }
    @Published var volumeWidthEnabled = false {
        didSet {
            updatePreferences()
            if ready && running { cancelRequest(); load(history: true) }
        }
    }
    @Published var volumeStrength = 0.65 { didSet { updatePreferences() } }
    @Published var textContent = "行到水穷处，坐看云起时。 " {
        didSet {
            guard ready else { return }
            defaults.set(textContent, forKey: key("textContent"))
            onVisualChange?()
        }
    }
    @Published var textSpeed: Double = 18 { didSet { updatePreferences() } }
    @Published var textFontSize: Double = 14 { didSet { updatePreferences() } }
    var onVisualChange: (() -> Void)?
    private var fetchTask: Task<Void, Never>?
    private var timer: Task<Void, Never>?
    private var requestID = UUID()
    private var failedAt: Date?
    private let defaults: UserDefaults
    private let feed: any MarketFeed
    private var ready = false
    private var running = false
    private func key(_ name: String) -> String { "curve.\(selected.id).\(name)" }

    init(instrument: Instrument, defaults: UserDefaults, feed: any MarketFeed = FeedClient()) {
        selected = instrument
        self.defaults = defaults
        self.feed = feed
        // Existing single-curve preferences seed each newly added instrument.
        func value(_ name: String) -> Any? {
            defaults.object(forKey: "curve.\(instrument.id).\(name)") ?? defaults.object(forKey: name)
        }
        func number(_ name: String, fallback: Double, limits: ClosedRange<Double>) -> Double {
            let v = (value(name) as? NSNumber)?.doubleValue ?? fallback
            return v.isFinite ? min(limits.upperBound, max(limits.lowerBound, v)) : fallback
        }
        range = HistoryRange(rawValue: (value("range") as? NSNumber)?.intValue ?? 60) ?? .hour
        width = number("width", fallback: 360, limits: 160...720)
        height = number("height", fallback: 100, limits: 36...180)
        opacity = number("opacity", fallback: 0.72, limits: 0.15...1)
        thickness = number("thickness", fallback: 1.3, limits: 0.6...3)
        ink = Ink(rawValue: (value("ink") as? NSNumber)?.intValue ?? 0) ?? .graphite
        curveMode = CurveMode(rawValue: value("curveMode") as? String ?? "line") ?? .line
        textContent = value("textContent") as? String ?? textContent
        textSpeed = number("textSpeed", fallback: 18, limits: 0...100)
        textFontSize = number("textFontSize", fallback: 14, limits: 9...24)
        volumeWidthEnabled = value("volumeWidthEnabled") as? Bool ?? false
        volumeStrength = number("volumeStrength", fallback: 0.65, limits: 0...1)
        visible = defaults.object(forKey: "curve.\(instrument.id).visible") as? Bool ?? true
        ready = true
    }

    var savedOrigin: NSPoint? {
        defaults.string(forKey: key("overlayOrigin")).map(NSPointFromString)
    }
    func saveOrigin(_ point: NSPoint) {
        defaults.set(NSStringFromPoint(point), forKey: key("overlayOrigin"))
    }
    func start() {
        guard !running else { return }
        running = true
        if visible { refresh() }
        timer = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(2)) } catch { break }
                guard let self else { break }
                if self.visible && (self.failedAt.map { Date().timeIntervalSince($0) >= 10 } ?? true) {
                    self.load(history: self.series == nil)
                }
            }
        }
    }
    func stop() {
        running = false
        timer?.cancel(); timer = nil
        cancelRequest()
    }
    private func cancelRequest() {
        fetchTask?.cancel(); fetchTask = nil
        requestID = UUID()
        loading = false
    }
    private func resetFeed() {
        cancelRequest()
        series = nil; fetchedAt = nil; error = nil; failedAt = nil
        if running { load(history: true) }
    }
    func refresh() { load(history: true) }

    private func load(history: Bool) {
        guard fetchTask == nil else { return }
        let instrument = selected
        let selectedRange = range
        let needsVolume = volumeWidthEnabled && curveMode == .line
        let token = UUID()
        requestID = token
        loading = true
        fetchTask = Task { [weak self, feed] in
            do {
                let updated: PriceSeries
                if history {
                    updated = try await feed.fetch(instrument, range: selectedRange)
                } else {
                    let snapshot = needsVolume ? try await feed.recent(instrument, range: selectedRange) : nil
                    let tick = try await feed.latest(instrument)
                    guard let self, self.requestID == token, let current = self.series else { return }
                    let withVolume = snapshot.map { current.merging($0, bucketSeconds: selectedRange.bucketSeconds, limit: selectedRange.limit) } ?? current
                    updated = withVolume.applying(tick, bucketSeconds: selectedRange.bucketSeconds, limit: selectedRange.limit)
                }
                guard let self, !Task.isCancelled, self.requestID == token else { return }
                self.series = updated
                self.fetchedAt = Date()
                self.error = nil
                self.failedAt = nil
            } catch {
                guard let self, !Task.isCancelled, self.requestID == token else { return }
                self.series = nil
                self.error = error.localizedDescription
                self.failedAt = Date()
            }
            guard let self, self.requestID == token else { return }
            self.loading = false
            self.fetchTask = nil
        }
    }
    private func updatePreferences() {
        guard ready else { return }
        defaults.set(width, forKey: key("width")); defaults.set(height, forKey: key("height"))
        defaults.set(opacity, forKey: key("opacity")); defaults.set(thickness, forKey: key("thickness"))
        defaults.set(ink.rawValue, forKey: key("ink"))
        defaults.set(curveMode.rawValue, forKey: key("curveMode"))
        defaults.set(textSpeed, forKey: key("textSpeed")); defaults.set(textFontSize, forKey: key("textFontSize"))
        defaults.set(visible, forKey: key("visible"))
        defaults.set(volumeWidthEnabled, forKey: key("volumeWidthEnabled"))
        defaults.set(volumeStrength, forKey: key("volumeStrength"))
        onVisualChange?()
    }
}
