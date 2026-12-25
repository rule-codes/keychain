#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    package import Keychain
    package import Security

    extension Keychain.Access.Requirement {
        package var flags: SecAccessControlCreateFlags? {
            var flags: SecAccessControlCreateFlags = applicationPassword ? .applicationPassword : []
            for factor in factors {
                guard let flag = factor.flag else { return nil }
                flags.insert(flag)
            }
            if factors.count > 1 {
                flags.insert(combination == .any ? .or : .and)
            } else if combination == .all {
                flags.insert(.and)
            }
            return flags
        }
    }
#endif
