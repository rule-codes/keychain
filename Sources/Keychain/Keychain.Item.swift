extension Keychain {
    public struct Item: Hashable, Sendable {
        public let service: String
        public let account: String?
        public let scope: Scope
        public let accessibility: Accessibility?

        public init(service: String, account: String? = nil, scope: Scope = .standard, accessibility: Accessibility? = nil) {
            self.service = service
            self.account = account
            self.scope = scope
            self.accessibility = accessibility
        }
    }
}
