import CoreGraphics
import Foundation

/// Immutable values for one independently simulated SwiftUI particle.
struct IParticleParticlePlan {
    let origin: CGPoint
    let velocity: CGVector
    let gravity: CGFloat
    let drag: CGFloat
    let lifetime: TimeInterval
    let size: CGFloat
    let rotation: CGFloat
    let angularVelocity: CGFloat
    let color: IParticleColor
    let shape: IParticleShape

    /// Creates a focused fixture for deterministic simulation tests.
    static func fixture(
        origin: CGPoint,
        velocity: CGVector,
        gravity: CGFloat,
        drag: CGFloat,
        lifetime: TimeInterval
    ) -> IParticleParticlePlan {
        IParticleParticlePlan(
            origin: origin,
            velocity: velocity,
            gravity: gravity,
            drag: drag,
            lifetime: lifetime,
            size: 8,
            rotation: 0,
            angularVelocity: 1,
            color: .rose,
            shape: .heart
        )
    }
}

/// Immutable values for one SwiftUI rise, burst, and fade sequence.
struct IParticleRiseAndBurstPlan: Identifiable {
    let id = UUID()
    let startDate: Date
    let launchPoint: CGPoint
    let burstPoint: CGPoint
    let launchSize: CGFloat
    let launchDuration: TimeInterval
    let wobbleAmplitude: CGFloat
    let wobblePhase: CGFloat
    let launchShape: IParticleShape
    let launchColor: IParticleColor
    let fallbackShape: IParticleShape
    let particles: [IParticleParticlePlan]
    let trailSampleCount: Int

    /// The time after which this plan can no longer draw anything.
    var totalDuration: TimeInterval {
        launchDuration + (particles.map(\.lifetime).max() ?? 0) + 0.2
    }

    /// Creates a plan using system randomness.
    static func make(
        configuration: IParticleResolvedRiseAndBurstConfiguration,
        canvasSize: CGSize,
        startDate: Date
    ) -> IParticleRiseAndBurstPlan {
        var random = IParticleSystemRandomSource()
        return make(configuration: configuration, canvasSize: canvasSize, startDate: startDate, random: &random)
    }

    /// Creates a deterministic plan using an injected normalized source.
    static func make<Random: IParticleRandomSource>(
        configuration: IParticleResolvedRiseAndBurstConfiguration,
        canvasSize: CGSize,
        startDate: Date,
        random: inout Random
    ) -> IParticleRiseAndBurstPlan {
        let x = sample(configuration.spawnXRange, random: &random) * canvasSize.width
        let burstY = sample(configuration.burstYRange, random: &random) * canvasSize.height
        let launchSize = sample(configuration.launchSizeRange, random: &random)
        let launchDuration = sample(configuration.launchDurationRange, random: &random)
        let wobble = sample(configuration.wobbleAmplitudeRange, random: &random)
        let phase = sample(0...(CGFloat.pi * 2), random: &random)
        let particleCount = sample(configuration.burstParticleCountRange, random: &random)
        let origin = CGPoint(x: x, y: burstY)
        var particles: [IParticleParticlePlan] = []
        particles.reserveCapacity(particleCount)

        for index in 0..<particleCount {
            let angle = sample(0...(CGFloat.pi * 2), random: &random)
            let speed = sample(configuration.burstSpeedRange, random: &random)
            let size = sample(configuration.particleSizeRange, random: &random)
            let lifetime = sample(configuration.particleLifetimeRange, random: &random)
            let rotation = sample(0...(CGFloat.pi * 2), random: &random)
            let angularVelocity = sample((-CGFloat.pi * 2)...(CGFloat.pi * 2), random: &random)
            particles.append(
                IParticleParticlePlan(
                    origin: origin,
                    velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                    gravity: configuration.gravity,
                    drag: configuration.drag,
                    lifetime: lifetime,
                    size: size,
                    rotation: rotation,
                    angularVelocity: angularVelocity,
                    color: configuration.colors[0],
                    shape: index.isMultiple(of: 5) ? .circle : configuration.burstShape
                )
            )
        }

        return IParticleRiseAndBurstPlan(
            startDate: startDate,
            launchPoint: CGPoint(x: x, y: canvasSize.height + launchSize / 2),
            burstPoint: origin,
            launchSize: launchSize,
            launchDuration: launchDuration,
            wobbleAmplitude: wobble,
            wobblePhase: phase,
            launchShape: configuration.launchShape,
            launchColor: configuration.colors[0],
            fallbackShape: configuration.fallbackShape,
            particles: particles,
            trailSampleCount: configuration.trailSampleCount
        )
    }

    private static func sample<Random: IParticleRandomSource>(_ range: ClosedRange<CGFloat>, random: inout Random) -> CGFloat {
        let unit = min(max(random.nextUnitInterval(), 0), 1)
        return range.lowerBound + (range.upperBound - range.lowerBound) * unit
    }

    private static func sample<Random: IParticleRandomSource>(_ range: ClosedRange<TimeInterval>, random: inout Random) -> TimeInterval {
        let unit = TimeInterval(min(max(random.nextUnitInterval(), 0), 1))
        return range.lowerBound + (range.upperBound - range.lowerBound) * unit
    }

    private static func sample<Random: IParticleRandomSource>(_ range: ClosedRange<Int>, random: inout Random) -> Int {
        guard range.lowerBound != range.upperBound else { return range.lowerBound }
        let count = range.upperBound - range.lowerBound + 1
        let unit = min(max(random.nextUnitInterval(), 0), 1)
        return range.lowerBound + min(Int(floor(unit * CGFloat(count))), count - 1)
    }
}
