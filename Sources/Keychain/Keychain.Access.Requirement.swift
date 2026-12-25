extension Keychain.Access {
    public struct Requirement: Hashable, Sendable {
        public let factors: Set<Factor>
        public let combination: Combination
        public let applicationPassword: Bool

        public init(_ factors: Set<Factor>, combined combination: Combination = .any, applicationPassword: Bool = false) {
            self.factors = factors
            let joined = factors.count > 1 || (applicationPassword && !factors.isEmpty && factors != [.presence])
            self.combination = joined ? combination : .any
            self.applicationPassword = applicationPassword
        }
    }
}

extension Keychain.Access.Requirement {
    public static var presence: Self { Self([.presence]) }

    public static var passcode: Self { Self([.passcode]) }

    public static var companion: Self { Self([.companion]) }

    public static func biometry(_ biometry: Keychain.Access.Biometry) -> Self {
        Self([.biometry(biometry)])
    }

    public static func any(_ factors: Set<Keychain.Access.Factor>) -> Self {
        Self(factors, combined: .any)
    }

    public static func all(_ factors: Set<Keychain.Access.Factor>) -> Self {
        Self(factors, combined: .all)
    }
}
