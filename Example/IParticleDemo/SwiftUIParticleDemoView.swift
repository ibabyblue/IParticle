import IParticleAnimator
import SwiftUI

struct SwiftUIParticleDemoView: View {
    private enum DemoShape: String, CaseIterable, Identifiable {
        case heart = "Heart"
        case circle = "Circle"
        case star = "Star"

        var id: Self { self }

        var particleShape: IParticleShape {
            switch self {
            case .heart: return .heart
            case .circle: return .circle
            case .star: return .star
            }
        }
    }

    @State private var selectedShape = DemoShape.heart
    @State private var trigger = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color(red: 0.07, green: 0.08, blue: 0.14)
                .ignoresSafeArea()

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

    private func playRapidly() {
        for offset in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(offset) * 0.12) {
                trigger += 1
            }
        }
    }
}
