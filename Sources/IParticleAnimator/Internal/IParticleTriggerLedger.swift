/// Tracks one Equatable SwiftUI trigger without imposing identity semantics.
struct IParticleTriggerLedger<Trigger: Equatable> {
    /// The most recently observed trigger, if any.
    private var lastValue: Trigger?

    /// Creates an uninitialized trigger ledger.
    init() {}

    /// Creates a ledger whose initial value is already registered.
    init(initialValue: Trigger) {
        lastValue = initialValue
    }

    /// Registers a value and reports whether it differs from the preceding one.
    mutating func observe(_ value: Trigger) -> Bool {
        defer { lastValue = value }
        guard let lastValue else { return false }
        return lastValue != value
    }
}
