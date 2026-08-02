import CoreGraphics

/// Supplies normalized random values to UIKit recipe generation.
protocol IParticleRandomSource {
    /// Returns the next value in `0...1`.
    mutating func nextUnitInterval() -> CGFloat
}

/// Adapts the standard system generator to particle recipes.
struct IParticleSystemRandomSource: IParticleRandomSource {
    /// The standard random generator.
    private var generator = SystemRandomNumberGenerator()

    /// Returns one normalized system-random value.
    mutating func nextUnitInterval() -> CGFloat {
        CGFloat.random(in: 0...1, using: &generator)
    }
}
