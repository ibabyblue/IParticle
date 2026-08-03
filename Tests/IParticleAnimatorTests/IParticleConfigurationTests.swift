import CoreGraphics
import XCTest
@testable import IParticleAnimator

final class IParticleConfigurationTests: XCTestCase {
    func testDefaultsMatchSwiftUIContract() {
        let value = IParticleRiseAndBurstConfiguration()

        XCTAssertEqual(value.spawnXRange, 0.15...0.85)
        XCTAssertEqual(value.burstYRange, 0.15...0.50)
        XCTAssertEqual(value.launchSizeRange, 24...48)
        XCTAssertEqual(value.launchDurationRange, 0.6...0.9)
        XCTAssertEqual(value.wobbleAmplitudeRange, 10...18)
        XCTAssertEqual(value.colors, [.rose])
        XCTAssertEqual(value.burstParticleCountRange, 20...33)
        XCTAssertEqual(value.drag, 1.8)
        XCTAssertEqual(value.trailSampleCount, 5)
    }

    func testResolutionIsIndependentAndSafe() {
        let value = IParticleRiseAndBurstConfiguration(
            colors: [],
            spawnXRange: -2...3,
            burstYRange: 0.9...2,
            launchSizeRange: 0...900,
            launchDurationRange: 0.01...90,
            wobbleAmplitudeRange: 0...900,
            burstParticleCountRange: -4...400,
            particleSizeRange: 0...900,
            burstSpeedRange: -1...3_000,
            gravity: .infinity,
            drag: -12,
            particleLifetimeRange: -Double.infinity...2,
            trailSampleCount: 40
        ).resolved

        XCTAssertEqual(value.colors, [.rose])
        XCTAssertEqual(value.spawnXRange, 0...1)
        XCTAssertEqual(value.burstYRange, 0.9...1)
        XCTAssertEqual(value.launchSizeRange, 1...512)
        XCTAssertEqual(value.launchDurationRange, 0.1...30)
        XCTAssertEqual(value.wobbleAmplitudeRange, 1...512)
        XCTAssertEqual(value.burstParticleCountRange, 1...200)
        XCTAssertEqual(value.particleSizeRange, 1...512)
        XCTAssertEqual(value.burstSpeedRange, 0...2_000)
        XCTAssertEqual(value.gravity, 240)
        XCTAssertEqual(value.drag, 0)
        XCTAssertEqual(value.particleLifetimeRange, 0.8...1.2)
        XCTAssertEqual(value.trailSampleCount, 12)
    }

    func testEffectStoresSwiftUIConfiguration() {
        let effect = IParticleEffect.riseAndBurst(
            .init(burstParticleCountRange: 17...17)
        )

        guard case let .riseAndBurst(configuration) = effect.storage else {
            return XCTFail("Expected SwiftUI rise-and-burst storage")
        }
        XCTAssertEqual(configuration.burstParticleCountRange, 17...17)
    }

    func testAtmosphereDefaultsMatchSwiftUIContract() {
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

    func testAtmosphereResolutionIsIndependentAndSafe() {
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

    func testAtmosphereFactoryStoresSwiftUIConfiguration() {
        let effect = IParticleEffect.atmosphere(.init(glowIntensity: 1.5))

        guard case let .atmosphere(configuration) = effect.storage else {
            return XCTFail("Expected SwiftUI atmosphere storage")
        }
        XCTAssertEqual(configuration.glowIntensity, 1.5)
    }
}
