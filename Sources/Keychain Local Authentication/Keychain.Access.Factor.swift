#if os(macOS) || os(iOS) || os(visionOS)
    package import Keychain
    package import LocalAuthentication

    extension Keychain.Access.Factor {
        package var policy: LAPolicy? {
            switch self {
            case .presence, .passcode: .deviceOwnerAuthentication
            case .biometry: .deviceOwnerAuthenticationWithBiometrics

            case .companion:
                #if os(macOS) || os(iOS)
                    .deviceOwnerAuthenticationWithCompanion
                #else
                    nil
                #endif
            }
        }
    }
#endif
