extension Keychain {
    public enum Scope: Hashable, Sendable {
        case standard
        case protected(group: String? = nil, synchronized: Bool = false, accessibility: Accessibility? = nil)
    }
}
