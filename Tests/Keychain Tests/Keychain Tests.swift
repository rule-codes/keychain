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

    @Test func `an error tells a failed request from a cancelled one`() {
        #expect(Keychain.Error.unreadable(-25293).reason == .failed)
        #expect(Keychain.Error.unwritable(-25293).reason == .failed)
        #expect(Keychain.Error.unreadable(-128).reason != .failed)
    }

    @Test(arguments: [
        (-5, Keychain.Access.Unavailable.passcode),
        (-6, .biometry),
        (-7, .enrollment),
        (-8, .lockout),
        (-11, .companion),
        (-1004, .other(-1004)),
    ])
    func `a device that cannot meet a requirement says what it lacks`(code: Int, unavailable: Keychain.Access.Unavailable) {
        #expect(Keychain.Access.Unavailable(code: code) == unavailable)
    }

    @Test func `an access is bound to this unlocked device unless told otherwise`() {
        #expect(Keychain.Access(.presence).accessibility == .unlockedThisDevice)
        #expect(Keychain.Access(.passcode, accessibility: .passcodeThisDevice).accessibility == .passcodeThisDevice)
    }

    @Test func `one factor is the same requirement however it is combined`() {
        #expect(Keychain.Access.Requirement.any([.passcode]) == .all([.passcode]))
        #expect(Keychain.Access.Requirement.any([.passcode]) == .passcode)
        #expect(Keychain.Access.Requirement.any([.passcode, .presence]) != .all([.passcode, .presence]))
    }

    @Test func `an application password is its own requirement`() {
        let plain = Keychain.Access.Requirement([.presence])
        #expect(!plain.applicationPassword)
        #expect(Keychain.Access.Requirement([.presence], applicationPassword: true) != plain)
    }

    @Test func `one factor and an application password combine two ways`() {
        let any = Keychain.Access.Requirement([.passcode], combined: .any, applicationPassword: true)
        let all = Keychain.Access.Requirement([.passcode], combined: .all, applicationPassword: true)
        #expect(any != all)
        #expect(all.combination == .all)
        #expect(Keychain.Access.Requirement([], combined: .all, applicationPassword: true).combination == .any)
    }

    @Test func `presence has no and form with an application password`() {
        let all = Keychain.Access.Requirement([.presence], combined: .all, applicationPassword: true)
        #expect(all == Keychain.Access.Requirement([.presence], applicationPassword: true))
    }

    @Test func `an existing item's accessibility is replaced or kept`() {
        #expect(Keychain.Accessibility.Existing.allCases == [.replaced, .kept])
    }

    @Test func `every factor is listed once`() {
        #expect(Set(Keychain.Access.Factor.allCases).count == Keychain.Access.Factor.allCases.count)
        #expect(Keychain.Access.Factor.allCases.count == 5)
    }

    @Test func `a companion or biometry requirement is equal only to one of the same factor`() {
        #expect(Keychain.Access.Requirement.companion == Keychain.Access.Requirement([.companion]))
        #expect(Keychain.Access.Requirement.biometry(.current) == Keychain.Access.Requirement([.biometry(.current)]))
        #expect(Keychain.Access.Requirement.biometry(.current) != .biometry(.enrolled))
        #expect(Keychain.Access.Requirement.companion != .biometry(.current))
    }

    @Test func `a guarded item keeps what it was given`() {
        let access = Keychain.Access(.presence)
        let item = Keychain.Item.Guarded(service: "invented", account: "someone", group: "invented.group", access: access)
        #expect(item.service == "invented")
        #expect(item.account == "someone")
        #expect(item.group == "invented.group")
        #expect(item.access == access)
    }

    @Test func `a guarded item has no account and no group unless given`() {
        let item = Keychain.Item.Guarded(service: "invented", access: Keychain.Access(.passcode))
        #expect(item.account == nil)
        #expect(item.group == nil)
    }

    @Test func `a service keeps its name and scope`() {
        let scope = Keychain.Scope.protected(group: "invented.group")
        let service = Keychain.Service(name: "invented", scope: scope)
        #expect(service.name == "invented")
        #expect(service.scope == scope)
        #expect(Keychain.Service(name: "invented").scope == .standard)
    }
}
