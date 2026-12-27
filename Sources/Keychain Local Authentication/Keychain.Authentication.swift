#if os(macOS) || os(iOS) || os(watchOS) || os(visionOS)
    public import Keychain
    public import LocalAuthentication

    extension Keychain {
        public struct Authentication: ~Copyable {
            private let context: LAContext
            private let start = ContinuousClock.now
            private let lifetime: Duration?
            private let isOwned: Bool

            #if !os(watchOS)
                public init(reason: String, for lifetime: Duration? = nil) {
                    self.context = Self.context(reason)
                    self.lifetime = lifetime
                    self.isOwned = true
                }
            #endif

            public init(context: LAContext) {
                self.context = context
                self.lifetime = nil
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
                if let lifetime, start.duration(to: .now) >= lifetime { return Self.context(reason) }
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
