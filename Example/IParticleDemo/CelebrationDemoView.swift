import IParticleAnimator
import SwiftUI

/// An offline, replayable celebration preview on light and dark backgrounds.
struct CelebrationDemoView: View {
    /// Caller-owned event count; initial registration does not start playback.
    @State private var trigger = 0
    /// Whether the preview uses a dark canvas instead of white.
    @State private var darkBackground = false
    /// The real accessibility preference selects the package's stationary-star fallback.
    @Environment(\.accessibilityReduceMotion) private var systemReducedMotion

    /// A full-region overlay above content and controls, with transparent hit testing.
    var body: some View {
        ZStack {
            (darkBackground ? Color(red: 0.07, green: 0.08, blue: 0.14) : .white)
                .ignoresSafeArea()
            VStack(spacing: 20) {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 36))
                        .foregroundStyle(.pink)
                    Text("A little moment of magic")
                        .font(.title2.weight(.semibold))
                        .multilineTextAlignment(.center)
                    Text("Meteors, fireworks, and a sky full of stars.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                Spacer()
                VStack(spacing: 16) {
                    Button("Replay celebration") { trigger += 1 }
                        .buttonStyle(.borderedProminent)
                        .tint(.pink)
                        .accessibilityIdentifier("celebration.play")
                    Toggle("Dark background", isOn: $darkBackground)
                        .accessibilityIdentifier("celebration.dark")
                    Text(systemReducedMotion ? "Reduce Motion · gentle star fade" : "4.2 seconds · tap again to restart")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .tint(.pink)
            }
            .padding(28)
        }
        .foregroundStyle(darkBackground ? .white : .black)
        .overlay {
            Color.clear
                .particleAnimation(.celebration(.init(backdropOpacity: 0.25)), trigger: trigger)
                .ignoresSafeArea()
        }
    }
}
