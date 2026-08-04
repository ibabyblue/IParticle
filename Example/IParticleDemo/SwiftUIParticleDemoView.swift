import IParticleAnimator
import SwiftUI

/// Demonstrates declarative SwiftUI transient and atmosphere rendering.
struct SwiftUIParticleDemoView: View {
    /// The package shape choices exposed by the demo picker.
    private enum DemoShape: String, CaseIterable, Identifiable {
        /// The heart particle shape.
        case heart = "Heart"
        /// The circle particle shape.
        case circle = "Circle"
        /// The star particle shape.
        case star = "Star"

        /// The stable picker identity.
        var id: Self { self }

        /// The package particle shape represented by this choice.
        var particleShape: IParticleShape {
            switch self {
            case .heart: return .heart
            case .circle: return .circle
            case .star: return .star
            }
        }
    }

    /// The shape selected for transient particles.
    @State private var selectedShape = DemoShape.heart
    /// The caller-owned event value for transient playback.
    @State private var trigger = 0
    /// Whether the declarative continuous atmosphere is active.
    @State private var atmosphereIsActive = false

    /// The layered atmosphere background and foreground controls.
    var body: some View {
        ZStack(alignment: .bottom) {
            Color(red: 0.07, green: 0.08, blue: 0.14)
                .ignoresSafeArea()
                .particleAnimation(
                    .atmosphere(
                        .init(
                            glowColor: IParticleColor(
                                red: 220 / 255,
                                green: 70 / 255,
                                blue: 105 / 255,
                                alpha: 0.1
                            )
                        )
                    ),
                    trigger: atmosphereIsActive
                )

            VStack(spacing: 14) {
                Text(DemoScenario.swiftUI.title)
                    .font(.title2)
                    .foregroundStyle(.white)
                Text("Equatable trigger · native TimelineView and Canvas")
                    .foregroundStyle(.secondary)

                Picker("Shape", selection: $selectedShape) {
                    ForEach(DemoShape.allCases) { shape in
                        Text(shape.rawValue).tag(shape)
                    }
                }
                .pickerStyle(.segmented)

                Button("Play once") { trigger += 1 }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                    .accessibilityIdentifier("swiftui.play")

                Button("Rapid ×3") { playRapidly() }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                    .accessibilityIdentifier("swiftui.rapid")

                Toggle("Atmosphere", isOn: $atmosphereIsActive)
                    .tint(.pink)
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("swiftui.atmosphere.active")
            }
            .padding(24)
        }
        .particleAnimation(
            .riseAndBurst(
                .init(
                    launchShape: selectedShape.particleShape,
                    burstShape: selectedShape.particleShape
                )
            ),
            trigger: trigger
        )
    }

    /// Schedules three independent transient trigger increments.
    private func playRapidly() {
        for offset in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(offset) * 0.12) {
                trigger += 1
            }
        }
    }
}
