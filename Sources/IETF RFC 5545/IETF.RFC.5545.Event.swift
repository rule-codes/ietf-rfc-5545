public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`5545` {

    public struct Event: Sendable, Hashable {

        public var identifier: String

        public var stamp: Calendar.Gregorian.Moment

        public var start: Moment?

        public var end: Moment?

        public var summary: String?

        public var description: String?

        public var properties: [Property]

        public var components: [Component]

        public init(
            identifier: String,
            stamp: Calendar.Gregorian.Moment,
            start: Moment? = nil,
            end: Moment? = nil,
            summary: String? = nil,
            description: String? = nil,
            properties: [Property] = [],
            components: [Component] = []
        ) {
            self.identifier = identifier
            self.stamp = stamp
            self.start = start
            self.end = end
            self.summary = summary
            self.description = description
            self.properties = properties
            self.components = components
        }
    }
}

extension IETF.RFC.`5545`.Event {

    static let name = "VEVENT"

    private static let modelled: Set<String> = ["UID", "DTSTAMP", "DTSTART", "DTEND", "SUMMARY", "DESCRIPTION"]

    var component: IETF.RFC.`5545`.Component {
        var properties: [IETF.RFC.`5545`.Property] = []
        properties.append(IETF.RFC.`5545`.Property(name: "UID", value: IETF.RFC.`5545`.Text.escape(identifier)))
        properties.append(
            IETF.RFC.`5545`.Property(name: "DTSTAMP", value: IETF.RFC.`5545`.Moment.text(stamp) + "Z")
        )
        if let start { properties.append(start.property("DTSTART")) }
        if let end { properties.append(end.property("DTEND")) }
        if let summary {
            properties.append(IETF.RFC.`5545`.Property(name: "SUMMARY", value: IETF.RFC.`5545`.Text.escape(summary)))
        }
        if let description {
            properties.append(
                IETF.RFC.`5545`.Property(name: "DESCRIPTION", value: IETF.RFC.`5545`.Text.escape(description))
            )
        }
        properties.append(contentsOf: self.properties)
        return IETF.RFC.`5545`.Component(name: Self.name, properties: properties, components: components)
    }

    init(_ component: IETF.RFC.`5545`.Component) throws(IETF.RFC.`5545`.Error) {
        guard let identifier = try component.single("UID") else { throw .missing("UID") }
        guard let stamp = try component.single("DTSTAMP") else { throw .missing("DTSTAMP") }
        self.init(
            identifier: try IETF.RFC.`5545`.Text.unescape(identifier),
            stamp: try IETF.RFC.`5545`.Moment.moment(stamp, form: .utc),
            start: try component.single("DTSTART").map { property throws(IETF.RFC.`5545`.Error) in
                try IETF.RFC.`5545`.Moment(property)
            },
            end: try component.single("DTEND").map { property throws(IETF.RFC.`5545`.Error) in
                try IETF.RFC.`5545`.Moment(property)
            },
            summary: try component.single("SUMMARY").map { property throws(IETF.RFC.`5545`.Error) in
                try IETF.RFC.`5545`.Text.unescape(property)
            },
            description: try component.single("DESCRIPTION").map { property throws(IETF.RFC.`5545`.Error) in
                try IETF.RFC.`5545`.Text.unescape(property)
            },
            properties: component.properties.filter { !Self.modelled.contains($0.name.uppercased()) },
            components: component.components
        )
    }
}
