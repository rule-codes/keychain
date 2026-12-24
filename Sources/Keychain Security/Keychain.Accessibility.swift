#if canImport(Security)
    package import CoreFoundation
    package import Keychain
    import Security

    extension Keychain.Accessibility {
        package var attribute: CFString {
            switch self {
            case .unlocked: kSecAttrAccessibleWhenUnlocked
            case .unlockedThisDevice: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            case .firstUnlock: kSecAttrAccessibleAfterFirstUnlock
            case .firstUnlockThisDevice: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            case .passcodeThisDevice: kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
            }
        }
    }
#endif
