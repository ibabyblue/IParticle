# IParticle

Native particle animation for iOS with two independent Swift Package products: a UIKit renderer powered by `CAEmitterLayer`, and a SwiftUI renderer powered by `TimelineView` and `Canvas`.

![iOS 15+](https://img.shields.io/badge/iOS-15%2B-blue)
![Swift 5.10+](https://img.shields.io/badge/Swift-5.10%2B-orange)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

## Features

- A shape rises from a random horizontal position below the view, bursts in the upper portion, scatters, and fades
- Independent UIKit and SwiftUI implementations with no shared runtime target
- UIKit uses `CAEmitterLayer` and returns handles for targeted or complete cancellation
- SwiftUI uses `TimelineView` and `Canvas` with an `Equatable` trigger—no controller or UIKit bridge
- Heart, circle, and star built in; custom images, symbols, and assets supported by each platform product
- Geometry is derived from current view bounds and safely rebuilt after material size changes
- Empty-size requests are retained until layout; concurrent effects are supported
- Reduce Motion suppresses playback and lifecycle transitions clear active effects
- No third-party dependencies and no runtime network access

The products implement the same rise-and-burst concept independently. Pixel-for-pixel or frame-for-frame parity is not promised.

## Requirements

| | Minimum |
|---|---|
| iOS | 15.0 |
| Swift tools | 5.10 |
| Xcode | 15.3 |

## Installation

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies** and enter `https://github.com/ibabyblue/ibabyblue-IParticle.git`. Select the product for your UI framework; most application targets need only one.

To add the package in `Package.swift`, declare the dependency:

```swift
dependencies: [
    .package(
        url: "https://github.com/ibabyblue/ibabyblue-IParticle.git",
        from: "0.1.0"
    )
]
```

Then add the required product to a target. Both are shown here only to document their exact names:

```swift
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "IParticleView", package: "IParticle"),
            .product(name: "IParticleAnimator", package: "IParticle")
        ]
    )
]
```

The current release is `0.1.0`.

## UIKit

```swift
import IParticleView

let particleView = IParticleView(frame: view.bounds)
particleView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
view.addSubview(particleView)

let playback = particleView.play(
    .riseAndBurst(.init(launchShape: .heart, burstShape: .star))
)

particleView.stop(playback) // targeted cancellation
particleView.stopAll()      // cancel everything owned by this view
```

`IParticleView` is transparent, ignores touches, and uses its own bounds as the animation canvas. It animates the rising shape with Core Animation and owns the scattered particles in a real point-mode `CAEmitterLayer`.

## SwiftUI

```swift
import IParticleAnimator
import SwiftUI

struct CelebrationView: View {
    @State private var trigger = 0

    var body: some View {
        Button("Celebrate") { trigger += 1 }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .particleAnimation(
                .riseAndBurst(.init(launchShape: .heart, burstShape: .star)),
                trigger: trigger
            )
    }
}
```

The initial trigger registers without playing. Every later distinct value starts one effect. The modifier overlays a noninteractive `Canvas`; no `UIViewRepresentable`, display link, or public controller is involved.

## Shapes and Defaults

Both products expose module-local names such as `IParticleEffect`, `IParticleShape`, `IParticleColor`, and `IParticleRiseAndBurstConfiguration`. Import only the product used by that source file to avoid ambiguous same-spelling types.

The default launch position is `15%...85%` of width and the burst is `15%...50%` of height from the top. Both products use a fast-entry `0.6...0.9` second `easeOut` launch. SwiftUI follows one subtle lateral curve with a `10...18` point default offset, and every burst particle keeps the launch particle's first configured color. The default burst count is `20...33`. Sizes, durations, counts, speeds, gravity, and normalized coordinates are clamped to documented safe ranges; non-finite input falls back to defaults.

UIKit custom shapes use `UIImage`, SF Symbols, or bundled assets. SwiftUI custom shapes use `Image`, SF Symbols, or bundled assets. Unresolvable content uses the configured fallback shape.

## Lifecycle and Accessibility

- Zero-size playback requests remain ordered until a positive layout is available.
- A width or height change greater than one point clears plans based on old coordinates.
- UIKit stops when its view leaves the window or the application resigns active.
- SwiftUI clears on disappearance or an inactive scene.
- Reduce Motion makes new playback a no-op and clears active motion when enabled.
- Returning to the foreground or disabling Reduce Motion never replays an old event.

## Documentation

- [UIKit Getting Started](Sources/IParticleView/IParticleView.docc/GettingStarted.md)
- [UIKit Lifecycle and Accessibility](Sources/IParticleView/IParticleView.docc/LifecycleAndAccessibility.md)
- [SwiftUI Getting Started](Sources/IParticleAnimator/IParticleAnimator.docc/GettingStarted.md)
- [SwiftUI Lifecycle and Accessibility](Sources/IParticleAnimator/IParticleAnimator.docc/LifecycleAndAccessibility.md)

## Example

The offline `Example` app labels its tabs **UIKit · CAEmitterLayer** and **SwiftUI · Canvas** and demonstrates the public APIs separately. See [Example/README.md](Example/README.md).

## Scope

The initial implementation contains the rise-and-burst family only. The generic effect and shape APIs leave room for additional particle behaviors, such as falling rain, without encoding one motion pattern in the package name.

## License

IParticle is available under the MIT license. See [LICENSE](LICENSE). Release history is maintained in [CHANGELOG.md](CHANGELOG.md).
