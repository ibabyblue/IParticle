# Lifecycle and Accessibility in UIKit

The view owns every playback layer and cancelable delayed action.

Calls made while bounds are empty remain queued in call order and start once layout supplies positive dimensions. Concurrent calls remain independent, so stopping one playback does not disturb another. A width or height change greater than one point clears transient rise-and-burst work because its path used the previous coordinate space. Active atmosphere playbacks rebuild their deterministic normalized scenes under the same `IParticlePlayback` identity and seed.

Playback is cleared when the view leaves its window or the application resigns active. Returning to the foreground does not replay old work; start atmosphere with a new `play(_:)` call.

When Reduce Motion is enabled, `play(_:)` returns a valid handle but starts and queues nothing. If the setting becomes enabled during playback, the view cancels all effects immediately. Disabling it later does not replay an earlier request.

`IParticleView` keeps `isUserInteractionEnabled` false and allows underlying content to receive touches. Atmosphere is a continuous visual layer only.
