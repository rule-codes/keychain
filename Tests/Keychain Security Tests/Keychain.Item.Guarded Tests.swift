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
            (.either(.enrolled), [.biometryAny, .or, .devicePasscode]),
            (.either(.current), [.biometryCurrentSet, .or, .devicePasscode]),
            (.both(.enrolled), [.biometryAny, .and, .devicePasscode]),
            (.both(.current), [.biometryCurrentSet, .and, .devicePasscode]),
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
