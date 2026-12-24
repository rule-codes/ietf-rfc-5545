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
        let bytes = line.utf8
        var index = bytes.startIndex

        func fail() -> IETF.RFC.`5545`.Error { .malformed(line) }

        func isAt(_ byte: UInt8) -> Bool {
            index != bytes.endIndex && bytes[index] == byte
        }

        func advance(while holds: (UInt8) -> Bool) -> String {
            let start = index
            while index != bytes.endIndex, holds(bytes[index]) {
                bytes.formIndex(after: &index)
            }
            return String(decoding: bytes[start..<index], as: UTF8.self)
        }

        func name() throws(IETF.RFC.`5545`.Error) -> String {
            let start = index
            let name = advance(while: Self.isName)
            guard start != index else { throw fail() }
            return name
        }

        let propertyName = try name()
        var parameters: [IETF.RFC.`5545`.Parameter] = []

        while isAt(0x3B) {
            bytes.formIndex(after: &index)
            let parameterName = try name()
            guard isAt(0x3D) else { throw fail() }
            var values: [String] = []
            repeat {
                bytes.formIndex(after: &index)
                if isAt(0x22) {
                    bytes.formIndex(after: &index)
                    let value = advance { $0 != 0x22 }
                    guard isAt(0x22) else { throw fail() }
                    values.append(value)
                    bytes.formIndex(after: &index)
                } else {
                    values.append(advance { !Self.endsParameterValue($0) })
                }
            } while isAt(0x2C)
            parameters.append(IETF.RFC.`5545`.Parameter(name: parameterName, values: values))
        }

        guard isAt(0x3A) else { throw fail() }
        bytes.formIndex(after: &index)
        let value = String(decoding: bytes[index...], as: UTF8.self)
        self.init(name: propertyName, parameters: parameters, value: value)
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
