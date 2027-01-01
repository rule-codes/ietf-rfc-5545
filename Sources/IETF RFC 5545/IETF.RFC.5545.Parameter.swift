extension IETF.RFC.`5545` {

    public struct Parameter: Sendable, Hashable {

        public var name: String

        public var values: [String]

        public init(name: String, values: [String]) {
            self.name = name
            self.values = values
        }
    }
}

extension IETF.RFC.`5545`.Parameter {

    func write(into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write(name)
        writer.write("=")
        for (index, value) in values.enumerated() {
            if index > 0 { writer.write(",") }
            if value.utf8.contains(where: { $0 == 0x3A || $0 == 0x3B || $0 == 0x2C }) {
                writer.write("\"")
                Self.encode(value, into: &writer)
                writer.write("\"")
            } else {
                Self.encode(value, into: &writer)
            }
        }
    }

    private static func encode(_ value: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        var rest = Substring(value).utf8
        while !rest.isEmpty {
            let plain = rest.prefix { $0 != 0x5E && $0 != 0x22 && $0 != 0x0A && $0 != 0x0D }
            writer.write(Substring(plain))
            rest = rest.dropFirst(plain.count)
            switch rest.popFirst() {
            case 0x5E: writer.write("^^")
            case 0x22: writer.write("^'")
            case 0x0A: writer.write("^n")

            case 0x0D:
                if rest.first == 0x0A { rest = rest.dropFirst() }
                writer.write("^n")

            default: continue
            }
        }
    }

    static func decode(_ value: String) -> String {
        guard value.utf8.contains(0x5E) else { return value }
        var bytes: [UInt8] = []
        bytes.reserveCapacity(value.utf8.count)
        var encoded = false
        for byte in value.utf8 {
            if encoded {
                encoded = false
                switch byte {
                case 0x6E:
                    bytes.append(0x0A)
                    continue

                case 0x5E:
                    bytes.append(0x5E)
                    continue

                case 0x27:
                    bytes.append(0x22)
                    continue

                default: bytes.append(0x5E)
                }
            }
            if byte == 0x5E {
                encoded = true
            } else {
                bytes.append(byte)
            }
        }
        if encoded { bytes.append(0x5E) }
        return String(decoding: bytes, as: UTF8.self)
    }
}
