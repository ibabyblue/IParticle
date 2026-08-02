import Foundation
import SwiftUI

/// Describes one shape drawn by the independent SwiftUI particle product.
public struct IParticleShape {
    /// Storage interpreted only by the Canvas renderer.
    enum Storage {
        /// A normalized heart path.
        case heart
        /// A normalized circular path.
        case circle
        /// A normalized five-point star path.
        case star
        /// A caller-provided SwiftUI image.
        case image(Image)
        /// An SF Symbol name.
        case systemSymbol(name: String)
        /// An asset and its owning bundle.
        case asset(name: String, bundle: Bundle)
    }

    /// Renderer-owned storage.
    let storage: Storage

    /// A filled heart shape.
    public static let heart = IParticleShape(storage: .heart)
    /// A filled circle shape.
    public static let circle = IParticleShape(storage: .circle)
    /// A filled five-point star shape.
    public static let star = IParticleShape(storage: .star)

    /// Creates a shape from a SwiftUI image.
    public static func image(_ image: Image) -> IParticleShape {
        IParticleShape(storage: .image(image))
    }

    /// Creates a shape from an SF Symbol name.
    public static func systemSymbol(name: String) -> IParticleShape {
        IParticleShape(storage: .systemSymbol(name: name))
    }

    /// Creates a shape from an image asset.
    public static func asset(name: String, bundle: Bundle = .main) -> IParticleShape {
        IParticleShape(storage: .asset(name: name, bundle: bundle))
    }
}
