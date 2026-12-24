#if os(macOS) || os(iOS) || os(visionOS)
    public import Keychain
    package import LocalAuthentication

    extension Keychain.Access.Requirement {
        package var policies: [LAPolicy] {
            switch self {
            case .presence, .passcode, .either: [.deviceOwnerAuthentication]
            case .biometry: [.deviceOwnerAuthenticationWithBiometrics]
            case .both: [.deviceOwnerAuthentication, .deviceOwnerAuthenticationWithBiometrics]
            }
        }

        public func check() throws(Keychain.Access.Unavailable) {
            let context = LAContext()
            for policy in policies {
                var error: NSError?
                if unsafe !context.canEvaluatePolicy(policy, error: &error) {
                    throw Keychain.Access.Unavailable(code: error?.code ?? 0)
                }
            }
        }
    }
#endif
