# IParticle

Native particle animation for iOS with two independent Swift Package products: a UIKit renderer powered by `CAEmitterLayer`, and a SwiftUI renderer powered by `TimelineView` and `Canvas`.

![iOS 15+](https://img.shields.io/badge/iOS-15%2B-blue)
![Swift 5.10+](https://img.shields.io/badge/Swift-5.10%2B-orange)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

## Features

- A shape rises from a random horizontal position below the view, bursts in the upper portion, scatters, and fades
- A transparent continuous atmosphere combines drifting dots and four-point sparkles, floating edge bubbles, and breathing rose glows
- UIKit `.twinklingSnow()` combines fine crystals with twinkling stars and ribbons. `.perspectiveSnow()` adds snow that drifts toward the viewer with an optional lilac heart. Both play over existing content.
- SwiftUI celebration combines 4–8 meteors, natural primary and secondary fireworks, and scattered twinkling stars
- Independent UIKit and SwiftUI implementations with no shared runtime target
- UIKit uses `CAEmitterLayer` and returns handles for targeted or complete cancellation
- SwiftUI uses `TimelineView` and `Canvas` with an `Equatable` trigger—no controller or UIKit bridge
- Heart, circle, and star built in; custom images, symbols, and assets supported by each platform product
- Geometry is derived from current view bounds and safely rebuilt after material size changes
- Empty-size requests are retained until layout; concurrent effects are supported
- Reduce Motion suppresses travel effects; celebration uses a brief stationary-star fade, and lifecycle transitions clear active effects
- No third-party dependencies and no runtime network access

Both products implement rise-and-burst and atmosphere independently. Celebration is available in `IParticleAnimator` only. Pixel-for-pixel or frame-for-frame parity is not promised.

## Requirements

| | Minimum |
|---|---|
| iOS | 15.0 |
| Swift tools | 5.10 |
| Xcode | 15.3 |

## Installation

### Swift Package Manager

In Xcode, choose **File → Add Package Dependencies** and enter `https://github.com/ibabyblue/IParticle.git`. Select the product for your UI framework; most application targets need only one.

To add the package in `Package.swift`, declare the dependency:

```swift
dependencies: [
    .package(
        url: "https://github.com/ibabyblue/IParticle.git",
        from: "0.5.0"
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

## Atmosphere

`.atmosphere()` is a continuous full-screen overlay for business UI. It renders drifting dots and four-point sparkles, floating bubbles whose color fades inward from the boundary, and softly breathing rose edge glows. The canvas stays transparent, does not draw a background or center darkening, and never intercepts touches. The effect has no tap handling or click-triggered burst.

### UIKit

Add `IParticleView` above the business UI, then retain the returned playback only when targeted cancellation is needed:

```swift
import IParticleView

let atmosphereView = IParticleView(frame: view.bounds)
atmosphereView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
view.addSubview(atmosphereView)

let atmosphere = atmosphereView.play(.atmosphere())
atmosphereView.stop(atmosphere)
```

`IParticleView` disables interaction itself, so controls below the overlay continue receiving touches. `stop(_:)` ends one atmosphere playback and `stopAll()` clears everything owned by the view.

### SwiftUI

Use a `Bool` trigger to declare whether the atmosphere is active:

```swift
import IParticleAnimator
import SwiftUI

struct ContentView: View {
    @State private var atmosphereIsActive = true

    var body: some View {
        BusinessContent()
            .particleAnimation(
                .atmosphere(),
                trigger: atmosphereIsActive
            )
    }
}
```

An initial `true` starts after positive layout, `false` stops the effect, and an unchanged value does nothing. The overlay is hit-testing-disabled and accessibility-hidden. Calling atmosphere with a non-`Bool` trigger is a safe no-op.

## Rise and Burst

### UIKit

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

### SwiftUI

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

The initial trigger registers without playing and every later distinct value starts one effect. The modifier uses a package-owned `TimelineView` and `Canvas`; no `UIViewRepresentable`, display link, public controller, or interaction handling is involved.

## Atmosphere Configuration

Both products define their own `IParticleAtmosphereConfiguration` with the same public fields:

| Property | Default | Resolution |
|---|---:|---:|
| `glowColor` | `#DC4669` | finite package color |
| `sparkleColors` | white, pale pink | empty becomes white |
| `sparkleDensity` | `1` | `0...3` |
| `bubbleDensity` | `1` | `0...3` |
| `glowIntensity` | `1` | `0...2` |
| `breathingDuration` | `5` seconds | `2...20` seconds |

Sparkle count is `floor(canvasArea / 4500 × sparkleDensity)`, capped at 320. Bubble count is `floor((10 + canvasArea / 40000) × bubbleDensity)`, capped at 32. Zero density omits that element family. Atmosphere draws on a transparent canvas so underlying business UI remains visible. Bubble color stays transparent through radius `0...0.85`, then increases linearly to its strongest value at the `1.0` boundary; no separate outline is drawn. Edge-glow opacity combines `glowColor.alpha`, the gradient-stop alpha, `glowIntensity`, and the breathing animation opacity. Edge glows tint underlying content without making the overlay opaque, and the overlay never handles touches.

## Shapes and Defaults

Both products expose module-local names such as `IParticleEffect`, `IParticleShape`, `IParticleColor`, and `IParticleRiseAndBurstConfiguration`. Import only the product used by that source file to avoid ambiguous same-spelling types.

The default launch position is `15%...85%` of width and the burst is `15%...50%` of height from the top. Both products use a fast-entry `0.6...0.9` second `easeOut` launch. SwiftUI follows one subtle lateral curve with a `10...18` point default offset, and every burst particle keeps the launch particle's first configured color. The default burst count is `20...33`. Sizes, durations, counts, speeds, gravity, and normalized coordinates are clamped to documented safe ranges; non-finite input falls back to defaults.

UIKit custom shapes use `UIImage`, SF Symbols, or bundled assets. SwiftUI custom shapes use `Image`, SF Symbols, or bundled assets. Unresolvable content uses the configured fallback shape.

## Celebration (SwiftUI)

SwiftUI also provides `.particleAnimation(.celebration(), trigger: eventID)` for a
4.2-second pastel meteor-to-firework sequence with scattered star remnants. Each distinct event
restarts its celebration in the same modifier. See the
[celebration guide](Sources/IParticleAnimator/IParticleAnimator.docc/Celebration.md)
and the Example app's **Celebration** tab.

```swift
BusinessContent()
    .overlay {
        Color.clear
            .particleAnimation(
                .celebration(.init(backdropOpacity: 0.25)),
                trigger: purchaseSuccessEvent
            )
            .ignoresSafeArea()
    }
```

Increment a caller-owned event counter on the main actor after success. The initial
value does not play. Each primary explosion leaves 26–34 stars and produces 5–7
nearby secondary points, each with 10–15 smaller stars. All particles expand
naturally; the effect does not force a full-screen distribution.

`IParticleCelebrationConfiguration.backdropOpacity` controls optional black dimming
beneath the particles. It defaults to `0`, clamps finite values to `0...1`, and
uses `0` for non-finite values. The backdrop fades in over 0.25 seconds and out
over the last 0.65 seconds; Reduce Motion shares the stars' 0.8-second fade.
It covers the modified view's bounds and follows the same restart and cleanup
rules as the particles. Configuration changes apply on the next trigger.

The overlay passes touches through. Its host must remain mounted for
the 4.2-second playback: applications that dismiss their purchase page should own
the overlay above that page. Purchase verification, navigation, and host cleanup
remain application responsibilities. Cached star and glow artwork reduces drawing
cost without changing the choreography.

## Lifecycle and Accessibility

- Zero-size playback requests remain ordered until a positive layout is available.
- A width or height change greater than one point clears transient rise-and-burst plans based on old coordinates.
- UIKit rebuilds active atmosphere layers under the same `IParticlePlayback`; SwiftUI rebuilds its active atmosphere with the same seed.
- UIKit stops when its view leaves the window or the application resigns active.
- SwiftUI clears on disappearance or an inactive scene.
- Reduce Motion makes rise-and-burst and atmosphere playback a no-op. SwiftUI celebration instead uses a 0.8-second stationary-star fade; changing the preference clears current playback without replay.
- Lifecycle cleanup removes atmosphere as well as transient work. Returning to the foreground or disabling Reduce Motion never replays it: call UIKit `play` again or make a fresh SwiftUI `false → true` transition.

## Documentation

- [UIKit Getting Started](Sources/IParticleView/IParticleView.docc/GettingStarted.md)
- [UIKit Lifecycle and Accessibility](Sources/IParticleView/IParticleView.docc/LifecycleAndAccessibility.md)
- [SwiftUI Getting Started](Sources/IParticleAnimator/IParticleAnimator.docc/GettingStarted.md)
- [SwiftUI Lifecycle and Accessibility](Sources/IParticleAnimator/IParticleAnimator.docc/LifecycleAndAccessibility.md)
- [SwiftUI Celebration](Sources/IParticleAnimator/IParticleAnimator.docc/Celebration.md)

## Example

The offline `Example` app demonstrates the public APIs in **UIKit · CAEmitterLayer**, **SwiftUI · Canvas**, and **Celebration** tabs. See [Example/README.md](Example/README.md).

## Scope

The package contains rise-and-burst and atmosphere families in both products, plus celebration in SwiftUI. UIKit/Core Animation and SwiftUI/Canvas own independent configurations, plans, and renderers; exact visual parity is not a contract.

## License

IParticle is available under the MIT license. See [LICENSE](LICENSE). Release history is maintained in [CHANGELOG.md](CHANGELOG.md).
