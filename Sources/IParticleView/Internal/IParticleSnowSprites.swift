import UIKit

/// Small transparent drawing assets reused across frames. No host artwork is sampled.
final class IParticleSnowSprites {
    /// Reuses immutable artwork between simultaneous playbacks.
    static let shared = IParticleSnowSprites()
    /// White snow with a faint neutral rim that stays visible over light artwork.
    let dot: CGImage
    /// Defocused cool light behind the fine crystals.
    let haze: CGImage
    /// Fine silver, ice-blue and lilac snowflake outlines.
    let flakes: [CGImage]
    /// Pastel five-point stars and their diffuse glows.
    let stars: [CGImage]
    /// Narrow, curled strips in the same palette as the stars.
    let ribbons: [CGImage]
    /// A lilac heart for perspective snowfall.
    let heart: CGImage
    /// Colored halos whose opacity and radius follow the individual star's pulse.
    let halos: [CGImage]

    /// Rasterizes the fixed motifs once, keeping per-frame work to sprite placement.
    private init() {
        let colors: [UIColor] = [
            UIColor(red: 0.71, green: 0.88, blue: 1, alpha: 1),
            UIColor(red: 1, green: 0.78, blue: 0.92, alpha: 1),
            UIColor(red: 1, green: 0.94, blue: 0.60, alpha: 1),
            UIColor(red: 0.74, green: 1, blue: 0.86, alpha: 1),
            UIColor(red: 0.84, green: 0.79, blue: 1, alpha: 1)
        ]
        dot = Self.image { c in
            c.setShadow(offset: CGSize(width: 0, height: 2), blur: 3,
                        color: UIColor(white: 0.25, alpha: 0.14).cgColor)
            c.setFillColor(UIColor.white.cgColor)
            c.fillEllipse(in: CGRect(x: -16, y: -16, width: 32, height: 32))
        }
        haze = Self.image { Self.glow($0, color: .white, alpha: 0.85) }
        flakes = [UIColor.white, colors[0], UIColor(white: 0.96, alpha: 1),
                  UIColor(red: 0.94, green: 0.85, blue: 1, alpha: 1)].map { color in
            Self.image { c in
                c.setStrokeColor(color.cgColor)
                c.setLineWidth(0.95)
                c.setLineCap(.round)
                for _ in 0..<6 {
                    c.move(to: .zero)
                    c.addLine(to: CGPoint(x: 0, y: -22))
                    for (joint, width) in [(9, 5), (15, 3)] {
                        c.move(to: CGPoint(x: -width, y: -joint-3))
                        c.addLine(to: CGPoint(x: 0, y: -joint))
                        c.addLine(to: CGPoint(x: width, y: -joint-3))
                    }
                    // A thin hexagonal web joins the inner branches of each snowflake.
                    c.move(to: CGPoint(x: 0, y: -14))
                    c.addLine(to: CGPoint(x: 5, y: -8.66))
                    c.addLine(to: CGPoint(x: 12.12, y: -7))
                    c.strokePath()
                    c.rotate(by: .pi / 3)
                }
            }
        }
        halos = colors.map { color in Self.image { Self.glow($0, color: color, alpha: 0.88) } }
        stars = colors.map { color in
            Self.image { c in
                Self.star(c, color: color, radius: 13, inner: 0.44)
            }
        }
        ribbons = colors.map { color in
            Self.image { c in
                c.setShadow(offset: .zero, blur: 4, color: color.cgColor)
                c.move(to: CGPoint(x: -19, y: 3))
                c.addCurve(to: CGPoint(x: 0, y: 0), control1: CGPoint(x: -11, y: -10), control2: CGPoint(x: -8, y: 10))
                c.addCurve(to: CGPoint(x: 19, y: -2), control1: CGPoint(x: 8, y: -9), control2: CGPoint(x: 12, y: 6))
                c.setLineWidth(3.5)
                c.setStrokeColor(color.cgColor)
                c.strokePath()
            }
        }
        heart = Self.image { c in
            c.move(to: CGPoint(x: 0, y: 14))
            c.addCurve(to: CGPoint(x: 0, y: -5), control1: CGPoint(x: -17, y: 2), control2: CGPoint(x: -17, y: -13))
            c.addCurve(to: CGPoint(x: 0, y: 14), control1: CGPoint(x: 17, y: -13), control2: CGPoint(x: 17, y: 2))
            c.setFillColor(UIColor(red: 199/255, green: 177/255, blue: 229/255, alpha: 1).cgColor)
            c.fillPath()
        }
    }

    /// Makes one centered 48-point transparent sprite at a fixed 2× sampling scale.
    private static func image(_ draw: (CGContext) -> Void) -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: 48, height: 48), format: format).image { renderer in
            renderer.cgContext.translateBy(x: 24, y: 24)
            draw(renderer.cgContext)
        }.cgImage!
    }

    /// Draws a soft, colored radial falloff behind a star.
    private static func glow(_ c: CGContext, color: UIColor, alpha: CGFloat) {
        let colors = [color.withAlphaComponent(alpha).cgColor, color.withAlphaComponent(alpha * 0.46).cgColor,
                      color.withAlphaComponent(0).cgColor] as CFArray
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors,
                                        locations: [0, 0.48, 1]) else { return }
        c.drawRadialGradient(gradient, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 24, options: [])
    }

    /// Fills a five-point star with a sharp silhouette.
    private static func star(_ c: CGContext, color: UIColor, radius: CGFloat, inner: CGFloat) {
        for index in 0..<10 {
            let angle = CGFloat(index) * .pi / 5 - .pi / 2
            let r = index.isMultiple(of: 2) ? radius : radius * inner
            let point = CGPoint(x: cos(angle) * r, y: sin(angle) * r)
            if index == 0 { c.move(to: point) } else { c.addLine(to: point) }
        }
        c.closePath()
        c.setFillColor(color.cgColor)
        c.fillPath()
    }

    /// Composites a sprite upright in the layer's top-left coordinate space.
    func draw(_ image: CGImage, in c: CGContext, x: CGFloat, y: CGFloat, radius: CGFloat,
              angle: CGFloat = 0, alpha: CGFloat) {
        c.saveGState()
        c.translateBy(x: x, y: y)
        if angle != 0 { c.rotate(by: angle) }
        c.scaleBy(x: 1, y: -1)
        c.setAlpha(alpha)
        c.draw(image, in: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius))
        c.restoreGState()
    }
}
