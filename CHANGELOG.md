# Changelog

## 0.5.1 - 2026-11-26

- Remove the lilac heart from UIKit perspective snowfall. Existing calls that pass `showsHeart` now display only snow.

## 0.5.0 - 2026-11-25

- Add `IParticleEffect.twinklingSnow()` to UIKit for falling snow crystals, curled ribbons, and two columns of independently twinkling pastel stars.
- Add `IParticleEffect.perspectiveSnow(amount:speed:showsHeart:)` to UIKit for snow that grows into view, with configurable density, speed, and an optional lilac heart.
- Add an offline snow preview to the Example app with controls to switch, stop, and replay both transparent overlays.

## 0.4.0 - 2026-09-11

- Add `IParticleCelebrationConfiguration.backdropOpacity` for optional black dimming beneath the SwiftUI particle canvas, defaulting to transparent and clamped to `0...1`.
- Share backdrop fade, restart, geometry, accessibility, and cleanup with the celebration timeline; particle choreography remains unchanged.
- Enable a `0.25` backdrop in the offline Celebration example and verify visible dimming and restoration.

## 0.3.0 - 2026-09-11

- Add SwiftUI `.celebration()` with a continuous 4.2-second sequence of tapered meteors, irregular fireworks with random local secondary bursts, and scattered twinkling star remnants, restartable event playback, and a 0.8-second reduced-motion fade.
- Use 4–8 meteors, 26–34 primary star remnants per explosion, and 5–7 local secondary points with 10–15 smaller stars each.
- Cache celebration star and light artwork in a bounded sprite catalog to reduce dense-firework rendering stalls without changing particle counts or choreography.
- Add an offline Celebration demo with replay, light/dark backgrounds, and accessibility status, plus deterministic choreography and UI rendering tests.

## 0.2.1 - 2026-08-04

- Preserve `glowColor.alpha` in UIKit atmosphere gradients so color opacity composes with gradient stops, glow intensity, and breathing opacity.
- Configure both offline Demo atmosphere examples with a `0.1` glow-color alpha.

## 0.2.0 - 2026-08-03

- Add independent transparent UIKit/Core Animation and SwiftUI Canvas atmosphere overlays with drifting sparkles, inward-fading boundary bubbles, breathing edge glows, deterministic layout tests, and lifecycle-safe activation.

## 0.1.0 - 2026-08-02

- Add independent UIKit CAEmitterLayer and SwiftUI Canvas rise-and-burst products.
- Add built-in heart, circle, and star shapes with platform-native custom image support.
- Add bounds adaptation, concurrent playback, lifecycle cleanup, and Reduce Motion behavior.
- Add package tests, DocC catalogs, and an offline dual-renderer example.
