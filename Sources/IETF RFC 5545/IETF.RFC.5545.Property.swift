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
        writer.write(name)
        for parameter in parameters {
            writer.write(";")
            parameter.write(into: &writer)
        }
        writer.write(":")
        writer.write(value)
        writer.end()
    }

    static func write(_ name: String, text: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write(name)
        writer.write(":")
        IETF.RFC.`5545`.Text.escape(text, into: &writer)
        writer.end()
    }

    func parameter(_ name: String) -> [String]? {
        parameters.first { $0.name.uppercased() == name }?.values
    }

    init(line: String) throws(IETF.RFC.`5545`.Error) {
        var rest = Substring(line).utf8

        func fail() -> IETF.RFC.`5545`.Error { .malformed(line) }

        func take(_ byte: UInt8) -> Bool {
            guard rest.first == byte else { return false }
            rest = rest.dropFirst()
            return true
        }

        func take(while holds: (UInt8) -> Bool) -> String {
            let part = rest.prefix(while: holds)
            rest = rest.dropFirst(part.count)
            return String(Substring(part))
        }

        func name() throws(IETF.RFC.`5545`.Error) -> String {
            let name = take(while: Self.isName)
            guard !name.isEmpty else { throw fail() }
            return name
        }

        let propertyName = try name()
        var parameters: [IETF.RFC.`5545`.Parameter] = []

        while take(0x3B) {
            let parameterName = try name()
            guard take(0x3D) else { throw fail() }
            var values: [String] = []
            repeat {
                if take(0x22) {
                    values.append(IETF.RFC.`5545`.Parameter.decode(take { $0 != 0x22 }))
                    guard take(0x22) else { throw fail() }
                } else {
                    values.append(IETF.RFC.`5545`.Parameter.decode(take { !Self.endsParameterValue($0) }))
                }
            } while take(0x2C)
            parameters.append(IETF.RFC.`5545`.Parameter(name: parameterName, values: values))
        }

        guard take(0x3A) else { throw fail() }
        self.init(name: propertyName, parameters: parameters, value: String(Substring(rest)))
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
