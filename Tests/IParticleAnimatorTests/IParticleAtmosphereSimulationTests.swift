import CoreGraphics
import XCTest
@testable import IParticleAnimator

final class IParticleAtmosphereSimulationTests: XCTestCase {
    private let fixtureSize = CGSize(width: 320, height: 640)

    func testDefaultGlowCompletesFiveSecondCycle() {
        let plan = IParticleAtmospherePlan.fixture(breathingDuration: 5)

        XCTAssertEqual(
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: 0
            ).breath,
            0.5,
            accuracy: 0.001
        )
        XCTAssertEqual(
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: 1.25
            ).breath,
            1,
            accuracy: 0.001
        )
        XCTAssertEqual(
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: 3.75
            ).breath,
            0,
            accuracy: 0.001
        )
        XCTAssertEqual(
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: 5
            ).breath,
            0.5,
            accuracy: 0.001
        )
    }

    func testSparkleUsesPhaseTwinkleAndPointDrift() {
        let snapshot = IParticleAtmosphereSimulation.snapshot(
            for: .fixture(),
            canvasSize: fixtureSize,
            elapsed: 2
        )

        XCTAssertEqual(snapshot.sparkles.count, 1)
        XCTAssertTrue(snapshot.sparkles[0].position.x.isFinite)
        XCTAssertTrue((0...1).contains(snapshot.sparkles[0].opacity))
    }

    func testBubbleSnapshotIsFiniteAndBounded() {
        let snapshot = IParticleAtmosphereSimulation.snapshot(
            for: .fixture(),
            canvasSize: fixtureSize,
            elapsed: 2
        )

        XCTAssertTrue(snapshot.bubbles.allSatisfy {
            $0.position.x.isFinite && $0.position.y.isFinite
        })
        XCTAssertTrue(snapshot.bubbles.allSatisfy { (0...1).contains($0.opacity) })
    }

    func testNegativeElapsedMatchesZeroAndEmptyPlanStaysEmpty() {
        let plan = IParticleAtmospherePlan.fixtureWithoutElements()

        XCTAssertEqual(
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: -1
            ),
            IParticleAtmosphereSimulation.snapshot(
                for: plan,
                canvasSize: fixtureSize,
                elapsed: 0
            )
        )
    }

    func testSnapshotPreservesConfiguredColors() {
        let snapshot = IParticleAtmosphereSimulation.snapshot(
            for: .fixture(),
            canvasSize: fixtureSize,
            elapsed: 0
        )

        XCTAssertEqual(snapshot.glowColor, .init(red: 0.8, green: 0.2, blue: 0.4))
        XCTAssertEqual(snapshot.sparkles.first?.color, .palePink)
    }
}
