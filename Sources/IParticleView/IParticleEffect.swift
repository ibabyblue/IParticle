/// A UIKit particle effect that can be played by ``IParticleView``.
public struct IParticleEffect {
    /// The UIKit implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into emitter particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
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
}
