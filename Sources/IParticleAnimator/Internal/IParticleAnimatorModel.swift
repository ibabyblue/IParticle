import Combine
import CoreGraphics
import Foundation

/// Private state holder for one SwiftUI modifier instance.
@MainActor
final class IParticleAnimatorModel<Trigger: Equatable>: ObservableObject {
    /// Plans observed by the TimelineView and Canvas.
    @Published private(set) var activePlans: [IParticleRiseAndBurstPlan] = []
    /// Whether TimelineView should stop requesting frames.
    @Published private(set) var isPaused = false

    private var ledger: IParticleTriggerLedger<Trigger>
    private var canvasSize: CGSize = .zero
    private var pendingEffects: [IParticleEffect] = []
    private var expiryTasks: [UUID: Task<Void, Never>] = [:]
    private var reduceMotionEnabled = false
    private var sceneIsActive = true

    /// Creates a model with an already-registered initial trigger.
    init(initialTrigger: Trigger) {
        ledger = IParticleTriggerLedger(initialValue: initialTrigger)
    }

    deinit {
        expiryTasks.values.forEach { $0.cancel() }
    }

    /// Requests one playback for each distinct trigger change.
    func observe(trigger: Trigger, effect: IParticleEffect) {
        guard ledger.observe(trigger), !isPaused else { return }
        guard hasPositiveCanvas else {
            pendingEffects.append(effect)
            return
        }
        start(effect)
    }

    /// Updates geometry and invalidates absolute plans after material changes.
    func updateCanvasSize(_ size: CGSize) {
        let finiteSize = size.width.isFinite && size.height.isFinite ? size : .zero
        if materiallyDiffers(finiteSize, from: canvasSize) { clearPlaybackState() }
        canvasSize = finiteSize
        flushPendingIfPossible()
    }

    /// Applies Reduce Motion state without replay on later disablement.
    func setReduceMotionEnabled(_ enabled: Bool) {
        reduceMotionEnabled = enabled
        refreshPauseState()
        if enabled { clearPlaybackState() }
    }

    /// Applies scene activity without replay on foreground return.
    func setSceneActive(_ active: Bool) {
        sceneIsActive = active
        refreshPauseState()
        if !active { clearPlaybackState() }
    }

    /// Cancels all pending, active, and scheduled work.
    func clear() {
        clearPlaybackState()
    }

    /// Number of active immutable plans.
    var activePlanCount: Int { activePlans.count }
    /// Number of effects awaiting positive geometry.
    var pendingEffectCount: Int { pendingEffects.count }
    /// Particle counts in insertion order.
    var activeParticleCounts: [Int] { activePlans.map(\.particles.count) }
    /// Number of cancelable expiry tasks.
    var expiryTaskCount: Int { expiryTasks.count }

    /// Builds one plan against the current canvas.
    private func start(_ effect: IParticleEffect) {
        switch effect.storage {
        case let .riseAndBurst(configuration):
            let plan = IParticleRiseAndBurstPlan.make(
                configuration: configuration.resolved,
                canvasSize: canvasSize,
                startDate: Date()
            )
            activePlans.append(plan)
            let task = Task { [weak self] in
                let nanoseconds = UInt64(max(plan.totalDuration, 0) * 1_000_000_000)
                do {
                    try await Task.sleep(nanoseconds: nanoseconds)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                self?.expire(plan.id)
            }
            expiryTasks[plan.id] = task
        }
    }

    /// Removes one naturally completed plan.
    private func expire(_ id: UUID) {
        activePlans.removeAll { $0.id == id }
        expiryTasks[id] = nil
    }

    /// Starts retained effects once and in insertion order.
    private func flushPendingIfPossible() {
        guard hasPositiveCanvas, !isPaused else { return }
        let queued = pendingEffects
        pendingEffects.removeAll()
        queued.forEach(start)
    }

    /// Clears playback state without changing lifecycle causes.
    private func clearPlaybackState() {
        pendingEffects.removeAll()
        activePlans.removeAll()
        expiryTasks.values.forEach { $0.cancel() }
        expiryTasks.removeAll()
    }

    /// Recomputes pause from independent accessibility and scene causes.
    private func refreshPauseState() {
        isPaused = reduceMotionEnabled || !sceneIsActive
    }

    /// Whether geometry can produce absolute plans.
    private var hasPositiveCanvas: Bool {
        canvasSize.width > 0 && canvasSize.height > 0
    }

    /// Detects a dimension change over one point.
    private func materiallyDiffers(_ lhs: CGSize, from rhs: CGSize) -> Bool {
        guard rhs.width > 0, rhs.height > 0 else { return false }
        return abs(lhs.width - rhs.width) > 1 || abs(lhs.height - rhs.height) > 1
    }
}
