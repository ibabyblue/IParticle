import CoreGraphics
import UIKit

/// A finite sRGB color used by UIKit particle images and emitter cells.
public struct IParticleColor: Equatable {
    /// The red component in `0...1`.
    public let red: CGFloat

    /// The green component in `0...1`.
    public let green: CGFloat

    /// The blue component in `0...1`.
    public let blue: CGFloat

    /// The alpha component in `0...1`.
    public let alpha: CGFloat

    /// Creates a finite sRGB particle color.
    ///
    /// Non-finite values become zero and finite values are clamped to `0...1`.
    ///
    /// - Parameters:
    ///   - red: The red component.
    ///   - green: The green component.
    ///   - blue: The blue component.
    ///   - alpha: The alpha component.
    public init(
        red: CGFloat,
        green: CGFloat,
        blue: CGFloat,
        alpha: CGFloat = 1
    ) {
        self.red = Self.resolve(red)
        self.green = Self.resolve(green)
        self.blue = Self.resolve(blue)
        self.alpha = Self.resolve(alpha)
    }

    /// The default warm rose color, equivalent to `#FF4D8D`.
    public static let rose = IParticleColor(
        red: 1,
        green: 77 / 255,
        blue: 141 / 255
    )

    /// The default light pink color, equivalent to `#FF7AAA`.
    public static let pink = IParticleColor(
        red: 1,
        green: 122 / 255,
        blue: 170 / 255
    )

    /// The default purple accent, equivalent to `#C26EE8`.
    public static let purple = IParticleColor(
        red: 194 / 255,
        green: 110 / 255,
        blue: 232 / 255
    )

    /// A neutral white used by glowing atmosphere sparkles.
    public static let white = IParticleColor(red: 1, green: 1, blue: 1)

    /// A pale pink atmosphere sparkle color, equivalent to `#FFE8F2`.
    public static let palePink = IParticleColor(
        red: 1,
        green: 232 / 255,
        blue: 242 / 255
    )

    /// The UIKit color resolved from these sRGB components.
    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }

    /// Clamps one component to the supported finite interval.
    ///
    /// - Parameter value: The caller-provided component.
    /// - Returns: A finite value in `0...1`.
    private static func resolve(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }
}
