# Getting Started with SwiftUI

Use a changing `Equatable` value as an event trigger.

```swift
import IParticleAnimator
import SwiftUI

struct CelebrationView: View {
    @State private var trigger = 0

    var body: some View {
        Button("Celebrate") { trigger += 1 }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .particleAnimation(
                .riseAndBurst(
                    .init(launchShape: .heart, burstShape: .star)
                ),
                trigger: trigger
            )
    }
}
```

The modifier preserves base layout and overlays a hit-testing-disabled, accessibility-hidden `Canvas`. A private state object creates immutable plans only when triggers change; `TimelineView` supplies frame dates without publishing per-frame model mutations.

Built-in `.heart`, `.circle`, and `.star` shapes are drawn as paths. Use `.image(_:)`, `.systemSymbol(name:)`, or `.asset(name:bundle:)` for SwiftUI images.

## Units and Safety

Normalized position ranges use `0...1`. Sizes and wobble use points, durations use seconds, speed uses points per second, gravity uses points per second squared, and drag is a per-second coefficient. Unsafe finite values are clamped; non-finite ranges use this product's independent defaults.
