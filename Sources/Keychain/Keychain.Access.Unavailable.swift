extension Keychain.Access {
    public enum Unavailable: Swift.Error, Hashable {
        case passcode
        case biometry
        case enrollment
        case lockout
        case companion
        case other(Int)

        package init(code: Int) {
            self =
                switch code {
                case -5: .passcode
                case -6: .biometry
                case -7: .enrollment
                case -8: .lockout
                case -11: .companion
                default: .other(code)
                }
        }
    }
}
