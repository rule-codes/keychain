#if canImport(Security)
    package import CoreFoundation
    public import Keychain
    import Security

    extension Keychain.Service {
        package var query: CFMutableDictionary {
            let query = Keychain.dictionary()
            Keychain.set(query, kSecClass, kSecClassGenericPassword)
            Keychain.set(query, kSecAttrService, Keychain.string(name))
            if case .protected(let group, let synchronized, let accessibility) = scope {
                Keychain.set(query, kSecUseDataProtectionKeychain, kCFBooleanTrue)
                if let group { Keychain.set(query, kSecAttrAccessGroup, Keychain.string(group)) }
                if synchronized { Keychain.set(query, kSecAttrSynchronizable, kCFBooleanTrue) }
                if let accessibility { Keychain.set(query, kSecAttrAccessible, accessibility.attribute) }
            }
            return query
        }

        package func search(context: AnyObject?) -> CFMutableDictionary {
            let search = query
            Keychain.set(search, kSecReturnAttributes, kCFBooleanTrue)
            Keychain.set(search, kSecMatchLimit, kSecMatchLimitAll)
            if let context { Keychain.set(search, kSecUseAuthenticationContext, context) }
            return search
        }

        public func accounts() throws(Keychain.Error) -> [String] {
            try accounts(context: nil)
        }

        package func accounts(context: AnyObject?) throws(Keychain.Error) -> [String] {
            var found: CFTypeRef?
            let status = unsafe SecItemCopyMatching(search(context: context), &found)
            if status == errSecItemNotFound { return [] }
            guard status == errSecSuccess, let found, CFGetTypeID(found) == CFArrayGetTypeID() else { throw .unreadable(status) }
            let items = unsafe unsafeDowncast(found, to: CFArray.self)
            return (0..<CFArrayGetCount(items)).compactMap { Self.account(items, at: $0) }
        }

        @discardableResult
        public func remove() throws(Keychain.Error) -> Bool {
            try remove(context: nil)
        }

        package func remove(context: AnyObject?) throws(Keychain.Error) -> Bool {
            var removed = false
            var status = SecItemDelete(Keychain.authenticated(query, context))
            while status == errSecSuccess {
                removed = true
                status = SecItemDelete(Keychain.authenticated(query, context))
            }
            guard status == errSecItemNotFound else { throw .unwritable(status) }
            return removed
        }

        private static func account(_ items: CFArray, at index: CFIndex) -> String? {
            guard let entry = unsafe CFArrayGetValueAtIndex(items, index) else { return nil }
            let attributes = unsafe Unmanaged<CFDictionary>.fromOpaque(entry).takeUnretainedValue()
            guard let value = unsafe CFDictionaryGetValue(attributes, Unmanaged.passUnretained(kSecAttrAccount).toOpaque()) else { return nil }
            let account = unsafe Unmanaged<CFTypeRef>.fromOpaque(value).takeUnretainedValue()
            guard CFGetTypeID(account) == CFStringGetTypeID() else { return nil }
            let string = unsafe unsafeDowncast(account, to: CFString.self)
            return CFStringCreateExternalRepresentation(nil, string, CFStringBuiltInEncodings.UTF8.rawValue, 0).flatMap { Keychain.text($0) }
        }
    }
#endif
