import CoreGraphics

/// One time-resolved particle value drawn by Canvas.
struct IParticleFrameSnapshot {
    /// The particle center in canvas coordinates.
    let position: CGPoint
    /// The normalized alpha multiplier.
    let opacity: CGFloat
    /// The normalized size multiplier.
    let scale: CGFloat
    /// The clockwise rotation in radians.
    let rotation: CGFloat
}

/// One fully styled shape ready for Canvas drawing.
struct IParticleDrawableSnapshot {
    /// The time-resolved position, opacity, scale, and rotation.
    let frame: IParticleFrameSnapshot
    /// The base shape size in points.
    let size: CGFloat
    /// The package or custom shape to draw.
    let shape: IParticleShape
    /// The package-owned draw color.
    let color: IParticleColor
}

/// One complete frame of a rise-and-burst plan.
struct IParticleRiseAndBurstFrameSnapshot {
    /// The launch shape when it is still visible.
    let launch: IParticleDrawableSnapshot?
    /// The older low-opacity particle trail samples.
    let trails: [IParticleDrawableSnapshot]
    /// The currently visible burst particles.
    let particles: [IParticleDrawableSnapshot]
}
