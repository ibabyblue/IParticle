import CoreGraphics
import Foundation

/// The package-owned values used to configure one UIKit launch and emitter.
struct IParticleEmitterRecipe {
    /// The initial launch center in canvas coordinates.
    let launchPoint: CGPoint
    /// The burst center in canvas coordinates.
    let burstPoint: CGPoint
    /// The launch shape side length in points.
    let launchSize: CGFloat
    /// The launch travel duration in seconds.
    let launchDuration: TimeInterval
    /// The launch path's lateral amplitude in points.
    let wobbleAmplitude: CGFloat
    /// The approximate emitter particle count.
    let particleCount: Int
    /// The representative cell size in points.
    let particleSize: CGFloat
    /// The representative cell speed in points per second.
    let burstSpeed: CGFloat
    /// The representative cell lifetime in seconds.
    let particleLifetime: TimeInterval
    /// The downward acceleration in points per second squared.
    let gravity: CGFloat
    /// The resolved UIKit configuration used for shapes and ranges.
    let configuration: IParticleResolvedRiseAndBurstConfiguration

    /// Creates a recipe using system randomness.
    ///
    /// - Parameters:
    ///   - configuration: Finite UIKit effect values.
    ///   - canvasSize: The current positive view size.
    /// - Returns: A renderer-ready recipe.
    static func make(
        configuration: IParticleResolvedRiseAndBurstConfiguration,
        canvasSize: CGSize
    ) -> IParticleEmitterRecipe {
        var random = IParticleSystemRandomSource()
        return make(
            configuration: configuration,
            canvasSize: canvasSize,
            random: &random
        )
    }

    /// Creates a recipe using an injected normalized source.
    ///
    /// - Parameters:
    ///   - configuration: Finite UIKit effect values.
    ///   - canvasSize: The current positive view size.
    ///   - random: The source used for every selected value.
    /// - Returns: A renderer-ready recipe.
    static func make<Random: IParticleRandomSource>(
        configuration: IParticleResolvedRiseAndBurstConfiguration,
        canvasSize: CGSize,
        random: inout Random
    ) -> IParticleEmitterRecipe {
        let launchX = sample(configuration.spawnXRange, random: &random)
            * canvasSize.width
        let burstY = sample(configuration.burstYRange, random: &random)
            * canvasSize.height
        let launchSize = sample(configuration.launchSizeRange, random: &random)
        let launchDuration = sample(
            configuration.launchDurationRange,
            random: &random
        )
        let wobbleAmplitude = sample(
            configuration.wobbleAmplitudeRange,
            random: &random
        )
        let particleCount = sample(
            configuration.burstParticleCountRange,
            random: &random
        )
        let particleSize = sample(
            configuration.particleSizeRange,
            random: &random
        )
        let burstSpeed = sample(
            configuration.burstSpeedRange,
            random: &random
        )
        let particleLifetime = sample(
            configuration.particleLifetimeRange,
            random: &random
        )
        return IParticleEmitterRecipe(
            launchPoint: CGPoint(
                x: launchX,
                y: canvasSize.height + launchSize / 2
            ),
            burstPoint: CGPoint(x: launchX, y: burstY),
            launchSize: launchSize,
            launchDuration: launchDuration,
            wobbleAmplitude: wobbleAmplitude,
            particleCount: particleCount,
            particleSize: particleSize,
            burstSpeed: burstSpeed,
            particleLifetime: particleLifetime,
            gravity: configuration.gravity,
            configuration: configuration
        )
    }

    /// Samples a floating-point range.
    private static func sample<Random: IParticleRandomSource>(
        _ range: ClosedRange<CGFloat>,
        random: inout Random
    ) -> CGFloat {
        let unit = min(max(random.nextUnitInterval(), 0), 1)
        return range.lowerBound + (range.upperBound - range.lowerBound) * unit
    }

    /// Samples a duration range.
    private static func sample<Random: IParticleRandomSource>(
        _ range: ClosedRange<TimeInterval>,
        random: inout Random
    ) -> TimeInterval {
        let unit = TimeInterval(min(max(random.nextUnitInterval(), 0), 1))
        return range.lowerBound + (range.upperBound - range.lowerBound) * unit
    }

    /// Samples an inclusive integer range.
    private static func sample<Random: IParticleRandomSource>(
        _ range: ClosedRange<Int>,
        random: inout Random
    ) -> Int {
        guard range.lowerBound != range.upperBound else {
            return range.lowerBound
        }
        let count = range.upperBound - range.lowerBound + 1
        let unit = min(max(random.nextUnitInterval(), 0), 1)
        let offset = min(Int(floor(unit * CGFloat(count))), count - 1)
        return range.lowerBound + offset
    }
}
