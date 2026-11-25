import QuartzCore

/// Stable values needed to rebuild one persistent UIKit atmosphere playback.
struct IParticleAtmospherePlaybackState {
    /// The finite configuration preserved for the playback lifetime.
    let configuration: IParticleResolvedAtmosphereConfiguration
    /// The scene seed reused after every positive-size layout change.
    let seed: UInt64
}

/// Owns every Core Animation object and delayed action for one playback.
final class IParticlePlaybackRecord {
    /// The public playback identity.
    let playback: IParticlePlayback

    /// The root layer removed when playback ends.
    let containerLayer: CALayer

    /// The emitter created after the launch phase, when present.
    var emitterLayer: CAEmitterLayer?

    /// Persistent atmosphere metadata, or `nil` for transient playbacks.
    let atmosphereState: IParticleAtmospherePlaybackState?

    /// Frame clock and drawing delegate owned by a persistent snowfall playback.
    let snowRenderer: IParticleSnowRenderer?

    /// Delayed actions cancelled before layer removal.
    private var workItems: [DispatchWorkItem] = []

    /// Whether cancellation or cleanup has already occurred.
    private(set) var isCancelled = false

    /// Creates an active playback record.
    init(
        playback: IParticlePlayback,
        containerLayer: CALayer,
        atmosphereState: IParticleAtmospherePlaybackState? = nil,
        snowRenderer: IParticleSnowRenderer? = nil
    ) {
        self.playback = playback
        self.containerLayer = containerLayer
        self.atmosphereState = atmosphereState
        self.snowRenderer = snowRenderer
    }

    /// Retains one cancelable delayed action.
    func add(_ workItem: DispatchWorkItem) {
        workItems.append(workItem)
    }

    /// Cancels pending actions and removes all owned layers.
    func cancel() {
        guard !isCancelled else { return }
        isCancelled = true
        snowRenderer?.stop()
        workItems.forEach { $0.cancel() }
        workItems.removeAll()
        containerLayer.removeAllAnimations()
        containerLayer.removeFromSuperlayer()
        emitterLayer = nil
    }
}
