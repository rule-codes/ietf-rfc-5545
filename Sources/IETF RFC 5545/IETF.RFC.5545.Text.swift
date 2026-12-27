extension IETF.RFC.`5545` {

    enum Text {}
}

extension IETF.RFC.`5545`.Text {

    static func escape(_ value: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        var rest = Substring(value).utf8
        while !rest.isEmpty {
            let plain = rest.prefix { $0 != 0x5C && $0 != 0x3B && $0 != 0x2C && $0 != 0x0A && $0 != 0x0D }
            writer.write(Substring(plain))
            rest = rest.dropFirst(plain.count)
            switch rest.popFirst() {
            case 0x5C: writer.write("\\\\")
            case 0x3B: writer.write("\\;")
            case 0x2C: writer.write("\\,")
            case 0x0A: writer.write("\\n")
            default: continue
            }
        }
    }

    static func unescape(
        _ property: IETF.RFC.`5545`.Property
    ) throws(IETF.RFC.`5545`.Error) -> String {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(property.value.utf8.count)
        var escaped = false
        for byte in property.value.utf8 {
            if escaped {
                switch byte {
                case 0x5C, 0x3B, 0x2C: bytes.append(byte)
                case 0x6E, 0x4E: bytes.append(0x0A)
                default: throw .invalid(property.name, property.value)
                }
                escaped = false
            } else if byte == 0x5C {
                escaped = true
            } else {
                bytes.append(byte)
            }
        }
        guard !escaped else { throw .invalid(property.name, property.value) }
        return String(decoding: bytes, as: UTF8.self)
    }
}
