# Celebration

Play curved meteors that explode into irregular fireworks and scattered twinkling stars.

## Usage

```swift
import IParticleAnimator
import SwiftUI

struct CelebrationExample: View {
    @State private var celebrationTrigger = 0

    var body: some View {
        ZStack {
            Color.white
            Button("Celebrate") { celebrationTrigger += 1 }
        }
        .particleAnimation(.celebration(), trigger: celebrationTrigger)
    }
}
```

Update the caller-owned trigger on the main actor. Its initial value only registers
state; every later distinct value requests playback. Equal values do nothing.
Unlike rise-and-burst, a new celebration replaces the previous celebration in the
same modifier. There is no public controller, completion callback, or purchase logic.

## Appearance and layout

### Optional backdrop

The default `.celebration()` remains transparent. To darken content beneath the
particles, pass `.celebration(.init(backdropOpacity: 0.25))` through the same modifier.
``IParticleCelebrationConfiguration/backdropOpacity`` defaults to `0`; finite
values clamp to `0...1`, and non-finite values fall back to `0`. Configuration is
captured at playback start; changing it without a new trigger does not restart.

The black backdrop smoothly fades in over 0.25 seconds, holds the configured
opacity, and fades out over the last 0.65 seconds of the 4.2-second sequence.
With Reduce Motion it shares the stationary stars' 0.8-second fade. It fills only
the modified view's bounds, follows the caller's safe-area policy, and draws
behind all particles in the same Canvas. No extra view layer, timer, blur, or
offscreen filter is needed. Restarts replace the backdrop with the new playback;
invalid layout, expiration, and lifecycle cancellation leave no dimming behind.

### Particles

Each playback chooses four to eight meteors with randomized paths and staggered
launches. Flights last 0.65–0.85 seconds, with gently accelerating light cores and
tapered, fading trails sampled from recent positions. Each endpoint becomes its
own explosion center. Embers scatter with random radial velocities, drag, gravity,
and lifetimes. The primary explosion immediately scatters 26–34 star remnants along their
original radial trajectories. Around each primary center, five to seven smaller
secondary points appear after independent delays of 0.30–0.60 seconds. Their
random offsets span 0.08–0.20 canvas widths in any direction; no connecting
carrier particles are drawn. Each point flashes and emits ten to fifteen smaller
stars. These additions do not replace or delay the primary explosion.

Each primary explosion also emits 22 short-lived embers. Star remnants slow,
fall, twinkle independently, and fade during their last 0.65 seconds. There are
no destination positions or screen-coverage constraints. All random choices are
made once per playback, so timeline updates never rearrange particles. The
whole effect also fades at its end.
The frame at 4.2 seconds is transparent and playback resources expire.

Pink, blue, and yellow pastel fills use stronger edges and soft glow so that they
remain visible on white. Centers and travel scale with the modified view's bounds;
firework expansion scales with width. Star radii and line widths remain in points.
The caller chooses the display region, safe-area policy, background, and optional dimming. The package
does not insert a window, navigate, or delay a business operation. A page that leaves
before completion also ends its overlay.

The overlay preserves base layout, permits touches through to underlying controls,
and hides decorative elements from accessibility. A standalone celebration requests
at most 60 timeline updates per second. Other active effect families retain their
existing timeline cadence.

## Rendering cost

The SwiftUI renderer reuses a bounded catalog of 33 transparent sRGB sprite recipes for
stars and light cores. Core Graphics creates that artwork once before the first
playback clock starts; Canvas still owns every frame, position, rotation, scale,
and opacity. Each star recipe has a separate glow image, keeping the catalog
bounded at 63 images. The shared catalog has no per-particle or per-playback cache growth.
If bitmap allocation fails, vector rendering remains available as a fallback.

Star sprites use five canonical radii per shape and palette, then scale to each
particle's exact radius. Trails retain their sampled curved geometry and fading
gradients; their heads use cached light cores. Reusing the artwork avoids hundreds
of filtered particle layers and repeated radial-gradient rasterization each frame.
Particle counts, trajectories, explosion timing, and reduced-motion behavior are
independent of this rendering optimization. The implementation supports iOS 15
without UIKit, ImageRenderer, or external dependencies.

## Lifecycle and accessibility

Zero-size events wait for positive layout. A size change greater than one point,
disappearance, an inactive scene, or a changed Reduce Motion preference clears
pending events, active playback, and expiry tasks. Returning does not replay an old
event; send a fresh trigger after layout is available.

With Reduce Motion already enabled, a fresh celebration plays twelve stationary
stars that fade in and out over 0.8 seconds, without travel, expansion, or twinkling.
This fallback is specific to celebration; existing effect families remain no-ops.
Celebration is available only in `IParticleAnimator`.
