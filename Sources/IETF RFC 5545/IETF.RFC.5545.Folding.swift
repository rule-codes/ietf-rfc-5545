extension IETF.RFC.`5545` {

    enum Folding {}
}

extension IETF.RFC.`5545`.Folding {

    static var octets: Int { 75 }

    static func lines(of text: some StringProtocol) -> [String] {
        let bytes = Array(text.utf8)
        var lines: [String] = []
        var line: [UInt8] = []
        var index = 0
        while index < bytes.count {
            let byte = bytes[index]
            guard byte == 0x0A || byte == 0x0D else {
                line.append(byte)
                index += 1
                continue
            }
            var next = index + 1
            if byte == 0x0D, next < bytes.count, bytes[next] == 0x0A {
                next += 1
            }
            if next < bytes.count, bytes[next] == 0x20 || bytes[next] == 0x09 {
                index = next + 1
                continue
            }
            if !line.isEmpty {
                lines.append(String(decoding: line, as: UTF8.self))
                line.removeAll(keepingCapacity: true)
            }
            index = next
        }
        if !line.isEmpty {
            lines.append(String(decoding: line, as: UTF8.self))
        }
        return lines
    }
}
