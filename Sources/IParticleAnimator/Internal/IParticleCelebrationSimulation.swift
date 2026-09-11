import CoreGraphics
import Foundation

/// Resolves continuous meteor flights, ballistic explosions, and their star aftermath.
enum IParticleCelebrationSimulation {
    /// Evaluates one deterministic frame; invalid geometry or completed playback is empty.
    static func snapshot(
        for plan: IParticleCelebrationPlan,
        canvasSize size: CGSize,
        elapsed time: TimeInterval
    ) -> IParticleCelebrationFrameSnapshot {
        guard time.isFinite, time > 0, time < plan.duration,
              size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return .init() }
        var frame = IParticleCelebrationFrameSnapshot(
            backdropBounds: CGRect(origin: .zero, size: size),
            backdropOpacity: plan.backdropOpacity * (plan.reduceMotion
                ? sin(.pi * time / plan.duration)
                : smoothstep(time / 0.25) * smoothstep((plan.duration - time) / 0.65))
        )
        if plan.reduceMotion {
            for star in IParticleCelebrationPlan.reducedStars {
                frame.elements.append(.init(
                    geometry: .star(center: scaled(star.center, size), radius: star.radius,
                                    fivePoint: star.fivePoint, rotation: star.rotation),
                    palette: star.palette, opacity: sin(.pi * time / plan.duration)
                ))
            }
            return frame
        }
        for flight in plan.fireworks {
            append(flight, size: size, time: time, to: &frame)
        }
        for spark in plan.sparks {
            append(spark, source: plan.fireworks[spark.sourceIndex], size: size, time: time, to: &frame)
        }
        for burst in plan.secondaryBursts {
            append(burst, source: plan.fireworks[burst.sourceIndex], size: size, time: time, to: &frame)
        }
        for star in plan.climaxStars {
            append(star, size: size, time: time, duration: plan.duration, to: &frame)
        }
        for star in plan.secondaryStars {
            append(star, size: size, time: time, duration: plan.duration, to: &frame)
        }
        return frame
    }

    /// Samples the flight itself so the tail grows from actual recent head positions.
    private static func append(
        _ flight: IParticleCelebrationFirework, size: CGSize, time: TimeInterval,
        to frame: inout IParticleCelebrationFrameSnapshot
    ) {
        let age = time - flight.launch
        guard age > 0 else { return }
        if age < flight.flight {
            let opacity = smoothstep(age / 0.12)
            let history = min(age, 0.24)
            let points = (0...12).map { sample in
                meteorPosition(flight, size: size, age: age - history * (1 - Double(sample) / 12))
            }
            frame.elements.append(.init(geometry: .trail(points: points, width: 3.0),
                                        palette: flight.palette, opacity: opacity))
            frame.elements.append(.init(geometry: .glow(center: meteorPosition(flight, size: size, age: age), radius: 3.4),
                                        palette: flight.palette, opacity: opacity))
        } else {
            let burstAge = age - flight.flight
            guard burstAge < 0.24 else { return }
            let flash = pow(1 - burstAge / 0.24, 2)
            frame.elements.append(.init(geometry: .glow(center: scaled(flight.center, size),
                                                        radius: 3.4 + 17 * sin(.pi * burstAge / 0.24)),
                                        palette: flight.palette, opacity: flash))
        }
    }

    /// A gently accelerating curved flight with an exact endpoint at explosion time.
    static func meteorPosition(_ flight: IParticleCelebrationFirework, size: CGSize, age: TimeInterval) -> CGPoint {
        let progress = clamp(age / flight.flight)
        let t = progress * (0.65 + 0.35 * progress)
        let remaining = 1 - t
        return scaled(CGPoint(
            x: remaining * remaining * flight.origin.x + 2 * remaining * t * flight.control.x + t * t * flight.center.x,
            y: remaining * remaining * flight.origin.y + 2 * remaining * t * flight.control.y + t * t * flight.center.y
        ), size)
    }

    /// Scatters short glowing embers with drag, gravity, and individually timed expiry.
    private static func append(
        _ spark: IParticleCelebrationSpark, source: IParticleCelebrationFirework, size: CGSize, time: TimeInterval,
        to frame: inout IParticleCelebrationFrameSnapshot
    ) {
        let age = time - source.start - spark.delay
        guard age > 0, age < spark.duration else { return }
        let opacity = smoothstep(age / 0.035) * pow(1 - age / spark.duration, 1.3)
        let points = (0...5).map { sample in
            sparkPosition(spark, source: source, size: size, age: max(0, age - 0.075 * (1 - Double(sample) / 5)))
        }
        frame.elements.append(.init(geometry: .trail(points: points, width: spark.radius * 1.1),
                                    palette: source.palette, opacity: opacity * 0.85))
        frame.elements.append(.init(geometry: .glow(center: points[5], radius: spark.radius),
                                    palette: source.palette, opacity: opacity))
    }

    /// Solves damped radial displacement with a gentle downward acceleration.
    private static func sparkPosition(
        _ spark: IParticleCelebrationSpark, source: IParticleCelebrationFirework, size: CGSize, age: TimeInterval
    ) -> CGPoint {
        let travel = (1 - exp(-2.6 * age)) / 2.6
        let origin = scaled(source.center, size)
        return .init(x: origin.x + spark.velocity.dx * size.width * travel,
                     y: origin.y + spark.velocity.dy * size.width * travel + size.width * 0.04 * age * age)
    }

    /// Adds one delayed flash around the primary impact, without a traveling carrier.
    private static func append(
        _ burst: IParticleCelebrationSecondaryBurst, source: IParticleCelebrationFirework,
        size: CGSize, time: TimeInterval, to frame: inout IParticleCelebrationFrameSnapshot
    ) {
        let flashAge = time - source.start - burst.delay
        guard flashAge > 0, flashAge < 0.18 else { return }
        frame.elements.append(.init(
            geometry: .glow(center: secondaryPosition(burst, origin: source.center, size: size),
                            radius: 2.2 + 8 * sin(.pi * flashAge / 0.18)),
            palette: source.palette, opacity: pow(1 - flashAge / 0.18, 2)
        ))
    }

    /// Resolves a local secondary origin without stretching its offset on taller canvases.
    static func secondaryPosition(
        _ burst: IParticleCelebrationSecondaryBurst, origin: CGPoint, size: CGSize
    ) -> CGPoint {
        let center = scaled(origin, size)
        return .init(x: center.x + burst.offset.dx * size.width,
                     y: center.y + burst.offset.dy * size.width)
    }

    /// Reveals star-shaped remnants along their continuing ballistic trajectories.
    private static func append(
        _ star: IParticleCelebrationStar, size: CGSize, time: TimeInterval, duration: TimeInterval,
        to frame: inout IParticleCelebrationFrameSnapshot
    ) {
        let age = time - star.start
        guard age > 0, age < star.lifetime else { return }
        let center = starPosition(star, size: size, age: age)
        let starMix = smoothstep((age - 0.12) / 0.65)
        let fade = smoothstep(min(duration - time, star.lifetime - age) / 0.65)
        let twinkle = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(time * star.twinkleRate + star.phase), 2)
        let opacity = smoothstep(age / 0.045) * fade
        if starMix < 1 {
            let points = (0...5).map { sample in
                starPosition(star, size: size, age: max(0, age - 0.055 * (1 - Double(sample) / 5)))
            }
            frame.elements.append(.init(geometry: .trail(points: points, width: 1.6),
                                        palette: star.palette, opacity: opacity * (1 - starMix) * 0.8))
            frame.elements.append(.init(geometry: .glow(center: center, radius: 1.7),
                                        palette: star.palette, opacity: opacity * (1 - starMix)))
        }
        if starMix > 0 {
            frame.elements.append(.init(
                geometry: .star(center: center, radius: star.radius * (0.65 + 0.35 * starMix),
                                fivePoint: star.fivePoint, rotation: star.rotation + 0.12 * sin(age + star.phase)),
                palette: star.palette, opacity: opacity * starMix * twinkle
            ))
        }
    }

    /// Integrates radial drag and downward acceleration without any screen-space destination.
    static func starPosition(_ star: IParticleCelebrationStar, size: CGSize, age: TimeInterval) -> CGPoint {
        let elapsed = max(0, age)
        let travel = star.drag > 0 ? (1 - exp(-star.drag * elapsed)) / star.drag : elapsed
        let origin: CGPoint
        if let burst = star.secondaryBurst {
            origin = secondaryPosition(burst, origin: star.center, size: size)
        } else {
            origin = scaled(star.center, size)
        }
        return .init(x: origin.x + star.velocity.dx * size.width * travel,
                     y: origin.y + star.velocity.dy * size.width * travel + size.width * 0.035 * elapsed * elapsed)
    }

    /// Converts normalized coordinates into current canvas points.
    private static func scaled(_ point: CGPoint, _ size: CGSize) -> CGPoint {
        .init(x: point.x * size.width, y: point.y * size.height)
    }

    /// Restricts normalized timing values to `0...1`.
    private static func clamp(_ value: Double) -> Double { min(1, max(0, value)) }

    /// Eases opacity and shape changes with zero slope at both endpoints.
    private static func smoothstep(_ value: Double) -> Double {
        let t = clamp(value)
        return t * t * (3 - 2 * t)
    }
}
