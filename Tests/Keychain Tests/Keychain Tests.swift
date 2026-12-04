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
}
