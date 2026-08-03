# Lifecycle and Accessibility in SwiftUI

For rise-and-burst, the first trigger is registration, not an event. Every later distinct value requests one playback; assigning an equal value does nothing. Multiple transient plans can draw concurrently. Atmosphere instead uses Bool state: initial `true` activates, `false` stops, and equal values are idempotent.

If the modifier has zero geometry when an event arrives, transient effects remain pending in event order and one atmosphere activation may remain pending. Positive geometry flushes them once. A width or height change greater than one point clears transient plans but rebuilds active atmosphere from normalized values with the same seed.

The private model cancels pending events, plans, and expiry tasks on disappearance or when the scene becomes inactive. Returning active never replays an earlier trigger. Atmosphere requires a fresh `false → true` transition after lifecycle cleanup.

SwiftUI's `accessibilityReduceMotion` environment value pauses creation and clears active work. Turning Reduce Motion off does not synthesize or replay an event; use a fresh event or atmosphere `false → true` transition.

Both modifiers apply `allowsHitTesting(false)` and `accessibilityHidden(true)` to their overlays. Atmosphere never intercepts underlying controls.
