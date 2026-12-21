extension IETF.RFC.`5545` {

    public struct Object: Sendable, Hashable {

        public var producer: String

        public var events: [Event]

        public var properties: [Property]

        public var components: [Component]

        public init(
            producer: String,
            events: [Event] = [],
            properties: [Property] = [],
            components: [Component] = []
        ) {
            self.producer = producer
            self.events = events
            self.properties = properties
            self.components = components
        }
    }
}

extension IETF.RFC.`5545`.Object {

    public init(_ text: some StringProtocol) throws(IETF.RFC.`5545`.Error) {
        let component = try IETF.RFC.`5545`.Component(text: text)
        guard component.name == "VCALENDAR" else { throw .component(component.name) }
        guard let version = try component.single("VERSION") else { throw .missing("VERSION") }
        guard version.value == "2.0" else { throw .version(version.value) }
        guard let producer = try component.single("PRODID") else { throw .missing("PRODID") }
        var events: [IETF.RFC.`5545`.Event] = []
        var components: [IETF.RFC.`5545`.Component] = []
        for inner in component.components {
            if inner.name == IETF.RFC.`5545`.Event.name {
                events.append(try IETF.RFC.`5545`.Event(inner))
            } else {
                components.append(inner)
            }
        }
        self.init(
            producer: try IETF.RFC.`5545`.Text.unescape(producer),
            events: events,
            properties: component.properties.filter {
                let name = $0.name.uppercased()
                return name != "VERSION" && name != "PRODID"
            },
            components: components
        )
    }
}

extension IETF.RFC.`5545`.Object: CustomStringConvertible {

    public var description: String {
        var properties = [
            IETF.RFC.`5545`.Property(name: "VERSION", value: "2.0"),
            IETF.RFC.`5545`.Property(name: "PRODID", value: IETF.RFC.`5545`.Text.escape(producer)),
        ]
        properties.append(contentsOf: self.properties)
        let component = IETF.RFC.`5545`.Component(
            name: "VCALENDAR",
            properties: properties,
            components: events.map(\.component) + components
        )
        var lines: [String] = []
        component.write(into: &lines)
        var bytes: [UInt8] = []
        for line in lines {
            IETF.RFC.`5545`.Folding.fold(line, into: &bytes)
        }
        return String(decoding: bytes, as: UTF8.self)
    }
}
