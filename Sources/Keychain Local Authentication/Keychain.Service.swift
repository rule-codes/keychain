#if os(macOS) || os(iOS) || os(watchOS) || os(visionOS)
    public import Keychain
    import Keychain_Security
    import LocalAuthentication

    extension Keychain.Service {
        public func accounts(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> [String] {
            try accounts(context: authentication.current)
        }

        @discardableResult
        public func remove(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> Bool {
            try remove(context: authentication.current)
        }
    }
#endif
