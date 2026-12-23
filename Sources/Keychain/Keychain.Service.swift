extension Keychain {
    public struct Service: Hashable, Sendable {
        public let name: String
        public let scope: Scope

        public init(name: String, scope: Scope = .standard) {
            self.name = name
            self.scope = scope
        }
    }
}
