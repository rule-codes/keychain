#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import CoreFoundation
    public import Keychain
    import Security

    extension Keychain.Item.Guarded {
        package var query: CFMutableDictionary {
            Keychain.Item(service: service, account: account, scope: .protected(group: group)).query
        }

        package var presence: CFMutableDictionary {
            let search = query
            Keychain.set(search, kSecMatchLimit, kSecMatchLimitOne)
            return search
        }

        package func search(context: AnyObject) -> CFMutableDictionary {
            let search = presence
            Keychain.set(search, kSecReturnData, kCFBooleanTrue)
            Keychain.set(search, kSecUseAuthenticationContext, context)
            return search
        }

        package func change(_ bytes: [UInt8]) throws(Keychain.Error) -> CFMutableDictionary {
            let change = Keychain.dictionary()
            try set(change, bytes)
            return change
        }

        package func addition(_ bytes: [UInt8]) throws(Keychain.Error) -> CFMutableDictionary {
            let addition = query
            try set(addition, bytes)
            return addition
        }

        package func authenticated(_ dictionary: CFMutableDictionary, _ context: AnyObject?) -> CFMutableDictionary {
            if let context { Keychain.set(dictionary, kSecUseAuthenticationContext, context) }
            return dictionary
        }

        public func exists() throws(Keychain.Error) -> Bool {
            let status = SecItemCopyMatching(presence, nil)
            if status == errSecItemNotFound { return false }
            guard status == errSecSuccess || status == errSecInteractionNotAllowed else { throw .unreadable(status) }
            return true
        }

        public func write(_ value: String) throws(Keychain.Error) {
            try write(Array(value.utf8))
        }

        public func write(_ bytes: [UInt8]) throws(Keychain.Error) {
            try write(bytes, context: nil)
        }

        package func write(_ bytes: [UInt8], context: AnyObject?) throws(Keychain.Error) {
            var status = SecItemUpdate(authenticated(query, context), try change(bytes))
            if status == errSecItemNotFound { status = SecItemAdd(authenticated(try addition(bytes), context), nil) }
            guard status == errSecSuccess else { throw .unwritable(status) }
        }

        public func remove() throws(Keychain.Error) {
            try Keychain.Item(service: service, account: account, scope: .protected(group: group)).remove()
        }

        package func data(context: AnyObject) throws(Keychain.Error) -> [UInt8]? {
            var found: CFTypeRef?
            let status = unsafe SecItemCopyMatching(search(context: context), &found)
            if status == errSecItemNotFound { return nil }
            guard status == errSecSuccess, let found, CFGetTypeID(found) == CFDataGetTypeID() else { throw .unreadable(status) }
            let data = unsafe unsafeDowncast(found, to: CFData.self)
            return unsafe Array(UnsafeBufferPointer(start: CFDataGetBytePtr(data), count: CFDataGetLength(data)))
        }

        private func set(_ dictionary: CFMutableDictionary, _ bytes: [UInt8]) throws(Keychain.Error) {
            Keychain.set(dictionary, kSecValueData, unsafe CFDataCreate(nil, bytes, bytes.count))
            Keychain.set(dictionary, kSecAttrAccessControl, try access.control())
        }
    }
#endif
