extension IETF.RFC.`5545`.Folding {

    struct Writer {

        private(set) var text = ""

        private var room = IETF.RFC.`5545`.Folding.octets

        init(capacity: Int) {
            text.reserveCapacity(capacity)
        }
    }
}

extension IETF.RFC.`5545`.Folding.Writer {

    mutating func write(_ value: some StringProtocol) {
        var rest = Substring(value).utf8
        while true {
            let count = rest.count
            let room = Int(self.room)
            guard count > room else {
                text.append(contentsOf: Substring(rest))
                self.room = UInt8(truncatingIfNeeded: room - count)
                return
            }
            var part = rest.prefix(room + 1)
            while let last = part.popLast(), last & 0xC0 == 0x80 {}
            text.append(contentsOf: Substring(part))
            text.append("\r\n ")
            rest = rest.dropFirst(part.count)
            self.room = IETF.RFC.`5545`.Folding.octets - 1
        }
    }

    mutating func end() {
        text.append("\r\n")
        room = IETF.RFC.`5545`.Folding.octets
    }
}
