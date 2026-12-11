extension Keychain {
    public enum Error: Swift.Error, Equatable, Sendable {
        case unreadable(Int32)
        case unwritable(Int32)
    }
}

extension Keychain.Error {
    public var status: Int32 {
        switch self {
        case .unreadable(let status), .unwritable(let status): status
        }
    }
}
