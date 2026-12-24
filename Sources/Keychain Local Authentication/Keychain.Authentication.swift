#if os(macOS) || os(iOS) || os(visionOS)
    public import Keychain
    package import LocalAuthentication

    extension Keychain {
        public struct Authentication: ~Copyable {
            private let reason: String
            private let context: LAContext
            private let expiry: ContinuousClock.Instant

            public init(reason: String, for lifetime: Duration) {
                self.reason = reason
                self.context = Self.context(reason)
                self.expiry = .now + lifetime
            }

            deinit {
                context.invalidate()
            }
        }
    }

    extension Keychain.Authentication {
        package var current: LAContext {
            ContinuousClock.now < expiry ? context : Self.context(reason)
        }

        public consuming func end() {}

        private static func context(_ reason: String) -> LAContext {
            let context = LAContext()
            context.localizedReason = reason
            return context
        }
    }
#endif
