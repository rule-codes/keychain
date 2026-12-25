extension Keychain.Access {
    public enum Combination: Hashable, Sendable, CaseIterable {
        case any
        case all
    }
}
