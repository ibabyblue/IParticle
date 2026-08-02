# Lifecycle and Accessibility in UIKit

The view owns every playback layer and cancelable delayed action.

Calls made while bounds are empty remain queued in call order and start once layout supplies positive dimensions. Concurrent calls remain independent, so stopping one playback does not disturb another. A width or height change greater than one point clears active and pending effects because their paths use the previous coordinate space.

Playback is cleared when the view leaves its window or the application resigns active. Returning to the foreground does not replay old work.

When Reduce Motion is enabled, `play(_:)` returns a valid handle but starts and queues nothing. If the setting becomes enabled during playback, the view cancels all effects immediately. Disabling it later does not replay an earlier request.
