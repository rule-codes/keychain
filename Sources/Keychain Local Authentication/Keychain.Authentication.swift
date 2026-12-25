#if os(macOS) || os(iOS) || os(visionOS)
    public import Keychain
    public import LocalAuthentication

    extension Keychain {
        public struct Authentication: ~Copyable {
            private let context: LAContext
            private let expiry: ContinuousClock.Instant?
            private let isOwned: Bool

            public init(reason: String, for lifetime: Duration? = nil) {
                self.context = Self.context(reason)
                self.expiry = lifetime.map { .now + $0 }
                self.isOwned = true
            }

            public init(context: LAContext) {
                self.context = context
                self.expiry = nil
                self.isOwned = false
            }

            deinit {
                if isOwned { context.invalidate() }
            }
        }
    }

    extension Keychain.Authentication {
        public var reason: String {
            get { context.localizedReason }
            set { context.localizedReason = newValue }
        }

        package var current: LAContext {
            guard let expiry, ContinuousClock.now >= expiry else { return context }
            return Self.context(reason)
        }

        public consuming func end() {}

        private static func context(_ reason: String) -> LAContext {
            let context = LAContext()
            context.localizedReason = reason
            return context
        }
    }
#endif
