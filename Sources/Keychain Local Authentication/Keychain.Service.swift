#if os(macOS) || os(iOS) || os(visionOS)
    public import Keychain
    import Keychain_Security
    import LocalAuthentication

    extension Keychain.Service {
        public func accounts(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> [String] {
            try accounts(context: authentication.current)
        }
    }
#endif
