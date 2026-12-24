import Keychain
import Testing

@Suite struct `Keychain Tests` {
    @Test func `an item keeps its service and account`() {
        let item = Keychain.Item(service: "invented", account: "someone")
        #expect(item.service == "invented")
        #expect(item.account == "someone")
    }

    @Test func `an item without an account has none`() {
        #expect(Keychain.Item(service: "invented").account == nil)
    }

    @Test func `an error carries Security's status`() {
        #expect(Keychain.Error.unreadable(-1).status == -1)
        #expect(Keychain.Error.unwritable(-2).status == -2)
    }

    @Test func `an item has the default scope and accessibility unless given`() {
        let item = Keychain.Item(service: "invented")
        #expect(item.scope == .standard)
        #expect(item.accessibility == nil)
    }

    @Test func `an error tells a cancelled request and a missing entitlement apart`() {
        #expect(Keychain.Error.unreadable(-128).reason == .cancelled)
        #expect(Keychain.Error.unwritable(-34018).reason == .unentitled)
        #expect(Keychain.Error.unwritable(-34018).status == -34018)
        #expect(Keychain.Error.unreadable(-1).reason == nil)
    }
}
