#if canImport(Security)
    import Foundation
    import Keychain_Security
    import Security
    import Testing

    @Suite struct `Keychain.Item Tests` {
        @Test func `an item without an account searches by service alone`() {
            let query = Keychain.Item(service: "invented").query as NSMutableDictionary
            #expect(query[kSecAttrService as String] as? String == "invented")
            #expect(query[kSecAttrAccount as String] == nil)
        }

        @Test func `an item with an account searches by both`() {
            let query = Keychain.Item(service: "invented", account: "someone").query as NSMutableDictionary
            #expect(query[kSecAttrAccount as String] as? String == "someone")
        }

        @Test(arguments: [nil, "invented.group"], [false, true])
        func `a protected query holds the group and synchronization it was given and no accessibility`(group: String?, synchronized: Bool) {
            let scope = Keychain.Scope.protected(group: group, synchronized: synchronized)
            let query = Keychain.Item(service: "invented", scope: scope, accessibility: .unlocked).query as NSMutableDictionary
            #expect(query[kSecUseDataProtectionKeychain as String] as? Bool == true)
            #expect(query[kSecAttrAccessGroup as String] as? String == group)
            #expect(query[kSecAttrSynchronizable as String] as? Bool == (synchronized ? true : nil))
            #expect(query[kSecAttrAccessible as String] == nil)
        }

        @Test func `a scope of one accessibility searches for that and adds with it`() {
            let scope = Keychain.Scope.protected(accessibility: .firstUnlock)
            let item = Keychain.Item(service: "invented", account: "someone", scope: scope)
            let expected = kSecAttrAccessibleAfterFirstUnlock as String
            #expect((item.query as NSMutableDictionary)[kSecAttrAccessible as String] as? String == expected)
            #expect((item.addition([1]) as NSMutableDictionary)[kSecAttrAccessible as String] as? String == expected)
            #expect((item.change([1], existing: .replaced) as NSMutableDictionary)[kSecAttrAccessible as String] == nil)
        }

        @Test func `a standard query names no scope`() {
            let query = Keychain.Item(service: "invented").query as NSMutableDictionary
            #expect(query[kSecUseDataProtectionKeychain as String] == nil)
            #expect(query[kSecAttrAccessGroup as String] == nil)
            #expect(query[kSecAttrSynchronizable as String] == nil)
        }

        @Test(arguments: [
            (Keychain.Accessibility.unlocked, kSecAttrAccessibleWhenUnlocked as String),
            (.unlockedThisDevice, kSecAttrAccessibleWhenUnlockedThisDeviceOnly as String),
            (.firstUnlock, kSecAttrAccessibleAfterFirstUnlock as String),
            (.firstUnlockThisDevice, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String),
            (.passcodeThisDevice, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly as String),
        ])
        func `a write sets the value and the accessibility`(accessibility: Keychain.Accessibility, attribute: String) {
            let item = Keychain.Item(service: "invented", account: "someone", accessibility: accessibility)
            let change = item.change([0, 255], existing: .replaced) as NSMutableDictionary
            let addition = item.addition([0, 255]) as NSMutableDictionary
            #expect(change[kSecAttrAccessible as String] as? String == attribute)
            #expect(change[kSecValueData as String] as? Data == Data([0, 255]))
            #expect(change[kSecAttrService as String] == nil)
            #expect(addition[kSecAttrAccessible as String] as? String == attribute)
            #expect(addition[kSecValueData as String] as? Data == Data([0, 255]))
            #expect(addition[kSecAttrAccount as String] as? String == "someone")
        }

        @Test func `a write without an accessibility leaves it to the system`() {
            let change = Keychain.Item(service: "invented").change([1], existing: .replaced) as NSMutableDictionary
            #expect(change[kSecAttrAccessible as String] == nil)
        }

        @Test func `a write that keeps what exists gives the accessibility to a new item only`() {
            let item = Keychain.Item(service: "invented", account: "someone", accessibility: .firstUnlock)
            let change = item.change([1], existing: .kept) as NSMutableDictionary
            #expect(change[kSecAttrAccessible as String] == nil)
            #expect(change[kSecValueData as String] as? Data == Data([1]))
            #expect((item.addition([1]) as NSMutableDictionary)[kSecAttrAccessible as String] != nil)
        }

        @Test func `a search carries the authentication it was given`() {
            let context = NSObject()
            let item = Keychain.Item(service: "invented", account: "someone")
            for dictionary in [item.presence(context: context), item.search(context: context)] {
                #expect((dictionary as NSMutableDictionary)[kSecUseAuthenticationContext as String] as? NSObject === context)
            }
            #expect((item.search(context: nil) as NSMutableDictionary)[kSecUseAuthenticationContext as String] == nil)
        }

        @Test func `the reasons are Security's own statuses`() {
            #expect(Keychain.Error.unreadable(errSecUserCanceled).reason == .cancelled)
            #expect(Keychain.Error.unwritable(errSecMissingEntitlement).reason == .unentitled)
        }

        #if os(macOS)
            @Test func `text and bytes come back from the login keychain`() throws {
                let item = Keychain.Item(service: "codes.rule.keychain.tests.values", account: "someone")
                try item.remove()
                defer { _ = try? item.remove() }
                #expect(try !item.exists())
                #expect(try item.bytes() == nil)
                try item.write("first")
                #expect(try item.exists())
                #expect(try item.read() == "first")
                try item.write([0, 255, 128])
                #expect(try item.bytes() == [0, 255, 128])
                #expect(throws: Keychain.Error.unreadable(errSecDecode)) { try item.read() }
                try item.remove()
                #expect(try !item.exists())
            }

            @Test func `a removal says whether there was an item`() throws {
                let item = Keychain.Item(service: "codes.rule.keychain.tests.removal", account: "someone")
                try item.remove()
                defer { _ = try? item.remove() }
                #expect(try !item.remove())
                try item.write("first", existing: .kept)
                try item.write("second", existing: .kept)
                #expect(try item.read() == "second")
                #expect(try item.remove())
                #expect(try !item.remove())
            }

            @Test func `Security ignores an access group for an item of the login keychain`() throws {
                let item = Keychain.Item(service: "codes.rule.keychain.tests.group", account: "someone")
                try item.remove()
                defer { _ = try? item.remove() }
                let addition = item.addition(Array("value".utf8)) as NSMutableDictionary
                addition[kSecAttrAccessGroup as String] = "invented.group"
                #expect(SecItemAdd(addition, nil) == errSecSuccess)
                #expect(try item.read() == "value")
            }

            @Test func `Security takes an item with access control out of the login keychain`() throws {
                let item = Keychain.Item(service: "codes.rule.keychain.tests.control", account: "someone")
                try item.remove()
                defer { _ = try? item.remove() }
                let addition = item.addition(Array("value".utf8)) as NSMutableDictionary
                addition[kSecAttrAccessControl as String] = try Keychain.Access(.presence).control()
                #expect(SecItemAdd(addition, nil) == errSecMissingEntitlement)
                #expect(try !item.exists())
            }

            @Test func `an empty value comes back empty`() throws {
                let item = Keychain.Item(service: "codes.rule.keychain.tests.empty", account: "someone")
                try item.remove()
                defer { _ = try? item.remove() }
                try item.write([])
                #expect(try item.exists())
                #expect(try item.bytes() == [])
            }
        #endif
    }
#endif
