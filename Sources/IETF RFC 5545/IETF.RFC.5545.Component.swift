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

    func write(into lines: inout [String]) {
        lines.append("BEGIN:" + name)
        for property in properties {
            lines.append(property.line)
        }
        for component in components {
            component.write(into: &lines)
        }
        lines.append("END:" + name)
    }

    init(text: some StringProtocol) throws(IETF.RFC.`5545`.Error) {
        var stack: [Self] = []
        var root: Self?
        for line in IETF.RFC.`5545`.Folding.lines(of: text) {
            let property = try IETF.RFC.`5545`.Property(line: line)
            switch property.name.uppercased() {
            case "BEGIN":
                guard root == nil else { throw .unbalanced(line) }
                stack.append(Self(name: property.value.uppercased()))

            case "END":
                guard let last = stack.popLast(), last.name == property.value.uppercased() else {
                    throw .unbalanced(line)
                }
                if var parent = stack.popLast() {
                    parent.components.append(last)
                    stack.append(parent)
                } else {
                    root = last
                }

            default:
                guard var parent = stack.popLast() else { throw .unbalanced(line) }
                parent.properties.append(property)
                stack.append(parent)
            }
        }
        guard stack.isEmpty, let root else { throw .unbalanced(stack.last.map { "BEGIN:" + $0.name } ?? "") }
        self = root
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
