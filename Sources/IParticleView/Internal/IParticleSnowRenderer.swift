import UIKit

/// Continuous snow scenes owned by the UIKit product.
enum IParticleSnowStyle {
    /// Fine snow with independently twinkling stars and periodic confetti.
    case twinkling
    /// Perspective snow with a bounded particle count and an optional heart.
    case perspective(amount: Int, speed: Double, showsHeart: Bool)
}

/// Draws one transparent Core Animation surface per playback, using a single frame clock.
final class IParticleSnowRenderer: NSObject, CALayerDelegate {
    /// Prevents the run loop's display link from retaining a discarded renderer.
    private final class ClockTarget: NSObject {
        /// The playback that currently consumes ticks.
        weak var renderer: IParticleSnowRenderer?
        /// Forwards the monotonic timestamp without extending the playback lifetime.
        @objc func tick(_ link: CADisplayLink) { renderer?.advance(to: link.timestamp) }
    }

    /// The only backing surface installed in the caller's particle view.
    let layer = CALayer()
    /// Preset and stable seed retained across positive layout changes.
    private let style: IParticleSnowStyle
    /// The seed reused for layout reconstruction.
    private let seed = UInt64.random(in: .min ... .max)
    /// Shared transparent images for the particle silhouettes.
    private let sprites = IParticleSnowSprites.shared
    /// Particle placement and timing for the twinkling snow.
    private var twinkling: IParticleTwinklingSnowField?
    /// The live simulation for snow approaching the viewer.
    private var perspective: IParticlePerspectiveSnowField?
    /// The display clock invalidated on stop and deallocation.
    private var link: CADisplayLink?
    /// Previous display timestamp in seconds.
    private var lastTime: CFTimeInterval?
    /// Playback time in seconds.
    private var elapsed: CGFloat = 0

    /// Builds the initial fully populated frame and schedules updates on the main run loop.
    init(style: IParticleSnowStyle, size: CGSize, scale: CGFloat) {
        self.style = style
        super.init()
        layer.delegate = self
        layer.isOpaque = false
        layer.contentsScale = min(2, max(1, scale))
        if case .twinkling = style { twinkling = IParticleTwinklingSnowField(seed: seed, sprites: sprites) }
        resize(to: size)
        let target = ClockTarget()
        target.renderer = self
        let clock = CADisplayLink(target: target, selector: #selector(ClockTarget.tick(_:)))
        clock.preferredFramesPerSecond = 60
        clock.add(to: .main, forMode: .common)
        link = clock
    }

    /// Releases the display clock even if the owner disappears without explicitly stopping playback.
    deinit { link?.invalidate() }

    /// Disables callbacks and releases the delegate before detaching the layer.
    func stop() {
        link?.invalidate()
        link = nil
        layer.delegate = nil
    }

    /// Resizes immediately and reseeds the perspective field across the new positive canvas.
    func resize(to size: CGSize) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.frame = CGRect(origin: .zero, size: size)
        CATransaction.commit()
        if case let .perspective(amount, speed, showsHeart) = style {
            perspective = IParticlePerspectiveSnowField(size: size, seed: seed, amount: amount, speed: speed, showsHeart: showsHeart)
        }
        layer.setNeedsDisplay()
    }

    /// Advances the field by at most 50 ms after a delayed display tick, to avoid jumps in perspective motion.
    private func advance(to timestamp: CFTimeInterval) {
        let delta = max(0, timestamp - (lastTime ?? timestamp))
        lastTime = timestamp
        elapsed += delta
        perspective?.advance(seconds: min(0.05, delta))
        layer.setNeedsDisplay()
    }

    /// Composites only particles into Core Animation's transparent backing store.
    func draw(_ layer: CALayer, in ctx: CGContext) {
        let size = layer.bounds.size
        if let twinkling {
            twinkling.draw(in: ctx, size: size, elapsed: elapsed, sprites: sprites)
        }
        guard let perspective else { return }
        let focus = CGRect(x: size.width * 0.06, y: size.height * 0.16,
                           width: size.width * 0.88, height: size.height * 0.78)
        for p in perspective.particles {
            let x = p.x + sin(perspective.elapsed * p.frequency + p.phase) * p.sway
            let focused = focus.contains(CGPoint(x: x, y: p.y))
            if p.kind == .snow {
                let radius = p.radius * (0.85 + p.growth * p.depth * p.depth)
                let opacity = p.alpha * (0.82 + 0.18 * p.depth) * (focused ? 0.97 : 1)
                let t = p.crystal ? min(1, max(0, (p.depth - 0.25) / 0.65)) : 0
                let morph = t * t * (3 - 2 * t)
                if morph < 1 {
                    sprites.draw(sprites.dot, in: ctx, x: x, y: p.y, radius: 1.5 * radius * (1 - 0.68 * morph),
                                 alpha: opacity * (1 - 0.25 * morph))
                }
                if morph > 0.02 {
                    drawCrystal(in: ctx, x: x, particle: p, radius: radius, morph: morph, opacity: opacity * morph)
                }
            } else {
                sprites.draw(sprites.heart,
                             in: ctx, x: x, y: p.y, radius: p.radius * 1.2, angle: p.angle,
                             alpha: p.alpha * (focused ? 0.91 : 1))
            }
        }
    }

    /// Opens the branches of a nearby white crystal while preserving its rounded stroke width in points.
    private func drawCrystal(in c: CGContext, x: CGFloat, particle: IParticlePerspectiveSnowField.Particle,
                             radius: CGFloat, morph: CGFloat, opacity: CGFloat) {
        c.saveGState()
        c.translateBy(x: x, y: particle.y)
        c.rotate(by: particle.angle)
        let arm = radius * (0.55 + 0.9 * morph)
        let joint = arm * 0.62
        let branch = radius * 0.4 * morph
        for _ in 0..<6 {
            c.move(to: .zero)
            c.addLine(to: CGPoint(x: arm, y: 0))
            c.move(to: CGPoint(x: joint + cos(0.65) * branch, y: -sin(0.65) * branch))
            c.addLine(to: CGPoint(x: joint, y: 0))
            c.addLine(to: CGPoint(x: joint + cos(0.65) * branch, y: sin(0.65) * branch))
            c.rotate(by: .pi / 3)
        }
        c.setLineCap(.round)
        c.setLineJoin(.round)
        let path = c.path
        c.setStrokeColor(gray: 0.40, alpha: opacity * 0.10)
        c.setLineWidth(2.5 + 1.1 * morph)
        c.strokePath()
        if let path { c.addPath(path) }
        c.setLineWidth(1.25 + 1.05 * morph)
        c.setStrokeColor(gray: 1, alpha: opacity)
        c.strokePath()
        c.restoreGState()
    }
}
