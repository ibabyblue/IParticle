import UIKit

/// Rasterizes UIKit particle shapes into emitter-safe square images.
final class IParticleImageRenderer {
    /// Returns a tinted image for a shape, using a fallback when custom content fails.
    ///
    /// - Parameters:
    ///   - shape: The requested particle shape.
    ///   - fallback: The shape used when custom content cannot be resolved.
    ///   - color: The tint applied to the rendered content.
    ///   - size: The requested square side length in points.
    /// - Returns: A nonempty square image suitable for a layer's `contents`.
    func image(
        for shape: IParticleShape,
        fallback: IParticleShape,
        color: IParticleColor,
        size: CGFloat
    ) -> UIImage {
        let side = min(max(size.isFinite ? size : 1, 1), 512)
        if let image = render(shape, color: color, side: side) {
            return image
        }
        if let image = render(fallback, color: color, side: side) {
            return image
        }
        return render(.circle, color: color, side: side) ?? UIImage()
    }

    /// Resolves and rasterizes one shape without applying fallback behavior.
    private func render(
        _ shape: IParticleShape,
        color: IParticleColor,
        side: CGFloat
    ) -> UIImage? {
        switch shape.storage {
        case .heart:
            return renderBuiltIn(.heart, color: color, side: side)
        case .circle:
            return renderBuiltIn(.circle, color: color, side: side)
        case .star:
            return renderBuiltIn(.star, color: color, side: side)
        case let .systemSymbol(name):
            guard let image = UIImage(systemName: name) else { return nil }
            return render(image, color: color, side: side)
        case let .asset(name, bundle):
            guard let image = UIImage(named: name, in: bundle, compatibleWith: nil) else {
                return nil
            }
            return render(image, color: color, side: side)
        case let .image(image):
            guard image.size.width > 0, image.size.height > 0 else { return nil }
            return render(image, color: color, side: side)
        }
    }

    /// Draws a normalized package-owned vector path.
    private func renderBuiltIn(
        _ shape: IParticleShape,
        color: IParticleColor,
        side: CGFloat
    ) -> UIImage {
        let renderer = makeRenderer(side: side)
        return renderer.image { context in
            color.uiColor.setFill()
            let inset = side * 0.06
            let rect = CGRect(x: inset, y: inset, width: side - inset * 2, height: side - inset * 2)
            switch shape.storage {
            case .heart:
                heartPath(in: rect).fill()
            case .circle:
                UIBezierPath(ovalIn: rect).fill()
            case .star:
                starPath(in: rect).fill()
            default:
                context.cgContext.fillEllipse(in: rect)
            }
        }
    }

    /// Tints and aspect-fits caller-provided image content.
    private func render(
        _ image: UIImage,
        color: IParticleColor,
        side: CGFloat
    ) -> UIImage {
        let renderer = makeRenderer(side: side)
        return renderer.image { _ in
            let inset = side * 0.06
            let available = CGSize(width: side - inset * 2, height: side - inset * 2)
            let scale = min(available.width / image.size.width, available.height / image.size.height)
            let drawSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let rect = CGRect(
                x: (side - drawSize.width) / 2,
                y: (side - drawSize.height) / 2,
                width: drawSize.width,
                height: drawSize.height
            )
            image.withTintColor(color.uiColor, renderingMode: .alwaysOriginal).draw(in: rect)
        }
    }

    /// Creates a deterministic one-point-scale image renderer.
    private func makeRenderer(side: CGFloat) -> UIGraphicsImageRenderer {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
    }

    /// Creates a normalized filled heart path.
    private func heartPath(in rect: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.34 + rect.minY),
            controlPoint1: CGPoint(x: rect.width * 0.19 + rect.minX, y: rect.height * 0.78 + rect.minY),
            controlPoint2: CGPoint(x: rect.minX, y: rect.height * 0.55 + rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.height * 0.23 + rect.minY),
            controlPoint1: CGPoint(x: rect.minX, y: rect.height * 0.08 + rect.minY),
            controlPoint2: CGPoint(x: rect.width * 0.34 + rect.minX, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.34 + rect.minY),
            controlPoint1: CGPoint(x: rect.width * 0.66 + rect.minX, y: rect.minY),
            controlPoint2: CGPoint(x: rect.maxX, y: rect.height * 0.08 + rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            controlPoint1: CGPoint(x: rect.maxX, y: rect.height * 0.55 + rect.minY),
            controlPoint2: CGPoint(x: rect.width * 0.81 + rect.minX, y: rect.height * 0.78 + rect.minY)
        )
        path.close()
        return path
    }

    /// Creates a centered five-point star path.
    private func starPath(in rect: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * 0.43
        for index in 0..<10 {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * CGFloat.pi / 5
            let radius = index.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            index == 0 ? path.move(to: point) : path.addLine(to: point)
        }
        path.close()
        return path
    }
}
