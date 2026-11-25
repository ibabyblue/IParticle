import CoreGraphics

/// Thin snow crystals and drifting haze under a repeating five-point-star and ribbon sequence.
struct IParticleTwinklingSnowField {
    /// One sprite's position, size and motion in the reference's 626 × 1350 coordinate space.
    private struct Sprite {
        /// Shared transparent drawing asset.
        let image: CGImage
        /// Normalized horizontal origin.
        let x: CGFloat
        /// Normalized vertical origin.
        let y: CGFloat
        /// Outer sprite radius, in reference pixels.
        let radius: CGFloat
        /// Downward velocity, in reference pixels per second.
        let speed: CGFloat
        /// Angular offset for sway and rotation.
        let phase: CGFloat
        /// Maximum composited opacity.
        let alpha: CGFloat
    }

    /// One star track sampled from the 626 × 1350 reference. Times use 67 ms source frames.
    private struct Star {
        /// Horizontal center in reference pixels at frame 34, before tightening the column spacing.
        let x: CGFloat
        /// Vertical center in reference pixels at frame 34.
        let y: CGFloat
        /// Maximum halo radius in reference pixels.
        let radius: CGFloat
        /// Index shared by the pastel core and its matching halo.
        let color: Int
        /// Frame at which the star begins appearing.
        let onset: CGFloat
        /// One observed brightness maximum during the fully visible interval.
        let crest: CGFloat
        /// Frame at which the last glow disappears.
        let end: CGFloat
    }

    /// Stable staggered columns. Each star has its own entrance, brightness phase and exit.
    private static let stars: [Star] = [
        Star(x: 505, y: 193, radius: 25, color: 0, onset: 16, crest: 35, end: 71),
        Star(x: 557, y: 195, radius: 22, color: 3, onset: 16, crest: 43, end: 75),
        Star(x: 576, y: 188, radius: 28, color: 1, onset: 15, crest: 29, end: 65),
        Star(x: 523, y: 297, radius: 31, color: 0, onset: 11, crest: 42, end: 68),
        Star(x: 477, y: 384, radius: 23, color: 4, onset: 13, crest: 48, end: 76),
        Star(x: 567, y: 392, radius: 26, color: 2, onset: 13, crest: 30, end: 73),
        Star(x: 504, y: 445, radius: 31, color: 0, onset: 18, crest: 42, end: 69),
        Star(x: 140, y: 441, radius: 20, color: 4, onset: 23, crest: 47, end: 77),
        Star(x: 162, y: 521, radius: 32, color: 2, onset: 18, crest: 45, end: 74),
        Star(x: 76, y: 597, radius: 26, color: 2, onset: 15, crest: 41, end: 70),
        Star(x: 68, y: 667, radius: 24, color: 1, onset: 15, crest: 45, end: 72),
        Star(x: 103, y: 712, radius: 31, color: 0, onset: 14, crest: 46, end: 65),
        Star(x: 112, y: 797, radius: 31, color: 3, onset: 17, crest: 43, end: 69),
        Star(x: 158, y: 934, radius: 23, color: 3, onset: 14, crest: 32, end: 63),
        Star(x: 486, y: 625, radius: 21, color: 2, onset: 18, crest: 49, end: 75),
        Star(x: 551, y: 750, radius: 27, color: 0, onset: 20, crest: 35, end: 74),
        Star(x: 465, y: 830, radius: 23, color: 4, onset: 20, crest: 32, end: 70),
    ]

    /// Compresses both columns about the midpoint, preserving their individual horizontal offsets.
    private static func columnX(_ fraction: CGFloat, width: CGFloat) -> CGFloat {
        (0.5 + (fraction - 0.5) * 0.80) * width
    }

    /// Continuous fine snow and defocused lights in back-to-front order.
    private let snow: [Sprite]
    /// Curled ribbons interspersed among the star tracks.
    private let ribbons: [Sprite]

    /// Creates a seeded scene with particles already distributed across the host.
    init(seed: UInt64, sprites: IParticleSnowSprites) {
        var random = IParticleSeededRandomSource(seed: seed)
        /// Samples a range using the scene seed.
        func sample(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b-a) * random.nextUnitInterval() }
        var field: [Sprite] = []
        for index in 0..<100 {
            let haze = index < 20
            let texture = haze ? sprites.haze : sprites.flakes[index % sprites.flakes.count]
            let radius = haze ? sample(17, 53) : sample(4, 18)
            field.append(Sprite(image: texture, x: sample(0, 1), y: sample(0, 1), radius: radius,
                                speed: haze ? sample(42, 88) : sample(65, 136), phase: sample(0, .pi * 2),
                                alpha: haze ? sample(0.05, 0.18) : sample(0.55, 0.96)))
        }
        snow = field
        var accents: [Sprite] = []
        for band in 0..<3 {
            let left = band == 1
            let top: CGFloat = [0.13, 0.32, 0.55][band]
            for index in 0..<6 {
                let images = sprites.ribbons
                accents.append(Sprite(image: images[(band + index) % images.count],
                                      x: left ? sample(0.07, 0.26) : sample(0.74, 0.95),
                                      y: top + sample(0, left ? 0.35 : 0.21),
                                      radius: sample(9, 17),
                                      speed: sample(3, 13), phase: sample(0, 2 * .pi), alpha: sample(0.72, 0.98)))
            }
        }
        ribbons = accents
    }

    /// Returns the accent envelope during the reference's 84 frames at 67 ms each.
    static func confettiOpacity(at time: CGFloat) -> CGFloat {
        let phase = time.truncatingRemainder(dividingBy: 5.628)
        return max(0, min(1, (phase - 0.92) / 0.65, (4.92 - phase) / 0.85))
    }

    /// Draws falling snow throughout the cycle, and edge accents during its middle section.
    func draw(in c: CGContext, size: CGSize, elapsed: CGFloat, sprites: IParticleSnowSprites) {
        let scale = min(size.width / 626, size.height / 1350)
        for p in snow {
            let radius = p.radius * scale
            let travel = size.height + 2 * radius
            let y = (p.y * travel + elapsed * p.speed * scale).truncatingRemainder(dividingBy: travel) - radius
            let x = p.x * size.width + sin(elapsed + p.phase) * 11 * scale
            sprites.draw(p.image, in: c, x: x, y: y, radius: radius, angle: p.phase + elapsed * 0.28,
                         alpha: p.alpha * (0.88 + 0.12 * sin(elapsed * 2 + p.phase)))
        }
        let phase = elapsed.truncatingRemainder(dividingBy: 5.628)
        let frame = phase / 0.067
        for star in Self.stars where frame > star.onset && frame < star.end {
            // Gradual entrance/exit and a separate ~0.64 s pulse at each star's recorded phase.
            let envelope = min(1, (frame - star.onset) / 11, (star.end - frame) / 13)
            let pulse = 0.5 + 0.5 * cos((frame - star.crest) * (2 * .pi / 9.6))
            let x = Self.columnX(star.x / 626, width: size.width)
            let y = star.y / 1350 * size.height + (frame - 34) * 0.64 * scale
            let radius = star.radius * scale
            sprites.draw(sprites.halos[star.color], in: c, x: x, y: y,
                         radius: radius * (0.91 + 0.09 * pulse), alpha: envelope * (0.15 + 0.59 * pulse))
            sprites.draw(sprites.stars[star.color], in: c, x: x, y: y, radius: radius,
                         angle: star.crest + phase * 0.48, alpha: envelope * (0.47 + 0.38 * pulse))
        }
        let opacity = Self.confettiOpacity(at: elapsed)
        guard opacity > 0 else { return }
        for p in ribbons {
            let x = Self.columnX(p.x, width: size.width) + sin(phase + p.phase) * 12 * scale
            let y = p.y * size.height + (phase - 2.3) * p.speed * scale
            sprites.draw(p.image, in: c, x: x, y: y, radius: p.radius * scale,
                         angle: p.phase + phase * 0.48, alpha: opacity * p.alpha)
        }
    }
}
