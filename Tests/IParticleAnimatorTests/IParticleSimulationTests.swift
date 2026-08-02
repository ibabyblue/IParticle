import CoreGraphics
import XCTest
@testable import IParticleAnimator

final class IParticleSimulationTests: XCTestCase {
    func testLaunchUsesFastEntryAlongSubtleSingleCurveWithoutScaling() throws {
        var random = IParticleSimulationSequenceRandomSource(
            values: [0.5, 0.5, 0.5, 0.5, 0.5, 0]
        )
        let plan = IParticleRiseAndBurstPlan.make(
            configuration: IParticleRiseAndBurstConfiguration(
                launchDurationRange: 1...1,
                wobbleAmplitudeRange: 12...12,
                burstParticleCountRange: 1...1
            ).resolved,
            canvasSize: CGSize(width: 320, height: 640),
            startDate: .init(timeIntervalSinceReferenceDate: 0),
            random: &random
        )

        let start = try XCTUnwrap(
            IParticleSimulation.snapshot(for: plan, elapsed: 0).launch
        )
        let launch = try XCTUnwrap(
            IParticleSimulation.snapshot(for: plan, elapsed: 0.25).launch
        )
        let verticalProgress = (plan.launchPoint.y - launch.frame.position.y)
            / (plan.launchPoint.y - plan.burstPoint.y)

        XCTAssertEqual(start.frame.position.x, plan.launchPoint.x, accuracy: 0.001)
        XCTAssertEqual(verticalProgress, 0.4375, accuracy: 0.001)
        XCTAssertGreaterThan(abs(launch.frame.position.x - plan.launchPoint.x), 0)
        XCTAssertLessThanOrEqual(abs(launch.frame.position.x - plan.launchPoint.x), 12)
        XCTAssertEqual(launch.frame.scale, 1, accuracy: 0.001)
    }

    func testBurstStartsDirectlyWithParticles() {
        var random = IParticleSimulationSequenceRandomSource(values: [0.5])
        let plan = IParticleRiseAndBurstPlan.make(
            configuration: IParticleRiseAndBurstConfiguration(
                launchDurationRange: 1...1,
                burstParticleCountRange: 1...1
            ).resolved,
            canvasSize: CGSize(width: 320, height: 640),
            startDate: .init(timeIntervalSinceReferenceDate: 0),
            random: &random
        )

        let snapshot = IParticleSimulation.snapshot(for: plan, elapsed: 1.01)

        XCTAssertNil(snapshot.launch)
        XCTAssertFalse(snapshot.particles.isEmpty)
    }

    func testParticleUsesVelocityGravityAndLifetime() throws {
        let particle = IParticleParticlePlan.fixture(
            origin: CGPoint(x: 10, y: 20),
            velocity: CGVector(dx: 100, dy: -50),
            gravity: 200,
            drag: 0,
            lifetime: 2
        )
        let value = try XCTUnwrap(IParticleSimulation.particleSnapshot(particle, age: 1))

        XCTAssertEqual(value.position.x, 110, accuracy: 0.001)
        XCTAssertEqual(value.position.y, 70, accuracy: 0.001)
        XCTAssertEqual(value.opacity, 0.5, accuracy: 0.001)
        XCTAssertNil(IParticleSimulation.particleSnapshot(particle, age: 2.001))
    }

    func testDragUsesFrameRateIndependentClosedForm() throws {
        let particle = IParticleParticlePlan.fixture(
            origin: .zero,
            velocity: CGVector(dx: 100, dy: -50),
            gravity: 200,
            drag: 2,
            lifetime: 3
        )
        let snapshot = try XCTUnwrap(IParticleSimulation.particleSnapshot(particle, age: 1))
        let decay = exp(-2.0)

        XCTAssertEqual(snapshot.position.x, 100 * (1 - decay) / 2, accuracy: 0.001)
        XCTAssertEqual(snapshot.position.y, (-50 - 100) * (1 - decay) / 2 + 100, accuracy: 0.001)
    }

    func testTrailContainsFiveOlderSamplesWithIncreasingOpacity() {
        let particle = IParticleParticlePlan.fixture(
            origin: .zero,
            velocity: CGVector(dx: 100, dy: -50),
            gravity: 200,
            drag: 0,
            lifetime: 2
        )

        let trail = IParticleSimulation.trailSnapshots(particle, age: 1, sampleCount: 5)

        XCTAssertEqual(trail.count, 5)
        XCTAssertTrue(zip(trail, trail.dropFirst()).allSatisfy { $0.opacity < $1.opacity })
        XCTAssertTrue(trail.allSatisfy { $0.position.x < 110 })
    }
}

private struct IParticleSimulationSequenceRandomSource: IParticleRandomSource {
    let values: [CGFloat]
    private var index = 0

    init(values: [CGFloat]) {
        self.values = values
    }

    mutating func nextUnitInterval() -> CGFloat {
        defer { index += 1 }
        return values[index % values.count]
    }
}
