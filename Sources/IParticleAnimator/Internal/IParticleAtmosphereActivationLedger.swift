/// The state transition requested by a Bool atmosphere trigger.
enum IParticleAtmosphereActivationAction: Equatable {
    /// No rendering state should change.
    case none
    /// A fresh atmosphere should start when lifecycle and geometry permit.
    case start
    /// The current or pending atmosphere should stop.
    case stop
}

/// Tracks declarative Bool activation and lifecycle invalidation.
struct IParticleAtmosphereActivationLedger {
    /// The most recently observed activation value.
    private var lastValue: Bool?
    /// Whether a lifecycle cleanup requires a false-to-true transition.
    private var requiresFreshFalse = false

    /// Observes a Bool and returns its idempotent activation action.
    mutating func observe(_ isActive: Bool) -> IParticleAtmosphereActivationAction {
        guard lastValue != isActive else { return .none }
        let previous = lastValue
        lastValue = isActive
        if isActive {
            return requiresFreshFalse ? .none : .start
        }
        let shouldStop = previous == true && !requiresFreshFalse
        requiresFreshFalse = false
        return shouldStop ? .stop : .none
    }

    /// Invalidates an active true value without changing the observed input.
    mutating func invalidateActiveValue() {
        if lastValue == true { requiresFreshFalse = true }
    }
}
