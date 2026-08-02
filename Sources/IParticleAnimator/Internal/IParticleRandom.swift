import CoreGraphics

/// Supplies normalized randomness to the independent SwiftUI planner.
protocol IParticleRandomSource {
    /// Returns a value expected near the unit interval.
    mutating func nextUnitInterval() -> CGFloat
}

/// Uses the Swift standard library random generator.
struct IParticleSystemRandomSource: IParticleRandomSource {
    /// Returns a uniformly distributed unit value.
    mutating func nextUnitInterval() -> CGFloat {
        CGFloat.random(in: 0...1)
    }
}
