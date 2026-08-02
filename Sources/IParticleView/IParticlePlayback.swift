import Foundation

/// Identifies one UIKit particle playback for targeted cancellation.
public struct IParticlePlayback: Hashable {
    /// The identity owned by one animation view.
    let id: UUID

    /// Creates a new unique playback identity.
    init() {
        id = UUID()
    }
}
