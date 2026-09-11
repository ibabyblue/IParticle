/// Configures the optional backdrop beneath a SwiftUI celebration.
public struct IParticleCelebrationConfiguration {
    /// Maximum black-backdrop opacity; defaults to `0` (no dimming).
    ///
    /// Rendering clamps finite values to `0...1`; non-finite values use `0`.
    /// The backdrop covers the modified view's bounds, follows its safe-area
    /// policy, and never intercepts touches or exposes accessibility elements.
    public var backdropOpacity: Double

    /// Creates a celebration backdrop configuration without starting playback.
    ///
    /// The backdrop fades in over 0.25 seconds and out over the final 0.65
    /// seconds of the 4.2-second effect. Reduce Motion instead uses the same
    /// 0.8-second fade as the stationary stars. A new trigger captures the
    /// current configuration; changing configuration alone does not restart.
    /// Playback, restart, and lifecycle cleanup share the particle timeline.
    /// Attach the effect through `particleAnimation(_:trigger:)` on the main actor.
    ///
    /// - Parameter backdropOpacity: Peak opacity in `0...1`; defaults to transparent.
    public init(backdropOpacity: Double = 0) {
        self.backdropOpacity = backdropOpacity
    }

    /// Finite, bounded opacity captured when playback begins.
    var resolvedBackdropOpacity: Double {
        backdropOpacity.isFinite ? min(1, max(0, backdropOpacity)) : 0
    }
}
