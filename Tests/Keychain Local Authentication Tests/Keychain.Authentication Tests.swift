#if os(macOS) || os(iOS) || os(visionOS)
    import Keychain_Local_Authentication
    import LocalAuthentication
    import Testing

    @Suite struct `Keychain.Authentication Tests` {
        @Test func `reads within the lifetime share one authentication that tells the reason`() {
            let authentication = Keychain.Authentication(reason: "to open the invented box", for: .seconds(60))
            let first = authentication.current
            let second = authentication.current
            #expect(first === second)
            #expect(first.localizedReason == "to open the invented box")
        }

        @Test func `an authentication past its lifetime asks again`() {
            let authentication = Keychain.Authentication(reason: "to open the invented box", for: .zero)
            let first = authentication.current
            let second = authentication.current
            #expect(first !== second)
            #expect(second.localizedReason == "to open the invented box")
        }

        @Test func `the longest lifetime never ends`() {
            let authentication = Keychain.Authentication(reason: "to open the invented box", for: Duration(attoseconds: .max))
            let first = authentication.current
            let second = authentication.current
            #expect(first === second)
        }

        @Test func `an authentication without a lifetime lasts and tells each read its own reason`() {
            var authentication = Keychain.Authentication(reason: "to open the invented box")
            let first = authentication.current
            authentication.reason = "to close the invented box"
            let second = authentication.current
            #expect(first === second)
            #expect(second.localizedReason == "to close the invented box")
        }

        @Test func `biometry with a passcode needs both to be available`() {
            #expect(Keychain.Access.Requirement.all([.biometry(.current), .passcode]).policies.count == 2)
            #expect(Keychain.Access.Requirement.biometry(.enrolled).policies == [.deviceOwnerAuthenticationWithBiometrics])
            #expect(
                Keychain.Access.Requirement.any([.biometry(.current), .passcode]).policies
                    == [.deviceOwnerAuthentication, .deviceOwnerAuthenticationWithBiometrics]
            )
        }

        @Test func `a companion has its own policy`() {
            #if os(macOS) || os(iOS)
                #expect(Keychain.Access.Requirement.companion.policies == [.deviceOwnerAuthenticationWithCompanion])
            #else
                #expect(Keychain.Access.Requirement.companion.policies == [nil])
            #endif
        }

        @Test func `a caller's own context is the one reads use and is never invalidated`() {
            let context = Recording()
            context.localizedReason = "to open the invented box"
            do {
                let authentication = Keychain.Authentication(context: context)
                #expect(authentication.current === context)
                #expect(authentication.reason == "to open the invented box")
            }
            #expect(!context.isInvalidated)
        }
    }

    private final class Recording: LAContext {
        var isInvalidated = false

        override func invalidate() {
            isInvalidated = true
            super.invalidate()
        }
    }
#endif
