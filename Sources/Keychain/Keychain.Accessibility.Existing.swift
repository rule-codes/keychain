extension Keychain.Accessibility {
    public enum Existing: Hashable, Sendable, CaseIterable {
        case replaced
        case kept
    }
}
