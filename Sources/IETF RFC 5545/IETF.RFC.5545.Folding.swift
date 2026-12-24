extension IETF.RFC.`5545` {

    enum Folding {}
}

extension IETF.RFC.`5545`.Folding {

    static var octets: Int { 75 }

    static func lines<Failure: Swift.Error>(
        of text: some StringProtocol,
        _ body: (String) throws(Failure) -> Void
    ) throws(Failure) {
        let bytes = text.utf8
        var folded: [UInt8] = []
        var start = bytes.startIndex
        var index = start
        while index != bytes.endIndex {
            let byte = bytes[index]
            guard byte == 0x0A || byte == 0x0D else {
                bytes.formIndex(after: &index)
                continue
            }
            var next = bytes.index(after: index)
            if byte == 0x0D, next != bytes.endIndex, bytes[next] == 0x0A {
                bytes.formIndex(after: &next)
            }
            if next != bytes.endIndex, bytes[next] == 0x20 || bytes[next] == 0x09 {
                folded.append(contentsOf: bytes[start..<index])
                start = bytes.index(after: next)
                index = start
                continue
            }
            if !folded.isEmpty {
                folded.append(contentsOf: bytes[start..<index])
                try body(String(decoding: folded, as: UTF8.self))
                folded.removeAll(keepingCapacity: true)
            } else if start != index {
                try body(String(decoding: bytes[start..<index], as: UTF8.self))
            }
            start = next
            index = next
        }
        if !folded.isEmpty {
            folded.append(contentsOf: bytes[start...])
            try body(String(decoding: folded, as: UTF8.self))
        } else if start != bytes.endIndex {
            try body(String(decoding: bytes[start...], as: UTF8.self))
        }
    }
}
