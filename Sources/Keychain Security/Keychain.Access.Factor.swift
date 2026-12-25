#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import Keychain
    package import Security

    extension Keychain.Access.Factor {
        package var flag: SecAccessControlCreateFlags? {
            switch self {
            case .presence: .userPresence
            case .passcode: .devicePasscode
            case .biometry(.enrolled): .biometryAny
            case .biometry(.current): .biometryCurrentSet

            case .companion:
                #if os(macOS) || os(iOS)
                    .companion
                #else
                    nil
                #endif
            }
        }
    }
#endif
