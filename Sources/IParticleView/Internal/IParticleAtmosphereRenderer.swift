import QuartzCore
import UIKit

/// Builds persistent Core Animation layers for the UIKit atmosphere effect.
final class IParticleAtmosphereRenderer {
    /// Creates the complete transparent three-group layer tree for one recipe.
    ///
    /// - Parameter recipe: The deterministic atmosphere scene to render.
    /// - Returns: A clipped container sized to the recipe canvas.
    func makeContainerLayer(recipe: IParticleAtmosphereRecipe) -> CALayer {
        let container = CALayer()
        configure(container, recipe: recipe)
        return container
    }

    /// Starts one persistent atmosphere playback in a host layer.
    ///
    /// - Parameters:
    ///   - playback: The stable identity exposed by ``IParticleView``.
    ///   - state: Values retained for future size rebuilds.
    ///   - canvasSize: The current positive canvas size in points.
    ///   - hostLayer: The view-owned backing layer.
    /// - Returns: A record that remains active until explicitly cleaned up.
    func start(
        playback: IParticlePlayback,
        state: IParticleAtmospherePlaybackState,
        canvasSize: CGSize,
        in hostLayer: CALayer
    ) -> IParticlePlaybackRecord {
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: state.configuration,
            canvasSize: canvasSize,
            seed: state.seed
        )
        let container = makeContainerLayer(recipe: recipe)
        hostLayer.addSublayer(container)
        return IParticlePlaybackRecord(
            playback: playback,
            containerLayer: container,
            atmosphereState: state
        )
    }

    /// Rebuilds one atmosphere in place while preserving its playback identity.
    ///
    /// A record without atmosphere metadata is left unchanged.
    ///
    /// - Parameters:
    ///   - record: The active record to rebuild.
    ///   - canvasSize: The new positive canvas size in points.
    func rebuild(
        record: IParticlePlaybackRecord,
        canvasSize: CGSize
    ) {
        guard let state = record.atmosphereState else { return }
        let recipe = IParticleAtmosphereRecipe.make(
            configuration: state.configuration,
            canvasSize: canvasSize,
            seed: state.seed
        )
        record.containerLayer.removeAllAnimations()
        record.containerLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        configure(record.containerLayer, recipe: recipe)
    }

    /// Replaces one container's geometry, groups, and animations.
    private func configure(
        _ container: CALayer,
        recipe: IParticleAtmosphereRecipe
    ) {
        let bounds = CGRect(origin: .zero, size: recipe.canvasSize)
        container.frame = bounds
        container.bounds = bounds
        container.masksToBounds = true

        container.addSublayer(makeBubbles(recipe: recipe))
        container.addSublayer(makeSparkles(recipe: recipe))
        container.addSublayer(makeGlows(recipe: recipe))
    }

    /// Creates every drifting radial edge bubble.
    private func makeBubbles(recipe: IParticleAtmosphereRecipe) -> CALayer {
        let group = CALayer()
        group.name = "IParticle.atmosphere.bubbles"
        group.frame = CGRect(origin: .zero, size: recipe.canvasSize)
        for bubble in recipe.bubbles {
            group.addSublayer(makeBubble(bubble, recipe: recipe))
        }
        return group
    }

    /// Creates one boundary-lit bubble that fades inward without an outline.
    private func makeBubble(
        _ bubble: IParticleAtmosphereBubbleRecipe,
        recipe: IParticleAtmosphereRecipe
    ) -> CALayer {
        let diameter = bubble.radius * 2
        let bounds = CGRect(x: 0, y: 0, width: diameter, height: diameter)
        let basePosition = CGPoint(
            x: bubble.normalizedBasePosition.x * recipe.canvasSize.width,
            y: bubble.normalizedBasePosition.y * recipe.canvasSize.height
        )
        let layer = CALayer()
        layer.bounds = bounds
        layer.position = basePosition
        layer.opacity = Float(bubble.baseAlpha)

        let interior = CAGradientLayer()
        interior.type = .radial
        interior.frame = bounds
        interior.startPoint = CGPoint(x: 0.5, y: 0.5)
        interior.endPoint = CGPoint(x: 1, y: 1)
        let glow = recipe.configuration.glowColor
        interior.colors = [
            color(glow, alpha: 0),
            color(glow, alpha: 0),
            color(glow, alpha: recipe.configuration.glowIntensity),
        ]
        interior.locations = [0, 0.85, 1]
        let mask = CAShapeLayer()
        mask.path = UIBezierPath(ovalIn: bounds).cgPath
        interior.mask = mask
        layer.addSublayer(interior)

        let drift = CAKeyframeAnimation(keyPath: "position")
        drift.values = (0...8).map { step in
            let angle = CGFloat(step) / 8 * 2 * .pi + bubble.phase
            return CGPoint(
                x: basePosition.x + sin(angle) * bubble.driftAmplitude.dx,
                y: basePosition.y + cos(angle * 0.82) * bubble.driftAmplitude.dy
            )
        }
        drift.duration = max(16, 2 * .pi / TimeInterval(bubble.driftFrequency.dx))
        drift.repeatCount = .infinity
        drift.isRemovedOnCompletion = false
        layer.add(drift, forKey: "IParticle.atmosphere.bubbleDrift")

        let breathing = CAKeyframeAnimation(keyPath: "opacity")
        breathing.values = [
            bubble.baseAlpha * 0.65,
            bubble.baseAlpha,
            bubble.baseAlpha * 0.65,
        ]
        breathing.keyTimes = [0, 0.5, 1]
        breathing.duration = 2 * .pi / TimeInterval(bubble.breathingSpeed)
        breathing.repeatCount = .infinity
        breathing.isRemovedOnCompletion = false
        breathing.timeOffset = TimeInterval(bubble.breathingPhase / bubble.breathingSpeed)
        layer.add(breathing, forKey: "IParticle.atmosphere.bubbleBreathing")
        return layer
    }

    /// Creates every dot and four-point sparkle.
    private func makeSparkles(recipe: IParticleAtmosphereRecipe) -> CALayer {
        let group = CALayer()
        group.name = "IParticle.atmosphere.sparkles"
        group.frame = CGRect(origin: .zero, size: recipe.canvasSize)
        for sparkle in recipe.sparkles {
            group.addSublayer(makeSparkle(sparkle, recipe: recipe))
        }
        return group
    }

    /// Creates one glowing sparkle with drift and twinkle animations.
    private func makeSparkle(
        _ sparkle: IParticleAtmosphereSparkleRecipe,
        recipe: IParticleAtmosphereRecipe
    ) -> CALayer {
        let side = max(2, sparkle.size * (sparkle.kind == .fourPoint ? 3.2 : 1.8))
        let bounds = CGRect(x: 0, y: 0, width: side, height: side)
        let basePosition = CGPoint(
            x: sparkle.normalizedBasePosition.x * recipe.canvasSize.width,
            y: sparkle.normalizedBasePosition.y * recipe.canvasSize.height
        )
        let layer = CAShapeLayer()
        layer.bounds = bounds
        layer.position = basePosition
        layer.fillColor = sparkle.color.uiColor.cgColor
        layer.shadowColor = sparkle.color.uiColor.cgColor
        layer.shadowOpacity = 0.9
        layer.shadowRadius = max(2, sparkle.size * 2.5)
        layer.opacity = Float(sparkle.baseAlpha)
        switch sparkle.kind {
        case .dot:
            layer.path = UIBezierPath(ovalIn: bounds).cgPath
        case .fourPoint:
            layer.path = fourPointPath(in: bounds)
        }

        let drift = CAKeyframeAnimation(keyPath: "position")
        drift.values = (0...8).map { step in
            let angle = CGFloat(step) / 8 * 2 * .pi + sparkle.driftPhase
            return CGPoint(
                x: basePosition.x + sin(angle) * sparkle.driftAmplitude.dx,
                y: basePosition.y + cos(angle) * sparkle.driftAmplitude.dy
            )
        }
        drift.duration = 2 * .pi / 0.18
        drift.repeatCount = .infinity
        drift.isRemovedOnCompletion = false
        layer.add(drift, forKey: "IParticle.atmosphere.sparkleDrift")

        let twinkle = CAKeyframeAnimation(keyPath: "opacity")
        twinkle.values = [0.25, 1, 0.25]
        twinkle.keyTimes = [0, 0.5, 1]
        twinkle.duration = .pi / TimeInterval(sparkle.twinkleSpeed)
        twinkle.repeatCount = .infinity
        twinkle.isRemovedOnCompletion = false
        twinkle.timeOffset = TimeInterval(sparkle.phase / sparkle.twinkleSpeed)
        layer.add(twinkle, forKey: "IParticle.atmosphere.sparkleTwinkle")
        return layer
    }

    /// Creates the breathing top, side, bottom, and corner glow group.
    private func makeGlows(recipe: IParticleAtmosphereRecipe) -> CALayer {
        let size = recipe.canvasSize
        let group = CALayer()
        group.name = "IParticle.atmosphere.glows"
        group.frame = CGRect(origin: .zero, size: size)

        let bottom = linearGradient(
            frame: CGRect(x: 0, y: size.height * 0.38, width: size.width, height: size.height * 0.62),
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1),
            stops: [(0, 0), (0.45, 0.55), (0.78, 0.88), (1, 1)],
            recipe: recipe
        )
        addBreathing(bottom, low: 0.45, high: 1.15, recipe: recipe)
        group.addSublayer(bottom)

        let sideWidth = size.width * 0.42
        for isRight in [false, true] {
            let side = linearGradient(
                frame: CGRect(
                    x: isRight ? size.width - sideWidth : 0,
                    y: 0,
                    width: sideWidth,
                    height: size.height
                ),
                startPoint: CGPoint(x: isRight ? 1 : 0, y: 0.5),
                endPoint: CGPoint(x: isRight ? 0 : 1, y: 0.5),
                stops: [(0, 0.95), (0.35, 0.50), (1, 0)],
                recipe: recipe
            )
            addBreathing(side, low: 0.38, high: 1, recipe: recipe)
            group.addSublayer(side)
        }

        let top = linearGradient(
            frame: CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.36),
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1),
            stops: [(0, 0.90), (1, 0)],
            recipe: recipe
        )
        addBreathing(top, low: 0.20, high: 0.65, recipe: recipe)
        group.addSublayer(top)

        for isRight in [false, true] {
            let corner = radialGradient(
                frame: CGRect(origin: .zero, size: size),
                startPoint: CGPoint(x: isRight ? 1 : 0, y: 1),
                endPoint: CGPoint(
                    x: isRight ? 1 - size.width * 0.52 / max(size.width, 1) : size.width * 0.52 / max(size.width, 1),
                    y: 1 - size.width * 0.52 / max(size.height, 1)
                ),
                stops: [(0, 1), (0.45, 0.60), (1, 0)],
                color: recipe.configuration.glowColor,
                intensity: 1
            )
            let low: CGFloat = isRight ? 0.30 : 0.35
            let high: CGFloat = isRight ? 0.90 : 1
            addBreathing(corner, low: low, high: high, recipe: recipe)
            group.addSublayer(corner)
        }
        return group
    }

    /// Creates one package-colored linear gradient.
    private func linearGradient(
        frame: CGRect,
        startPoint: CGPoint,
        endPoint: CGPoint,
        stops: [(location: CGFloat, alpha: CGFloat)],
        recipe: IParticleAtmosphereRecipe
    ) -> CAGradientLayer {
        let layer = CAGradientLayer()
        layer.frame = frame
        layer.startPoint = startPoint
        layer.endPoint = endPoint
        layer.colors = stops.map {
            color(
                recipe.configuration.glowColor,
                alpha: $0.alpha
            )
        }
        layer.locations = stops.map { NSNumber(value: Double($0.location)) }
        return layer
    }

    /// Creates one package-colored radial gradient.
    private func radialGradient(
        frame: CGRect,
        startPoint: CGPoint,
        endPoint: CGPoint,
        stops: [(location: CGFloat, alpha: CGFloat)],
        color source: IParticleColor,
        intensity: CGFloat
    ) -> CAGradientLayer {
        let layer = CAGradientLayer()
        layer.type = .radial
        layer.frame = frame
        layer.startPoint = startPoint
        layer.endPoint = endPoint
        layer.colors = stops.map { color(source, alpha: $0.alpha * intensity) }
        layer.locations = stops.map { NSNumber(value: Double($0.location)) }
        return layer
    }

    /// Adds a full-cycle opacity breathing animation to one glow.
    private func addBreathing(
        _ layer: CALayer,
        low: CGFloat,
        high: CGFloat,
        recipe: IParticleAtmosphereRecipe
    ) {
        layer.opacity = Float(clamp(low * recipe.configuration.glowIntensity))
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = clamp(low * recipe.configuration.glowIntensity)
        animation.toValue = clamp(high * recipe.configuration.glowIntensity)
        animation.duration = recipe.configuration.breathingDuration / 2
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        layer.add(animation, forKey: "IParticle.atmosphere.glowBreathing")
    }

    /// Creates a symmetric four-point star path.
    private func fourPointPath(in bounds: CGRect) -> CGPath {
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: center.x, y: bounds.minY))
        path.addLine(to: CGPoint(x: center.x + bounds.width * 0.12, y: center.y - bounds.height * 0.12))
        path.addLine(to: CGPoint(x: bounds.maxX, y: center.y))
        path.addLine(to: CGPoint(x: center.x + bounds.width * 0.12, y: center.y + bounds.height * 0.12))
        path.addLine(to: CGPoint(x: center.x, y: bounds.maxY))
        path.addLine(to: CGPoint(x: center.x - bounds.width * 0.12, y: center.y + bounds.height * 0.12))
        path.addLine(to: CGPoint(x: bounds.minX, y: center.y))
        path.addLine(to: CGPoint(x: center.x - bounds.width * 0.12, y: center.y - bounds.height * 0.12))
        path.close()
        return path.cgPath
    }

    /// Creates one alpha-adjusted package color.
    private func color(_ value: IParticleColor, alpha: CGFloat) -> CGColor {
        UIColor(
            red: value.red,
            green: value.green,
            blue: value.blue,
            alpha: clamp(value.alpha * alpha)
        ).cgColor
    }

    /// Creates one darkened and alpha-adjusted package color.
    private func color(
        _ value: IParticleColor,
        darkness: CGFloat,
        alpha: CGFloat
    ) -> CGColor {
        UIColor(
            red: value.red * darkness,
            green: value.green * darkness,
            blue: value.blue * darkness,
            alpha: clamp(alpha)
        ).cgColor
    }

    /// Clamps an opacity to Core Animation's supported interval.
    private func clamp(_ value: CGFloat) -> CGFloat {
        min(max(value, 0), 1)
    }
}
