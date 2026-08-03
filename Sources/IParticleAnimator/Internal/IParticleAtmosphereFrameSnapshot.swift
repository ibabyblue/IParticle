import CoreGraphics

/// Frame-ready SwiftUI values for one atmosphere sparkle.
struct IParticleAtmosphereSparkleFrameSnapshot: Equatable {
    /// The resolved canvas position in points.
    let position: CGPoint
    /// The sparkle side length in points.
    let size: CGFloat
    /// The bounded frame opacity.
    let opacity: CGFloat
    /// The package-owned sparkle color.
    let color: IParticleColor
    /// The rendered sparkle form.
    let kind: IParticleAtmosphereSparkleKind
}

/// Frame-ready SwiftUI values for one atmosphere bubble.
struct IParticleAtmosphereBubbleFrameSnapshot: Equatable {
    /// The resolved canvas position in points.
    let position: CGPoint
    /// The bubble radius in points.
    let radius: CGFloat
    /// The bounded frame opacity.
    let opacity: CGFloat
}

/// Complete immutable values drawn for one SwiftUI atmosphere frame.
struct IParticleAtmosphereFrameSnapshot: Equatable {
    /// The current Canvas size in points.
    let canvasSize: CGSize
    /// The source glow color.
    let glowColor: IParticleColor
    /// The bounded glow intensity.
    let glowIntensity: CGFloat
    /// The normalized full-scene breathing phase in `0...1`.
    let breath: CGFloat
    /// The resolved sparkle frame values.
    let sparkles: [IParticleAtmosphereSparkleFrameSnapshot]
    /// The resolved bubble frame values.
    let bubbles: [IParticleAtmosphereBubbleFrameSnapshot]
}
