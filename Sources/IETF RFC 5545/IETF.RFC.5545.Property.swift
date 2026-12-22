extension IETF.RFC.`5545` {

    public struct Property: Sendable, Hashable {

        public var name: String

        public var parameters: [Parameter]

        public var value: String

        public init(name: String, parameters: [Parameter] = [], value: String) {
            self.name = name
            self.parameters = parameters
            self.value = value
        }
    }
}

extension IETF.RFC.`5545`.Property {

    func write(into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write(name[...])
        for parameter in parameters {
            writer.write(";")
            parameter.write(into: &writer)
        }
        writer.write(":")
        writer.write(value[...])
        writer.end()
    }

    static func write(_ name: Substring, text: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write(name)
        writer.write(":")
        IETF.RFC.`5545`.Text.escape(text, into: &writer)
        writer.end()
    }

    func parameter(_ name: String) -> [String]? {
        parameters.first { $0.name.uppercased() == name }?.values
    }

    init(line: String) throws(IETF.RFC.`5545`.Error) {
        let bytes = Array(line.utf8)
        var index = 0

        func fail() -> IETF.RFC.`5545`.Error { .malformed(line) }

        func text(_ start: Int, _ end: Int) -> String {
            String(decoding: bytes[start..<end], as: UTF8.self)
        }

        func name() throws(IETF.RFC.`5545`.Error) -> String {
            let start = index
            while index < bytes.count, Self.isName(bytes[index]) {
                index += 1
            }
            guard start < index else { throw fail() }
            return text(start, index)
        }

        let propertyName = try name()
        var parameters: [IETF.RFC.`5545`.Parameter] = []

        while index < bytes.count, bytes[index] == 0x3B {
            index += 1
            let parameterName = try name()
            guard index < bytes.count, bytes[index] == 0x3D else { throw fail() }
            var values: [String] = []
            repeat {
                index += 1
                if index < bytes.count, bytes[index] == 0x22 {
                    index += 1
                    let start = index
                    while index < bytes.count, bytes[index] != 0x22 {
                        index += 1
                    }
                    guard index < bytes.count else { throw fail() }
                    values.append(text(start, index))
                    index += 1
                } else {
                    let start = index
                    while index < bytes.count, !Self.endsParameterValue(bytes[index]) {
                        index += 1
                    }
                    values.append(text(start, index))
                }
            } while index < bytes.count && bytes[index] == 0x2C
            parameters.append(IETF.RFC.`5545`.Parameter(name: parameterName, values: values))
        }

        guard index < bytes.count, bytes[index] == 0x3A else { throw fail() }
        self.init(name: propertyName, parameters: parameters, value: text(index + 1, bytes.count))
    }

    private static func isName(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x41...0x5A, 0x61...0x7A, 0x30...0x39, 0x2D: true
        default: false
        }
    }

    private static func endsParameterValue(_ byte: UInt8) -> Bool {
        byte == 0x2C || byte == 0x3B || byte == 0x3A || byte == 0x22
    }
}
