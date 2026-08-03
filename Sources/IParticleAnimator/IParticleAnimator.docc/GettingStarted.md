# Getting Started with SwiftUI

Use a changing `Equatable` value as an event trigger.

```swift
import IParticleAnimator
import SwiftUI

struct CelebrationView: View {
    @State private var trigger = 0
    @State private var atmosphereIsActive = false

    var body: some View {
        Button("Celebrate") { trigger += 1 }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .particleAnimation(
                .riseAndBurst(
                    .init(launchShape: .heart, burstShape: .star)
                ),
                trigger: trigger
            )
            .particleAnimation(.atmosphere(), trigger: atmosphereIsActive)
    }
}
```

The modifier preserves base layout and overlays a hit-testing-disabled, accessibility-hidden `Canvas`. A private state object creates immutable plans only when triggers change; `TimelineView` supplies frame dates without publishing per-frame model mutations.

Atmosphere uses the Bool-specific overload. Initial `true` starts after positive geometry, `false` stops, and equal values do nothing. A non-Bool atmosphere trigger is a safe no-op. The transparent Canvas draws floating bubbles, drifting dots and four-point sparkles, and breathing edge glows without interaction handling. Bubble color remains transparent through radius `0...0.85`, then increases linearly to its strongest value at the `1.0` boundary without a separate outline, so underlying content remains visible.

Built-in `.heart`, `.circle`, and `.star` shapes are drawn as paths. Use `.image(_:)`, `.systemSymbol(name:)`, or `.asset(name:bundle:)` for SwiftUI images.

## Units and Safety

Normalized position ranges use `0...1`. Sizes and wobble use points, durations use seconds, speed uses points per second, gravity uses points per second squared, and drag is a per-second coefficient. Unsafe finite values are clamped; non-finite ranges use this product's independent defaults.

Atmosphere density resolves to `0...3`, glow intensity to `0...2`, and the complete breathing cycle to `2...20` seconds. Empty sparkle colors become white. Sparkles cap at 320 and bubbles at 32 after area-based count scaling.
