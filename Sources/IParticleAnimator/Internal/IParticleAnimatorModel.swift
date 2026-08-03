import Combine
import CoreGraphics
import Foundation

/// Private state holder for one SwiftUI modifier instance.
@MainActor
final class IParticleAnimatorModel<Trigger: Equatable>: ObservableObject {
    /// Plans observed by the TimelineView and Canvas.
    @Published private(set) var activePlans: [IParticleRiseAndBurstPlan] = []
    /// The single continuous atmosphere plan, when active.
    @Published private(set) var atmospherePlan: IParticleAtmospherePlan?
    /// Whether TimelineView should stop requesting frames.
    @Published private(set) var isPaused = false

    private var ledger: IParticleTriggerLedger<Trigger>
    /// Bool-specific atmosphere transition state.
    private var atmosphereLedger = IParticleAtmosphereActivationLedger()
    /// The latest finite Canvas geometry.
    private var canvasSize: CGSize = .zero
    /// Transient effects retained until geometry becomes positive.
    private var pendingEffects: [IParticleEffect] = []
    /// Configuration retained while atmosphere activation awaits geometry.
    private var pendingAtmosphereConfiguration: IParticleResolvedAtmosphereConfiguration?
    /// Stable seed retained while atmosphere activation awaits geometry.
    private var pendingAtmosphereSeed: UInt64?
    /// Cancelable natural-expiry tasks keyed by transient plan identity.
    private var expiryTasks: [UUID: Task<Void, Never>] = [:]
    /// Whether accessibility currently suppresses animation.
    private var reduceMotionEnabled = false
    /// Whether the owning SwiftUI scene currently permits animation.
    private var sceneIsActive = true

    /// Creates a model with an already-registered initial trigger.
    init(initialTrigger: Trigger) {
        ledger = IParticleTriggerLedger(initialValue: initialTrigger)
    }

    /// Cancels outstanding expiry tasks when the modifier releases its model.
    deinit {
        expiryTasks.values.forEach { $0.cancel() }
    }

    /// Requests one playback for each distinct trigger change.
    func observe(trigger: Trigger, effect: IParticleEffect) {
        guard case .riseAndBurst = effect.storage else { return }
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
        let changed = materiallyDiffers(finiteSize, from: canvasSize)
        canvasSize = finiteSize
        if changed {
            clearTransientPlaybackState()
            rebuildAtmosphereForCurrentSize()
        }
        flushPendingIfPossible()
    }

    /// Applies Reduce Motion state without replay on later disablement.
    func setReduceMotionEnabled(_ enabled: Bool) {
        reduceMotionEnabled = enabled
        refreshPauseState()
        if enabled { clearPlaybackState(invalidateAtmosphere: true) }
    }

    /// Applies scene activity without replay on foreground return.
    func setSceneActive(_ active: Bool) {
        sceneIsActive = active
        refreshPauseState()
        if !active { clearPlaybackState(invalidateAtmosphere: true) }
    }

    /// Cancels all pending, active, and scheduled work.
    func clear() {
        clearPlaybackState(invalidateAtmosphere: true)
    }

    /// Number of active immutable plans.
    var activePlanCount: Int { activePlans.count }
    /// Number of effects awaiting positive geometry.
    var pendingEffectCount: Int { pendingEffects.count }
    /// Particle counts in insertion order.
    var activeParticleCounts: [Int] { activePlans.map(\.particles.count) }
    /// Number of cancelable expiry tasks.
    var expiryTaskCount: Int { expiryTasks.count }
    /// Whether either continuous or transient content needs Canvas frames.
    var hasRenderablePlans: Bool {
        atmospherePlan != nil || !activePlans.isEmpty
    }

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
        case .atmosphere:
            return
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
        if let configuration = pendingAtmosphereConfiguration,
           let seed = pendingAtmosphereSeed {
            pendingAtmosphereConfiguration = nil
            pendingAtmosphereSeed = nil
            startAtmosphere(configuration: configuration, seed: seed)
        }
    }

    /// Clears only transient plans and their scheduled expiry work.
    private func clearTransientPlaybackState() {
        pendingEffects.removeAll()
        activePlans.removeAll()
        expiryTasks.values.forEach { $0.cancel() }
        expiryTasks.removeAll()
    }

    /// Clears all rendering state and optionally latches lifecycle invalidation.
    private func clearPlaybackState(invalidateAtmosphere: Bool) {
        clearTransientPlaybackState()
        pendingAtmosphereConfiguration = nil
        pendingAtmosphereSeed = nil
        atmospherePlan = nil
        if invalidateAtmosphere { atmosphereLedger.invalidateActiveValue() }
    }

    /// Applies one Bool atmosphere action without affecting transient plans.
    private func applyAtmosphere(
        action: IParticleAtmosphereActivationAction,
        configuration: IParticleResolvedAtmosphereConfiguration
    ) {
        switch action {
        case .none:
            return
        case .start:
            guard !isPaused else { return }
            let seed = UInt64.random(in: UInt64.min...UInt64.max)
            guard hasPositiveCanvas else {
                pendingAtmosphereConfiguration = configuration
                pendingAtmosphereSeed = seed
                return
            }
            startAtmosphere(configuration: configuration, seed: seed)
        case .stop:
            pendingAtmosphereConfiguration = nil
            pendingAtmosphereSeed = nil
            atmospherePlan = nil
        }
    }

    /// Starts a continuous plan against the current positive canvas.
    private func startAtmosphere(
        configuration: IParticleResolvedAtmosphereConfiguration,
        seed: UInt64
    ) {
        guard hasPositiveCanvas, !isPaused else { return }
        atmospherePlan = IParticleAtmospherePlan.make(
            configuration: configuration,
            canvasSize: canvasSize,
            startDate: Date(),
            seed: seed
        )
    }

    /// Rebuilds an active atmosphere with its stable seed after geometry changes.
    private func rebuildAtmosphereForCurrentSize() {
        guard let plan = atmospherePlan else { return }
        guard hasPositiveCanvas else {
            pendingAtmosphereConfiguration = plan.configuration
            pendingAtmosphereSeed = plan.seed
            atmospherePlan = nil
            return
        }
        atmospherePlan = IParticleAtmospherePlan.make(
            configuration: plan.configuration,
            canvasSize: canvasSize,
            startDate: plan.startDate,
            seed: plan.seed
        )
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

/// Bool-specific continuous activation behavior for the private animator model.
extension IParticleAnimatorModel where Trigger == Bool {
    /// Registers the initial Bool value, allowing initial true atmosphere state.
    func observeInitialBool(trigger: Bool, effect: IParticleEffect) {
        switch effect.storage {
        case let .atmosphere(configuration):
            _ = ledger.observe(trigger)
            applyAtmosphere(
                action: atmosphereLedger.observe(trigger),
                configuration: configuration.resolved
            )
        case .riseAndBurst:
            observe(trigger: trigger, effect: effect)
        }
    }

    /// Applies one changed Bool to continuous or transient effect semantics.
    func observeBool(trigger: Bool, effect: IParticleEffect) {
        switch effect.storage {
        case let .atmosphere(configuration):
            _ = ledger.observe(trigger)
            applyAtmosphere(
                action: atmosphereLedger.observe(trigger),
                configuration: configuration.resolved
            )
        case .riseAndBurst:
            observe(trigger: trigger, effect: effect)
        }
    }
}
