import IParticleView
import UIKit

final class UIKitParticleDemoViewController: UIViewController {
    private let particleView = IParticleView()
    private let shapeControl = UISegmentedControl(items: ["Heart", "Circle", "Star"])

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.07, green: 0.08, blue: 0.14, alpha: 1)
        configureParticleView()
        configureControls()
    }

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
        let stop = makeButton(title: "Stop all", identifier: "uikit.stopAll", action: #selector(stopAll))

        let stack = UIStackView(arrangedSubviews: [title, detail, shapeControl, play, rapid, stop])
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

    private func makeButton(title: String, identifier: String, action: Selector) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = title
        configuration.baseBackgroundColor = .systemPink
        let button = UIButton(configuration: configuration)
        button.accessibilityIdentifier = identifier
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    private var selectedShape: IParticleShape {
        switch shapeControl.selectedSegmentIndex {
        case 1: return .circle
        case 2: return .star
        default: return .heart
        }
    }

    @objc private func playOnce() {
        particleView.play(
            .riseAndBurst(
                .init(launchShape: selectedShape, burstShape: selectedShape)
            )
        )
    }

    @objc private func playRapidly() {
        for offset in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(offset) * 0.12) { [weak self] in
                self?.playOnce()
            }
        }
    }

    @objc private func stopAll() {
        particleView.stopAll()
    }
}
