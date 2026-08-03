import CoreGraphics
import XCTest
@testable import IParticleView

final class IParticleConfigurationTests: XCTestCase {
    func testDefaultsMatchUIKitContract() {
        let value = IParticleRiseAndBurstConfiguration()

        XCTAssertEqual(value.spawnXRange, 0.15...0.85)
        XCTAssertEqual(value.burstYRange, 0.15...0.50)
        XCTAssertEqual(value.launchSizeRange, 24...48)
        XCTAssertEqual(value.launchDurationRange, 0.6...0.9)
        XCTAssertEqual(value.wobbleAmplitudeRange, 40...72)
        XCTAssertEqual(value.burstParticleCountRange, 20...33)
        XCTAssertEqual(value.particleSizeRange, 4...10)
        XCTAssertEqual(value.burstSpeedRange, 140...300)
        XCTAssertEqual(value.gravity, 240)
        XCTAssertEqual(value.particleLifetimeRange, 0.8...1.2)
    }

    func testResolutionClampsFiniteValuesAndFallsBackForInfinity() {
        let value = IParticleRiseAndBurstConfiguration(
            colors: [],
            spawnXRange: -2...3,
            burstYRange: 0.9...2,
            launchSizeRange: -5...2,
            launchDurationRange: 0...(.infinity),
            wobbleAmplitudeRange: -2...3_000,
            burstParticleCountRange: -4...500,
            particleSizeRange: -10...1_000,
            burstSpeedRange: -10...3_000,
            gravity: .infinity,
            particleLifetimeRange: (-.infinity)...0
        ).resolved

        XCTAssertEqual(value.colors, [.rose, .pink, .purple])
        XCTAssertEqual(value.spawnXRange, 0...1)
        XCTAssertEqual(value.burstYRange, 0.9...1)
        XCTAssertEqual(value.launchSizeRange, 1...2)
        XCTAssertEqual(value.launchDurationRange, 0.6...0.9)
        XCTAssertEqual(value.wobbleAmplitudeRange, 1...512)
        XCTAssertEqual(value.burstParticleCountRange, 1...200)
        XCTAssertEqual(value.particleSizeRange, 1...512)
        XCTAssertEqual(value.burstSpeedRange, 0...2_000)
        XCTAssertEqual(value.gravity, 240)
        XCTAssertEqual(value.particleLifetimeRange, 0.8...1.2)
    }

    func testEffectFactoryStoresUIKitConfiguration() {
        let effect = IParticleEffect.riseAndBurst(
            .init(burstParticleCountRange: 22...22)
        )

        guard case let .riseAndBurst(configuration) = effect.storage else {
            return XCTFail("Expected rise-and-burst effect")
        }
        XCTAssertEqual(configuration.burstParticleCountRange, 22...22)
    }

    func testAtmosphereDefaultsMatchUIKitContract() {
        let value = IParticleAtmosphereConfiguration()

        XCTAssertEqual(
            value.glowColor,
            .init(red: 220 / 255, green: 70 / 255, blue: 105 / 255)
        )
        XCTAssertEqual(value.sparkleColors, [.white, .palePink])
        XCTAssertEqual(value.sparkleDensity, 1)
        XCTAssertEqual(value.bubbleDensity, 1)
        XCTAssertEqual(value.glowIntensity, 1)
        XCTAssertEqual(value.breathingDuration, 5)
    }

    func testAtmosphereResolutionClampsAndFallsBack() {
        let resolved = IParticleAtmosphereConfiguration(
            sparkleColors: [],
            sparkleDensity: .infinity,
            bubbleDensity: -1,
            glowIntensity: 9,
            breathingDuration: .nan
        ).resolved

        XCTAssertEqual(resolved.sparkleColors, [.white])
        XCTAssertEqual(resolved.sparkleDensity, 1)
        XCTAssertEqual(resolved.bubbleDensity, 0)
        XCTAssertEqual(resolved.glowIntensity, 2)
        XCTAssertEqual(resolved.breathingDuration, 5)
    }

    func testAtmosphereFactoryStoresUIKitConfiguration() {
        let effect = IParticleEffect.atmosphere(.init(sparkleDensity: 2))

        guard case let .atmosphere(configuration) = effect.storage else {
            return XCTFail("Expected UIKit atmosphere storage")
        }
        XCTAssertEqual(configuration.sparkleDensity, 2)
    }
}
