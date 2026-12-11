extension Keychain {
    public struct Item: Hashable, Sendable {
        public let service: String
        public let account: String?

        public init(service: String, account: String? = nil) {
            self.service = service
            self.account = account
        }
    }
}
