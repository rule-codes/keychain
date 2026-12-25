#if os(macOS)
    import Keychain_Local_Authentication
    import LocalAuthentication
    import Testing

    @Suite struct `Keychain.Item Tests` {
        @Test func `a plain item and its service take a caller's authentication`() throws {
            let context = LAContext()
            context.interactionNotAllowed = true
            let authentication = Keychain.Authentication(context: context)
            let service = Keychain.Service(name: "codes.rule.keychain.tests.authentication")
            let item = Keychain.Item(service: service.name, account: "someone")
            try item.remove(with: authentication)
            defer { _ = try? item.remove() }
            #expect(try !item.exists(with: authentication))
            try item.write("first", with: authentication)
            #expect(try item.exists(with: authentication))
            #expect(try item.read(with: authentication) == "first")
            try item.write([0, 255], existing: .kept, with: authentication)
            #expect(try item.bytes(with: authentication) == [0, 255])
            #expect(try service.accounts(with: authentication) == ["someone"])
            #expect(try item.remove(with: authentication))
            #expect(try !item.remove(with: authentication))
            try item.write("again", with: authentication)
            #expect(try service.remove(with: authentication))
            #expect(try !item.exists(with: authentication))
        }
    }
#endif
