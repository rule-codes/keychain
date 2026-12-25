#if os(macOS) || os(iOS) || os(watchOS) || os(visionOS)
    public import Keychain
    public import LocalAuthentication

    extension Keychain {
        public struct Authentication: ~Copyable {
            private let context: LAContext
            private let expiry: ContinuousClock.Instant?
            private let isOwned: Bool

            #if !os(watchOS)
                public init(reason: String, for lifetime: Duration? = nil) {
                    self.context = Self.context(reason)
                    self.expiry = lifetime.map { .now + $0 }
                    self.isOwned = true
                }
            #endif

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
        package var current: LAContext {
            #if !os(watchOS)
                if let expiry, ContinuousClock.now >= expiry { return Self.context(reason) }
            #endif
            return context
        }

        public consuming func end() {}
    }

    #if !os(watchOS)
        extension Keychain.Authentication {
            public var reason: String {
                get { context.localizedReason }
                set { context.localizedReason = newValue }
            }

            private static func context(_ reason: String) -> LAContext {
                let context = LAContext()
                context.localizedReason = reason
                return context
            }
        }
    #endif
#endif
