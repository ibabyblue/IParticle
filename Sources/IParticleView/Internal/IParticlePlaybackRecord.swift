import QuartzCore

/// Owns every Core Animation object and delayed action for one playback.
final class IParticlePlaybackRecord {
    /// The public playback identity.
    let playback: IParticlePlayback

    /// The root layer removed when playback ends.
    let containerLayer: CALayer

    /// The emitter created after the launch phase, when present.
    var emitterLayer: CAEmitterLayer?

    /// Delayed actions cancelled before layer removal.
    private var workItems: [DispatchWorkItem] = []

    /// Whether cancellation or cleanup has already occurred.
    private(set) var isCancelled = false

    /// Creates an active playback record.
    init(playback: IParticlePlayback, containerLayer: CALayer) {
        self.playback = playback
        self.containerLayer = containerLayer
    }

    /// Retains one cancelable delayed action.
    func add(_ workItem: DispatchWorkItem) {
        workItems.append(workItem)
    }

    /// Cancels pending actions and removes all owned layers.
    func cancel() {
        guard !isCancelled else { return }
        isCancelled = true
        workItems.forEach { $0.cancel() }
        workItems.removeAll()
        containerLayer.removeAllAnimations()
        containerLayer.removeFromSuperlayer()
        emitterLayer = nil
    }
}
