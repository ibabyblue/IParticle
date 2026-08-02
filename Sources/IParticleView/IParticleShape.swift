import Foundation
import UIKit

/// Describes one shape rendered by the UIKit particle product.
public struct IParticleShape {
    /// The storage interpreted by the UIKit image renderer.
    enum Storage {
        /// A normalized heart path.
        case heart

        /// A normalized circular path.
        case circle

        /// A normalized five-point star path.
        case star

        /// An SF Symbol resolved by name at playback time.
        case systemSymbol(name: String)

        /// An asset resolved from a bundle at playback time.
        case asset(name: String, bundle: Bundle)

        /// A caller-provided UIKit image.
        case image(UIImage)
    }

    /// The renderer-owned storage.
    let storage: Storage

    /// A filled heart shape.
    public static let heart = IParticleShape(storage: .heart)

    /// A filled circle shape.
    public static let circle = IParticleShape(storage: .circle)

    /// A filled five-point star shape.
    public static let star = IParticleShape(storage: .star)

    /// Creates a shape from an SF Symbol name.
    ///
    /// - Parameter name: The system symbol name resolved at playback time.
    /// - Returns: A symbol-backed particle shape.
    public static func systemSymbol(name: String) -> IParticleShape {
        IParticleShape(storage: .systemSymbol(name: name))
    }

    /// Creates a shape from an image asset.
    ///
    /// - Parameters:
    ///   - name: The asset name.
    ///   - bundle: The bundle containing the asset.
    /// - Returns: An asset-backed particle shape.
    public static func asset(
        name: String,
        bundle: Bundle = .main
    ) -> IParticleShape {
        IParticleShape(storage: .asset(name: name, bundle: bundle))
    }

    /// Creates a shape from a UIKit image.
    ///
    /// - Parameter image: The image drawn into each particle cell.
    /// - Returns: An image-backed particle shape.
    public static func image(_ image: UIImage) -> IParticleShape {
        IParticleShape(storage: .image(image))
    }
}
