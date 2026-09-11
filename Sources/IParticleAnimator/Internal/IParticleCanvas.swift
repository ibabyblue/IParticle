import SwiftUI

/// Timeline-driven Canvas for one modifier's active immutable plans.
struct IParticleCanvas<Trigger: Equatable>: View {
    /// The modifier-owned private model.
    @ObservedObject var model: IParticleAnimatorModel<Trigger>

    /// The Canvas content.
    var body: some View {
        TimelineView(
            .animation(
                minimumInterval: model.celebrationPlan != nil && model.activePlans.isEmpty
                    && model.atmospherePlan == nil ? 1.0 / 60.0 : nil,
                paused: model.isTimelinePaused
            )
        ) { timeline in
            Canvas { graphics, canvasSize in
                let celebration = model.celebrationPlan.map { plan in
                    IParticleCelebrationSimulation.snapshot(
                        for: plan, canvasSize: canvasSize,
                        elapsed: timeline.date.timeIntervalSince(plan.startDate)
                    )
                }
                if let celebration {
                    IParticleCelebrationCanvasRenderer.drawBackdrop(celebration, in: &graphics)
                }
                if let plan = model.atmospherePlan {
                    let elapsed = timeline.date.timeIntervalSince(plan.startDate)
                    let snapshot = IParticleAtmosphereSimulation.snapshot(
                        for: plan,
                        canvasSize: canvasSize,
                        elapsed: elapsed
                    )
                    IParticleAtmosphereCanvasRenderer.draw(snapshot, in: &graphics)
                }
                for plan in model.activePlans {
                    let elapsed = timeline.date.timeIntervalSince(plan.startDate)
                    let snapshot = IParticleSimulation.snapshot(for: plan, elapsed: elapsed)
                    IParticleCanvasShapeRenderer.draw(
                        snapshot,
                        fallback: plan.fallbackShape,
                        in: &graphics
                    )
                }
                if let celebration {
                    IParticleCelebrationCanvasRenderer.draw(celebration, in: &graphics)
                }
            }
        }
    }
}
