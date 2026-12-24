extension Keychain.Access {
    public enum Requirement: Hashable, Sendable {
        case presence
        case passcode
        case biometry(Biometry)
        case either(Biometry)
        case both(Biometry)
    }
}
