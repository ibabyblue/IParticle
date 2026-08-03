# ``IParticleAnimator``

Overlay particle effects using native SwiftUI `TimelineView` and `Canvas` rendering.

## Overview

Attach `particleAnimation(_:trigger:)` to any SwiftUI view. Rise-and-burst uses distinct trigger events. Atmosphere uses Bool activation and owns at most one continuous immutable plan.

The SwiftUI product has no public controller, UIKit bridge, display link, or shared runtime target. Its visual timing can differ from the independent UIKit implementation.

## Topics

### Essentials

- <doc:GettingStarted>
- ``IParticleEffect``
- ``IParticleRiseAndBurstConfiguration``
- ``IParticleAtmosphereConfiguration``

### Appearance

- ``IParticleShape``
- ``IParticleColor``

### Behavior

- <doc:LifecycleAndAccessibility>
