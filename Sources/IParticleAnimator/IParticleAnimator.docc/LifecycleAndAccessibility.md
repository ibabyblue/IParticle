# Lifecycle and Accessibility in SwiftUI

The first trigger is registration, not an event. Every later distinct value requests one playback; assigning an equal value does nothing. Multiple plans can draw concurrently.

If the modifier has zero geometry when an event arrives, the effect remains pending in event order. Positive geometry flushes every pending effect once. A width or height change greater than one point clears existing plans because their coordinates were calculated for the old size.

The private model cancels pending events, plans, and expiry tasks on disappearance or when the scene becomes inactive. Returning active never replays an earlier trigger.

SwiftUI's `accessibilityReduceMotion` environment value pauses creation and clears active work. Turning Reduce Motion off does not synthesize or replay an event; change the trigger again to request playback.
