#if canImport(Security)
    import Foundation
    import Keychain_Security
    import Security
    import Testing

    /// These never reach the keychain: a test touches no real item.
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
    }
#endif
