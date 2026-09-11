import CoreGraphics

/// Ordered, fully resolved drawing elements for one celebration frame.
struct IParticleCelebrationFrameSnapshot: Equatable {
    /// Modified-view bounds covered by the backdrop; zero for invalid or expired frames.
    var backdropBounds: CGRect = .zero
    /// Resolved black opacity for this instant; zero omits backdrop drawing.
    var backdropOpacity: Double = 0
    /// Painter-order particles, drawn above the optional backdrop.
    var elements: [IParticleCelebrationElement] = []
}

/// A glowing trail, light core, or star independent of the drawing context.
struct IParticleCelebrationElement: Equatable {
    /// Point-based geometry consumed directly by the Canvas renderer.
    enum Geometry: Equatable {
        /// Actual recent positions, oldest first, with head width measured in points.
        case trail(points: [CGPoint], width: CGFloat)
        /// A round light core whose soft halo uses a point-based radius.
        case glow(center: CGPoint, radius: CGFloat)
        /// A four- or five-point star with radius in points and rotation in radians.
        case star(center: CGPoint, radius: CGFloat, fivePoint: Bool, rotation: Double)
    }

    /// Resolved position and shape for this frame.
    let geometry: Geometry
    /// The pastel fill and stronger edge pairing.
    let palette: IParticleCelebrationPalette
    /// The finite opacity multiplier in `0...1`.
    let opacity: Double
}

/// The three fixed pastel pairs used throughout the celebration.
enum IParticleCelebrationPalette: Int, Equatable {
    /// Pink fill with a slightly stronger pink edge.
    case pink
    /// Blue fill with a slightly stronger blue edge.
    case blue
    /// Yellow fill with a slightly stronger yellow edge.
    case yellow

    /// The reference sRGB fill, preserving its original rounded components.
    var fill: IParticleColor {
        switch self {
        case .pink: return .init(red: 0.996, green: 0.937, blue: 1)
        case .blue: return .init(red: 0.843, green: 0.933, blue: 1)
        case .yellow: return .init(red: 1, green: 0.996, blue: 0.827)
        }
    }

    /// The outline color that keeps pale particles visible on white backgrounds.
    var edge: IParticleColor {
        switch self {
        case .pink: return .init(red: 0.965, green: 0.827, blue: 0.976)
        case .blue: return .init(red: 0.718, green: 0.871, blue: 0.976)
        case .yellow: return .init(red: 0.976, green: 0.933, blue: 0.682)
        }
    }

    /// Cycles pink, blue, and yellow in stable particle order.
    static func at(_ index: Int) -> Self {
        switch index % 3 {
        case 0: return .pink
        case 1: return .blue
        default: return .yellow
        }
    }
}
