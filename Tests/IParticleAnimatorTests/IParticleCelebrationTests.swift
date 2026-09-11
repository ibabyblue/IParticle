import SwiftUI
import XCTest
@testable import IParticleAnimator

/// Verifies celebration events, continuous choreography, and accessibility.
@MainActor
final class IParticleCelebrationTests: XCTestCase {
    /// Invalid opacity safely resolves and dimming never changes particle choreography.
    func testBackdropClampingAndParticleIndependence() {
        let size = CGSize(width: 390, height: 844)
        let baseline = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        let particles = IParticleCelebrationSimulation.snapshot(for: baseline, canvasSize: size, elapsed: 1).elements
        for (input, expected) in [(Double.nan, 0.0), (.infinity, 0), (-.infinity, 0), (-0.2, 0), (1.5, 1), (0.25, 0.25)] {
            let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42,
                                              configuration: .init(backdropOpacity: input))
            let frame = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 1)
            XCTAssertEqual(frame.backdropOpacity, expected)
            XCTAssertEqual(frame.elements, particles)
            XCTAssertEqual(IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: .zero, elapsed: 1), .init())
        }
    }

    /// Reduced Motion shares the stars' gentle fade and lifecycle cancellation.
    func testReducedBackdropAndPendingLifecycle() throws {
        let model = IParticleAnimatorModel(initialTrigger: 0)
        model.setReduceMotionEnabled(true)
        model.observe(trigger: 1, effect: .celebration(.init(backdropOpacity: 0.25)))
        XCTAssertNil(model.celebrationPlan)
        let size = CGSize(width: 320, height: 568)
        model.updateCanvasSize(size)
        let plan = try XCTUnwrap(model.celebrationPlan)
        let peak = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 0.4)
        XCTAssertEqual(peak.backdropOpacity, 0.25, accuracy: 0.0001)
        for time in [0.1, 0.3, 0.6] {
            let frame = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: time)
            XCTAssertEqual(frame.backdropOpacity, try XCTUnwrap(frame.elements.first).opacity * 0.25, accuracy: 0.0001)
        }
        XCTAssertEqual(IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 0.8), .init())
        model.setSceneActive(false)
        XCTAssertNil(model.celebrationPlan)
        XCTAssertEqual(model.expiryTaskCount, 0)
        model.setSceneActive(true)
        XCTAssertNil(model.celebrationPlan)
        model.observe(trigger: 2, effect: .celebration(.init(backdropOpacity: 0.25)))
        model.updateCanvasSize(CGSize(width: 390, height: 844))
        XCTAssertNil(model.celebrationPlan)
        model.observe(trigger: 3, effect: .celebration(.init(backdropOpacity: 0.25)))
        model.setReduceMotionEnabled(false)
        XCTAssertNil(model.celebrationPlan)
        model.clear()
    }

    /// Caller-selected dimming follows the same clock and bounds as the particles.
    func testConfiguredBackdropFadesWithPlaybackAndDefaultsToTransparent() throws {
        let model = IParticleAnimatorModel(initialTrigger: 0)
        let size = CGSize(width: 390, height: 844)
        model.updateCanvasSize(size)
        model.observe(trigger: 1, effect: .celebration(.init(backdropOpacity: 0.25)))
        let plan = try XCTUnwrap(model.celebrationPlan)
        let start = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 0)
        let entry = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 0.125)
        let peak = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 1)
        let exit = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 3.875)
        let end = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 4.2)
        XCTAssertEqual(start.backdropOpacity, 0)
        XCTAssertEqual(entry.backdropOpacity, 0.125, accuracy: 0.0001)
        XCTAssertEqual(peak.backdropOpacity, 0.25)
        XCTAssertEqual(peak.backdropBounds, CGRect(origin: .zero, size: size))
        XCTAssertEqual(exit.backdropOpacity, 0.125, accuracy: 0.0001)
        XCTAssertEqual(end.backdropOpacity, 0)
        model.observe(trigger: 2, effect: .celebration())
        XCTAssertEqual(IParticleCelebrationSimulation.snapshot(
            for: try XCTUnwrap(model.celebrationPlan), canvasSize: size, elapsed: 1
        ).backdropOpacity, 0)
        model.clear()
    }

    /// Initial registration is silent; each later event restarts one celebration.
    func testCelebrationRestartsWithoutAccumulatingPlayback() throws {
        _ = Color.clear.particleAnimation(.celebration(), trigger: 0)
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.updateCanvasSize(CGSize(width: 390, height: 844))
        model.observe(trigger: 0, effect: .celebration())
        XCTAssertNil(model.celebrationPlan)
        model.observe(trigger: 1, effect: .celebration())
        let first = try XCTUnwrap(model.celebrationPlan)
        XCTAssertEqual(first.duration, 4.2)
        model.observe(trigger: 1, effect: .celebration())
        XCTAssertEqual(model.celebrationPlan?.id, first.id)
        model.observe(trigger: 2, effect: .celebration())
        XCTAssertNotEqual(model.celebrationPlan?.id, first.id)
        XCTAssertEqual(model.expiryTaskCount, 1)
        model.clear()
        XCTAssertNil(model.celebrationPlan)
        XCTAssertEqual(model.expiryTaskCount, 0)
        XCTAssertFalse(model.hasRenderablePlans)
    }

    /// The moving phases settle to scattered stars and end on a transparent frame.
    func testChoreographyAndTransparentEnd() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        let size = CGSize(width: 390, height: 844)
        func frame(_ time: TimeInterval) -> IParticleCelebrationFrameSnapshot {
            IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: time)
        }
        XCTAssertTrue(frame(-1).elements.isEmpty)
        XCTAssertTrue(frame(0).elements.isEmpty)
        XCTAssertGreaterThan(frame(0.5).elements.count, 0)
        XCTAssertGreaterThan(frame(1.2).elements.count, frame(0.25).elements.count)
        XCTAssertGreaterThan(frame(3.6).elements.count, 0)
        XCTAssertTrue(frame(4.2).elements.isEmpty)
        XCTAssertTrue(frame(.nan).elements.isEmpty)
        XCTAssertTrue(IParticleCelebrationSimulation.snapshot(
            for: plan, canvasSize: .zero, elapsed: 1.6
        ).elements.isEmpty)
    }

    /// Entry should look like shooting light, without large star-shaped heads.
    func testMeteorsDoNotUseSymbolicStarHeads() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        let frame = IParticleCelebrationSimulation.snapshot(
            for: plan, canvasSize: CGSize(width: 390, height: 844), elapsed: 0.25
        )
        XCTAssertFalse(frame.elements.isEmpty)
        XCTAssertFalse(frame.elements.contains {
            if case .star = $0.geometry { return true }
            return false
        })
        let entry = IParticleCelebrationSimulation.snapshot(
            for: plan, canvasSize: CGSize(width: 768, height: 1024),
            elapsed: plan.fireworks[0].launch + plan.fireworks[0].flight * 0.75
        )
        XCTAssertTrue(entry.elements.contains {
            guard case let .glow(center, _) = $0.geometry else { return false }
            return CGRect(x: 0, y: 0, width: 768, height: 1024).contains(center)
        }, "The first meteor should already be visible during entry, including on iPad.")
    }

    /// Entry leaves time to read the meteor trail without returning to a one-second flight.
    func testMeteorEntryUsesModerateFlightDuration() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        XCTAssertTrue(plan.fireworks.allSatisfy { (0.65...0.85).contains($0.flight) })
    }

    /// A taller canvas moves the explosion origin without stretching its radial scatter.
    func testExplosionDisplacementDoesNotTargetCanvasHeight() {
        let phone = CGSize(width: 390, height: 844)
        let tall = CGSize(width: 390, height: 1200)
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        for star in plan.climaxStars {
            let birth = IParticleCelebrationSimulation.starPosition(star, size: phone, age: 0)
            let later = IParticleCelebrationSimulation.starPosition(star, size: phone, age: 1)
            let tallBirth = IParticleCelebrationSimulation.starPosition(star, size: tall, age: 0)
            let tallLater = IParticleCelebrationSimulation.starPosition(star, size: tall, age: 1)
            XCTAssertEqual(later.x - birth.x, tallLater.x - tallBirth.x, accuracy: 0.001)
            XCTAssertEqual(later.y - birth.y, tallLater.y - tallBirth.y, accuracy: 0.001)
        }
    }

    /// Primary stars start at meteor impacts while secondary stars start at their local flash points.
    func testMeteorEndpointsConnectToTheirStarRemnantsWithoutJumping() throws {
        let size = CGSize(width: 390, height: 844)
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        for star in plan.climaxStars {
            let source = plan.fireworks[star.sourceIndex]
            let impact = IParticleCelebrationSimulation.meteorPosition(source, size: size, age: source.flight)
            let birth = IParticleCelebrationSimulation.starPosition(star, size: size, age: 0)
            XCTAssertEqual(impact, birth)
            let justBefore = IParticleCelebrationSimulation.meteorPosition(source, size: size, age: source.flight - 0.001)
            XCTAssertLessThan(hypot(impact.x - justBefore.x, impact.y - justBefore.y), 2)
        }
        for star in plan.secondaryStars {
            let burst = try XCTUnwrap(star.secondaryBurst)
            let source = plan.fireworks[star.sourceIndex]
            XCTAssertEqual(IParticleCelebrationSimulation.starPosition(star, size: size, age: 0),
                           IParticleCelebrationSimulation.secondaryPosition(burst, origin: source.center, size: size))
            XCTAssertGreaterThanOrEqual(star.start, source.start + burst.delay)
            XCTAssertLessThanOrEqual(star.start, source.start + burst.delay + 0.02)
        }
    }

    /// Seeds vary the bounded meteor count while every frame within a playback stays stable.
    func testSeededPlaybackVariesMeteorCountAndKeepsFramesStable() {
        let size = CGSize(width: 390, height: 844)
        var counts = Set<Int>()
        for seed in UInt64(0)..<32 {
            let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: seed)
            let copy = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: seed)
            counts.insert(plan.fireworks.count)
            XCTAssertTrue((4...8).contains(plan.fireworks.count))
            XCTAssertTrue(plan.fireworks.allSatisfy { (0.65...0.85).contains($0.flight) })
            XCTAssertEqual(IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 1.5),
                           IParticleCelebrationSimulation.snapshot(for: copy, canvasSize: size, elapsed: 1.5))
        }
        XCTAssertEqual(counts, Set(4...8))
    }

    /// A modestly wider explosion carries a few more stars while keeping bounded particle counts.
    func testExplosionHasWiderImpulseAndMoreStarRemnants() {
        var emberSpeeds: [CGFloat] = []
        var starSpeeds: [CGFloat] = []
        for seed in UInt64(0)..<32 {
            let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: seed)
            for source in plan.fireworks.indices {
                XCTAssertTrue((26...34).contains(plan.climaxStars.filter { $0.sourceIndex == source }.count))
            }
            emberSpeeds += plan.sparks.map { hypot($0.velocity.dx, $0.velocity.dy) }
            starSpeeds += plan.climaxStars.map { hypot($0.velocity.dx, $0.velocity.dy) }
        }
        XCTAssertTrue((0.73...0.81).contains(emberSpeeds.reduce(0, +) / CGFloat(emberSpeeds.count)))
        XCTAssertTrue((0.70...0.78).contains(starSpeeds.reduce(0, +) / CGFloat(starSpeeds.count)))
    }

    /// Primary explosions retain their immediate 26–34-star scatter before any secondary bursts.
    func testPrimaryStarsKeepTheirOriginalImmediateExplosion() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        for star in plan.climaxStars {
            let source = plan.fireworks[star.sourceIndex]
            XCTAssertNil(star.secondaryBurst)
            XCTAssertGreaterThanOrEqual(star.start, source.start)
            XCTAssertLessThanOrEqual(star.start, source.start + 0.04)
        }
    }

    /// Delayed secondary flashes appear around primary impact points.
    func testSecondaryFlashesAppearAroundPrimaryImpacts() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        let size = CGSize(width: 390, height: 844)
        let impacts = plan.fireworks.map { CGPoint(x: $0.center.x * size.width, y: $0.center.y * size.height) }
        let hasSecondaryFlash = stride(from: 0.9, through: 2.4, by: 0.025).contains { time in
            IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: time).elements.contains {
                guard case let .glow(center, radius) = $0.geometry, radius > 6 else { return false }
                return impacts.allSatisfy { hypot(center.x - $0.x, center.y - $0.y) > 3 }
            }
        }
        XCTAssertTrue(hasSecondaryFlash, "Secondary explosions should flash around the primary impacts.")
    }

    /// Additional bursts stay local, vary per seed, and produce small bounded clusters.
    func testSecondaryPointsAreRandomAndLocal() {
        var counts = Set<Int>()
        var offsets = Set<String>()
        for seed in UInt64(0)..<32 {
            let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: seed)
            for source in plan.fireworks.indices {
                let bursts = plan.secondaryBursts.filter { $0.sourceIndex == source }
                counts.insert(bursts.count)
                XCTAssertTrue((5...7).contains(bursts.count))
                let stars = plan.secondaryStars.filter { $0.sourceIndex == source }
                XCTAssertTrue((bursts.count * 10...bursts.count * 15).contains(stars.count))
                for burst in bursts {
                    let count = stars.filter {
                        $0.secondaryBurst?.offset == burst.offset && $0.secondaryBurst?.delay == burst.delay
                    }.count
                    XCTAssertTrue((10...15).contains(count))
                }
            }
            for burst in plan.secondaryBursts {
                XCTAssertTrue((0.08...0.20).contains(hypot(burst.offset.dx, burst.offset.dy)))
                XCTAssertTrue((0.30...0.60).contains(burst.delay))
                offsets.insert("\(burst.offset.dx),\(burst.offset.dy)")
            }
        }
        XCTAssertEqual(counts, Set(5...7))
        XCTAssertGreaterThan(offsets.count, 100)
    }

    /// Remnants slow radially, fall under gravity, and twinkle on independent phases.
    func testRemnantsKeepNaturalMotionAndIndependentTwinkle() {
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 42)
        let size = CGSize(width: 390, height: 844)
        for star in plan.climaxStars {
            let positions = [0.0, 0.1, 1.0, 1.1, 2.0, 2.1].map {
                IParticleCelebrationSimulation.starPosition(star, size: size, age: $0)
            }
            XCTAssertLessThan(abs(positions[3].x - positions[2].x), abs(positions[1].x - positions[0].x))
            XCTAssertGreaterThan(positions[5].y, positions[4].y)
        }
        let frame = IParticleCelebrationSimulation.snapshot(for: plan, canvasSize: size, elapsed: 2.3)
        XCTAssertGreaterThan(Set(frame.elements.map { Int($0.opacity * 100) }).count, 10)
    }

    /// Dense playback reuses a fixed artwork catalog instead of creating per-particle textures.
    func testDenseFramesUseABoundedSpriteCatalog() throws {
        let atlas = try XCTUnwrap(IParticleCelebrationSpriteAtlas.shared)
        XCTAssertEqual(atlas.stars.count, 30)
        XCTAssertEqual(atlas.glows.count, 3)
        XCTAssertTrue(atlas.stars.allSatisfy { $0.shadow != nil })
        XCTAssertTrue(atlas.glows.allSatisfy { $0.shadow == nil })
        let plan = IParticleCelebrationPlan(startDate: .distantPast, reduceMotion: false, seed: 0)
        for time in stride(from: 0.5, through: 4.0, by: 0.1) {
            let frame = IParticleCelebrationSimulation.snapshot(
                for: plan, canvasSize: CGSize(width: 390, height: 844), elapsed: time
            )
            for element in frame.elements {
                guard case let .star(_, radius, fivePoint, _) = element.geometry else { continue }
                let index = atlas.starIndex(palette: element.palette, radius: radius, fivePoint: fivePoint)
                XCTAssertTrue(atlas.stars.indices.contains(index))
                let sprite = atlas.stars[index]
                XCTAssertLessThanOrEqual(abs(sprite.radius - radius), 0.6)
                XCTAssertGreaterThan(sprite.dimension, sprite.radius * 2)
            }
        }
    }

    /// Accessibility keeps twelve stationary stars while suppressing other motion.
    func testReducedMotionFadeAndLifecycle() throws {
        let model = IParticleAnimatorModel<Int>(initialTrigger: 0)
        model.setReduceMotionEnabled(true)
        model.observe(trigger: 1, effect: .celebration())
        XCTAssertEqual(model.pendingEffectCount, 1)
        model.updateCanvasSize(CGSize(width: 390, height: 844))
        let plan = try XCTUnwrap(model.celebrationPlan)
        XCTAssertTrue(plan.reduceMotion)
        XCTAssertEqual(plan.duration, 0.8)
        XCTAssertFalse(model.isTimelinePaused)
        let early = IParticleCelebrationSimulation.snapshot(
            for: plan, canvasSize: CGSize(width: 390, height: 844), elapsed: 0.2
        )
        let peak = IParticleCelebrationSimulation.snapshot(
            for: plan, canvasSize: CGSize(width: 390, height: 844), elapsed: 0.4
        )
        XCTAssertEqual(peak.elements.count, 12)
        XCTAssertEqual(early.elements.map(\.geometry), peak.elements.map(\.geometry))
        XCTAssertTrue(zip(early.elements, peak.elements).allSatisfy { $0.opacity < $1.opacity })
        model.setSceneActive(false)
        XCTAssertNil(model.celebrationPlan)
        XCTAssertEqual(model.expiryTaskCount, 0)
        model.observe(trigger: 2, effect: .celebration())
        model.setSceneActive(true)
        model.observe(trigger: 2, effect: .celebration())
        XCTAssertNil(model.celebrationPlan)
        model.observe(trigger: 3, effect: .riseAndBurst())
        XCTAssertTrue(model.activePlans.isEmpty)
        model.observe(trigger: 4, effect: .celebration())
        model.updateCanvasSize(CGSize(width: 500, height: 844))
        XCTAssertNil(model.celebrationPlan)
        XCTAssertTrue(model.isTimelinePaused)
    }
}
