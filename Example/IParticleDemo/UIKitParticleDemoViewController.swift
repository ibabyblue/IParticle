import IParticleView
import UIKit

/// Demonstrates imperative UIKit particle and continuous atmosphere playback.
final class UIKitParticleDemoViewController: UIViewController {
    /// The noninteractive full-screen UIKit particle surface.
    private let particleView = IParticleView()
    /// Selects the rise-and-burst launch and burst shape.
    private let shapeControl = UISegmentedControl(items: ["Heart", "Circle", "Star"])
    /// The currently running atmosphere handle, if one was started.
    private var atmospherePlayback: IParticlePlayback?

    /// Builds the particle surface before adding interactive controls above it.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.08, blue: 0.14, alpha: 1)
        configureParticleView()
        configureControls()
    }

    /// Pins the noninteractive particle view to the complete scene.
    private func configureParticleView() {
        particleView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(particleView)
        NSLayoutConstraint.activate([
            particleView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            particleView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            particleView.topAnchor.constraint(equalTo: view.topAnchor),
            particleView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    /// Builds the shape, transient, atmosphere, and cleanup controls.
    private func configureControls() {
        let title = UILabel()
        title.text = DemoScenario.uiKit.title
        title.textColor = .white
        title.font = .preferredFont(forTextStyle: .title2)
        title.textAlignment = .center

        let detail = UILabel()
        detail.text = "Imperative playback · real CAEmitterLayer"
        detail.textColor = .secondaryLabel
        detail.textAlignment = .center

        shapeControl.selectedSegmentIndex = 0
        shapeControl.selectedSegmentTintColor = .systemPink

        let play = makeButton(title: "Play once", identifier: "uikit.play", action: #selector(playOnce))
        let rapid = makeButton(title: "Rapid ×3", identifier: "uikit.rapid", action: #selector(playRapidly))
        let startAtmosphere = makeButton(
            title: "Start atmosphere",
            identifier: "uikit.atmosphere.start",
            action: #selector(startAtmosphere)
        )
        let stopAtmosphere = makeButton(
            title: "Stop atmosphere",
            identifier: "uikit.atmosphere.stop",
            action: #selector(stopAtmosphere)
        )
        let stop = makeButton(title: "Stop all", identifier: "uikit.stopAll", action: #selector(stopAll))

        let stack = UIStackView(arrangedSubviews: [
            title,
            detail,
            shapeControl,
            play,
            rapid,
            startAtmosphere,
            stopAtmosphere,
            stop,
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    /// Creates one consistently styled and accessibility-addressable button.
    private func makeButton(
        title: String,
        identifier: String,
        action: Selector
    ) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = .systemPink
        let button = UIButton(configuration: configuration)
        button.accessibilityIdentifier = identifier
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    /// The package shape represented by the current segment.
    private var selectedShape: IParticleShape {
        switch shapeControl.selectedSegmentIndex {
        case 1: return .circle
        case 2: return .star
        default: return .heart
        }
    }

    /// Plays one transient rise-and-burst effect.
    @objc private func playOnce() {
        particleView.play(
            .riseAndBurst(
                .init(launchShape: selectedShape, burstShape: selectedShape)
            )
        )
    }

    /// Schedules three independent transient playbacks.
    @objc private func playRapidly() {
        for offset in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(offset) * 0.12) { [weak self] in
                self?.playOnce()
            }
        }
    }

    /// Starts one atmosphere and ignores repeated starts until it is stopped.
    @objc private func startAtmosphere() {
        guard atmospherePlayback == nil else { return }
        atmospherePlayback = particleView.play(
            .atmosphere(
                .init(
                    glowColor: IParticleColor(
                        red: 220 / 255,
                        green: 70 / 255,
                        blue: 105 / 255,
                        alpha: 0.1
                    )
                )
            )
        )
    }

    /// Stops only the stored atmosphere playback.
    @objc private func stopAtmosphere() {
        guard let atmospherePlayback else { return }
        particleView.stop(atmospherePlayback)
        self.atmospherePlayback = nil
    }

    /// Stops all active and pending effects and clears the stored handle.
    @objc private func stopAll() {
        particleView.stopAll()
        atmospherePlayback = nil
    }
}
