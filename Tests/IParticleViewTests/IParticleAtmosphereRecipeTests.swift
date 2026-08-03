import CoreGraphics
import XCTest
@testable import IParticleView

final class IParticleAtmosphereRecipeTests: XCTestCase {
    func testDefaultRecipeUsesAreaDensityAndCaps() {
        let phone = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 390, height: 844),
            seed: 42
        )
        XCTAssertEqual(phone.sparkles.count, 73)
        XCTAssertEqual(phone.bubbles.count, 18)

        let large = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: 3,
                bubbleDensity: 3
            ).resolved,
            canvasSize: CGSize(width: 2_000, height: 2_000),
            seed: 42
        )
        XCTAssertEqual(large.sparkles.count, 320)
        XCTAssertEqual(large.bubbles.count, 32)
    }

    func testZeroDensityCreatesNoElements() {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: 0,
                bubbleDensity: 0
            ).resolved,
            canvasSize: CGSize(width: 390, height: 844),
            seed: 7
        )

        XCTAssertTrue(recipe.sparkles.isEmpty)
        XCTAssertTrue(recipe.bubbles.isEmpty)
    }

    func testSameSeedRebuildsSameNormalizedScene() {
        let first = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 320, height: 640),
            seed: 99
        )
        let second = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 640, height: 320),
            seed: 99
        )

        XCTAssertEqual(
            first.sparkles.first?.normalizedBasePosition,
            second.sparkles.first?.normalizedBasePosition
        )
        XCTAssertEqual(
            first.bubbles.first?.normalizedBasePosition,
            second.bubbles.first?.normalizedBasePosition
        )
    }

    func testGeneratedValuesStayInsideOwnedRangesAndRoles() {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration().resolved,
            canvasSize: CGSize(width: 390, height: 844),
            seed: 123
        )

        let centralSparkleCount = recipe.sparkles.filter {
            (0.10...0.90).contains($0.normalizedBasePosition.x)
                && (0.05...0.80).contains($0.normalizedBasePosition.y)
        }.count
        XCTAssertGreaterThanOrEqual(
            centralSparkleCount,
            Int(ceil(CGFloat(recipe.sparkles.count) * 0.75))
        )

        for sparkle in recipe.sparkles {
            XCTAssertTrue(sparkle.normalizedBasePosition.x.isFinite)
            XCTAssertTrue(sparkle.normalizedBasePosition.y.isFinite)
            XCTAssertTrue((0.8...3.3).contains(sparkle.size))
        }

        XCTAssertEqual(Set(recipe.bubbles.map(\.edge)), Set([
            .left,
            .right,
            .bottom,
            .topCorner,
        ]))
        for bubble in recipe.bubbles {
            XCTAssertTrue(bubble.normalizedBasePosition.x.isFinite)
            XCTAssertTrue(bubble.normalizedBasePosition.y.isFinite)
            XCTAssertTrue((38...118).contains(bubble.radius))
        }
    }
}
