import CoreGraphics
import SwiftUI

/// A finite sRGB color used by the SwiftUI Canvas renderer.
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
    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1) {
        self.red = Self.resolve(red)
        self.green = Self.resolve(green)
        self.blue = Self.resolve(blue)
        self.alpha = Self.resolve(alpha)
    }

    /// The default warm rose color.
    public static let rose = IParticleColor(red: 1, green: 77 / 255, blue: 141 / 255)
    /// The default light pink color.
    public static let pink = IParticleColor(red: 1, green: 122 / 255, blue: 170 / 255)
    /// The default purple accent.
    public static let purple = IParticleColor(red: 194 / 255, green: 110 / 255, blue: 232 / 255)
    /// A neutral white used by glowing atmosphere sparkles.
    public static let white = IParticleColor(red: 1, green: 1, blue: 1)
    /// A pale pink atmosphere sparkle color, equivalent to `#FFE8F2`.
    public static let palePink = IParticleColor(red: 1, green: 232 / 255, blue: 242 / 255)

    /// The SwiftUI color resolved from the stored components.
    var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    /// Clamps one component to a finite unit interval.
    private static func resolve(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }
}
