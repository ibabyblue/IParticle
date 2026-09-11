# ``IParticleAnimator``

Overlay particle effects using native SwiftUI `TimelineView` and `Canvas` rendering.

## Overview

Attach `particleAnimation(_:trigger:)` to any SwiftUI view. Rise-and-burst uses distinct trigger events. Atmosphere uses Bool activation and owns at most one continuous immutable plan.

Celebration uses distinct trigger events to restart a 4.2-second pastel meteor,
firework, and star sequence. See <doc:Celebration> for layout and accessibility.

The SwiftUI product has no public controller, UIKit bridge, display link, or shared runtime target. Its visual timing can differ from the independent UIKit implementation.

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Celebration>
- ``IParticleEffect``
- ``IParticleRiseAndBurstConfiguration``
- ``IParticleAtmosphereConfiguration``
- ``IParticleCelebrationConfiguration``

### Appearance

- ``IParticleShape``
- ``IParticleColor``

### Behavior

- <doc:LifecycleAndAccessibility>
