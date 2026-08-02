import UIKit

/// Supplies the current Reduce Motion preference to the UIKit renderer.
protocol IParticleMotionAccessibilityProviding: AnyObject {
    /// Whether motion-heavy effects should currently be suppressed.
    var isReduceMotionEnabled: Bool { get }
}

/// Reads Reduce Motion from UIKit accessibility state.
final class IParticleSystemMotionAccessibilityProvider: IParticleMotionAccessibilityProviding {
    /// Whether the system currently requests reduced motion.
    var isReduceMotionEnabled: Bool {
        UIAccessibility.isReduceMotionEnabled
    }
}
