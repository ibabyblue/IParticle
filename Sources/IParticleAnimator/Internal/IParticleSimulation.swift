import CoreGraphics
import Foundation

/// Resolves immutable SwiftUI plans into frame-time drawing snapshots.
enum IParticleSimulation {
    /// Resolves a complete rise-and-burst plan for one timeline date.
    static func snapshot(
        for plan: IParticleRiseAndBurstPlan,
        elapsed: TimeInterval
    ) -> IParticleRiseAndBurstFrameSnapshot {
        guard elapsed >= 0 else {
            return .init(launch: nil, trails: [], particles: [])
        }
        if elapsed < plan.launchDuration {
            let linearProgress = CGFloat(elapsed / plan.launchDuration)
            let progress = 1 - (1 - linearProgress) * (1 - linearProgress)
            let y = plan.launchPoint.y + (plan.burstPoint.y - plan.launchPoint.y) * progress
            let curveDirection: CGFloat = cos(plan.wobblePhase) < 0 ? -1 : 1
            let x = plan.launchPoint.x
                + sin(progress * .pi) * plan.wobbleAmplitude * curveDirection
            let launch = IParticleDrawableSnapshot(
                frame: .init(
                    position: CGPoint(x: x, y: y),
                    opacity: min(progress * 4, 1),
                    scale: 1,
                    rotation: 0
                ),
                size: plan.launchSize,
                shape: plan.launchShape,
                color: plan.launchColor
            )
            return .init(launch: launch, trails: [], particles: [])
        }

        let burstAge = elapsed - plan.launchDuration
        var trails: [IParticleDrawableSnapshot] = []
        var particles: [IParticleDrawableSnapshot] = []
        for particle in plan.particles {
            trails.append(contentsOf: trailSnapshots(
                particle,
                age: burstAge,
                sampleCount: plan.trailSampleCount
            ).map { .init(frame: $0, size: particle.size, shape: particle.shape, color: particle.color) })
            if let frame = particleSnapshot(particle, age: burstAge) {
                particles.append(.init(frame: frame, size: particle.size, shape: particle.shape, color: particle.color))
            }
        }
        return .init(
            launch: nil,
            trails: trails,
            particles: particles
        )
    }

    /// Resolves one scattered particle at an age measured from burst time.
    static func particleSnapshot(
        _ particle: IParticleParticlePlan,
        age: TimeInterval
    ) -> IParticleFrameSnapshot? {
        guard age >= 0, age <= particle.lifetime else { return nil }
        let time = CGFloat(age)
        let position: CGPoint
        if particle.drag > 0 {
            let decay = CGFloat(Foundation.exp(Double(-particle.drag * time)))
            let displacementScale = (1 - decay) / particle.drag
            position = CGPoint(
                x: particle.origin.x + particle.velocity.dx * displacementScale,
                y: particle.origin.y
                    + (particle.velocity.dy - particle.gravity / particle.drag) * displacementScale
                    + particle.gravity * time / particle.drag
            )
        } else {
            position = CGPoint(
                x: particle.origin.x + particle.velocity.dx * time,
                y: particle.origin.y + particle.velocity.dy * time + particle.gravity * time * time / 2
            )
        }
        let progress = min(max(time / CGFloat(particle.lifetime), 0), 1)
        return IParticleFrameSnapshot(
            position: position,
            opacity: 1 - progress,
            scale: 1 - progress * 0.35,
            rotation: particle.rotation + particle.angularVelocity * time
        )
    }

    /// Resolves older positions from oldest to newest for a visual motion trail.
    static func trailSnapshots(
        _ particle: IParticleParticlePlan,
        age: TimeInterval,
        sampleCount: Int
    ) -> [IParticleFrameSnapshot] {
        guard sampleCount > 0 else { return [] }
        return (1...sampleCount).reversed().compactMap { offset in
            let sampleAge = age - TimeInterval(offset) / 60
            guard let snapshot = particleSnapshot(particle, age: sampleAge) else { return nil }
            let closeness = CGFloat(sampleCount - offset + 1) / CGFloat(sampleCount + 1)
            return IParticleFrameSnapshot(
                position: snapshot.position,
                opacity: snapshot.opacity * closeness * 0.45,
                scale: snapshot.scale * 0.7,
                rotation: snapshot.rotation
            )
        }
    }
}
