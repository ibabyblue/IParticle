import IParticleView
import UIKit

/// An offline comparison stage for the two transparent snow overlays.
final class SnowDemoViewController: UIViewController {
    /// A plain slate surface for evaluating white, translucent and colored particles.
    private let stage = UIView()
    /// The same imperative overlay a host screen would install above its content.
    private let particles = IParticleView()
    /// Selects one snow style at a time.
    private let scenes = UISegmentedControl(items: ["星光飘雪", "纵深飘雪"])
    /// Stops the selected effect or restarts it from its initial state.
    private let toggle = UIButton(type: .system)
    /// Preserves the user's play/stop choice while switching tabs.
    private var wantsPlayback = true

    /// Installs the comparison stage above a compact row of accessible playback controls.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        stage.backgroundColor = UIColor(red: 0.16, green: 0.19, blue: 0.23, alpha: 1)
        stage.accessibilityIdentifier = "snow.stage"
        stage.isAccessibilityElement = true
        stage.accessibilityLabel = "飘雪预览"
        particles.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        particles.frame = stage.bounds
        stage.addSubview(particles)
        scenes.selectedSegmentIndex = ProcessInfo.processInfo.arguments.contains("--perspective-snow-preview") ? 1 : 0
        scenes.addTarget(self, action: #selector(refreshPlayback), for: .valueChanged)
        toggle.accessibilityIdentifier = "snow.playback"
        toggle.addTarget(self, action: #selector(togglePlayback), for: .touchUpInside)
        let controls = UIStackView(arrangedSubviews: [scenes, toggle])
        controls.spacing = 20
        for element in [stage, controls] {
            view.addSubview(element)
            element.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            stage.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stage.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stage.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stage.bottomAnchor.constraint(equalTo: controls.topAnchor, constant: -8),
            controls.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            controls.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            controls.heightAnchor.constraint(equalToConstant: 44),
            controls.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -4),
            toggle.widthAnchor.constraint(greaterThanOrEqualToConstant: 60)
        ])
        NotificationCenter.default.addObserver(self, selector: #selector(refreshPlayback),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    /// Resumes the selected scene when returning to its tab.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        refreshPlayback()
    }

    /// Releases the frame clock as soon as another tab takes over.
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        particles.stopAll()
    }

    /// Switches between an empty stage and the selected effect.
    @objc private func togglePlayback() {
        wantsPlayback.toggle()
        refreshPlayback()
    }

    /// Reconciles the visible stage after scene selection, playback changes and foregrounding.
    @objc private func refreshPlayback() {
        particles.stopAll()
        toggle.setTitle(wantsPlayback ? "停止" : "播放", for: .normal)
        guard wantsPlayback, viewIfLoaded?.window != nil else { return }
        particles.play(scenes.selectedSegmentIndex == 0 ? .twinklingSnow() : .perspectiveSnow())
    }
}
