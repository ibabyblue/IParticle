import CoreGraphics

/// Supplies a stable SplitMix64 sequence for one UIKit atmosphere scene.
struct IParticleSeededRandomSource: IParticleRandomSource {
    /// The evolving SplitMix64 state.
    private var state: UInt64

    /// Creates a stable random source from one scene seed.
    ///
    /// - Parameter seed: The seed whose sequence must survive layout rebuilds.
    init(seed: UInt64) {
        state = seed
    }

    /// Returns the next finite normalized value in `0...1`.
    mutating func nextUnitInterval() -> CGFloat {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        value ^= value >> 31
        return CGFloat(Double(value) / Double(UInt64.max))
    }
}
