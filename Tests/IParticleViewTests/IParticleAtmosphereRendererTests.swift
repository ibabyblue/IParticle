import QuartzCore
import XCTest
@testable import IParticleView

final class IParticleAtmosphereRendererTests: XCTestCase {
    func testContainerUsesOwnedLayerGroupOrder() {
        let container = makeContainer()
        defer { container.removeFromSuperlayer() }

        XCTAssertEqual(
            container.sublayers?.compactMap(\.name),
            [
                "IParticle.atmosphere.bubbles",
                "IParticle.atmosphere.sparkles",
                "IParticle.atmosphere.glows",
            ]
        )
        XCTAssertTrue(container.masksToBounds)
        XCTAssertFalse(descendants(of: container).contains { $0 is CAEmitterLayer })
    }

    func testBubblesUseRadialInteriorsWithoutShapeRims() throws {
        let container = makeContainer()
        let bubbles = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.bubbles" }
        )

        XCTAssertEqual(bubbles.sublayers?.count, 2)
        for bubble in bubbles.sublayers ?? [] {
            XCTAssertTrue(bubble.sublayers?.contains {
                ($0 as? CAGradientLayer)?.type == .radial
            } ?? false)
            XCTAssertFalse(
                descendants(of: bubble).contains { $0 is CAShapeLayer }
            )
            XCTAssertNotNil(bubble.animation(forKey: "IParticle.atmosphere.bubbleDrift"))
            XCTAssertNotNil(bubble.animation(forKey: "IParticle.atmosphere.bubbleBreathing"))
        }
    }

    func testBubbleGradientFadesFromOuterBoundaryIntoTransparentInterior() throws {
        let container = makeContainer()
        let bubbles = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.bubbles" }
        )
        let bubble = try XCTUnwrap(bubbles.sublayers?.first)
        let gradient = try XCTUnwrap(bubble.sublayers?.first as? CAGradientLayer)
        let locations = try XCTUnwrap(gradient.locations?.map(\.doubleValue))
        let alphas = try XCTUnwrap(gradient.colors).map {
            ($0 as! CGColor).alpha
        }

        XCTAssertEqual(locations, [0, 0.85, 1])
        XCTAssertEqual(alphas.count, 3)
        for (actual, expected) in zip(alphas, [CGFloat(0), 0, 1]) {
            XCTAssertEqual(actual, expected, accuracy: 0.001)
        }
        let breathing = try XCTUnwrap(
            bubble.animation(forKey: "IParticle.atmosphere.bubbleBreathing")
                as? CAKeyframeAnimation
        )
        let breathingValues = try XCTUnwrap(breathing.values as? [NSNumber])
            .map(\.doubleValue)
        let baseAlpha = Double(bubble.opacity)
        for (actual, expected) in zip(
            breathingValues,
            [baseAlpha * 0.65, baseAlpha, baseAlpha * 0.65]
        ) {
            XCTAssertEqual(actual, expected, accuracy: 0.001)
        }
    }

    func testGlowsBreatheForConfiguredFullCycle() throws {
        let container = makeContainer()
        let glows = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.glows" }
        )
        let animations = (glows.sublayers ?? []).compactMap {
            $0.animation(forKey: "IParticle.atmosphere.glowBreathing")
                as? CABasicAnimation
        }

        XCTAssertFalse(animations.isEmpty)
        for animation in animations {
            XCTAssertEqual(animation.keyPath, "opacity")
            XCTAssertEqual(animation.duration, 2.5, accuracy: 0.001)
            XCTAssertTrue(animation.autoreverses)
            XCTAssertEqual(animation.repeatCount, .infinity)
        }
    }

    func testSparklesUseRepeatingDriftAndTwinkleAnimations() throws {
        let container = makeContainer()
        let sparkles = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.sparkles" }
        )

        XCTAssertEqual(sparkles.sublayers?.count, 2)
        for sparkle in sparkles.sublayers ?? [] {
            let drift = try XCTUnwrap(
                sparkle.animation(forKey: "IParticle.atmosphere.sparkleDrift")
            )
            let twinkle = try XCTUnwrap(
                sparkle.animation(forKey: "IParticle.atmosphere.sparkleTwinkle")
            )
            XCTAssertEqual(drift.repeatCount, .infinity)
            XCTAssertEqual(twinkle.repeatCount, .infinity)
        }
    }

    func testEdgeGlowGradientPreservesConfiguredColorAlpha() throws {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                glowColor: IParticleColor(
                    red: 220 / 255,
                    green: 70 / 255,
                    blue: 105 / 255,
                    alpha: 0.1
                ),
                sparkleDensity: 0,
                bubbleDensity: 0
            ).resolved,
            canvasSize: CGSize(width: 100, height: 100),
            seed: 42
        )
        let container = IParticleAtmosphereRenderer().makeContainerLayer(
            recipe: recipe
        )
        let glows = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.glows" }
        )
        let bottom = try XCTUnwrap(glows.sublayers?.first as? CAGradientLayer)
        let alphas = try XCTUnwrap(bottom.colors).map {
            ($0 as! CGColor).alpha
        }

        XCTAssertEqual(try XCTUnwrap(alphas.last), 0.1, accuracy: 0.001)
    }

    func testGlowIntensityIsAppliedOnceByBreathingOpacity() throws {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: 0,
                bubbleDensity: 0,
                glowIntensity: 0.5
            ).resolved,
            canvasSize: CGSize(width: 100, height: 100),
            seed: 42
        )
        let container = IParticleAtmosphereRenderer().makeContainerLayer(
            recipe: recipe
        )
        let glows = try XCTUnwrap(
            container.sublayers?.first { $0.name == "IParticle.atmosphere.glows" }
        )
        let bottom = try XCTUnwrap(glows.sublayers?.first as? CAGradientLayer)
        let fullIntensityRecipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: 0,
                bubbleDensity: 0,
                glowIntensity: 1
            ).resolved,
            canvasSize: CGSize(width: 100, height: 100),
            seed: 42
        )
        let fullIntensityContainer = IParticleAtmosphereRenderer()
            .makeContainerLayer(recipe: fullIntensityRecipe)
        let fullIntensityGlows = try XCTUnwrap(
            fullIntensityContainer.sublayers?.first {
                $0.name == "IParticle.atmosphere.glows"
            }
        )
        let fullIntensityBottom = try XCTUnwrap(
            fullIntensityGlows.sublayers?.first as? CAGradientLayer
        )
        let breathing = try XCTUnwrap(
            bottom.animation(forKey: "IParticle.atmosphere.glowBreathing")
                as? CABasicAnimation
        )
        let highOpacity = try XCTUnwrap(breathing.toValue as? NSNumber)

        XCTAssertTrue(
            NSArray(array: bottom.colors ?? []).isEqual(
                to: fullIntensityBottom.colors ?? []
            )
        )
        XCTAssertEqual(highOpacity.doubleValue, 0.575, accuracy: 0.001)
    }

    private func makeContainer() -> CALayer {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: IParticleAtmosphereConfiguration(
                sparkleDensity: 1,
                bubbleDensity: 0.2
            ).resolved,
            canvasSize: CGSize(width: 100, height: 100),
            seed: 42
        )
        XCTAssertEqual(recipe.sparkles.count, 2)
        XCTAssertEqual(recipe.bubbles.count, 2)
        return IParticleAtmosphereRenderer().makeContainerLayer(recipe: recipe)
    }

    private func descendants(of layer: CALayer) -> [CALayer] {
        let children = layer.sublayers ?? []
        return children + children.flatMap(descendants(of:))
    }
}
