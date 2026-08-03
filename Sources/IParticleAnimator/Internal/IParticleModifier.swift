import SwiftUI

/// Private SwiftUI modifier that owns trigger and lifecycle state.
struct IParticleModifier<Trigger: Equatable>: ViewModifier {
    /// The effect routed by trigger changes.
    let effect: IParticleEffect
    /// The current caller-owned event value.
    let trigger: Trigger

    @StateObject private var model: IParticleAnimatorModel<Trigger>
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    /// Creates a modifier and registers its initial trigger without playback.
    init(effect: IParticleEffect, trigger: Trigger) {
        self.effect = effect
        self.trigger = trigger
        _model = StateObject(wrappedValue: IParticleAnimatorModel(initialTrigger: trigger))
    }

    /// Overlays noninteractive Canvas content without affecting base layout.
    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { proxy in
                IParticleCanvas(model: model)
                    .onAppear {
                        model.setReduceMotionEnabled(reduceMotion)
                        // A UIHostingController can report `.background` as its
                        // initial environment value even while visible. Later
                        // transitions remain useful, but must not seed pause.
                        model.updateCanvasSize(proxy.size)
                    }
                    .onChange(of: proxy.size) { size in
                        model.updateCanvasSize(size)
                    }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .onChange(of: trigger) { value in
            model.observe(trigger: value, effect: effect)
        }
        .onChange(of: reduceMotion) { enabled in
            model.setReduceMotionEnabled(enabled)
        }
        .onChange(of: scenePhase) { phase in
            model.setSceneActive(phase == .active)
        }
        .onDisappear {
            model.clear()
        }
    }
}

/// Bool-specific modifier that supports declarative atmosphere activation.
struct IParticleBoolModifier: ViewModifier {
    /// The continuous or transient effect selected by the caller.
    let effect: IParticleEffect
    /// The current activation or event value.
    let trigger: Bool

    /// Modifier-owned rendering and lifecycle state.
    @StateObject private var model: IParticleAnimatorModel<Bool>
    /// The current Reduce Motion preference.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The current SwiftUI scene lifecycle phase.
    @Environment(\.scenePhase) private var scenePhase

    /// Creates a Bool modifier and registers its initial trigger value.
    init(effect: IParticleEffect, trigger: Bool) {
        self.effect = effect
        self.trigger = trigger
        _model = StateObject(
            wrappedValue: IParticleAnimatorModel(initialTrigger: trigger)
        )
    }

    /// Overlays noninteractive Canvas content without affecting base layout.
    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { proxy in
                IParticleCanvas(model: model)
                    .onAppear {
                        model.setReduceMotionEnabled(reduceMotion)
                        model.updateCanvasSize(proxy.size)
                        model.observeInitialBool(trigger: trigger, effect: effect)
                    }
                    .onChange(of: proxy.size) { size in
                        model.updateCanvasSize(size)
                    }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .onChange(of: trigger) { value in
            model.observeBool(trigger: value, effect: effect)
        }
        .onChange(of: reduceMotion) { enabled in
            model.setReduceMotionEnabled(enabled)
        }
        .onChange(of: scenePhase) { phase in
            model.setSceneActive(phase == .active)
        }
        .onDisappear {
            model.clear()
        }
    }
}
