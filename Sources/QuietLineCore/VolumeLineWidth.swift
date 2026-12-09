import Foundation

public enum VolumeLineWidth {
    public static func widths(volumes: [Double?], base: Double, strength: Double, enabled: Bool) -> [Double] {
        let baseline = base.isFinite && base > 0 ? base : 1.3
        let amount = strength.isFinite ? min(1, max(0, strength)) : 0
        let positive = volumes.compactMap { $0 }.filter { $0.isFinite && $0 > 0 }.sorted()
        guard enabled, amount > 0, !positive.isEmpty else { return volumes.map { _ in baseline } }
        let middle = positive.count / 2
        let typical = positive.count.isMultiple(of: 2) ? positive[middle - 1] / 2 + positive[middle] / 2 : positive[middle]
        return volumes.map { volume in
            guard let volume, volume.isFinite, volume >= 0 else { return baseline }
            // A median reference and a capped log scale keep isolated block trades
            // from flattening the contrast across the rest of the visible window.
            let factor = volume == 0 ? 0.5 : min(3.5, max(0.5, 1 + 0.4 * (log2(volume) - log2(typical))))
            return baseline * (1 + amount * (factor - 1))
        }
    }
}
