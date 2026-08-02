import SwiftUI

/// Draws frame snapshots using SwiftUI `GraphicsContext` primitives.
enum IParticleCanvasShapeRenderer {
    /// Draws one complete plan frame without mutating model state.
    static func draw(
        _ snapshot: IParticleRiseAndBurstFrameSnapshot,
        fallback: IParticleShape,
        in context: inout GraphicsContext
    ) {
        snapshot.trails.forEach { draw($0, fallback: fallback, in: &context) }
        snapshot.particles.forEach { draw($0, fallback: fallback, in: &context) }
        if let launch = snapshot.launch {
            draw(launch, fallback: fallback, in: &context)
        }
    }

    /// Draws one rotated and tinted particle shape.
    private static func draw(
        _ snapshot: IParticleDrawableSnapshot,
        fallback: IParticleShape,
        in context: inout GraphicsContext
    ) {
        var local = context
        local.opacity = Double(snapshot.frame.opacity)
        local.translateBy(x: snapshot.frame.position.x, y: snapshot.frame.position.y)
        local.rotate(by: .radians(Double(snapshot.frame.rotation)))
        let side = snapshot.size * snapshot.frame.scale
        let rect = CGRect(x: -side / 2, y: -side / 2, width: side, height: side)
        draw(shape: snapshot.shape, fallback: fallback, color: snapshot.color, rect: rect, in: &local)
    }

    /// Draws a built-in path or resolved SwiftUI image.
    private static func draw(
        shape: IParticleShape,
        fallback: IParticleShape,
        color: IParticleColor,
        rect: CGRect,
        in context: inout GraphicsContext
    ) {
        switch shape.storage {
        case .heart:
            context.fill(heartPath(in: rect), with: .color(color.color))
        case .circle:
            context.fill(Path(ellipseIn: rect), with: .color(color.color))
        case .star:
            context.fill(starPath(in: rect), with: .color(color.color))
        case let .image(image):
            draw(image: image, color: color, rect: rect, in: &context)
        case let .systemSymbol(name):
            draw(image: Image(systemName: name), color: color, rect: rect, in: &context)
        case let .asset(name, bundle):
            draw(image: Image(name, bundle: bundle), color: color, rect: rect, in: &context)
        }
    }

    /// Resolves and tints a SwiftUI image for Canvas.
    private static func draw(
        image: Image,
        color: IParticleColor,
        rect: CGRect,
        in context: inout GraphicsContext
    ) {
        var resolved = context.resolve(image)
        resolved.shading = .color(color.color)
        context.draw(resolved, in: rect)
    }

    /// Creates a normalized heart path.
    private static func heartPath(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.34),
            control1: CGPoint(x: rect.minX + rect.width * 0.19, y: rect.minY + rect.height * 0.78),
            control2: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.55)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.23),
            control1: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.08),
            control2: CGPoint(x: rect.minX + rect.width * 0.34, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.34),
            control1: CGPoint(x: rect.minX + rect.width * 0.66, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.08)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.55),
            control2: CGPoint(x: rect.minX + rect.width * 0.81, y: rect.minY + rect.height * 0.78)
        )
        path.closeSubpath()
        return path
    }

    /// Creates a centered five-point star path.
    private static func starPath(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        for index in 0..<10 {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * .pi / 5
            let radius = index.isMultiple(of: 2) ? outer : outer * 0.43
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}
