#if canImport(Security)
    import Foundation
    import Keychain_Security
    import Security
    import Testing

    @Suite struct `Keychain.Service Tests` {
        @Test func `a service searches by its name and scope and no account`() {
            let query = Keychain.Service(name: "invented", scope: .protected(group: "invented.group")).query as NSMutableDictionary
            #expect(query[kSecAttrService as String] as? String == "invented")
            #expect(query[kSecAttrAccessGroup as String] as? String == "invented.group")
            #expect(query[kSecAttrAccount as String] == nil)
        }

        @Test func `a list asks for attributes and for the authentication it was given`() {
            let context = NSObject()
            let service = Keychain.Service(name: "invented")
            let plain = service.search(context: nil) as NSMutableDictionary
            let authenticated = service.search(context: context) as NSMutableDictionary
            #expect(plain[kSecUseAuthenticationContext as String] == nil)
            #expect(authenticated[kSecUseAuthenticationContext as String] as? NSObject === context)
            #expect(authenticated[kSecReturnAttributes as String] as? Bool == true)
            #expect(authenticated[kSecReturnData as String] == nil)
        }

        #if os(macOS)
            @Test func `a removal of a service says whether there was an item`() throws {
                let service = Keychain.Service(name: "codes.rule.keychain.tests.removal.service")
                try service.remove()
                defer { _ = try? service.remove() }
                #expect(try !service.remove())
                try Keychain.Item(service: service.name, account: "anna").write("value")
                #expect(try service.remove())
            }

            @Test func `a service lists and removes its own accounts only`() throws {
                let service = Keychain.Service(name: "codes.rule.keychain.tests.accounts")
                let other = Keychain.Service(name: "\(service.name).other")
                defer {
                    _ = try? service.remove()
                    _ = try? other.remove()
                }
                try service.remove()
                try other.remove()
                #expect(try service.accounts().isEmpty)
                for account in ["anna", "bo", "zoë"] {
                    try Keychain.Item(service: service.name, account: account).write(account)
                }
                try Keychain.Item(service: other.name, account: "anna").write("kept")
                #expect(try service.accounts().sorted() == ["anna", "bo", "zoë"])
                try service.remove()
                #expect(try service.accounts().isEmpty)
                #expect(try other.accounts() == ["anna"])
            }

            @Test func `an unsigned process misses the entitlement for an access group`() {
                let scope = Keychain.Scope.protected(group: "invented.group")
                let error = #expect(throws: Keychain.Error.self) {
                    try Keychain.Item(service: "codes.rule.keychain.tests", account: "someone", scope: scope).write("value")
                }
                #expect(error?.reason == .unentitled)
            }
        #endif
    }
#endif
