import IETF_RFC_5545
import Testing

enum `IETF.RFC.5545.Object Tests` {}

extension `IETF.RFC.5545.Object Tests` {
    @Suite
    struct Test {

        static let text =
            "BEGIN:VCALENDAR\r\n"
            + "VERSION:2.0\r\n"
            + "PRODID:-//hacksw/handcal//NONSGML v1.0//EN\r\n"
            + "BEGIN:VEVENT\r\n"
            + "UID:19970610T172345Z-AF23B2@example.com\r\n"
            + "DTSTAMP:19970610T172345Z\r\n"
            + "DTSTART:19970714T170000Z\r\n"
            + "DTEND:19970715T040000Z\r\n"
            + "SUMMARY:Bastille Day Party\r\n"
            + "END:VEVENT\r\n"
            + "BEGIN:VEVENT\r\n"
            + "UID:19970901T130000Z-123403@example.com\r\n"
            + "DTSTAMP:19970901T130000Z\r\n"
            + "DTSTART;VALUE=DATE:19971102\r\n"
            + "SUMMARY:Our Blissful Anniversary\r\n"
            + "TRANSP:TRANSPARENT\r\n"
            + "CLASS:CONFIDENTIAL\r\n"
            + "CATEGORIES:ANNIVERSARY,PERSONAL,SPECIAL OCCASION\r\n"
            + "RRULE:FREQ=YEARLY\r\n"
            + "END:VEVENT\r\n"
            + "END:VCALENDAR\r\n"

        static func object() throws -> IETF.RFC.`5545`.Object {
            IETF.RFC.`5545`.Object(
                producer: "-//hacksw/handcal//NONSGML v1.0//EN",
                events: [
                    IETF.RFC.`5545`.Event(
                        identifier: "19970610T172345Z-AF23B2@example.com",
                        stamp: try Calendar.Gregorian.Moment(year: 1997, month: 6, day: 10, hour: 17, minute: 23, second: 45),
                        start: .utc(try Calendar.Gregorian.Moment(year: 1997, month: 7, day: 14, hour: 17, minute: 0, second: 0)),
                        end: .utc(try Calendar.Gregorian.Moment(year: 1997, month: 7, day: 15, hour: 4, minute: 0, second: 0)),
                        summary: "Bastille Day Party"
                    ),
                    IETF.RFC.`5545`.Event(
                        identifier: "19970901T130000Z-123403@example.com",
                        stamp: try Calendar.Gregorian.Moment(year: 1997, month: 9, day: 1, hour: 13, minute: 0, second: 0),
                        start: .day(try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(1997), month: Calendar.Gregorian.Month(11), day: 2)),
                        summary: "Our Blissful Anniversary",
                        properties: [
                            IETF.RFC.`5545`.Property(name: "TRANSP", value: "TRANSPARENT"),
                            IETF.RFC.`5545`.Property(name: "CLASS", value: "CONFIDENTIAL"),
                            IETF.RFC.`5545`.Property(name: "CATEGORIES", value: "ANNIVERSARY,PERSONAL,SPECIAL OCCASION"),
                            IETF.RFC.`5545`.Property(name: "RRULE", value: "FREQ=YEARLY"),
                        ]
                    ),
                ]
            )
        }

        @Test
        func `A calendar with two events is written as the RFC's examples show`() throws {
            #expect(try Self.object().description == Self.text)
        }

        @Test
        func `The RFC's examples are read as the same calendar`() throws {
            #expect(try IETF.RFC.`5545`.Object(Self.text) == Self.object())
        }

        @Test
        func `A long line folds at 75 octets and unfolds`() throws {
            var object = try Self.object()
            object.events[0].description = String(repeating: "Fête de la Fédération, 14 juillet. ", count: 8)
            let text = object.description
            let lines = text.split(separator: "\r\n", omittingEmptySubsequences: true)
            #expect(lines.allSatisfy { $0.utf8.count <= 75 })
            #expect(lines.contains { $0.hasPrefix(" ") })
            #expect(try IETF.RFC.`5545`.Object(text) == object)
        }

        @Test
        func `Text with a comma, a semicolon, a backslash and a line break round-trips`() throws {
            var object = try Self.object()
            object.events[0].summary = "Party; bring food, drinks\nand a \\ to share"
            let text = object.description
            #expect(text.contains("SUMMARY:Party\\; bring food\\, drinks\\nand a \\\\ to share\r\n"))
            #expect(try IETF.RFC.`5545`.Object(text) == object)
        }

        @Test
        func `Folds with LF and with a tab are read`() throws {
            let text =
                "BEGIN:VCALENDAR\nVERSION:2.0\nPRODID:-//hacksw/handcal//NON\n\tSGML v1.0//EN\nBEGIN:VEVENT\n"
                + "UID:1@example.com\nDTSTAMP:19970610T172345Z\nDTSTART:19980118T230000\nSUMMARY:Bastille\n  Day\n"
                + "END:VEVENT\nEND:VCALENDAR\n"
            let object = try IETF.RFC.`5545`.Object(text)
            #expect(object.producer == "-//hacksw/handcal//NONSGML v1.0//EN")
            #expect(object.events.first?.summary == "Bastille Day")
            #expect(
                object.events.first?.start
                    == .floating(try Calendar.Gregorian.Moment(year: 1998, month: 1, day: 18, hour: 23, minute: 0, second: 0))
            )
        }

        @Test
        func `Other components and quoted parameters are kept`() throws {
            let text =
                "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//ABC Corporation//NONSGML My Product//EN\r\n"
                + "METHOD:REQUEST\r\nBEGIN:VTODO\r\nUID:2@example.com\r\n"
                + "ATTENDEE;CN=\"Doe, John\":mailto:john@example.com\r\nEND:VTODO\r\nEND:VCALENDAR\r\n"
            let object = try IETF.RFC.`5545`.Object(text)
            #expect(object.components.first?.properties.last?.parameters.first?.values == ["Doe, John"])
            #expect(object.description == text)
        }

        @Test
        func `An event without its identifier is refused`() {
            let text = Self.text.replacing("UID:19970610T172345Z-AF23B2@example.com\r\n", with: "")
            #expect(throws: IETF.RFC.`5545`.Error.missing("UID")) { try IETF.RFC.`5545`.Object(text) }
        }

        @Test
        func `A stamp that is not in UTC is refused`() {
            let text = Self.text.replacing("DTSTAMP:19970610T172345Z", with: "DTSTAMP:19970610T172345")
            #expect(throws: IETF.RFC.`5545`.Error.invalid("DTSTAMP", "19970610T172345")) {
                try IETF.RFC.`5545`.Object(text)
            }
        }

        @Test
        func `A day that its month does not have is refused`() {
            let text = Self.text.replacing("19971102", with: "19970231")
            #expect(throws: IETF.RFC.`5545`.Error.invalid("DTSTART", "19970231")) { try IETF.RFC.`5545`.Object(text) }
        }

        @Test
        func `A time zone is refused until the package reads it`() {
            let text = Self.text.replacing("DTSTART:19970714T170000Z", with: "DTSTART;TZID=Europe/Paris:19970714T170000")
            #expect(throws: IETF.RFC.`5545`.Error.timeZone("DTSTART")) { try IETF.RFC.`5545`.Object(text) }
        }

        @Test
        func `An event without its END is refused`() {
            let text = Self.text.replacing("END:VEVENT\r\nEND:VCALENDAR\r\n", with: "END:VCALENDAR\r\n")
            #expect(throws: IETF.RFC.`5545`.Error.unbalanced("END:VCALENDAR")) { try IETF.RFC.`5545`.Object(text) }
        }
    }
}

extension `IETF.RFC.5545.Object Tests`.Test {

    @Test
    func `a component left open is named in the refusal`() {
        #expect(throws: IETF.RFC.`5545`.Error.unbalanced("BEGIN:VCALENDAR")) {
            _ = try IETF.RFC.`5545`.Object("BEGIN:VCALENDAR\r\nVERSION:2.0\r\n")
        }
    }

    @Test
    func `an empty text is no calendar`() {
        #expect(throws: IETF.RFC.`5545`.Error.unbalanced("")) {
            _ = try IETF.RFC.`5545`.Object("")
        }
    }

    @Test(arguments: [":value", "NAME", "NAME;KEY:value", "NAME;KEY=\"open:value"])
    func `a line that is no content line is refused`(line: String) {
        #expect(throws: IETF.RFC.`5545`.Error.malformed(line)) {
            _ = try IETF.RFC.`5545`.Object("BEGIN:VCALENDAR\r\n" + line + "\r\nEND:VCALENDAR\r\n")
        }
    }
}
