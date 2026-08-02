# Getting Started with UIKit

Add an `IParticleView` above the content that should receive particles.

```swift
import IParticleView

let particles = IParticleView(frame: view.bounds)
particles.autoresizingMask = [.flexibleWidth, .flexibleHeight]
view.addSubview(particles)

let playback = particles.play(
    .riseAndBurst(
        .init(
            launchShape: .heart,
            burstShape: .star,
            colors: [.rose, .pink, .purple]
        )
    )
)
```

Call `stop(_:)` with the returned handle to cancel one playback, or `stopAll()` to cancel every playback and queued request owned by the view. Multiple calls can run concurrently.

## Rendering

The launch shape follows a Core Animation path from below the current bounds to a randomized point in the upper region. At burst time, a point-mode `CAEmitterLayer` emits three cell roles: the configured burst shape, a spark, and a short-lived trail spark. The emitter stops its birth rate after a short one-shot interval while existing particles finish naturally.

Built-in `.heart`, `.circle`, and `.star` shapes render without assets. Use `.image(_:)`, `.systemSymbol(name:)`, or `.asset(name:bundle:)` for custom visuals. Invalid custom content uses `fallbackShape`.

## Units and Safety

`spawnXRange` and `burstYRange` are fractions of width and height in `0...1`; all other distances are points, durations are seconds, speed is points per second, and gravity is points per second squared. Values are bounded before rendering. A non-finite range falls back to the complete default for that field.
