extension Keychain {
    /// A generic password, found by its service and, when it has one, its account.
    public struct Item: Hashable, Sendable {
        public let service: String
        /// nil finds an item of this service under any account, and adds one under the user's name.
        public let account: String?

        public init(service: String, account: String? = nil) {
            self.service = service
            self.account = account
        }
    }
}
