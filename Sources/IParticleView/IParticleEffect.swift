/// A UIKit particle effect that can be played by ``IParticleView``.
public struct IParticleEffect {
    /// The UIKit implementation selected for this effect.
    enum Storage {
        /// One shape rises from the bottom and bursts into emitter particles.
        case riseAndBurst(IParticleRiseAndBurstConfiguration)
        /// A continuous field of bubbles, sparkles, and breathing edge glows.
        case atmosphere(IParticleAtmosphereConfiguration)
        /// One persistent transparent snowfall scene.
        case snow(IParticleSnowStyle)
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

    /// Creates a continuous field of fine snow crystals with recurring pastel stars and curled confetti.
    ///
    /// Play on the main actor above host content. The accent sequence repeats every
    /// 5.628 seconds. Snow fills the current bounds and ignores touches. Reduce Motion
    /// suppresses playback. Stopping the handle or leaving the active lifecycle clears it.
    /// - Returns: The twinkling snow effect for ``IParticleView/play(_:)``.
    public static func twinklingSnow() -> Self {
        Self(storage: .snow(.twinkling))
    }

    /// Creates a continuous snow field drifting down and outward toward the viewer.
    ///
    /// Play on the main actor above host artwork. Positive layout changes redistribute the
    /// field. The overlay ignores touches and follows the same cleanup and Reduce Motion
    /// behavior as ``twinklingSnow()``.
    /// - Parameters:
    ///   - amount: Number of white particles, clamped to 120...600. Defaults to 500.
    ///   - speed: Fall-speed multiplier, clamped to 0.4...1.4. Nonfinite values use the default 0.9.
    /// - Returns: The perspective snow effect for ``IParticleView/play(_:)``.
    public static func perspectiveSnow(amount: Int = 500, speed: Double = 0.9) -> Self {
        Self(storage: .snow(.perspective(
            amount: min(600, max(120, amount)),
            speed: speed.isFinite ? min(1.4, max(0.4, speed)) : 0.9
        )))
    }

    /// Creates the same snow field as ``perspectiveSnow(amount:speed:)``.
    /// - Parameters:
    ///   - amount: Number of snow particles, clamped to 120...600. Defaults to 500.
    ///   - speed: Fall-speed multiplier, clamped to 0.4...1.4. Defaults to 0.9 for omitted or nonfinite values.
    ///   - showsHeart: Ignored. Both values produce only snow.
    /// - Returns: The perspective snow effect for ``IParticleView/play(_:)``.
    @available(*, deprecated, message: "Use perspectiveSnow(amount:speed:).")
    public static func perspectiveSnow(amount: Int = 500, speed: Double = 0.9, showsHeart: Bool) -> Self {
        perspectiveSnow(amount: amount, speed: speed)
    }
}
