#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import Foundation
    import Keychain_Security
    import Security
    import Testing

    @Suite struct `Keychain.Item.Guarded Tests` {
        private static let requirements: [(Keychain.Access.Requirement, SecAccessControlCreateFlags)] = [
            (.presence, .userPresence),
            (.passcode, .devicePasscode),
            (.biometry(.enrolled), .biometryAny),
            (.biometry(.current), .biometryCurrentSet),
            (.any([.biometry(.enrolled), .passcode]), [.biometryAny, .or, .devicePasscode]),
            (.any([.biometry(.current), .passcode]), [.biometryCurrentSet, .or, .devicePasscode]),
            (.all([.biometry(.enrolled), .passcode]), [.biometryAny, .and, .devicePasscode]),
            (.all([.biometry(.current), .passcode]), [.biometryCurrentSet, .and, .devicePasscode]),
            (Keychain.Access.Requirement([], applicationPassword: true), .applicationPassword),
            (Keychain.Access.Requirement([.presence], applicationPassword: true), [.userPresence, .applicationPassword]),
            (
                Keychain.Access.Requirement([.presence], combined: .all, applicationPassword: true),
                [.userPresence, .applicationPassword]
            ),
            (
                Keychain.Access.Requirement([.passcode], combined: .all, applicationPassword: true),
                [.devicePasscode, .and, .applicationPassword]
            ),
            (
                Keychain.Access.Requirement([.biometry(.enrolled)], combined: .all, applicationPassword: true),
                [.biometryAny, .and, .applicationPassword]
            ),
            (
                Keychain.Access.Requirement([.biometry(.current)], combined: .all, applicationPassword: true),
                [.biometryCurrentSet, .and, .applicationPassword]
            ),
            (Keychain.Access.Requirement([], combined: .all, applicationPassword: true), .applicationPassword),
            (Keychain.Access.Requirement([]), []),
        ]

        @Test(arguments: requirements)
        func `each requirement has its flags and the system accepts them`(
            requirement: Keychain.Access.Requirement,
            flags: SecAccessControlCreateFlags
        ) throws {
            #expect(requirement.flags == flags)
            for accessibility in Keychain.Accessibility.allCases {
                _ = try Keychain.Access(requirement, accessibility: accessibility).control()
            }
        }

        #if os(macOS)
            @Test func `a companion stands alone or beside other factors`() throws {
                #expect(Keychain.Access.Requirement.companion.flags == .companion)
                #expect(Keychain.Access.Requirement.any([.companion, .passcode]).flags == [.companion, .or, .devicePasscode])
                _ = try Keychain.Access(.companion).control()
                let joined = Keychain.Access.Requirement([.companion], combined: .all, applicationPassword: true)
                #expect(joined.flags == [.companion, .and, .applicationPassword])
                _ = try Keychain.Access(joined).control()
                _ = try Keychain.Access(.any([.companion, .biometry(.current), .passcode])).control()
            }
        #endif

        @Test func `an authentication joins a write only when given`() {
            let context = NSObject()
            let item = Keychain.Item.Guarded(service: "invented", access: Keychain.Access(.presence))
            let given = Keychain.authenticated(item.query, context) as NSMutableDictionary
            let none = Keychain.authenticated(item.query, nil) as NSMutableDictionary
            #expect(given[kSecUseAuthenticationContext as String] as? NSObject === context)
            #expect(none[kSecUseAuthenticationContext as String] == nil)
        }

        @Test func `a write sets the value and the access control and no accessibility`() throws {
            let item = Keychain.Item.Guarded(service: "invented", account: "someone", access: Keychain.Access(.presence))
            for dictionary in [try item.change([0, 255]), try item.addition([0, 255])] {
                let written = dictionary as NSMutableDictionary
                #expect(written[kSecValueData as String] as? Data == Data([0, 255]))
                #expect(written[kSecAttrAccessControl as String] != nil)
                #expect(written[kSecAttrAccessible as String] == nil)
            }
            let addition = try item.addition([1]) as NSMutableDictionary
            #expect(addition[kSecUseDataProtectionKeychain as String] as? Bool == true)
            #expect(addition[kSecAttrSynchronizable as String] == nil)
            #expect(addition[kSecAttrAccount as String] as? String == "someone")
        }

        @Test func `a presence check asks for no value and so never asks the user`() {
            let item = Keychain.Item.Guarded(service: "invented", group: "invented.group", access: Keychain.Access(.presence))
            let query = item.presence as NSMutableDictionary
            #expect(query[kSecReturnData as String] == nil)
            #expect(query[kSecUseAuthenticationContext as String] == nil)
            #expect(query[kSecAttrAccessGroup as String] as? String == "invented.group")
            #expect(query[kSecUseDataProtectionKeychain as String] as? Bool == true)
        }

        @Test func `a read asks for the value with the authentication it was given`() {
            let context = NSObject()
            let item = Keychain.Item.Guarded(service: "invented", access: Keychain.Access(.presence))
            let query = item.search(context: context) as NSMutableDictionary
            #expect(query[kSecReturnData as String] as? Bool == true)
            #expect(query[kSecUseAuthenticationContext as String] as? NSObject === context)
        }
    }
#endif
