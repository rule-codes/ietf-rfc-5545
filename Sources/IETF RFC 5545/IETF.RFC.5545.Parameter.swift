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

    func write(into text: inout String) {
        text += name
        text += "="
        for (index, value) in values.enumerated() {
            if index > 0 { text += "," }
            if value.utf8.contains(where: { $0 == 0x3A || $0 == 0x3B || $0 == 0x2C }) {
                text += "\""
                text += value
                text += "\""
            } else {
                text += value
            }
        }
    }
}
