#if os(macOS) || os(iOS) || os(watchOS) || os(visionOS)
    public import Keychain
    import Keychain_Security
    import LocalAuthentication

    extension Keychain.Item {
        public func exists(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> Bool {
            try exists(context: authentication.current)
        }

        public func bytes(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> [UInt8]? {
            try bytes(context: authentication.current)
        }

        public func read(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> String? {
            try read(context: authentication.current)
        }

        public func write(
            _ bytes: [UInt8],
            existing: Keychain.Accessibility.Existing = .replaced,
            with authentication: borrowing Keychain.Authentication
        ) throws(Keychain.Error) {
            try write(bytes, existing: existing, context: authentication.current)
        }

        public func write(
            _ value: String,
            existing: Keychain.Accessibility.Existing = .replaced,
            with authentication: borrowing Keychain.Authentication
        ) throws(Keychain.Error) {
            try write(Array(value.utf8), existing: existing, context: authentication.current)
        }

        @discardableResult
        public func remove(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> Bool {
            try remove(context: authentication.current)
        }
    }
#endif
