extension Keychain.Item {
    public struct Guarded: Hashable, Sendable {
        public let service: String
        public let account: String?
        public let group: String?
        public let access: Keychain.Access

        public init(service: String, account: String? = nil, group: String? = nil, access: Keychain.Access) {
            self.service = service
            self.account = account
            self.group = group
            self.access = access
        }
    }
}
