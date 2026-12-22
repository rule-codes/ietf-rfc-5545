extension IETF.RFC.`5545` {

    enum Text {}
}

extension IETF.RFC.`5545`.Text {

    static func escape(_ value: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        let bytes = value.utf8
        var start = bytes.startIndex
        for index in bytes.indices {
            switch bytes[index] {
            case 0x5C, 0x3B, 0x2C:
                writer.write(value[start..<index])
                writer.write("\\")
                start = index

            case 0x0A:
                writer.write(value[start..<index])
                writer.write("\\n")
                start = bytes.index(after: index)

            case 0x0D:
                writer.write(value[start..<index])
                start = bytes.index(after: index)

            default: continue
            }
        }
        writer.write(value[start...])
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
