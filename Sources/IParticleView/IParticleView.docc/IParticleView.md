# ``IParticleView``

Play transient emitter particles and persistent atmosphere effects with UIKit and Core Animation.

## Overview

Add ``IParticleView/IParticleView`` above application content and call ``IParticleView/IParticleView/play(_:)``. Each call returns an ``IParticlePlayback`` for targeted cancellation. The view is transparent, ignores touches, and derives absolute paths from its current bounds.

The UIKit product is independent from the SwiftUI product. It imports no SwiftUI code and shares no runtime target with `IParticleAnimator`.

## Topics

### Essentials

- <doc:GettingStarted>
- ``IParticleView/IParticleView``
- ``IParticleEffect``
- ``IParticleRiseAndBurstConfiguration``
- ``IParticleAtmosphereConfiguration``
- ``IParticlePlayback``

### Appearance

- ``IParticleShape``
- ``IParticleColor``

### Behavior

- <doc:LifecycleAndAccessibility>
