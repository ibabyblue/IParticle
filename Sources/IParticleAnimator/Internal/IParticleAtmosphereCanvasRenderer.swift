import SwiftUI

/// Draws frame-ready atmosphere values with native SwiftUI Canvas primitives.
enum IParticleAtmosphereCanvasRenderer {
    /// Draws bubbles, sparkles, and edge glows over a transparent canvas.
    static func draw(
        _ snapshot: IParticleAtmosphereFrameSnapshot,
        in context: inout GraphicsContext
    ) {
        drawBubbles(snapshot, in: &context)
        drawSparkles(snapshot, in: &context)
        drawEdgeGlows(snapshot, in: &context)
    }

    /// Draws boundary-lit bubbles that fade inward without outlines.
    private static func drawBubbles(
        _ snapshot: IParticleAtmosphereFrameSnapshot,
        in context: inout GraphicsContext
    ) {
        for bubble in snapshot.bubbles {
            let rect = CGRect(
                x: bubble.position.x - bubble.radius,
                y: bubble.position.y - bubble.radius,
                width: bubble.radius * 2,
                height: bubble.radius * 2
            )
            let path = Path(ellipseIn: rect)
            let center = bubble.position
            let glow = snapshot.glowColor.color
            context.fill(
                path,
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: glow.opacity(0), location: 0),
                        .init(color: glow.opacity(0), location: 0.85),
                        .init(color: glow.opacity(clamp(bubble.opacity * snapshot.glowIntensity)), location: 1),
                    ]),
                    center: center,
                    startRadius: 0,
                    endRadius: bubble.radius
                )
            )
        }
    }

    /// Draws glowing dot and four-point sparkle paths.
    private static func drawSparkles(
        _ snapshot: IParticleAtmosphereFrameSnapshot,
        in context: inout GraphicsContext
    ) {
        for sparkle in snapshot.sparkles {
            let side: CGFloat
            switch sparkle.kind {
            case .dot:
                side = max(2, sparkle.size * 1.8)
            case .fourPoint:
                side = max(2, sparkle.size * 3.2)
            }
            let rect = CGRect(
                x: sparkle.position.x - side / 2,
                y: sparkle.position.y - side / 2,
                width: side,
                height: side
            )
            let path: Path
            switch sparkle.kind {
            case .dot:
                path = Path(ellipseIn: rect)
            case .fourPoint:
                path = fourPointPath(in: rect)
            }
            var sparkleContext = context
            sparkleContext.addFilter(
                .shadow(
                    color: sparkle.color.color.opacity(clamp(sparkle.opacity)),
                    radius: max(2, sparkle.size * 2.5)
                )
            )
            sparkleContext.fill(
                path,
                with: .color(sparkle.color.color.opacity(clamp(sparkle.opacity)))
            )
        }
    }

    /// Draws four linear edge glows and two radial bottom-corner glows.
    private static func drawEdgeGlows(
        _ snapshot: IParticleAtmosphereFrameSnapshot,
        in context: inout GraphicsContext
    ) {
        let size = snapshot.canvasSize
        let color = snapshot.glowColor.color
        let bottomAlpha = clamp((0.45 + 0.70 * snapshot.breath) * snapshot.glowIntensity)
        let sideAlpha = clamp((0.38 + 0.62 * snapshot.breath) * snapshot.glowIntensity)
        let topAlpha = clamp((0.20 + 0.45 * snapshot.breath) * snapshot.glowIntensity)
        let bottomLeftInnerAlpha = clamp((0.35 + 0.65 * snapshot.breath) * snapshot.glowIntensity)
        let bottomLeftMidAlpha = clamp((0.20 + 0.40 * snapshot.breath) * snapshot.glowIntensity)
        let bottomRightInnerAlpha = clamp((0.30 + 0.60 * snapshot.breath) * snapshot.glowIntensity)
        let bottomRightMidAlpha = clamp((0.18 + 0.36 * snapshot.breath) * snapshot.glowIntensity)

        let bottomRect = CGRect(
            x: 0,
            y: size.height * 0.38,
            width: size.width,
            height: size.height * 0.62
        )
        context.fill(
            Path(bottomRect),
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: color.opacity(0), location: 0),
                    .init(color: color.opacity(clamp(bottomAlpha * 0.55)), location: 0.45),
                    .init(color: color.opacity(clamp(bottomAlpha * 0.88)), location: 0.78),
                    .init(color: color.opacity(bottomAlpha), location: 1),
                ]),
                startPoint: CGPoint(x: size.width / 2, y: bottomRect.minY),
                endPoint: CGPoint(x: size.width / 2, y: bottomRect.maxY)
            )
        )

        let sideWidth = size.width * 0.42
        for isRight in [false, true] {
            let rect = CGRect(
                x: isRight ? size.width - sideWidth : 0,
                y: 0,
                width: sideWidth,
                height: size.height
            )
            context.fill(
                Path(rect),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: color.opacity(clamp(sideAlpha * 0.95)), location: 0),
                        .init(color: color.opacity(clamp(sideAlpha * 0.50)), location: 0.35),
                        .init(color: color.opacity(0), location: 1),
                    ]),
                    startPoint: CGPoint(
                        x: isRight ? rect.maxX : rect.minX,
                        y: rect.midY
                    ),
                    endPoint: CGPoint(
                        x: isRight ? rect.minX : rect.maxX,
                        y: rect.midY
                    )
                )
            )
        }

        let topRect = CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.36)
        context.fill(
            Path(topRect),
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: color.opacity(clamp(topAlpha * 0.90)), location: 0),
                    .init(color: color.opacity(0), location: 1),
                ]),
                startPoint: CGPoint(x: topRect.midX, y: topRect.minY),
                endPoint: CGPoint(x: topRect.midX, y: topRect.maxY)
            )
        )

        let fullBounds = CGRect(origin: .zero, size: size)
        let cornerRadius = size.width * 0.52
        for isRight in [false, true] {
            let inner = isRight ? bottomRightInnerAlpha : bottomLeftInnerAlpha
            let middle = isRight ? bottomRightMidAlpha : bottomLeftMidAlpha
            let center = CGPoint(x: isRight ? size.width : 0, y: size.height)
            context.fill(
                Path(fullBounds),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: color.opacity(inner), location: 0),
                        .init(color: color.opacity(middle), location: 0.45),
                        .init(color: color.opacity(0), location: 1),
                    ]),
                    center: center,
                    startRadius: 0,
                    endRadius: cornerRadius
                )
            )
        }
    }

    /// Creates a symmetric four-point star path.
    private static func fourPointPath(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()
        path.move(to: CGPoint(x: center.x, y: rect.minY))
        path.addLine(to: CGPoint(x: center.x + rect.width * 0.12, y: center.y - rect.height * 0.12))
        path.addLine(to: CGPoint(x: rect.maxX, y: center.y))
        path.addLine(to: CGPoint(x: center.x + rect.width * 0.12, y: center.y + rect.height * 0.12))
        path.addLine(to: CGPoint(x: center.x, y: rect.maxY))
        path.addLine(to: CGPoint(x: center.x - rect.width * 0.12, y: center.y + rect.height * 0.12))
        path.addLine(to: CGPoint(x: rect.minX, y: center.y))
        path.addLine(to: CGPoint(x: center.x - rect.width * 0.12, y: center.y - rect.height * 0.12))
        path.closeSubpath()
        return path
    }

    /// Clamps one Canvas opacity to `0...1`.
    private static func clamp(_ value: CGFloat) -> CGFloat {
        min(max(value, 0), 1)
    }
}
