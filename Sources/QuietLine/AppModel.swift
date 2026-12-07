import AppKit
import Combine
import QuietLineCore

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var selectedCurve: CurveModel
    @Published private(set) var instruments: [Instrument]
    @Published private(set) var curves: [CurveModel]
    var onVisualChange: (() -> Void)?
    private let defaults: UserDefaults
    private let feed: any MarketFeed
    private var cache: [String: CurveModel]
    private var subscriptions: [String: AnyCancellable] = [:]
    private var started = false

    init(defaults: UserDefaults = .standard, feed: any MarketFeed = FeedClient()) {
        self.defaults = defaults
        self.feed = feed
        let custom = defaults.data(forKey: "cryptoInstruments")
            .flatMap { try? JSONDecoder().decode([Instrument].self, from: $0) } ?? []
        let options = Instrument.presets + custom.filter { item in !Instrument.presets.contains(where: { $0.id == item.id }) }
        instruments = options
        let focusID = defaults.string(forKey: "desktopSelected") ?? defaults.string(forKey: "cryptoSelected")
        let focused = options.first(where: { $0.id == focusID }) ?? options[0]
        let stored = defaults.stringArray(forKey: "desktopCurves")
        var seen: Set<String> = []
        let active = (stored ?? [focused.id]).compactMap { id -> Instrument? in
            guard seen.insert(id).inserted else { return nil }
            return options.first { $0.id == id }
        }
        if stored == nil, let origin = defaults.string(forKey: "overlayOrigin") {
            defaults.set(origin, forKey: "curve.\(focused.id).overlayOrigin")
        }
        var models: [String: CurveModel] = [:]
        curves = active.map { instrument in
            let model = CurveModel(instrument: instrument, defaults: defaults, feed: feed)
            models[instrument.id] = model
            return model
        }
        let current = models[focused.id] ?? CurveModel(instrument: focused, defaults: defaults, feed: feed)
        selectedCurve = current
        models[focused.id] = current
        cache = models
        for curve in models.values { observe(curve) }
        saveCombination()
    }

    var hasVisibleCurves: Bool { curves.contains { $0.visible } }
    func isIncluded(_ instrument: Instrument) -> Bool { curves.contains { $0.selected.id == instrument.id } }
    private func observe(_ curve: CurveModel) {
        subscriptions[curve.selected.id] = curve.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }
        curve.onVisualChange = { [weak self] in self?.onVisualChange?() }
    }
    private func model(for instrument: Instrument) -> CurveModel {
        if let existing = cache[instrument.id] { return existing }
        let curve = CurveModel(instrument: instrument, defaults: defaults, feed: feed)
        cache[instrument.id] = curve
        observe(curve)
        return curve
    }
    func selectCurve(_ instrument: Instrument) {
        if !isIncluded(selectedCurve.selected) { selectedCurve.stop() }
        selectedCurve = model(for: instrument)
        defaults.set(instrument.id, forKey: "desktopSelected")
        if started && !isIncluded(instrument) && selectedCurve.series == nil { selectedCurve.refresh() }
    }
    func setIncluded(_ instrument: Instrument, _ included: Bool) {
        if included {
            guard !isIncluded(instrument) else { return }
            let curve = model(for: instrument)
            curves.append(curve)
            curve.visible = true
            if started { curve.start() }
        } else {
            guard let index = curves.firstIndex(where: { $0.selected.id == instrument.id }) else { return }
            let curve = curves.remove(at: index)
            curve.stop()
        }
        saveCombination()
        onVisualChange?()
    }
    func toggleSelectedVisibility() {
        if isIncluded(selectedCurve.selected) { selectedCurve.visible.toggle() }
        else { setIncluded(selectedCurve.selected, true) }
    }
    func toggleAll() {
        let show = !hasVisibleCurves
        for curve in curves { curve.visible = show }
    }
    func add(_ input: String, venue: Venue? = nil) throws {
        let instrument = try Instrument.custom(input, venue: venue)
        let existing = instruments.first { $0.id == instrument.id }
        if existing == nil {
            instruments.append(instrument)
            let custom = instruments.filter { item in !Instrument.presets.contains(where: { $0.id == item.id }) }
            defaults.set(try JSONEncoder().encode(custom), forKey: "cryptoInstruments")
        }
        let item = existing ?? instrument
        setIncluded(item, true)
        selectCurve(item)
    }
    func start() {
        guard !started else { return }
        started = true
        for curve in curves { curve.start() }
    }
    func stop() {
        started = false
        for curve in cache.values { curve.stop() }
    }
    private func saveCombination() { defaults.set(curves.map(\.selected.id), forKey: "desktopCurves") }
}
