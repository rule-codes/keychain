extension Keychain {
    public struct Access: Hashable, Sendable {
        public let requirement: Requirement
        public let accessibility: Accessibility

        public init(_ requirement: Requirement, accessibility: Accessibility = .unlockedThisDevice) {
            self.requirement = requirement
            self.accessibility = accessibility
        }
    }
}
