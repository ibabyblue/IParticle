import CoreGraphics
import Foundation

/// Configures the SwiftUI-native rise-and-burst particle effect.
public struct IParticleRiseAndBurstConfiguration {
    /// The shape rising from below the canvas.
    public var launchShape: IParticleShape
    /// The primary scattered shape.
    public var burstShape: IParticleShape
    /// The built-in shape used when image resolution fails.
    public var fallbackShape: IParticleShape
    /// Candidate colors whose first value colors both launch and burst particles.
    public var colors: [IParticleColor]
    /// Relative horizontal spawn positions.
    public var spawnXRange: ClosedRange<CGFloat>
    /// Relative vertical burst positions measured from the top.
    public var burstYRange: ClosedRange<CGFloat>
    /// Launch-shape side lengths in points.
    public var launchSizeRange: ClosedRange<CGFloat>
    /// Launch travel durations in seconds.
    public var launchDurationRange: ClosedRange<TimeInterval>
    /// Lateral launch wobble in points.
    public var wobbleAmplitudeRange: ClosedRange<CGFloat>
    /// Number of simulated scattered particles.
    public var burstParticleCountRange: ClosedRange<Int>
    /// Scattered particle side lengths in points.
    public var particleSizeRange: ClosedRange<CGFloat>
    /// Initial scattered speeds in points per second.
    public var burstSpeedRange: ClosedRange<CGFloat>
    /// Downward acceleration in points per second squared.
    public var gravity: CGFloat
    /// Frame-rate-independent velocity drag coefficient.
    public var drag: CGFloat
    /// Scattered particle lifetimes in seconds.
    public var particleLifetimeRange: ClosedRange<TimeInterval>
    /// Number of historical trail samples per particle.
    public var trailSampleCount: Int
    /// Creates an independent SwiftUI rise-and-burst configuration.
    public init(
        launchShape: IParticleShape = .heart,
        burstShape: IParticleShape = .heart,
        fallbackShape: IParticleShape = .circle,
        colors: [IParticleColor] = [.rose],
        spawnXRange: ClosedRange<CGFloat> = 0.15...0.85,
        burstYRange: ClosedRange<CGFloat> = 0.15...0.50,
        launchSizeRange: ClosedRange<CGFloat> = 24...48,
        launchDurationRange: ClosedRange<TimeInterval> = 0.6...0.9,
        wobbleAmplitudeRange: ClosedRange<CGFloat> = 10...18,
        burstParticleCountRange: ClosedRange<Int> = 20...33,
        particleSizeRange: ClosedRange<CGFloat> = 4...10,
        burstSpeedRange: ClosedRange<CGFloat> = 140...300,
        gravity: CGFloat = 240,
        drag: CGFloat = 1.8,
        particleLifetimeRange: ClosedRange<TimeInterval> = 0.8...1.2,
        trailSampleCount: Int = 5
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
        self.drag = drag
        self.particleLifetimeRange = particleLifetimeRange
        self.trailSampleCount = trailSampleCount
    }

    /// Finite and bounded values consumed by the SwiftUI planner.
    var resolved: IParticleResolvedRiseAndBurstConfiguration {
        let defaults = IParticleRiseAndBurstConfiguration()
        return IParticleResolvedRiseAndBurstConfiguration(
            launchShape: launchShape,
            burstShape: burstShape,
            fallbackShape: fallbackShape,
            colors: colors.isEmpty ? defaults.colors : colors,
            spawnXRange: Self.resolve(spawnXRange, default: defaults.spawnXRange, limits: 0...1),
            burstYRange: Self.resolve(burstYRange, default: defaults.burstYRange, limits: 0...1),
            launchSizeRange: Self.resolve(launchSizeRange, default: defaults.launchSizeRange, limits: 1...512),
            launchDurationRange: Self.resolve(launchDurationRange, default: defaults.launchDurationRange, limits: 0.1...30),
            wobbleAmplitudeRange: Self.resolve(wobbleAmplitudeRange, default: defaults.wobbleAmplitudeRange, limits: 1...512),
            burstParticleCountRange: Self.resolve(burstParticleCountRange, limits: 1...200),
            particleSizeRange: Self.resolve(particleSizeRange, default: defaults.particleSizeRange, limits: 1...512),
            burstSpeedRange: Self.resolve(burstSpeedRange, default: defaults.burstSpeedRange, limits: 0...2_000),
            gravity: Self.resolve(gravity, default: defaults.gravity, limits: 0...2_000),
            drag: Self.resolve(drag, default: defaults.drag, limits: 0...2_000),
            particleLifetimeRange: Self.resolve(particleLifetimeRange, default: defaults.particleLifetimeRange, limits: 0.1...30),
            trailSampleCount: min(max(trailSampleCount, 0), 12)
        )
    }

    /// Resolves one finite scalar.
    private static func resolve(_ value: CGFloat, default defaultValue: CGFloat, limits: ClosedRange<CGFloat>) -> CGFloat {
        guard value.isFinite else { return defaultValue }
        return min(max(value, limits.lowerBound), limits.upperBound)
    }

    /// Resolves one finite duration.
    private static func resolve(_ value: TimeInterval, default defaultValue: TimeInterval, limits: ClosedRange<TimeInterval>) -> TimeInterval {
        guard value.isFinite else { return defaultValue }
        return min(max(value, limits.lowerBound), limits.upperBound)
    }

    /// Resolves a finite scalar range.
    private static func resolve(_ range: ClosedRange<CGFloat>, default defaultRange: ClosedRange<CGFloat>, limits: ClosedRange<CGFloat>) -> ClosedRange<CGFloat> {
        guard range.lowerBound.isFinite, range.upperBound.isFinite else { return defaultRange }
        let lower = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upper = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lower...upper
    }

    /// Resolves a finite duration range.
    private static func resolve(_ range: ClosedRange<TimeInterval>, default defaultRange: ClosedRange<TimeInterval>, limits: ClosedRange<TimeInterval>) -> ClosedRange<TimeInterval> {
        guard range.lowerBound.isFinite, range.upperBound.isFinite else { return defaultRange }
        let lower = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upper = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lower...upper
    }

    /// Resolves an inclusive count range.
    private static func resolve(_ range: ClosedRange<Int>, limits: ClosedRange<Int>) -> ClosedRange<Int> {
        let lower = min(max(range.lowerBound, limits.lowerBound), limits.upperBound)
        let upper = min(max(range.upperBound, limits.lowerBound), limits.upperBound)
        return lower...upper
    }
}

/// Renderer-safe SwiftUI configuration values.
struct IParticleResolvedRiseAndBurstConfiguration {
    /// The finite launch shape.
    let launchShape: IParticleShape
    /// The finite burst shape.
    let burstShape: IParticleShape
    /// The built-in fallback for unavailable custom content.
    let fallbackShape: IParticleShape
    /// The nonempty particle palette.
    let colors: [IParticleColor]
    /// The normalized launch horizontal interval.
    let spawnXRange: ClosedRange<CGFloat>
    /// The normalized burst vertical interval.
    let burstYRange: ClosedRange<CGFloat>
    /// The launch side-length interval in points.
    let launchSizeRange: ClosedRange<CGFloat>
    /// The launch-duration interval in seconds.
    let launchDurationRange: ClosedRange<TimeInterval>
    /// The lateral curve amplitude interval in points.
    let wobbleAmplitudeRange: ClosedRange<CGFloat>
    /// The inclusive burst particle-count interval.
    let burstParticleCountRange: ClosedRange<Int>
    /// The particle side-length interval in points.
    let particleSizeRange: ClosedRange<CGFloat>
    /// The initial particle-speed interval in points per second.
    let burstSpeedRange: ClosedRange<CGFloat>
    /// The downward acceleration in points per second squared.
    let gravity: CGFloat
    /// The nonnegative per-second velocity drag coefficient.
    let drag: CGFloat
    /// The particle-lifetime interval in seconds.
    let particleLifetimeRange: ClosedRange<TimeInterval>
    /// The bounded number of trail samples per particle.
    let trailSampleCount: Int
}
