#if Process
    #if os(macOS)
        public import Keychain
        import Process

        extension Keychain.Item {
            /// An item read through `/usr/bin/security`, for one that tool created by hand and so already trusts: no process
            /// reading it this way is asked for access, however often it's rebuilt. Values come back through a pipe and are
            /// never logged, printed or stored here.
            public struct Tool: Hashable, Sendable {
                public let item: Keychain.Item
            }

            public var tool: Tool { Tool(item: self) }
        }

        extension Keychain.Item.Tool {
            private var arguments: [Swift.String] {
                ["find-generic-password", "-s", item.service] + (item.account.map { ["-a", $0] } ?? [])
            }

            /// The kept value; nil when none is kept. A value that isn't one line of printable text comes back as hex,
            /// as `security` prints it.
            public func read() throws(Keychain.Error) -> Swift.String? {
                guard let output = try run(arguments + ["-w"]) else { return nil }
                let value = output.drop(while: \.isNewline).reversed().drop(while: \.isNewline).reversed()
                return value.isEmpty ? nil : Swift.String(value)
            }

            /// The item's Account attribute.
            public func account() throws(Keychain.Error) -> Swift.String? {
                guard let attributes = try run(arguments) else { return nil }
                for line in attributes.split(separator: "\n") where line.contains("\"acct\"<blob>=") {
                    guard let equals = line.firstIndex(of: "=") else { continue }
                    let value = line[line.index(after: equals)...]
                    if value.hasPrefix("\""), value.hasSuffix("\""), value.count >= 2 { return Swift.String(value.dropFirst().dropLast()) }
                    if value.hasPrefix("0x") { return Self.decode(hex: value.dropFirst(2).prefix { $0 != " " }) }
                }
                return nil
            }

            /// The bytes that pairs of hex digits spell, as UTF-8, up to the first pair that isn't one.
            private static func decode(hex: Substring) -> Swift.String {
                var bytes: [UInt8] = []
                bytes.reserveCapacity(hex.count / 2)
                var index = hex.startIndex
                while index < hex.endIndex, let next = hex.index(index, offsetBy: 2, limitedBy: hex.endIndex),
                    let byte = UInt8(hex[index..<next], radix: 16)
                {
                    bytes.append(byte)
                    index = next
                }
                return Swift.String(decoding: bytes, as: UTF8.self)
            }

            private func run(_ arguments: [Swift.String]) throws(Keychain.Error) -> Swift.String? {
                let output: Process.Output
                do {
                    output = try Process.Spawn.run(
                        .init(executable: "/usr/bin/security", arguments: arguments, stdout: .pipe, stderr: .pipe)
                    )
                } catch {
                    throw .unreadable(-1)
                }
                switch output.status {
                case .exited(code: 0): return Swift.String(decoding: output.stdout ?? [], as: UTF8.self)
                case .exited(code: 44): return nil
                case .exited(let code): throw .unreadable(code)
                case .signaled(let signal), .stopped(let signal): throw .unreadable(signal)
                }
            }
        }
    #endif
#endif
