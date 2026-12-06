#if canImport(Security)
    package import CoreFoundation
    public import Keychain
    import Security

    extension Keychain.Item {
        /// The attributes that find this item: its class, its service and, when it has one, its account.
        package var query: CFMutableDictionary {
            let query = Self.dictionary()
            Self.set(query, kSecClass, kSecClassGenericPassword)
            Self.set(query, kSecAttrService, Self.string(service))
            if let account { Self.set(query, kSecAttrAccount, Self.string(account)) }
            return query
        }

        /// The kept value; nil when none is kept.
        public func read() throws(Keychain.Error) -> String? {
            let search = query
            Self.set(search, kSecReturnData, kCFBooleanTrue)
            Self.set(search, kSecMatchLimit, kSecMatchLimitOne)
            var item: CFTypeRef?
            let status = unsafe SecItemCopyMatching(search, &item)
            if status == errSecItemNotFound { return nil }
            guard status == errSecSuccess, let item, CFGetTypeID(item) == CFDataGetTypeID() else { throw .unreadable(status) }
            guard let value = Self.text(unsafe unsafeDowncast(item, to: CFData.self)) else { throw .unreadable(errSecDecode) }
            return value
        }

        /// Updates the item in place, adding it when it is not there, so a failed write never loses the kept value.
        public func write(_ value: String) throws(Keychain.Error) {
            let data = Self.data(value)
            let update = Self.dictionary()
            Self.set(update, kSecValueData, data)
            var status = SecItemUpdate(query, update)
            if status == errSecItemNotFound {
                let added = query
                Self.set(added, kSecValueData, data)
                status = SecItemAdd(added, nil)
            }
            guard status == errSecSuccess else { throw .unwritable(status) }
        }

        /// Forgets the kept value; nothing kept is not a failure.
        public func remove() throws(Keychain.Error) {
            let status = SecItemDelete(query)
            guard status == errSecSuccess || status == errSecItemNotFound else { throw .unwritable(status) }
        }
    }

    extension Keychain.Item {
        private static func dictionary() -> CFMutableDictionary {
            var keys = kCFTypeDictionaryKeyCallBacks
            var values = kCFTypeDictionaryValueCallBacks
            return unsafe CFDictionaryCreateMutable(nil, 0, &keys, &values)
        }

        private static func set(_ dictionary: CFMutableDictionary, _ key: CFString, _ value: some AnyObject) {
            unsafe CFDictionarySetValue(dictionary, Unmanaged.passUnretained(key).toOpaque(), Unmanaged.passUnretained(value).toOpaque())
        }

        private static func string(_ value: String) -> CFString {
            let bytes = Array(value.utf8)
            return unsafe CFStringCreateWithBytes(nil, bytes, bytes.count, CFStringBuiltInEncodings.UTF8.rawValue, false)
        }

        private static func data(_ value: String) -> CFData {
            let bytes = Array(value.utf8)
            return unsafe CFDataCreate(nil, bytes, bytes.count)
        }

        /// The data as text; nil when it isn't UTF-8.
        private static func text(_ data: CFData) -> String? {
            unsafe String(validating: UnsafeBufferPointer(start: CFDataGetBytePtr(data), count: CFDataGetLength(data)), as: UTF8.self)
        }
    }
#endif
