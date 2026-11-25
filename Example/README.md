# IParticle Demo

This offline iOS 15 example presents both independent package products and a celebration preview in one tab bar:

- **UIKit · CAEmitterLayer** embeds `IParticleView`, calls `play(_:)` imperatively, and exposes single, rapid-three, atmosphere Start/Stop, and stop-all actions.
- **SwiftUI · Canvas** attaches `particleAnimation(_:trigger:)` to native SwiftUI views, changes an event trigger for transient playback, and uses an Atmosphere Toggle for declarative continuous activation.
- **Celebration** previews the SwiftUI `.celebration()` effect. Tap **Replay celebration** for the 4.2-second sequence; tap again during playback to restart. **Dark background** tests contrast. Enabling **Settings → Accessibility → Motion → Reduce Motion** in the simulator selects the 0.8-second stationary-star fade; the page labels the active mode.
- **飘雪** opens a neutral stage with **星光飘雪** and **纵深飘雪** selectors. Playback starts on entry. Use **停止** and **播放** to clear or replay the selected overlay. Launch with `--snow-preview` or `--perspective-snow-preview` to open a scene directly.

The Celebration example uses `.celebration(.init(backdropOpacity: 0.25))` to dim
the page beneath the particles during playback and restore it afterward. The
package default remains transparent. Dimming and particles share the same clock
and Reduce Motion fallback; the controls remain interactive throughout.

The optional launch argument `--celebration-preview` opens the celebration tab directly.

Both screens select heart, circle, or star shapes. Atmosphere uses a transparent overlay above each demo background, remains behind the controls, and never intercepts touches. Their source files import only the product they demonstrate; `DemoCatalogViewController` is the application-level host that embeds the SwiftUI screen. Package sources contain no bridge between the renderers, and exact visual parity is not guaranteed.

The app uses only the local package at `..`, has no runtime network behavior, and leaves `DEVELOPMENT_TEAM` empty.

Generate and run:

```bash
xcodegen generate --spec Example/project.yml --project Example
xcodebuild test \
  -project Example/IParticleDemo.xcodeproj \
  -scheme IParticleDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' \
  CODE_SIGNING_ALLOWED=NO
```
