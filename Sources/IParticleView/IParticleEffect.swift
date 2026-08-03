/// A UIKit particle effect that can be played by ``IParticleView``.
public struct IParticleEffect {
    /// The UIKit implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into emitter particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
        /// A continuous field of bubbles, sparkles, and breathing edge glows.
        case atmosphere(IParticleAtmosphereConfiguration)
    }

    /// The renderer-facing effect storage.
    let storage: Storage

    /// Creates the rise-and-burst effect.
    ///
    /// - Parameter configuration: UIKit-specific appearance and motion values.
    /// - Returns: An effect ready for ``IParticleView/play(_:)``.
    public static func riseAndBurst(
        _ configuration: IParticleRiseAndBurstConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .riseAndBurst(configuration))
    }

    /// Creates a continuous UIKit atmosphere effect.
    ///
    /// The effect runs until its playback is stopped or the owning view leaves
    /// its active lifecycle. It never installs gestures or intercepts touches.
    ///
    /// - Parameter configuration: UIKit-specific atmosphere appearance values.
    /// - Returns: An effect ready for ``IParticleView/play(_:)``.
    public static func atmosphere(
        _ configuration: IParticleAtmosphereConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .atmosphere(configuration))
    }
}
