/// A particle effect drawn by the SwiftUI Canvas product.
public struct IParticleEffect {
    /// The independent SwiftUI implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into simulated particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
    }

    /// Renderer-facing effect storage.
    let storage: Storage

    /// Creates the SwiftUI rise-and-burst effect.
    public static func riseAndBurst(
        _ configuration: IParticleRiseAndBurstConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .riseAndBurst(configuration))
    }
}
