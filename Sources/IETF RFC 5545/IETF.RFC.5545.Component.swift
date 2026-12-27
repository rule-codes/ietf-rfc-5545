extension IETF.RFC.`5545` {

    public struct Component: Sendable, Hashable {

        public var name: String

        public var properties: [Property]

        public var components: [Component]

        public init(name: String, properties: [Property] = [], components: [Component] = []) {
            self.name = name
            self.properties = properties
            self.components = components
        }
    }
}

extension IETF.RFC.`5545`.Component {

    func write(into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        Self.begin(name, into: &writer)
        for property in properties {
            property.write(into: &writer)
        }
        for component in components {
            component.write(into: &writer)
        }
        Self.end(name, into: &writer)
    }

    static func begin(_ name: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write("BEGIN:")
        writer.write(name)
        writer.end()
    }

    static func end(_ name: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write("END:")
        writer.write(name)
        writer.end()
    }

    init(text: some StringProtocol) throws(IETF.RFC.`5545`.Error) {
        self = try Self.read(text, many: false)[0]
    }

    static func all(in text: some StringProtocol) throws(IETF.RFC.`5545`.Error) -> [Self] {
        try read(text, many: true)
    }

    private static func read(
        _ text: some StringProtocol,
        many: Bool
    ) throws(IETF.RFC.`5545`.Error) -> [Self] {
        var stack: [Self] = []
        var roots: [Self] = []
        try IETF.RFC.`5545`.Folding.lines(of: text) { line throws(IETF.RFC.`5545`.Error) in
            let property = try IETF.RFC.`5545`.Property(line: line)
            switch property.name.uppercased() {
            case "BEGIN":
                guard many || roots.isEmpty else { throw .unbalanced(line) }
                stack.append(Self(name: property.value.uppercased()))

            case "END":
                guard let last = stack.popLast(), last.name == property.value.uppercased() else {
                    throw .unbalanced(line)
                }
                if var parent = stack.popLast() {
                    parent.components.append(last)
                    stack.append(parent)
                } else {
                    roots.append(last)
                }

            default:
                guard var parent = stack.popLast() else { throw .unbalanced(line) }
                parent.properties.append(property)
                stack.append(parent)
            }
        }
        guard stack.isEmpty, !roots.isEmpty else { throw .unbalanced(stack.last.map { "BEGIN:" + $0.name } ?? "") }
        return roots
    }

    func single(_ name: String) throws(IETF.RFC.`5545`.Error) -> IETF.RFC.`5545`.Property? {
        var found: IETF.RFC.`5545`.Property?
        for property in properties where property.name.uppercased() == name {
            guard found == nil else { throw .repeated(name) }
            found = property
        }
        return found
    }
}
