#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import Keychain
    package import Security

    extension Keychain.Access.Requirement {
        package var flags: SecAccessControlCreateFlags {
            switch self {
            case .presence: .userPresence
            case .passcode: .devicePasscode
            case .biometry(let biometry): Self.flag(biometry)
            case .either(let biometry): [Self.flag(biometry), .or, .devicePasscode]
            case .both(let biometry): [Self.flag(biometry), .and, .devicePasscode]
            }
        }

        private static func flag(_ biometry: Keychain.Access.Biometry) -> SecAccessControlCreateFlags {
            switch biometry {
            case .enrolled: .biometryAny
            case .current: .biometryCurrentSet
            }
        }
    }
#endif
