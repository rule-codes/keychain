extension Keychain.Error {
    public enum Reason: Hashable, Sendable {
        case cancelled
        case failed
        case unentitled
    }

    public var reason: Reason? {
        switch status {
        case -128: .cancelled
        case -25293: .failed
        case -34018: .unentitled
        default: nil
        }
    }
}
