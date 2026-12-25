extension Keychain.Access {
    public enum Factor: Hashable, Sendable {
        case presence
        case passcode
        case biometry(Biometry)
        case companion
    }
}

extension Keychain.Access.Factor: CaseIterable {
    public static var allCases: [Self] {
        [.presence, .passcode] + Keychain.Access.Biometry.allCases.map(Self.biometry) + [.companion]
    }
}
