/// A particle effect drawn by the SwiftUI Canvas product.
public struct IParticleEffect {
    /// The independent SwiftUI implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into simulated particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
        /// A continuous, noninteractive atmosphere scene.
        case atmosphere(IParticleAtmosphereConfiguration)
    }

    /// Renderer-facing effect storage.
    let storage: Storage

    /// Creates the SwiftUI rise-and-burst effect.
    public static func riseAndBurst(
        _ configuration: IParticleRiseAndBurstConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .riseAndBurst(configuration))
    }

    /// Creates the native SwiftUI continuous atmosphere effect.
    ///
    /// The effect starts and stops declaratively through the Bool-specific
    /// `particleAnimation(_:trigger:)` overload. It does not install gestures
    /// or produce click-position bursts.
    ///
    /// - Parameter configuration: Colors, density, glow, and breathing values.
    /// - Returns: An independently rendered SwiftUI atmosphere effect.
    public static func atmosphere(
        _ configuration: IParticleAtmosphereConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .atmosphere(configuration))
    }
}
