extension IETF.RFC.`5545` {

    enum Folding {}
}

extension IETF.RFC.`5545`.Folding {

    static var octets: UInt8 { 75 }

    static func lines<Failure: Swift.Error>(
        of text: some StringProtocol,
        _ body: (String) throws(Failure) -> Void
    ) throws(Failure) {
        var rest = Substring(text).utf8
        var folded: [UInt8] = []
        while !rest.isEmpty {
            let part = rest.prefix { $0 != 0x0A && $0 != 0x0D }
            rest = rest.dropFirst(part.count)
            if rest.popFirst() == 0x0D, rest.first == 0x0A {
                rest = rest.dropFirst()
            }
            let isFolded = rest.first == 0x20 || rest.first == 0x09
            if isFolded {
                rest = rest.dropFirst()
            } else if folded.isEmpty {
                if !part.isEmpty { try body(String(Substring(part))) }
                continue
            }
            folded.append(contentsOf: part)
            if isFolded, !rest.isEmpty { continue }
            if !folded.isEmpty { try body(String(decoding: folded, as: UTF8.self)) }
            folded.removeAll(keepingCapacity: true)
        }
    }
}
