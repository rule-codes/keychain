extension Keychain {
    public enum Accessibility: Hashable, Sendable, CaseIterable {
        case unlocked
        case unlockedThisDevice
        case firstUnlock
        case firstUnlockThisDevice
        case passcodeThisDevice
    }
}
