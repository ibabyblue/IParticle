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
    let frame: IParticleFrameSnapshot
    let size: CGFloat
    let shape: IParticleShape
    let color: IParticleColor
}

/// One complete frame of a rise-and-burst plan.
struct IParticleRiseAndBurstFrameSnapshot {
    let launch: IParticleDrawableSnapshot?
    let trails: [IParticleDrawableSnapshot]
    let particles: [IParticleDrawableSnapshot]
}
