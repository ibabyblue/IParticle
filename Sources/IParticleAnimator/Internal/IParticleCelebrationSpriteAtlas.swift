import CoreGraphics
import SwiftUI

/// A fixed, lazily built set of reusable particle images for the SwiftUI renderer.
///
/// The 33 transparent sprite recipes use sRGB and six pixels per point so scaling remains
/// sharp at the effect's point sizes. They are shared across playbacks, with no
/// per-particle or per-frame cache entries. Core Graphics rasterizes the artwork;
/// the animation itself remains entirely in SwiftUI Canvas.
struct IParticleCelebrationSpriteAtlas {
    /// One bounded atlas, or nil if bitmap allocation fails and vector fallback is needed.
    static let shared: Self? = Self()

    /// Five radius variants for each of the three palettes and two star shapes.
    let stars: [IParticleCelebrationSprite]
    /// One scalable light-core sprite for each pastel palette.
    let glows: [IParticleCelebrationSprite]

    /// Rasterizes the catalog once, outside the moving frame loop.
    private init?() {
        var stars: [IParticleCelebrationSprite] = []
        var glows: [IParticleCelebrationSprite] = []
        for paletteIndex in 0..<3 {
            let palette = IParticleCelebrationPalette.at(paletteIndex)
            for fivePoint in [false, true] {
                for radius in 2...6 {
                    guard let sprite = Self.make(palette: palette, radius: CGFloat(radius), fivePoint: fivePoint) else {
                        return nil
                    }
                    stars.append(sprite)
                }
            }
            guard let glow = Self.make(palette: palette, radius: 3, fivePoint: nil) else { return nil }
            glows.append(glow)
        }
        self.stars = stars
        self.glows = glows
    }

    /// Picks the nearest baked radius while final placement retains the exact requested size.
    func starIndex(palette: IParticleCelebrationPalette, radius: CGFloat, fivePoint: Bool) -> Int {
        let radiusIndex = min(4, max(0, Int(radius.rounded()) - 2))
        return palette.rawValue * 10 + (fivePoint ? 5 : 0) + radiusIndex
    }

    /// Draws one star or radial light into a small transparent sRGB bitmap.
    private static func make(
        palette: IParticleCelebrationPalette, radius: CGFloat, fivePoint: Bool?
    ) -> IParticleCelebrationSprite? {
        let scale: CGFloat = 6
        let shadowRadius = max(1.5, radius * 0.42)
        let dimension = fivePoint == nil ? 24 : ceil((radius + shadowRadius * 3 + 1) * 2)
        let pixels = Int(dimension * scale)
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: pixels, height: pixels,
                                      bitsPerComponent: 8, bytesPerRow: pixels * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.translateBy(x: 0, y: CGFloat(pixels))
        context.scaleBy(x: 1, y: -1)
        let center = CGPoint(x: CGFloat(pixels) / 2, y: CGFloat(pixels) / 2)
        var shadowImage: Image?
        let fill = cgColor(palette.fill)
        let edge = cgColor(palette.edge)
        if let fivePoint {
            let path = IParticleCelebrationCanvasRenderer.starPath(
                center: center, radius: radius * scale, fivePoint: fivePoint, rotation: 0
            ).cgPath
            guard let shadow = CGContext(data: nil, width: pixels, height: pixels,
                                         bitsPerComponent: 8, bytesPerRow: pixels * 4, space: space,
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            shadow.translateBy(x: 0, y: CGFloat(pixels))
            shadow.scaleBy(x: 1, y: -1)
            let shift = CGFloat(pixels * 2)
            var transform = CGAffineTransform(translationX: -shift, y: 0)
            guard let displaced = path.copy(using: &transform) else { return nil }
            shadow.setShadow(offset: CGSize(width: shift, height: 0), blur: shadowRadius * scale,
                             color: cgColor(palette.fill, alpha: 0.55))
            shadow.setFillColor(fill)
            shadow.addPath(displaced)
            shadow.fillPath()
            guard let bitmap = shadow.makeImage() else { return nil }
            shadowImage = Image(decorative: bitmap, scale: scale)
            context.setFillColor(fill)
            context.addPath(path)
            context.fillPath()
            context.setStrokeColor(edge)
            context.setLineWidth(max(0.8, radius * 0.13) * scale)
            context.addPath(path)
            context.strokePath()
            context.setFillColor(fill)
            context.addPath(path)
            context.fillPath()
        } else {
            let colors = [edge, cgColor(palette.fill, alpha: 0.85),
                          cgColor(palette.edge, alpha: 0.16), cgColor(palette.edge, alpha: 0)]
            guard let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray,
                                            locations: [0, 0.2, 0.55, 1]) else { return nil }
            context.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                                       endCenter: center, endRadius: radius * 3 * scale, options: [])
            context.setFillColor(CGColor(gray: 1, alpha: 0.8))
            context.fillEllipse(in: CGRect(x: center.x - radius * 0.2 * scale, y: center.y - radius * 0.2 * scale,
                                          width: radius * 0.4 * scale, height: radius * 0.4 * scale))
        }
        guard let bitmap = context.makeImage() else { return nil }
        return .init(image: Image(decorative: bitmap, scale: scale), shadow: shadowImage, radius: radius, dimension: dimension)
    }

    /// Converts the package's finite sRGB components to bitmap drawing colors.
    private static func cgColor(_ color: IParticleColor, alpha: CGFloat = 1) -> CGColor {
        CGColor(red: color.red, green: color.green, blue: color.blue, alpha: color.alpha * alpha)
    }
}

/// An immutable sprite whose logical size and canonical radius control exact placement.
struct IParticleCelebrationSprite {
    /// Reusable transparent artwork, resolved once per atlas entry in each Canvas frame.
    let image: Image
    /// Separate baked star shadow so its opacity follows the original squared-alpha glow.
    let shadow: Image?
    /// Canonical particle radius in points, before per-particle scaling.
    let radius: CGFloat
    /// Full image side in points, including a guard band for the glow.
    let dimension: CGFloat
}
