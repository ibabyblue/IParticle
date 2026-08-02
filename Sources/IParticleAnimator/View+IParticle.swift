import SwiftUI

public extension View {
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
