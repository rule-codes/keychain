#if canImport(Security)
    package import CoreFoundation
    public import Keychain
    import Security

    extension Keychain.Item {
        package var query: CFMutableDictionary {
            let query = Keychain.Service(name: service, scope: scope).query
            if let account { Keychain.set(query, kSecAttrAccount, Keychain.string(account)) }
            return query
        }

        package func change(_ bytes: [UInt8]) -> CFMutableDictionary {
            let change = Keychain.dictionary()
            Self.set(change, bytes, accessibility)
            return change
        }

        package func addition(_ bytes: [UInt8]) -> CFMutableDictionary {
            let addition = query
            Self.set(addition, bytes, accessibility)
            return addition
        }

        public func exists() throws(Keychain.Error) -> Bool {
            let search = query
            Keychain.set(search, kSecMatchLimit, kSecMatchLimitOne)
            let status = unsafe SecItemCopyMatching(search, nil)
            if status == errSecItemNotFound { return false }
            guard status == errSecSuccess else { throw .unreadable(status) }
            return true
        }

        public func read() throws(Keychain.Error) -> String? {
            guard let data = try data() else { return nil }
            guard let value = Keychain.text(data) else { throw .unreadable(errSecDecode) }
            return value
        }

        public func bytes() throws(Keychain.Error) -> [UInt8]? {
            guard let data = try data() else { return nil }
            return unsafe Array(UnsafeBufferPointer(start: CFDataGetBytePtr(data), count: CFDataGetLength(data)))
        }

        public func write(_ value: String) throws(Keychain.Error) {
            try write(Array(value.utf8))
        }

        public func write(_ bytes: [UInt8]) throws(Keychain.Error) {
            var status = SecItemUpdate(query, change(bytes))
            if status == errSecItemNotFound { status = unsafe SecItemAdd(addition(bytes), nil) }
            guard status == errSecSuccess else { throw .unwritable(status) }
        }

        public func remove() throws(Keychain.Error) {
            let status = SecItemDelete(query)
            guard status == errSecSuccess || status == errSecItemNotFound else { throw .unwritable(status) }
        }
    }

    extension Keychain.Item {
        private func data() throws(Keychain.Error) -> CFData? {
            let search = query
            Keychain.set(search, kSecReturnData, kCFBooleanTrue)
            Keychain.set(search, kSecMatchLimit, kSecMatchLimitOne)
            var item: CFTypeRef?
            let status = unsafe SecItemCopyMatching(search, &item)
            if status == errSecItemNotFound { return nil }
            guard status == errSecSuccess, let item, CFGetTypeID(item) == CFDataGetTypeID() else { throw .unreadable(status) }
            return unsafe unsafeDowncast(item, to: CFData.self)
        }

        private static func set(_ dictionary: CFMutableDictionary, _ bytes: [UInt8], _ accessibility: Keychain.Accessibility?) {
            Keychain.set(dictionary, kSecValueData, unsafe CFDataCreate(nil, bytes, bytes.count))
            if let accessibility { Keychain.set(dictionary, kSecAttrAccessible, accessibility.attribute) }
        }
    }
#endif
