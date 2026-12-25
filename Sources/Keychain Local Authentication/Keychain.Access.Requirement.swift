#if os(macOS) || os(iOS) || os(visionOS)
    public import Keychain
    package import LocalAuthentication

    extension Keychain.Access.Requirement {
        package var policies: [LAPolicy?] {
            Keychain.Access.Factor.allCases.filter(factors.contains).map(\.policy)
        }

        public func check() throws(Keychain.Access.Unavailable) {
            let context = LAContext()
            var failure: Keychain.Access.Unavailable?
            for policy in policies {
                do throws(Keychain.Access.Unavailable) {
                    try Self.check(policy, context)
                    if combination == .any { return }
                } catch {
                    if combination == .all { throw error }
                    failure = failure ?? error
                }
            }
            if let failure { throw failure }
        }

        private static func check(_ policy: LAPolicy?, _ context: LAContext) throws(Keychain.Access.Unavailable) {
            guard let policy else { throw .companion }
            var error: NSError?
            if unsafe !context.canEvaluatePolicy(policy, error: &error) {
                throw Keychain.Access.Unavailable(code: error?.code ?? 0)
            }
        }
    }
#endif
