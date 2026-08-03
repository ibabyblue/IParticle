import SwiftUI

/// Adds independent native Canvas particle effects to SwiftUI views.
public extension View {
    /// Overlays a declaratively activated atmosphere or Bool event effect.
    ///
    /// For ``IParticleEffect/atmosphere(_:)``, an initial `true` starts after
    /// positive layout, `false` stops, and equal values are idempotent. For
    /// transient effects, distinct Bool changes retain event semantics. The
    /// overlay never intercepts touches and respects Reduce Motion.
    ///
    /// - Parameters:
    ///   - effect: The independent SwiftUI effect to draw.
    ///   - trigger: Atmosphere activation or a transient event value.
    /// - Returns: The original view with a noninteractive Canvas overlay.
    func particleAnimation(
        _ effect: IParticleEffect,
        trigger: Bool
    ) -> some View {
        modifier(IParticleBoolModifier(effect: effect, trigger: trigger))
    }

    /// Overlays a native SwiftUI particle effect whenever a value changes.
    ///
    /// The initial value registers state without playing. Every later distinct
    /// `Equatable` value requests exactly one playback. The overlay uses the
    /// modified view's current bounds as its self-adapting Canvas.
    ///
    /// - Parameters:
    ///   - effect: The independent SwiftUI effect to draw.
    ///   - trigger: A caller-owned event value that changes for each playback.
    /// - Returns: The original view with a noninteractive Canvas overlay.
    func particleAnimation<Trigger: Equatable>(
        _ effect: IParticleEffect,
        trigger: Trigger
    ) -> some View {
        modifier(IParticleModifier(effect: effect, trigger: trigger))
    }
}
