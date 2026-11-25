import UIKit

/// A self-sizing UIKit surface that plays package-owned particle effects.
///
/// Add the view above the content that should receive particles. It uses its own
/// current bounds as the animation canvas and ignores touches.
@MainActor
public final class IParticleView: UIView {
    /// The active renderer records in insertion order.
    private var records: [IParticlePlaybackRecord] = []

    /// Requests retained until the view has positive bounds.
    private var pending: [(playback: IParticlePlayback, effect: IParticleEffect)] = []

    /// The system or test provider for Reduce Motion.
    private let motionAccessibility: IParticleMotionAccessibilityProviding

    /// Builds actual Core Animation layers.
    private let renderer = IParticleRiseAndBurstRenderer()

    /// Builds persistent Core Animation atmosphere layers.
    private let atmosphereRenderer = IParticleAtmosphereRenderer()

    /// The last size accepted as this playback canvas.
    private var lastCanvasSize: CGSize

    /// Creates an empty particle animation view.
    ///
    /// - Parameter frame: The initial canvas frame.
    public override init(frame: CGRect) {
        motionAccessibility = IParticleSystemMotionAccessibilityProvider()
        lastCanvasSize = frame.size
        super.init(frame: frame)
        configureView()
    }

    /// Creates an empty particle animation view with zero bounds.
    public convenience init() {
        self.init(frame: .zero)
    }

    /// Creates a particle view from an archive.
    ///
    /// - Parameter coder: The archive decoder.
    public required init?(coder: NSCoder) {
        motionAccessibility = IParticleSystemMotionAccessibilityProvider()
        lastCanvasSize = .zero
        super.init(coder: coder)
        lastCanvasSize = bounds.size
        configureView()
    }

    /// Creates a view with an injected motion preference provider.
    init(
        frame: CGRect = .zero,
        motionAccessibility: IParticleMotionAccessibilityProviding
    ) {
        self.motionAccessibility = motionAccessibility
        lastCanvasSize = frame.size
        super.init(frame: frame)
        configureView()
    }

    /// Removes lifecycle observers when the view is released.
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// Plays one effect using the view's current bounds.
    ///
    /// Requests made before layout are retained in order. If Reduce Motion is
    /// enabled, this method returns an identity but intentionally starts nothing.
    ///
    /// - Parameter effect: The UIKit particle effect to start.
    /// - Returns: An identity that can be passed to ``stop(_:)``.
    @discardableResult
    public func play(_ effect: IParticleEffect) -> IParticlePlayback {
        let playback = IParticlePlayback()
        guard !motionAccessibility.isReduceMotionEnabled else { return playback }
        guard hasPositiveBounds else {
            pending.append((playback, effect))
            return playback
        }
        start(playback: playback, effect: effect)
        return playback
    }

    /// Stops one playback, if it is pending or active.
    ///
    /// Repeated calls with the same identity are safe.
    ///
    /// - Parameter playback: The identity returned by ``play(_:)``.
    public func stop(_ playback: IParticlePlayback) {
        pending.removeAll { $0.playback == playback }
        guard let index = records.firstIndex(where: { $0.playback == playback }) else {
            return
        }
        let record = records.remove(at: index)
        record.cancel()
    }

    /// Stops every pending and active playback owned by this view.
    public func stopAll() {
        pending.removeAll()
        let active = records
        records.removeAll()
        active.forEach { $0.cancel() }
    }

    /// Reconciles queued requests and bounds-dependent animation state.
    public override func layoutSubviews() {
        super.layoutSubviews()
        let newSize = bounds.size
        if materiallyDiffers(newSize, from: lastCanvasSize) {
            reconcileRecordsForSizeChange(newSize)
        }
        lastCanvasSize = newSize
        flushPendingIfPossible()
    }

    /// Stops playback when the view leaves its window.
    public override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            stopAll()
        }
    }

    /// Number of active Core Animation playback records.
    var activePlaybackCount: Int { records.count }

    /// Number of requests awaiting positive bounds.
    var pendingPlaybackCount: Int { pending.count }

    /// Pending identities in request order.
    var pendingPlaybackIDs: [UUID] { pending.map(\.playback.id) }

    /// Active identities in start order.
    var activePlaybackIDs: [UUID] { records.map(\.playback.id) }

    /// Whether at least one active playback has reached its emitter stage.
    var containsEmitterPlayback: Bool {
        records.contains { $0.emitterLayer?.superlayer != nil }
    }

    /// Applies transparent, overlay-friendly behavior and lifecycle observers.
    private func configureView() {
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.masksToBounds = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reduceMotionStatusDidChange),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
    }

    /// Starts an effect after bounds and accessibility validation.
    private func start(playback: IParticlePlayback, effect: IParticleEffect) {
        guard hasPositiveBounds, !motionAccessibility.isReduceMotionEnabled else { return }
        switch effect.storage {
        case let .riseAndBurst(configuration):
            let recipe = IParticleEmitterRecipe.make(
                configuration: configuration.resolved,
                canvasSize: bounds.size
            )
            let record = renderer.start(
                playback: playback,
                recipe: recipe,
                in: layer
            ) { [weak self] finishedPlayback in
                self?.stop(finishedPlayback)
            }
            records.append(record)
        case let .snow(style):
            let snow = IParticleSnowRenderer(style: style, size: bounds.size, scale: traitCollection.displayScale)
            layer.addSublayer(snow.layer)
            records.append(IParticlePlaybackRecord(playback: playback, containerLayer: snow.layer, snowRenderer: snow))
        case let .atmosphere(configuration):
            let state = IParticleAtmospherePlaybackState(
                configuration: configuration.resolved,
                seed: UInt64.random(in: UInt64.min...UInt64.max)
            )
            records.append(
                atmosphereRenderer.start(
                    playback: playback,
                    state: state,
                    canvasSize: bounds.size,
                    in: layer
                )
            )
        }
    }

    /// Cancels transient records and resizes continuous effects in place.
    private func reconcileRecordsForSizeChange(_ newSize: CGSize) {
        guard newSize.width.isFinite,
              newSize.height.isFinite,
              newSize.width > 0,
              newSize.height > 0 else {
            stopAll()
            return
        }
        records.removeAll { record in
            if let snow = record.snowRenderer {
                snow.resize(to: newSize)
                return false
            }
            if record.atmosphereState != nil {
                atmosphereRenderer.rebuild(record: record, canvasSize: newSize)
                return false
            }
            record.cancel()
            return true
        }
    }

    /// Starts all retained requests exactly once and in insertion order.
    private func flushPendingIfPossible() {
        guard hasPositiveBounds, !motionAccessibility.isReduceMotionEnabled else {
            if motionAccessibility.isReduceMotionEnabled { pending.removeAll() }
            return
        }
        let queued = pending
        pending.removeAll()
        queued.forEach { start(playback: $0.playback, effect: $0.effect) }
    }

    /// Whether both canvas dimensions are finite and positive.
    private var hasPositiveBounds: Bool {
        bounds.width.isFinite && bounds.height.isFinite
            && bounds.width > 0 && bounds.height > 0
    }

    /// Detects a canvas dimension change large enough to invalidate active plans.
    private func materiallyDiffers(_ lhs: CGSize, from rhs: CGSize) -> Bool {
        guard rhs.width > 0, rhs.height > 0 else { return false }
        return abs(lhs.width - rhs.width) > 1 || abs(lhs.height - rhs.height) > 1
    }

    /// Cancels animation when the owning application resigns active.
    @objc private func applicationWillResignActive() {
        stopAll()
    }

    /// Cancels existing motion immediately when Reduce Motion becomes enabled.
    @objc private func reduceMotionStatusDidChange() {
        if motionAccessibility.isReduceMotionEnabled {
            stopAll()
        }
    }
}
