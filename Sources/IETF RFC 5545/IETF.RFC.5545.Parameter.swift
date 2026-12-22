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
        writer.write(name[...])
        writer.write("=")
        for (index, value) in values.enumerated() {
            if index > 0 { writer.write(",") }
            if value.utf8.contains(where: { $0 == 0x3A || $0 == 0x3B || $0 == 0x2C }) {
                writer.write("\"")
                writer.write(value[...])
                writer.write("\"")
            } else {
                writer.write(value[...])
            }
        }
    }
}
