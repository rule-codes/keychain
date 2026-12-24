#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import Keychain
    package import Security

    extension Keychain.Access {
        package func control() throws(Keychain.Error) -> SecAccessControl {
            guard let control = SecAccessControlCreateWithFlags(nil, accessibility.attribute, requirement.flags, nil) else {
                throw .unwritable(errSecParam)
            }
            return control
        }
    }
#endif
