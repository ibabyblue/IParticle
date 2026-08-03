# IParticle Demo

This offline iOS 15 example presents both independent package products in one tab bar:

- **UIKit · CAEmitterLayer** embeds `IParticleView`, calls `play(_:)` imperatively, and exposes single, rapid-three, atmosphere Start/Stop, and stop-all actions.
- **SwiftUI · Canvas** attaches `particleAnimation(_:trigger:)` to native SwiftUI views, changes an event trigger for transient playback, and uses an Atmosphere Toggle for declarative continuous activation.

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
