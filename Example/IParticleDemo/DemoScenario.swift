import Foundation

/// The independent renderer demos and dedicated celebration preview.
enum DemoScenario: CaseIterable {
    /// The imperative UIKit and Core Animation renderer.
    case uiKit
    /// The declarative SwiftUI Canvas renderer.
    case swiftUI
    /// The SwiftUI meteor, firework, and star celebration preview.
    case celebration
    /// Twinkling and perspective snowfall previews.
    case snow

    /// The stable user-facing tab title.
    var title: String {
        switch self {
        case .uiKit: return "UIKit · CAEmitterLayer"
        case .swiftUI: return "SwiftUI · Canvas"
        case .celebration: return "Celebration"
        case .snow: return "飘雪"
        }
    }
}
