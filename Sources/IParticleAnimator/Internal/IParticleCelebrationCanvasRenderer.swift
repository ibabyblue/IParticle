import SwiftUI

/// Paints ordered celebration snapshots without owning timing or playback state.
enum IParticleCelebrationCanvasRenderer {
    /// Fills the shared canvas beneath all particles, without filters or separate layers.
    static func drawBackdrop(_ snapshot: IParticleCelebrationFrameSnapshot, in context: inout GraphicsContext) {
        guard snapshot.backdropOpacity > 0 else { return }
        context.fill(Path(snapshot.backdropBounds), with: .color(.black.opacity(snapshot.backdropOpacity)))
    }

    /// Draws cached star/light artwork and curved trails without per-particle filtered layers.
    static func draw(_ snapshot: IParticleCelebrationFrameSnapshot, in context: inout GraphicsContext) {
        guard let atlas = IParticleCelebrationSpriteAtlas.shared else {
            drawVectorFallback(snapshot, in: &context)
            return
        }
        let stars = atlas.stars.map { context.resolve($0.image) }
        let shadows = atlas.stars.map { $0.shadow.map { context.resolve($0) } }
        let glows = atlas.glows.map { context.resolve($0.image) }
        for element in snapshot.elements {
            guard element.opacity > 0 else { continue }
            switch element.geometry {
            case let .trail(points, width):
                guard let start = points.first, let end = points.last, points.count > 1 else { continue }
                let edge = element.palette.edge.color
                let opacity = element.opacity
                context.fill(trailPath(points, width: width), with: .linearGradient(
                    Gradient(stops: [
                        .init(color: edge.opacity(0), location: 0),
                        .init(color: edge.opacity(opacity * 0.24), location: 0.35),
                        .init(color: edge.opacity(opacity * 0.85), location: 0.8),
                        .init(color: element.palette.fill.color.opacity(opacity), location: 1),
                    ]), startPoint: start, endPoint: end
                ))
            case let .glow(center, radius):
                let sprite = atlas.glows[element.palette.rawValue]
                let dimension = sprite.dimension * radius / sprite.radius
                var particle = context
                particle.opacity *= element.opacity
                particle.draw(glows[element.palette.rawValue], in: CGRect(
                    x: center.x - dimension / 2, y: center.y - dimension / 2, width: dimension, height: dimension
                ))
            case let .star(center, radius, fivePoint, rotation):
                let index = atlas.starIndex(palette: element.palette, radius: radius, fivePoint: fivePoint)
                let sprite = atlas.stars[index]
                let dimension = sprite.dimension * radius / sprite.radius
                var particle = context
                particle.translateBy(x: center.x, y: center.y)
                particle.rotate(by: .radians(rotation))
                let rect = CGRect(x: -dimension / 2, y: -dimension / 2, width: dimension, height: dimension)
                if let shadow = shadows[index] {
                    var halo = particle
                    halo.opacity *= element.opacity * element.opacity
                    halo.draw(shadow, in: rect)
                }
                particle.opacity *= element.opacity * (2 - element.opacity)
                particle.draw(stars[index], in: rect)
                let coreRadius = max(1.2, radius * 0.16)
                context.fill(Path(ellipseIn: CGRect(x: center.x - coreRadius, y: center.y - coreRadius,
                                                   width: coreRadius * 2, height: coreRadius * 2)),
                             with: .color(.white.opacity(element.opacity)))
            }
        }
    }

    /// Draws a transparent frame using fixed point-based edge and glow treatments.
    private static func drawVectorFallback(_ snapshot: IParticleCelebrationFrameSnapshot, in context: inout GraphicsContext) {
        for element in snapshot.elements {
            let fill = element.palette.fill.color
            let edge = element.palette.edge.color
            let opacity = element.opacity
            switch element.geometry {
            case let .trail(points, width):
                guard let start = points.first, let end = points.last, points.count > 1 else { continue }
                let path = trailPath(points, width: width)
                let shading = GraphicsContext.Shading.linearGradient(
                    Gradient(stops: [
                        .init(color: edge.opacity(0), location: 0),
                        .init(color: edge.opacity(opacity * 0.24), location: 0.35),
                        .init(color: edge.opacity(opacity * 0.85), location: 0.8),
                        .init(color: fill.opacity(opacity), location: 1),
                    ]), startPoint: start, endPoint: end
                )
                context.drawLayer { glow in
                    glow.addFilter(.shadow(color: edge.opacity(opacity * 0.5), radius: width * 1.8))
                    glow.fill(path, with: shading)
                }

            case let .glow(center, radius):
                let extent = radius * 3
                let rect = CGRect(x: center.x - extent, y: center.y - extent,
                                  width: extent * 2, height: extent * 2)
                context.fill(Path(ellipseIn: rect), with: .radialGradient(
                    Gradient(stops: [
                        .init(color: edge.opacity(opacity), location: 0),
                        .init(color: fill.opacity(opacity * 0.85), location: 0.2),
                        .init(color: edge.opacity(opacity * 0.16), location: 0.55),
                        .init(color: edge.opacity(0), location: 1),
                    ]), center: center, startRadius: 0, endRadius: extent
                ))
                let core = CGRect(x: center.x - radius * 0.2, y: center.y - radius * 0.2,
                                  width: radius * 0.4, height: radius * 0.4)
                context.fill(Path(ellipseIn: core), with: .color(.white.opacity(opacity * 0.8)))

            case let .star(center, radius, fivePoint, rotation):
                let path = starPath(center: center, radius: radius, fivePoint: fivePoint, rotation: rotation)
                context.drawLayer { glow in
                    glow.addFilter(.shadow(color: fill.opacity(opacity * 0.55), radius: max(1.5, radius * 0.42)))
                    glow.fill(path, with: .color(fill.opacity(opacity)))
                }
                context.stroke(path, with: .color(edge.opacity(opacity)), lineWidth: max(0.8, radius * 0.13))
                context.fill(path, with: .color(fill.opacity(opacity)))
                let coreRadius = max(1.2, radius * 0.16)
                let core = CGRect(x: center.x - coreRadius, y: center.y - coreRadius,
                                  width: coreRadius * 2, height: coreRadius * 2)
                context.fill(Path(ellipseIn: core), with: .color(.white.opacity(opacity)))
            }
        }
    }

    /// Creates a curved ribbon that narrows to zero at the oldest sampled position.
    private static func trailPath(_ points: [CGPoint], width: CGFloat) -> Path {
        var left: [CGPoint] = []
        var right: [CGPoint] = []
        for index in points.indices {
            let before = points[max(0, index - 1)]
            let after = points[min(points.count - 1, index + 1)]
            let dx = after.x - before.x
            let dy = after.y - before.y
            let length = max(0.001, hypot(dx, dy))
            let halfWidth = width * 0.5 * pow(CGFloat(index) / CGFloat(points.count - 1), 1.4)
            let offset = CGSize(width: -dy / length * halfWidth, height: dx / length * halfWidth)
            left.append(.init(x: points[index].x + offset.width, y: points[index].y + offset.height))
            right.append(.init(x: points[index].x - offset.width, y: points[index].y - offset.height))
        }
        var path = Path()
        path.addLines(left + right.reversed())
        path.closeSubpath()
        return path
    }

    /// Builds a closed alternating-radius star in the snapshot's point coordinates.
    static func starPath(center: CGPoint, radius: CGFloat, fivePoint: Bool, rotation: Double) -> Path {
        let pointCount = fivePoint ? 5 : 4
        let innerRatio: CGFloat = fivePoint ? 0.43 : 0.16
        var path = Path()
        for index in 0..<(pointCount * 2) {
            let angle = rotation + Double(index) * .pi / Double(pointCount)
            let distance = index.isMultiple(of: 2) ? radius : radius * innerRatio
            let point = CGPoint(x: center.x + cos(angle) * distance, y: center.y + sin(angle) * distance)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
