import CoreGraphics
import Foundation

/// Configures the UIKit-native continuous atmosphere effect.
public struct IParticleAtmosphereConfiguration {
    /// The source color for breathing edges and bubble boundaries.
    public var glowColor: IParticleColor

    /// Candidate colors used by dots and four-point sparkles.
    public var sparkleColors: [IParticleColor]

    /// The package-owned sparkle-count multiplier in `0...3`.
    public var sparkleDensity: CGFloat

    /// The package-owned bubble-count multiplier in `0...3`.
    public var bubbleDensity: CGFloat

    /// The edge-glow opacity multiplier in `0...2`.
    public var glowIntensity: CGFloat

    /// The duration of one complete edge-glow breathing cycle in seconds.
    public var breathingDuration: TimeInterval

    /// Creates a UIKit atmosphere configuration.
    ///
    /// Non-finite numeric values use their documented defaults. Rendering
    /// clamps density to `0...3`, glow intensity to `0...2`, and breathing
    /// duration to `2...20` seconds. An empty sparkle palette falls back to
    /// white. A density of zero omits that element family.
    ///
    /// - Parameters:
    ///   - glowColor: Edge-glow source color; defaults to `#DC4669`.
    ///   - sparkleColors: Sparkle palette; defaults to white and pale pink.
    ///   - sparkleDensity: Sparkle-count multiplier; defaults to `1`.
    ///   - bubbleDensity: Bubble-count multiplier; defaults to `1`.
    ///   - glowIntensity: Edge-glow opacity multiplier; defaults to `1`.
    ///   - breathingDuration: Full breathing cycle in seconds; defaults to `5`.
    public init(
        glowColor: IParticleColor = .init(
            red: 220 / 255,
            green: 70 / 255,
            blue: 105 / 255
        ),
        sparkleColors: [IParticleColor] = [.white, .palePink],
        sparkleDensity: CGFloat = 1,
        bubbleDensity: CGFloat = 1,
        glowIntensity: CGFloat = 1,
        breathingDuration: TimeInterval = 5
    ) {
        self.glowColor = glowColor
        self.sparkleColors = sparkleColors
        self.sparkleDensity = sparkleDensity
        self.bubbleDensity = bubbleDensity
        self.glowIntensity = glowIntensity
        self.breathingDuration = breathingDuration
    }

    /// Finite and bounded values consumed by UIKit atmosphere rendering.
    var resolved: IParticleResolvedAtmosphereConfiguration {
        let defaults = IParticleAtmosphereConfiguration()
        return IParticleResolvedAtmosphereConfiguration(
            glowColor: glowColor,
            sparkleColors: sparkleColors.isEmpty ? [.white] : sparkleColors,
            sparkleDensity: Self.resolve(
                sparkleDensity,
                default: defaults.sparkleDensity,
                limits: 0...3
            ),
            bubbleDensity: Self.resolve(
                bubbleDensity,
                default: defaults.bubbleDensity,
                limits: 0...3
            ),
            glowIntensity: Self.resolve(
                glowIntensity,
                default: defaults.glowIntensity,
                limits: 0...2
            ),
            breathingDuration: Self.resolve(
                breathingDuration,
                default: defaults.breathingDuration,
                limits: 2...20
            )
        )
    }

    /// Resolves one finite scalar into its supported interval.
    private static func resolve(
        _ value: CGFloat,
        default defaultValue: CGFloat,
        limits: ClosedRange<CGFloat>
    ) -> CGFloat {
        guard value.isFinite else { return defaultValue }
        return min(max(value, limits.lowerBound), limits.upperBound)
    }

    /// Resolves one finite duration into its supported interval.
    private static func resolve(
        _ value: TimeInterval,
        default defaultValue: TimeInterval,
        limits: ClosedRange<TimeInterval>
    ) -> TimeInterval {
        guard value.isFinite else { return defaultValue }
        return min(max(value, limits.lowerBound), limits.upperBound)
    }
}

/// Renderer-safe UIKit atmosphere values.
struct IParticleResolvedAtmosphereConfiguration {
    /// The edge-glow source color.
    let glowColor: IParticleColor
    /// The nonempty sparkle palette.
    let sparkleColors: [IParticleColor]
    /// The bounded sparkle-density multiplier.
    let sparkleDensity: CGFloat
    /// The bounded bubble-density multiplier.
    let bubbleDensity: CGFloat
    /// The bounded glow-intensity multiplier.
    let glowIntensity: CGFloat
    /// The bounded full breathing cycle in seconds.
    let breathingDuration: TimeInterval
}
