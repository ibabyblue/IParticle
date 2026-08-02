# ``IParticleAnimator``

Overlay particle effects using native SwiftUI `TimelineView` and `Canvas` rendering.

## Overview

Attach ``SwiftUICore/View/particleAnimation(_:trigger:)`` to any SwiftUI view. The initial `Equatable` trigger registers without playback; each later distinct value creates exactly one immutable particle plan.

The SwiftUI product has no public controller, UIKit bridge, display link, or shared runtime target. Its visual timing can differ from the independent UIKit implementation.

## Topics

### Essentials

- <doc:GettingStarted>
- ``IParticleEffect``
- ``IParticleRiseAndBurstConfiguration``

### Appearance

- ``IParticleShape``
- ``IParticleColor``

### Behavior

- <doc:LifecycleAndAccessibility>
