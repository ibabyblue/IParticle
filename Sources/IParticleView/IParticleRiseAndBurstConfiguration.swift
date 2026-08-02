import CoreGraphics
import Foundation

/// Configures the UIKit rise-and-burst particle effect.
public struct IParticleRiseAndBurstConfiguration {
    /// The shape that rises from the bottom.
    public var launchShape: IParticleShape

    /// The primary shape emitted at the burst point.
    public var burstShape: IParticleShape

    /// The built-in shape used when visual content cannot be resolved.
    public var fallbackShape: IParticleShape

    /// The color palette sampled by emitter cells.
    public var colors: [IParticleColor]

    /// The horizontal spawn interval relative to canvas width.
    public var spawnXRange: ClosedRange<CGFloat>

    /// The burst interval relative to canvas height, measured from the top.
    public var burstYRange: ClosedRange<CGFloat>

    /// The launch-shape side length range in points.
    public var launchSizeRange: ClosedRange<CGFloat>

    /// The launch travel duration range in seconds.
    public var launchDurationRange: ClosedRange<TimeInterval>

    /// The lateral launch wobble-amplitude range in points.
    public var wobbleAmplitudeRange: ClosedRange<CGFloat>

    /// The approximate number of particles emitted by one burst.
    public var burstParticleCountRange: ClosedRange<Int>

    /// The particle side-length range in points.
    public var particleSizeRange: ClosedRange<CGFloat>

    /// The initial radial speed range in points per second.
    public var burstSpeedRange: ClosedRange<CGFloat>

    /// The downward emitter acceleration in points per second squared.
    public var gravity: CGFloat

    /// The burst-particle lifetime range in seconds.
    public var particleLifetimeRange: ClosedRange<TimeInterval>

    /// Creates a UIKit rise-and-burst configuration.
    public init(
        launchShape: IParticleShape = .heart,
        burstShape: IParticleShape = .heart,
        fallbackShape: IParticleShape = .circle,
        colors: [IParticleColor] = [.rose, .pink, .purple],
        spawnXRange: ClosedRange<CGFloat> = 0.15...0.85,
        burstYRange: ClosedRange<CGFloat> = 0.15...0.50,
        launchSizeRange: ClosedRange<CGFloat> = 24...48,
        launchDurationRange: ClosedRange<TimeInterval> = 0.6...0.9,
        wobbleAmplitudeRange: ClosedRange<CGFloat> = 40...72,
        burstParticleCountRange: ClosedRange<Int> = 20...33,
        particleSizeRange: ClosedRange<CGFloat> = 4...10,
        burstSpeedRange: ClosedRange<CGFloat> = 140...300,
        gravity: CGFloat = 240,
        particleLifetimeRange: ClosedRange<TimeInterval> = 0.8...1.2
    ) {
        self.launchShape = launchShape
        self.burstShape = burstShape
        self.fallbackShape = fallbackShape
        self.colors = colors
        self.spawnXRange = spawnXRange
        self.burstYRange = burstYRange
        self.launchSizeRange = launchSizeRange
        self.launchDurationRange = launchDurationRange
        self.wobbleAmplitudeRange = wobbleAmplitudeRange
        self.burstParticleCountRange = burstParticleCountRange
        self.particleSizeRange = particleSizeRange
        self.burstSpeedRange = burstSpeedRange
        self.gravity = gravity
        self.particleLifetimeRange = particleLifetimeRange
    }

    /// The finite and bounded values consumed by UIKit rendering.
    var resolved: IParticleResolvedRiseAndBurstConfiguration {
        let defaults = IParticleRiseAndBurstConfiguration()
        return IParticleResolvedRiseAndBurstConfiguration(
            launchShape: launchShape,
            burstShape: burstShape,
            fallbackShape: fallbackShape,
            colors: colors.isEmpty ? defaults.colors : colors,
            spawnXRange: Self.resolve(
                spawnXRange,
                default: defaults.spawnXRange,
                limits: 0...1
            ),
            burstYRange: Self.resolve(
                burstYRange,
                default: defaults.burstYRange,
                limits: 0...1
            ),
            launchSizeRange: Self.resolve(
                launchSizeRange,
                default: defaults.launchSizeRange,
                limits: 1...512
            ),
            launchDurationRange: Self.resolve(
                launchDurationRange,
                default: defaults.launchDurationRange,
                limits: 0.1...30
            ),
            wobbleAmplitudeRange: Self.resolve(
                wobbleAmplitudeRange,
                default: defaults.wobbleAmplitudeRange,
                limits: 1...512
            ),
            burstParticleCountRange: Self.resolve(
                burstParticleCountRange,
                limits: 1...200
            ),
            particleSizeRange: Self.resolve(
                particleSizeRange,
                default: defaults.particleSizeRange,
                limits: 1...512
            ),
            burstSpeedRange: Self.resolve(
                burstSpeedRange,
                default: defaults.burstSpeedRange,
                limits: 0...2_000
            ),
            gravity: gravity.isFinite
                ? min(max(gravity, 0), 2_000)
                : defaults.gravity,
            particleLifetimeRange: Self.resolve(
                particleLifetimeRange,
                default: defaults.particleLifetimeRange,
                limits: 0.1...30
            )
        )
    }

    /// Resolves a floating-point range against finite limits.
    private static func resolve(
        _ range: ClosedRange<CGFloat>,
        default defaultRange: ClosedRange<CGFloat>,
        limits: ClosedRange<CGFloat>
    ) -> ClosedRange<CGFloat> {
        guard range.lowerBound.isFinite, range.upperBound.isFinite else {
            return defaultRange
        }
        let lowerBound = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upperBound = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lowerBound...upperBound
    }

    /// Resolves a duration range against finite limits.
    private static func resolve(
        _ range: ClosedRange<TimeInterval>,
        default defaultRange: ClosedRange<TimeInterval>,
        limits: ClosedRange<TimeInterval>
    ) -> ClosedRange<TimeInterval> {
        guard range.lowerBound.isFinite, range.upperBound.isFinite else {
            return defaultRange
        }
        let lowerBound = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upperBound = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lowerBound...upperBound
    }

    /// Resolves an integer count range against supported limits.
    private static func resolve(
        _ range: ClosedRange<Int>,
        limits: ClosedRange<Int>
    ) -> ClosedRange<Int> {
        let lowerBound = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upperBound = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lowerBound...upperBound
    }
}

/// The renderer-safe UIKit rise-and-burst values.
struct IParticleResolvedRiseAndBurstConfiguration {
    /// The rising shape.
    let launchShape: IParticleShape
    /// The primary burst shape.
    let burstShape: IParticleShape
    /// The visual fallback.
    let fallbackShape: IParticleShape
    /// The nonempty color palette.
    let colors: [IParticleColor]
    /// The normalized horizontal spawn range.
    let spawnXRange: ClosedRange<CGFloat>
    /// The normalized vertical burst range.
    let burstYRange: ClosedRange<CGFloat>
    /// The launch size range in points.
    let launchSizeRange: ClosedRange<CGFloat>
    /// The launch duration range in seconds.
    let launchDurationRange: ClosedRange<TimeInterval>
    /// The launch wobble range in points.
    let wobbleAmplitudeRange: ClosedRange<CGFloat>
    /// The approximate emitted count range.
    let burstParticleCountRange: ClosedRange<Int>
    /// The emitter particle-size range.
    let particleSizeRange: ClosedRange<CGFloat>
    /// The emitter velocity range.
    let burstSpeedRange: ClosedRange<CGFloat>
    /// The downward acceleration.
    let gravity: CGFloat
    /// The emitter lifetime range.
    let particleLifetimeRange: ClosedRange<TimeInterval>
}
