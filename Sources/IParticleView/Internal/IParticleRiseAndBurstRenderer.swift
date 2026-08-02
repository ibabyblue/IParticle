import QuartzCore
import UIKit

/// Builds and schedules the UIKit rise-and-burst Core Animation layers.
final class IParticleRiseAndBurstRenderer {
    /// The one-shot interval during which cells emit particles.
    private let emissionDuration: TimeInterval = 0.08

    /// Rasterizes package and caller-provided shapes.
    private let imageRenderer = IParticleImageRenderer()

    /// Creates the configured point emitter for one recipe.
    ///
    /// - Parameter recipe: The finite values selected for this playback.
    /// - Returns: A three-role `CAEmitterLayer` ready to add at burst time.
    func makeEmitterLayer(recipe: IParticleEmitterRecipe) -> CAEmitterLayer {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = recipe.burstPoint
        emitter.emitterSize = .zero
        emitter.emitterShape = .point
        emitter.emitterMode = .points
        emitter.renderMode = .additive
        emitter.preservesDepth = false

        let palette = recipe.configuration.colors
        let primaryColor = palette[0]
        let sparkColor = palette[palette.count > 1 ? 1 : 0]
        let trailColor = palette[palette.count > 2 ? 2 : 0]
        let roleCount: Float = 3
        let birthRate = Float(recipe.particleCount) / roleCount / Float(emissionDuration)

        let primary = makeCell(
            image: imageRenderer.image(
                for: recipe.configuration.burstShape,
                fallback: recipe.configuration.fallbackShape,
                color: primaryColor,
                size: recipe.particleSize
            ),
            recipe: recipe,
            birthRate: birthRate,
            lifetimeScale: 1,
            velocityScale: 1,
            contentScale: 1
        )
        let spark = makeCell(
            image: imageRenderer.image(
                for: .circle,
                fallback: .circle,
                color: sparkColor,
                size: max(2, recipe.particleSize * 0.55)
            ),
            recipe: recipe,
            birthRate: birthRate,
            lifetimeScale: 0.72,
            velocityScale: 1.15,
            contentScale: 0.7
        )
        let trail = makeCell(
            image: imageRenderer.image(
                for: .circle,
                fallback: .circle,
                color: trailColor,
                size: max(1, recipe.particleSize * 0.32)
            ),
            recipe: recipe,
            birthRate: birthRate,
            lifetimeScale: 0.42,
            velocityScale: 0.82,
            contentScale: 0.45
        )
        emitter.emitterCells = [primary, spark, trail]
        return emitter
    }

    /// Starts one launch and schedules its burst and cleanup.
    ///
    /// - Parameters:
    ///   - playback: The identity exposed to the caller.
    ///   - recipe: The selected finite effect values.
    ///   - hostLayer: The animation view's backing layer.
    ///   - completion: Called after natural cleanup.
    /// - Returns: A record retaining all owned animation state.
    func start(
        playback: IParticlePlayback,
        recipe: IParticleEmitterRecipe,
        in hostLayer: CALayer,
        completion: @escaping (IParticlePlayback) -> Void
    ) -> IParticlePlaybackRecord {
        let container = CALayer()
        container.frame = hostLayer.bounds
        container.masksToBounds = true
        hostLayer.addSublayer(container)

        let record = IParticlePlaybackRecord(playback: playback, containerLayer: container)
        let launchLayer = makeLaunchLayer(recipe: recipe)
        container.addSublayer(launchLayer)
        animateLaunch(layer: launchLayer, recipe: recipe)

        let burst = DispatchWorkItem { [weak self, weak record] in
            guard let self, let record, !record.isCancelled else { return }
            launchLayer.removeFromSuperlayer()
            let emitter = self.makeEmitterLayer(recipe: recipe)
            record.emitterLayer = emitter
            container.addSublayer(emitter)

            let cutoff = DispatchWorkItem { [weak record, weak emitter] in
                guard let record, !record.isCancelled else { return }
                emitter?.birthRate = 0
            }
            record.add(cutoff)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + self.emissionDuration,
                execute: cutoff
            )
        }
        record.add(burst)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + recipe.launchDuration,
            execute: burst
        )

        let totalDuration = recipe.launchDuration
            + recipe.particleLifetime
            + emissionDuration
            + 0.35
        let cleanup = DispatchWorkItem { [weak record] in
            guard let record, !record.isCancelled else { return }
            completion(record.playback)
        }
        record.add(cleanup)
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration, execute: cleanup)
        return record
    }

    /// Creates a configured emitter cell for one visual role.
    private func makeCell(
        image: UIImage,
        recipe: IParticleEmitterRecipe,
        birthRate: Float,
        lifetimeScale: Float,
        velocityScale: CGFloat,
        contentScale: CGFloat
    ) -> CAEmitterCell {
        let cell = CAEmitterCell()
        cell.contents = image.cgImage
        cell.birthRate = birthRate
        cell.lifetime = Float(recipe.particleLifetime) * lifetimeScale
        cell.lifetimeRange = cell.lifetime * 0.18
        cell.velocity = recipe.burstSpeed * velocityScale
        cell.velocityRange = recipe.burstSpeed * 0.35
        cell.emissionLongitude = -.pi / 2
        cell.emissionRange = .pi * 2
        cell.yAcceleration = recipe.gravity
        cell.scale = contentScale
        cell.scaleRange = contentScale * 0.3
        cell.scaleSpeed = -contentScale * 0.35
        cell.spinRange = .pi * 2
        cell.alphaSpeed = -1 / max(cell.lifetime, 0.1)
        return cell
    }

    /// Creates the shape that travels from below the canvas to the burst point.
    private func makeLaunchLayer(recipe: IParticleEmitterRecipe) -> CALayer {
        let image = imageRenderer.image(
            for: recipe.configuration.launchShape,
            fallback: recipe.configuration.fallbackShape,
            color: recipe.configuration.colors[0],
            size: recipe.launchSize
        )
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: recipe.launchSize, height: recipe.launchSize)
        layer.position = recipe.launchPoint
        layer.contents = image.cgImage
        layer.contentsGravity = .resizeAspect
        layer.shadowColor = recipe.configuration.colors[0].uiColor.cgColor
        layer.shadowOpacity = 0.7
        layer.shadowRadius = 8
        return layer
    }

    /// Animates the launch layer on a sampled, laterally wobbling path.
    private func animateLaunch(layer: CALayer, recipe: IParticleEmitterRecipe) {
        let path = UIBezierPath()
        path.move(to: recipe.launchPoint)
        let verticalDistance = recipe.launchPoint.y - recipe.burstPoint.y
        let first = CGPoint(
            x: recipe.launchPoint.x + recipe.wobbleAmplitude,
            y: recipe.launchPoint.y - verticalDistance * 0.35
        )
        let second = CGPoint(
            x: recipe.launchPoint.x - recipe.wobbleAmplitude,
            y: recipe.launchPoint.y - verticalDistance * 0.72
        )
        path.addCurve(to: recipe.burstPoint, controlPoint1: first, controlPoint2: second)

        let position = CAKeyframeAnimation(keyPath: "position")
        position.path = path.cgPath
        position.duration = recipe.launchDuration
        position.timingFunction = CAMediaTimingFunction(name: .easeOut)

        let group = CAAnimationGroup()
        group.animations = [position]
        group.duration = recipe.launchDuration
        group.isRemovedOnCompletion = false
        group.fillMode = .forwards
        layer.add(group, forKey: "IParticle.launch")
    }

}
