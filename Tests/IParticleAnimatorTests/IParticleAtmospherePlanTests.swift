import CoreGraphics
import Foundation
import XCTest
@testable import IParticleAnimator

final class IParticleAtmospherePlanTests: XCTestCase {
    func testAtmospherePlanUsesAreaCountsAndStableSeed() {
        let first = IParticleAtmospherePlan.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 390, height: 844),
            startDate: Date(timeIntervalSinceReferenceDate: 100),
            seed: 42
        )
        let resized = IParticleAtmospherePlan.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 844, height: 390),
            startDate: first.startDate,
            seed: 42
        )

        XCTAssertEqual(first.sparkles.count, 73)
        XCTAssertEqual(first.bubbles.count, 18)
        XCTAssertEqual(
            first.sparkles.first?.normalizedBasePosition,
            resized.sparkles.first?.normalizedBasePosition
        )
    }

    func testAtmospherePlanCapsLargeCounts() {
        let plan = makePlan(
            size: CGSize(width: 2_000, height: 2_000),
            density: 3,
            seed: 1
        )

        XCTAssertEqual(plan.sparkles.count, 320)
        XCTAssertEqual(plan.bubbles.count, 32)
    }

    func testAtmospherePlanSupportsZeroDensity() {
        let plan = makePlan(
            size: CGSize(width: 390, height: 844),
            density: 0,
            seed: 1
        )

        XCTAssertTrue(plan.sparkles.isEmpty)
        XCTAssertTrue(plan.bubbles.isEmpty)
    }

    func testAtmospherePlanKeepsFiniteNormalizedValuesAndRoles() {
        let plan = makePlan(
            size: CGSize(width: 390, height: 844),
            density: 1,
            seed: 8
        )

        XCTAssertTrue(plan.sparkles.allSatisfy {
            $0.normalizedBasePosition.x.isFinite
                && $0.normalizedBasePosition.y.isFinite
        })
        XCTAssertGreaterThanOrEqual(
            plan.sparkles.filter(\.usesCentralUpperZone).count,
            Int(Double(plan.sparkles.count) * 0.75)
        )
        XCTAssertEqual(
            Set(plan.bubbles.map(\.edge)),
            Set(IParticleAtmosphereBubbleEdge.allCases)
        )
        XCTAssertEqual(plan.startDate, Date(timeIntervalSinceReferenceDate: 100))
        XCTAssertEqual(plan.seed, 8)
    }

    private func makePlan(
        size: CGSize,
        density: CGFloat,
        seed: UInt64
    ) -> IParticleAtmospherePlan {
        IParticleAtmospherePlan.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: density,
                bubbleDensity: density
            ).resolved,
            canvasSize: size,
            startDate: Date(timeIntervalSinceReferenceDate: 100),
            seed: seed
        )
    }
}
