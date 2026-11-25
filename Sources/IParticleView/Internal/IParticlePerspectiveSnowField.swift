import CoreGraphics

/// A seeded perspective snow field, measured in points and seconds.
final class IParticlePerspectiveSnowField {
    /// The two silhouettes used by the perspective field.
    enum Kind {
        /// White dots that can open into crystals.
        case snow
        /// A single floating lilac heart.
        case heart
    }

    /// One drifting particle. Depth grows from the far plane (0) to the viewer (1).
    struct Particle {
        /// The silhouette and motion family.
        let kind: Kind
        /// Horizontal center before sinusoidal sway, in points.
        var x: CGFloat
        /// Vertical center in points.
        var y: CGFloat
        /// Distance travelled toward the viewer.
        var depth: CGFloat
        /// Current orientation in radians.
        var angle: CGFloat
        /// Far-plane radius in points.
        let radius: CGFloat
        /// Base fall speed in points per second.
        let speed: CGFloat
        /// Horizontal velocity in points per second.
        let drift: CGFloat
        /// Wave amplitude in points.
        let sway: CGFloat
        /// Initial sway phase in radians.
        let phase: CGFloat
        /// Sway angular frequency in radians per second.
        let frequency: CGFloat
        /// Particle opacity before depth and focus adjustments.
        let alpha: CGFloat
        /// Radial expansion coefficient for this depth band.
        let spread: CGFloat
        /// Quadratic radius growth for this depth band.
        let growth: CGFloat
        /// Depth units travelled per second.
        let depthSpeed: CGFloat
        /// Whether the white dot opens into a six-armed crystal at close range.
        let crystal: Bool
    }

    /// The current geometry and respawn boundaries.
    private let size: CGSize
    /// The reference's adjustable fall-speed multiplier.
    private let speed: CGFloat
    /// The stable source for initialization and recycling.
    private var random: IParticleSeededRandomSource
    /// Snow in draw order, followed by the optional heart.
    private(set) var particles: [Particle] = []
    /// The unscaled sway clock, in seconds.
    private(set) var elapsed: CGFloat = 0

    /// Populates the full canvas immediately, including particles already close to the viewer.
    init(size: CGSize, seed: UInt64, amount: Int = 500, speed: CGFloat = 0.9, showsHeart: Bool = true) {
        self.size = size
        self.speed = speed
        random = IParticleSeededRandomSource(seed: seed)
        particles.reserveCapacity(amount + 1)
        for _ in 0..<amount { particles.append(make(.snow, initial: true)) }
        if showsHeart {
            particles.append(make(.heart, initial: true))
        }
    }

    /// Integrates one display step and replaces snow at the far plane when it reaches the viewer.
    func advance(seconds: CGFloat) {
        elapsed += seconds
        let step = seconds * speed
        for index in particles.indices {
            var p = particles[index]
            if p.kind == .snow {
                p.depth += p.depthSpeed * step
                p.y += p.speed * (0.55 + 2.1 * p.depth) * step
                p.x += (p.drift + (p.x - size.width * 0.5) * p.spread * p.depth) * step
                p.angle += seconds * 0.12
            } else {
                p.y += p.speed * step
                p.x += p.drift * step
                p.angle += seconds * 0.2
            }
            if p.depth >= 1 || p.y > size.height + 24 || p.x < -28 || p.x > size.width + 28 {
                p = make(p.kind, initial: false)
            }
            particles[index] = p
        }
    }

    /// Draws one uniform value between the supplied endpoints.
    private func sample(_ low: CGFloat, _ high: CGFloat) -> CGFloat {
        low + random.nextUnitInterval() * (high - low)
    }

    /// Seeds near flakes preferentially toward the two edges, and reintroduces accents above the top.
    private func make(_ kind: Kind, initial: Bool) -> Particle {
        let accent = kind != .snow
        let foreground = !accent && sample(0, 1) < 0.035
        let near = foreground || (!accent && sample(0, 1) < 0.22)
        let x = foreground
            ? ((sample(0, 1) < 0.5 ? 0.16 : 0.84) + sample(-0.08, 0.08)) * size.width
            : sample(0, size.width)
        let radius: CGFloat
        let fallSpeed: CGFloat
        let depthSpeed: CGFloat
        if accent {
            radius = sample(7, 8.4)
            fallSpeed = sample(15, 25)
            depthSpeed = 0
        } else if foreground {
            radius = sample(2.2, 2.7)
            fallSpeed = sample(33, 45)
            depthSpeed = sample(0.28, 0.35)
        } else if near {
            radius = sample(1.75, 2.35)
            fallSpeed = sample(26, 39)
            depthSpeed = sample(0.2, 0.27)
        } else {
            radius = sample(1, 1.5)
            fallSpeed = sample(18, 30)
            depthSpeed = sample(0.15, 0.21)
        }
        return Particle(
            kind: kind, x: x, y: accent && !initial ? sample(-47, -12) : sample(0, size.height),
            depth: accent ? 0 : (initial ? sample(0, 1) : sample(0.02, 0.14)),
            angle: sample(0, 2 * .pi), radius: radius, speed: fallSpeed,
            drift: sample(-2.5, 2.5), sway: sample(2, 9), phase: sample(0, .pi * 2),
            frequency: sample(0.4, 1), alpha: accent ? sample(0.82, 0.94) : sample(0.9, 1),
            spread: foreground ? 0.32 : near ? 0.22 : 0.15,
            growth: foreground ? 5.2 : near ? 4 : 3.2, depthSpeed: depthSpeed,
            crystal: foreground || (near && sample(0, 1) < 0.2)
        )
    }
}
