# Lifecycle and Accessibility in SwiftUI

For rise-and-burst, the first trigger is registration, not an event. Every later distinct value requests one playback; assigning an equal value does nothing. Multiple transient plans can draw concurrently. Atmosphere instead uses Bool state: initial `true` activates, `false` stops, and equal values are idempotent.

If the modifier has zero geometry when an event arrives, transient effects remain pending in event order and one atmosphere activation may remain pending. Positive geometry flushes them once. A width or height change greater than one point clears transient plans but rebuilds active atmosphere from normalized values with the same seed.

The private model cancels pending events, plans, and expiry tasks on disappearance or when the scene becomes inactive. Returning active never replays an earlier trigger. Atmosphere requires a fresh `false → true` transition after lifecycle cleanup.

SwiftUI's `accessibilityReduceMotion` environment value suppresses rise-and-burst and atmosphere. Celebration instead uses a 0.8-second stationary-star fade for fresh events. Changing the preference clears active work and never synthesizes or replays an event; use a fresh event or atmosphere `false → true` transition.

Celebration follows transient registration, geometry, and lifecycle rules. A new
event replaces its previous plan in the same modifier instead of stacking it. See
<doc:Celebration> for its choreography and reduced-motion fallback.

Both modifiers apply `allowsHitTesting(false)` and `accessibilityHidden(true)` to their overlays. Atmosphere never intercepts underlying controls.
