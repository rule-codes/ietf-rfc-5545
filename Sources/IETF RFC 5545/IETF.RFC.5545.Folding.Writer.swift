extension IETF.RFC.`5545`.Folding {

    struct Writer {

        private(set) var text = ""

        private var length = 0

        init(capacity: Int) {
            text.reserveCapacity(capacity)
        }
    }
}

extension IETF.RFC.`5545`.Folding.Writer {

    mutating func write(_ value: some StringProtocol) {
        let bytes = value.utf8
        var start = bytes.startIndex
        for index in bytes.indices {
            if length >= IETF.RFC.`5545`.Folding.octets, bytes[index] & 0xC0 != 0x80 {
                text.append(contentsOf: value[start..<index])
                text.append("\r\n ")
                start = index
                length = 1
            }
            length += 1
        }
        text.append(contentsOf: value[start...])
    }

    mutating func end() {
        text.append("\r\n")
        length = 0
    }
}
