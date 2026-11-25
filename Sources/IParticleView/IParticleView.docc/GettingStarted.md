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

let atmosphere = particles.play(.atmosphere())
particles.stop(atmosphere)
```

Call `stop(_:)` with the returned handle to cancel one playback, or `stopAll()` to cancel every playback and queued request owned by the view. Multiple calls can run concurrently.

## Rendering

The launch shape follows a Core Animation path from below the current bounds to a randomized point in the upper region. At burst time, a point-mode `CAEmitterLayer` emits three cell roles: the configured burst shape, a spark, and a short-lived trail spark. The emitter stops its birth rate after a short one-shot interval while existing particles finish naturally.

Atmosphere owns a persistent Core Animation tree over a transparent canvas, with floating radial bubbles, drifting dots and four-point sparkles, and breathing edge glows. Bubble color remains transparent through radius `0...0.85`, then increases linearly to its strongest value at the `1.0` boundary without a separate outline. Underlying content remains visible, and the view stays noninteractive.

Built-in `.heart`, `.circle`, and `.star` shapes render without assets. Use `.image(_:)`, `.systemSymbol(name:)`, or `.asset(name:bundle:)` for custom visuals. Invalid custom content uses `fallbackShape`.

## Snow overlays

On the main actor, call `particles.play(.twinklingSnow())` for fine falling crystals and a repeating 5.628-second star and confetti sequence. Use `particles.play(.perspectiveSnow())` for 500 white particles that grow toward the viewer, a lilac heart. The perspective field defaults to 0.9× speed. Set `amount`, `speed` and `showsHeart` to adjust the field.

Both effects draw into transparent bounds and run until stopped. Resizing preserves the handle. The view clears playback when detached, when the app resigns active or when Reduce Motion becomes enabled.

## Units and Safety

`spawnXRange` and `burstYRange` are fractions of width and height in `0...1`; all other distances are points, durations are seconds, speed is points per second, and gravity is points per second squared. Values are bounded before rendering. A non-finite range falls back to the complete default for that field.

Atmosphere density resolves to `0...3`, glow intensity to `0...2`, and the complete breathing cycle to `2...20` seconds. Empty sparkle colors become white. Sparkles scale by canvas area and cap at 320; bubbles cap at 32.
