#if os(macOS) || os(iOS) || os(watchOS) || os(visionOS)
    public import Keychain
    import Keychain_Security
    import LocalAuthentication

    extension Keychain.Item.Guarded {
        public func bytes(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> [UInt8]? {
            try data(context: authentication.current)
        }

        public func read(with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) -> String? {
            guard let bytes = try bytes(with: authentication) else { return nil }
            guard let value = String(validating: bytes, as: UTF8.self) else { throw .unreadable(-26275) }
            return value
        }

        public func write(_ bytes: [UInt8], with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) {
            try write(bytes, context: authentication.current)
        }

        public func write(_ value: String, with authentication: borrowing Keychain.Authentication) throws(Keychain.Error) {
            try write(Array(value.utf8), with: authentication)
        }
    }

    #if !os(watchOS)
        extension Keychain.Item.Guarded {
            public func bytes(reason: String) throws(Keychain.Error) -> [UInt8]? {
                try bytes(with: Keychain.Authentication(reason: reason, for: .zero))
            }

            public func read(reason: String) throws(Keychain.Error) -> String? {
                try read(with: Keychain.Authentication(reason: reason, for: .zero))
            }
        }
    #endif
#endif
