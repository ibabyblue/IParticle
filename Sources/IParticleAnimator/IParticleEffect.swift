/// A particle effect drawn by the SwiftUI Canvas product.
public struct IParticleEffect {
    /// The independent SwiftUI implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into simulated particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
        /// A continuous, noninteractive atmosphere scene.
        case atmosphere(IParticleAtmosphereConfiguration)
        /// Continuous meteor flights, irregular fireworks, and scattered star remnants.
        case celebration(IParticleCelebrationConfiguration)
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

    /// Creates pastel meteors that explode into fireworks and scattered twinkling stars.
    ///
    /// Attach through `particleAnimation(_:trigger:)` on the main actor. The
    /// initial trigger only registers; each distinct later value restarts this
    /// effect in the same modifier instead of stacking celebrations. Playback
    /// lasts 4.2 seconds, or 0.8 seconds of stationary fading stars with Reduce
    /// Motion enabled. Changing accessibility settings clears current playback.
    ///
    /// Each playback chooses four to eight curved, tapered meteors with flights
    /// lasting 0.65–0.85 seconds. Each endpoint immediately scatters 26–34 star
    /// remnants. Five to seven additional points around that impact flash after
    /// 0.30–0.60 seconds, each emitting ten to fifteen smaller stars. All remnants
    /// slow, fall, twinkle, and fade along natural trajectories.
    /// Scatter scales with canvas width; no screen-filling destinations are used.
    /// Centers and travel adapt to the modified view's bounds; star sizes and
    /// stroke widths use points. The overlay is transparent by default and does not affect layout,
    /// intercept touches, or expose accessibility elements. Choose the display
    /// region and safe-area behavior at the call site. Zero-size events wait for
    /// positive geometry. Disappearance, an inactive scene, or a size change
    /// greater than one point clears playback without replay on return.
    ///
    /// - Parameter configuration: Optional black backdrop; opacity defaults to `0`, clamps
    ///   to `0...1`, and fades with playback. Non-finite opacity falls back to `0`.
    /// - Returns: A SwiftUI-only effect with fixed pastel colors and randomized meteor choreography.
    public static func celebration(
        _ configuration: IParticleCelebrationConfiguration = .init()
    ) -> IParticleEffect {
        IParticleEffect(storage: .celebration(configuration))
    }
}
