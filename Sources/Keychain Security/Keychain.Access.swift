#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import Keychain
    package import Security

    extension Keychain.Access {
        package func control() throws(Keychain.Error) -> SecAccessControl {
            guard let flags = requirement.flags, let control = SecAccessControlCreateWithFlags(nil, accessibility.attribute, flags, nil) else {
                throw .unwritable(errSecParam)
            }
            return control
        }
    }
#endif
