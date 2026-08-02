import CoreGraphics
import Foundation
import XCTest
@testable import IParticleAnimator

final class IParticlePlannerTests: XCTestCase {
    func testPlannerMapsSequenceIntoCanvasPlan() {
        var random = IParticleSequenceRandomSource(values: [0, 1, 0.5, 0.25, 0.75])
        let plan = IParticleRiseAndBurstPlan.make(
            configuration: IParticleRiseAndBurstConfiguration(
                spawnXRange: 0.2...0.8,
                burstYRange: 0.1...0.4,
                launchSizeRange: 20...40,
                launchDurationRange: 2...4,
                burstParticleCountRange: 2...2
            ).resolved,
            canvasSize: CGSize(width: 200, height: 400),
            startDate: Date(timeIntervalSinceReferenceDate: 10),
            random: &random
        )

        XCTAssertEqual(plan.launchPoint.x, 40, accuracy: 0.001)
        XCTAssertEqual(plan.burstPoint.y, 160, accuracy: 0.001)
        XCTAssertEqual(plan.launchSize, 30, accuracy: 0.001)
        XCTAssertEqual(plan.launchDuration, 2.5, accuracy: 0.001)
        XCTAssertEqual(plan.particles.count, 2)
        XCTAssertEqual(plan.startDate, Date(timeIntervalSinceReferenceDate: 10))
    }

    func testGeneratedPlansStayInsideSwiftUIRanges() {
        let configuration = IParticleRiseAndBurstConfiguration().resolved
        var random = IParticleSequenceRandomSource(values: [0, 0.1, 0.25, 0.5, 0.75, 0.9, 0.999])

        for offset in 0..<100 {
            let plan = IParticleRiseAndBurstPlan.make(
                configuration: configuration,
                canvasSize: CGSize(width: 390, height: 844),
                startDate: Date(timeIntervalSinceReferenceDate: TimeInterval(offset)),
                random: &random
            )
            let launchRange = (configuration.spawnXRange.lowerBound * 390)...(configuration.spawnXRange.upperBound * 390)
            let burstRange = (configuration.burstYRange.lowerBound * 844)...(configuration.burstYRange.upperBound * 844)
            XCTAssertTrue(launchRange ~= plan.launchPoint.x)
            XCTAssertTrue(burstRange ~= plan.burstPoint.y)
            XCTAssertTrue(configuration.launchSizeRange ~= plan.launchSize)
            XCTAssertTrue(configuration.launchDurationRange ~= plan.launchDuration)
            XCTAssertTrue(configuration.wobbleAmplitudeRange ~= plan.wobbleAmplitude)
            XCTAssertTrue(configuration.burstParticleCountRange ~= plan.particles.count)
            XCTAssertTrue(plan.particles.allSatisfy { configuration.particleSizeRange ~= $0.size })
            XCTAssertTrue(plan.particles.allSatisfy { configuration.particleLifetimeRange ~= $0.lifetime })
        }
    }

    func testBurstParticlesKeepTheLaunchColor() {
        let configuration = IParticleRiseAndBurstConfiguration(
            colors: [.pink, .purple],
            burstParticleCountRange: 6...6
        ).resolved
        var random = IParticleSequenceRandomSource(values: [0, 0.25, 0.5, 0.75, 0.999])

        let plan = IParticleRiseAndBurstPlan.make(
            configuration: configuration,
            canvasSize: CGSize(width: 390, height: 844),
            startDate: Date(timeIntervalSinceReferenceDate: 0),
            random: &random
        )

        XCTAssertEqual(plan.launchColor, .pink)
        XCTAssertTrue(plan.particles.allSatisfy { $0.color == plan.launchColor })
    }
}

private struct IParticleSequenceRandomSource: IParticleRandomSource {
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
