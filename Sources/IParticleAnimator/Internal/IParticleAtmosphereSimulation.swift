import CoreGraphics
import Foundation

/// Resolves immutable SwiftUI atmosphere plans into frame-ready values.
enum IParticleAtmosphereSimulation {
    /// Calculates one deterministic atmosphere frame.
    ///
    /// Negative or non-finite elapsed values resolve to zero. Positions use
    /// the current Canvas size so a stable normalized plan can survive layout.
    static func snapshot(
        for plan: IParticleAtmospherePlan,
        canvasSize: CGSize,
        elapsed: TimeInterval
    ) -> IParticleAtmosphereFrameSnapshot {
        let t = elapsed.isFinite ? max(0, elapsed) : 0
        let breath = 0.5 + 0.5 * sin(
            t * 2 * .pi / plan.configuration.breathingDuration
        )
        let sparkles = plan.sparkles.map { sparkle in
            let baseX = sparkle.normalizedBasePosition.x * canvasSize.width
            let baseY = sparkle.normalizedBasePosition.y * canvasSize.height
            let opacity = sparkle.baseAlpha * (
                0.25 + 0.75 * abs(sin(t * sparkle.twinkleSpeed + sparkle.phase))
            )
            return IParticleAtmosphereSparkleFrameSnapshot(
                position: CGPoint(
                    x: baseX + sin(t * 0.18 + sparkle.driftPhase) * sparkle.driftAmplitude.dx,
                    y: baseY + cos(t * 0.13 + sparkle.driftPhase * 1.3) * sparkle.driftAmplitude.dy
                ),
                size: sparkle.size,
                opacity: clamp(opacity),
                color: sparkle.color,
                kind: sparkle.kind
            )
        }
        let bubbles = plan.bubbles.map { bubble in
            let baseX = bubble.normalizedBasePosition.x * canvasSize.width
            let baseY = bubble.normalizedBasePosition.y * canvasSize.height
            let opacity = bubble.baseAlpha * (
                0.65 + 0.35 * sin(t * bubble.breathingSpeed + bubble.breathingPhase)
            )
            return IParticleAtmosphereBubbleFrameSnapshot(
                position: CGPoint(
                    x: baseX + sin(t * bubble.driftFrequency.dx + bubble.phase) * bubble.driftAmplitude.dx,
                    y: baseY + cos(t * bubble.driftFrequency.dy + bubble.phase * 1.2) * bubble.driftAmplitude.dy
                ),
                radius: bubble.radius,
                opacity: clamp(opacity)
            )
        }
        return IParticleAtmosphereFrameSnapshot(
            canvasSize: canvasSize,
            glowColor: plan.configuration.glowColor,
            glowIntensity: plan.configuration.glowIntensity,
            breath: clamp(CGFloat(breath)),
            sparkles: sparkles,
            bubbles: bubbles
        )
    }

    /// Clamps one opacity-like scalar to `0...1`.
    private static func clamp(_ value: CGFloat) -> CGFloat {
        min(max(value, 0), 1)
    }
}
