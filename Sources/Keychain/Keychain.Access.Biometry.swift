extension Keychain.Access {
    public enum Biometry: Hashable, Sendable, CaseIterable {
        case enrolled
        case current
    }
}
