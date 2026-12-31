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
        try self.init(IETF.RFC.`5545`.Component(text: text))
    }

    init(_ component: IETF.RFC.`5545`.Component) throws(IETF.RFC.`5545`.Error) {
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

extension IETF.RFC.`5545`.Object {

    var capacity: Int { 256 &* (1 &+ events.count &+ components.count) }

    func write(into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        IETF.RFC.`5545`.Component.begin("VCALENDAR", into: &writer)
        writer.write("VERSION:2.0")
        writer.end()
        IETF.RFC.`5545`.Property.write("PRODID", text: producer, into: &writer)
        for property in properties {
            property.write(into: &writer)
        }
        for event in events {
            event.write(into: &writer)
        }
        for component in components {
            component.write(into: &writer)
        }
        IETF.RFC.`5545`.Component.end("VCALENDAR", into: &writer)
    }
}

extension IETF.RFC.`5545`.Object: CustomStringConvertible {

    public var description: String {
        var writer = IETF.RFC.`5545`.Folding.Writer(capacity: capacity)
        write(into: &writer)
        return writer.text
    }
}
