#if canImport(Security)
    import CoreFoundation
    import Keychain

    extension Keychain {
        static func dictionary() -> CFMutableDictionary {
            var keys = kCFTypeDictionaryKeyCallBacks
            var values = kCFTypeDictionaryValueCallBacks
            return unsafe CFDictionaryCreateMutable(nil, 0, &keys, &values)
        }

        static func set(_ dictionary: CFMutableDictionary, _ key: CFString, _ value: some AnyObject) {
            unsafe CFDictionarySetValue(dictionary, Unmanaged.passUnretained(key).toOpaque(), Unmanaged.passUnretained(value).toOpaque())
        }

        static func string(_ value: String) -> CFString {
            let bytes = Array(value.utf8)
            return unsafe CFStringCreateWithBytes(nil, bytes, bytes.count, CFStringBuiltInEncodings.UTF8.rawValue, false)
        }

        static func text(_ data: CFData) -> String? {
            unsafe String(validating: UnsafeBufferPointer(start: CFDataGetBytePtr(data), count: CFDataGetLength(data)), as: UTF8.self)
        }
    }
#endif
