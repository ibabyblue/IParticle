import CoreGraphics
import XCTest
@testable import IParticleView

final class IParticleEmitterRecipeTests: XCTestCase {
    func testRecipeMapsValuesIntoCanvasAndConfiguredRanges() {
        var random = IParticleSequenceRandomSource(
            values: [0, 1, 0.5, 0.25, 0.75]
        )
        let recipe = IParticleEmitterRecipe.make(
            configuration: IParticleRiseAndBurstConfiguration(
                spawnXRange: 0.2...0.8,
                burstYRange: 0.1...0.4,
                launchSizeRange: 20...40,
                launchDurationRange: 2...4,
                wobbleAmplitudeRange: 8...8,
                burstParticleCountRange: 24...24
            ).resolved,
            canvasSize: CGSize(width: 200, height: 400),
            random: &random
        )

        XCTAssertEqual(recipe.launchPoint.x, 40, accuracy: 0.001)
        XCTAssertEqual(recipe.burstPoint.y, 160, accuracy: 0.001)
        XCTAssertEqual(recipe.launchSize, 30, accuracy: 0.001)
        XCTAssertEqual(recipe.launchDuration, 2.5, accuracy: 0.001)
        XCTAssertEqual(recipe.wobbleAmplitude, 8, accuracy: 0.001)
        XCTAssertEqual(recipe.particleCount, 24)
    }

    func testGeneratedRecipesStayInsideResolvedRanges() {
        let configuration = IParticleRiseAndBurstConfiguration().resolved
        var random = IParticleSequenceRandomSource(
            values: [0, 0.1, 0.25, 0.5, 0.75, 0.9, 0.999]
        )

        for _ in 0..<100 {
            let recipe = IParticleEmitterRecipe.make(
                configuration: configuration,
                canvasSize: CGSize(width: 390, height: 844),
                random: &random
            )
            let launchXLowerBound = configuration.spawnXRange.lowerBound * 390
            let launchXUpperBound = configuration.spawnXRange.upperBound * 390
            let launchXRange = launchXLowerBound...launchXUpperBound
            let burstYLowerBound = configuration.burstYRange.lowerBound * 844
            let burstYUpperBound = configuration.burstYRange.upperBound * 844
            let burstYRange = burstYLowerBound...burstYUpperBound

            XCTAssertTrue(launchXRange.contains(recipe.launchPoint.x))
            XCTAssertTrue(burstYRange.contains(recipe.burstPoint.y))
            XCTAssertTrue(configuration.launchSizeRange ~= recipe.launchSize)
            XCTAssertTrue(
                configuration.launchDurationRange ~= recipe.launchDuration
            )
            XCTAssertTrue(
                configuration.wobbleAmplitudeRange ~= recipe.wobbleAmplitude
            )
            XCTAssertTrue(
                configuration.burstParticleCountRange ~= recipe.particleCount
            )
            XCTAssertTrue(configuration.particleSizeRange ~= recipe.particleSize)
            XCTAssertTrue(configuration.burstSpeedRange ~= recipe.burstSpeed)
            XCTAssertTrue(
                configuration.particleLifetimeRange ~= recipe.particleLifetime
            )
            XCTAssertEqual(recipe.gravity, 240)
        }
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
