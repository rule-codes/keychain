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

        package func change(_ bytes: [UInt8], existing: Keychain.Accessibility.Existing) -> CFMutableDictionary {
            let change = Keychain.dictionary()
            Self.set(change, bytes, existing == .replaced ? accessibility : nil)
            return change
        }

        package func addition(_ bytes: [UInt8]) -> CFMutableDictionary {
            let addition = query
            Self.set(addition, bytes, accessibility)
            return addition
        }

        public func exists() throws(Keychain.Error) -> Bool {
            try exists(context: nil)
        }

        public func read() throws(Keychain.Error) -> String? {
            try read(context: nil)
        }

        public func bytes() throws(Keychain.Error) -> [UInt8]? {
            try bytes(context: nil)
        }

        public func write(_ value: String, existing: Keychain.Accessibility.Existing = .replaced) throws(Keychain.Error) {
            try write(Array(value.utf8), existing: existing)
        }

        public func write(_ bytes: [UInt8], existing: Keychain.Accessibility.Existing = .replaced) throws(Keychain.Error) {
            try write(bytes, existing: existing, context: nil)
        }

        @discardableResult
        public func remove() throws(Keychain.Error) -> Bool {
            try remove(context: nil)
        }

        package func presence(context: AnyObject?) -> CFMutableDictionary {
            let search = query
            Keychain.set(search, kSecMatchLimit, kSecMatchLimitOne)
            return Keychain.authenticated(search, context)
        }

        package func search(context: AnyObject?) -> CFMutableDictionary {
            let search = presence(context: context)
            Keychain.set(search, kSecReturnData, kCFBooleanTrue)
            return search
        }

        package func exists(context: AnyObject?) throws(Keychain.Error) -> Bool {
            let status = SecItemCopyMatching(presence(context: context), nil)
            if status == errSecItemNotFound { return false }
            guard status == errSecSuccess else { throw .unreadable(status) }
            return true
        }

        package func read(context: AnyObject?) throws(Keychain.Error) -> String? {
            guard let data = try data(context: context) else { return nil }
            guard let value = Keychain.text(data) else { throw .unreadable(errSecDecode) }
            return value
        }

        package func bytes(context: AnyObject?) throws(Keychain.Error) -> [UInt8]? {
            guard let data = try data(context: context) else { return nil }
            return unsafe Array(UnsafeBufferPointer(start: CFDataGetBytePtr(data), count: CFDataGetLength(data)))
        }

        package func write(_ bytes: [UInt8], existing: Keychain.Accessibility.Existing, context: AnyObject?) throws(Keychain.Error) {
            var status = SecItemUpdate(Keychain.authenticated(query, context), change(bytes, existing: existing))
            if status == errSecItemNotFound { status = SecItemAdd(Keychain.authenticated(addition(bytes), context), nil) }
            guard status == errSecSuccess else { throw .unwritable(status) }
        }

        package func remove(context: AnyObject?) throws(Keychain.Error) -> Bool {
            let status = SecItemDelete(Keychain.authenticated(query, context))
            if status == errSecItemNotFound { return false }
            guard status == errSecSuccess else { throw .unwritable(status) }
            return true
        }
    }

    extension Keychain.Item {
        private func data(context: AnyObject?) throws(Keychain.Error) -> CFData? {
            var item: CFTypeRef?
            let status = unsafe SecItemCopyMatching(search(context: context), &item)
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
