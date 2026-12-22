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

    func write(into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        IETF.RFC.`5545`.Component.begin(Self.name[...], into: &writer)
        IETF.RFC.`5545`.Property.write("UID", text: identifier, into: &writer)
        IETF.RFC.`5545`.Moment.utc(stamp).write("DTSTAMP", into: &writer)
        start?.write("DTSTART", into: &writer)
        end?.write("DTEND", into: &writer)
        if let summary { IETF.RFC.`5545`.Property.write("SUMMARY", text: summary, into: &writer) }
        if let description { IETF.RFC.`5545`.Property.write("DESCRIPTION", text: description, into: &writer) }
        for property in properties {
            property.write(into: &writer)
        }
        for component in components {
            component.write(into: &writer)
        }
        IETF.RFC.`5545`.Component.end(Self.name[...], into: &writer)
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
