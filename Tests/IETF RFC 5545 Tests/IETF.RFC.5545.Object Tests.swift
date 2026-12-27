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

extension `IETF.RFC.5545.Object Tests`.Test {

    static func calendar(_ lines: String...) -> String {
        (["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Example//EN"] + lines + ["END:VCALENDAR", ""])
            .joined(separator: "\r\n")
    }

    static func event(_ lines: String...) -> String {
        calendar((["BEGIN:VEVENT", "UID:1@example.com", "DTSTAMP:19970610T172345Z"] + lines + ["END:VEVENT"]).joined(separator: "\r\n"))
    }

    @Test
    func `a character of more than one octet moves whole to the next line`() throws(IETF.RFC.`5545`.Error) {
        let start = String(repeating: "a", count: 66)
        let object = try IETF.RFC.`5545`.Object(Self.event("SUMMARY:" + start + "é"))
        #expect(object.description == Self.event("SUMMARY:" + start + "\r\n é"))
    }

    @Test
    func `a line of 75 octets stays whole and each next line holds 74 more`() throws(IETF.RFC.`5545`.Error) {
        let full = "SUMMARY:" + String(repeating: "a", count: 67)
        #expect(try IETF.RFC.`5545`.Object(Self.event(full)).description == Self.event(full))
        let next = String(repeating: "b", count: 74)
        let object = try IETF.RFC.`5545`.Object(Self.event(full + next + "c"))
        #expect(object.description == Self.event(full + "\r\n " + next + "\r\n c"))
    }

    @Test
    func `components inside components are written as they were read`() throws(IETF.RFC.`5545`.Error) {
        let alarm = "BEGIN:VALARM\r\nACTION:AUDIO\r\nEND:VALARM"
        let inEvent = Self.event(alarm)
        #expect(try IETF.RFC.`5545`.Object(inEvent).description == inEvent)
        let inTask = Self.calendar("BEGIN:VTODO", "UID:2@example.com", alarm, "END:VTODO")
        #expect(try IETF.RFC.`5545`.Object(inTask).description == inTask)
    }

    @Test
    func `a floating time is written without a zone`() throws(IETF.RFC.`5545`.Error) {
        let text = Self.event("DTSTART:19980118T030509")
        #expect(try IETF.RFC.`5545`.Object(text).description == text)
    }

    @Test(arguments: [(-1, "0000"), (0, "0000"), (987, "0987"), (9_999, "9999"), (10_000, "9999")])
    func `a year is written in four digits, at most the last one they hold`(year: Int, digits: String) throws {
        var object = try IETF.RFC.`5545`.Object(Self.event())
        object.events[0].start = .day(
            try Calendar.Gregorian.Date(year: Calendar.Gregorian.Year(rawValue: year), month: Calendar.Gregorian.Month(1), day: 2)
        )
        #expect(object.description == Self.event("DTSTART;VALUE=DATE:" + digits + "0102"))
    }

    @Test
    func `several values of a parameter are written with commas, and quoted where they need it`() throws(IETF.RFC.`5545`.Error) {
        let text = Self.event("ATTENDEE;ROLE=CHAIR;MEMBER=\"mailto:a@example.com\",\"b;c\",\"d,e\",f:x")
        let object = try IETF.RFC.`5545`.Object(text)
        #expect(
            object.events.first?.properties.first?.parameters == [
                IETF.RFC.`5545`.Parameter(name: "ROLE", values: ["CHAIR"]),
                IETF.RFC.`5545`.Parameter(name: "MEMBER", values: ["mailto:a@example.com", "b;c", "d,e", "f"]),
            ]
        )
        #expect(object.description == text)
    }

    @Test
    func `a carriage return in a text is left out`() throws(IETF.RFC.`5545`.Error) {
        var object = try IETF.RFC.`5545`.Object(Self.event())
        object.events[0].summary = "one\r\ntwo\rthree"
        #expect(object.description == Self.event("SUMMARY:one\\ntwothree"))
    }

    @Test(arguments: ["", "\r", "\n", "\r\n", "\r\n ", "\r\n\r\n"])
    func `the last line may end in any way`(end: String) throws(IETF.RFC.`5545`.Error) {
        let object = try IETF.RFC.`5545`.Object(Self.event())
        let text = Self.event().dropLast()
        #expect(try IETF.RFC.`5545`.Object(text + end) == object)
        #expect(try IETF.RFC.`5545`.Object(text.dropLast(3) + "\r\n DAR" + end) == object)
    }

    @Test
    func `one line may be folded more than once, with nothing between two folds`() throws(IETF.RFC.`5545`.Error) {
        let text = Self.event("SUMMARY:a\r\n b\r\n \r\n\tc")
        #expect(try IETF.RFC.`5545`.Object(text).events.first?.summary == "abc")
    }

    @Test(arguments: [
        (["BEGIN:VEVENT", "END:VCALENDAR"], IETF.RFC.`5545`.Error.unbalanced("END:VCALENDAR")),
        (["END:VCALENDAR", "BEGIN:VCALENDAR"], .unbalanced("BEGIN:VCALENDAR")),
        (["END:VCALENDAR", "METHOD:REQUEST"], .unbalanced("METHOD:REQUEST")),
        (["VERSION:2.0"], .repeated("VERSION")),
        (["BEGIN:VEVENT", "UID:1@example.com", "END:VEVENT"], .missing("DTSTAMP")),
    ])
    func `a calendar with parts out of place is refused`(lines: [String], error: IETF.RFC.`5545`.Error) {
        #expect(throws: error) { _ = try IETF.RFC.`5545`.Object(Self.calendar(lines.joined(separator: "\r\n"))) }
    }

    @Test(arguments: [
        ("BEGIN:VCARD\r\nEND:VCARD\r\n", IETF.RFC.`5545`.Error.component("VCARD")),
        ("BEGIN:VCALENDAR\r\nPRODID:a\r\nEND:VCALENDAR\r\n", .missing("VERSION")),
        ("BEGIN:VCALENDAR\r\nVERSION:1.0\r\nPRODID:a\r\nEND:VCALENDAR\r\n", .version("1.0")),
        ("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nEND:VCALENDAR\r\n", .missing("PRODID")),
    ])
    func `a text that is no calendar of version 2 is refused`(text: String, error: IETF.RFC.`5545`.Error) {
        #expect(throws: error) { _ = try IETF.RFC.`5545`.Object(text) }
    }

    @Test(arguments: [
        ("DTSTART;VALUE=DATE", ""),
        ("DTSTART;VALUE=DATE", "1997110"),
        ("DTSTART;VALUE=DATE", "199711021"),
        ("DTSTART;VALUE=DATE", "1997/102"),
        ("DTSTART;VALUE=DATE", "19971301"),
        ("DTSTART;VALUE=DATE", "1997110:"),
        ("DTSTART", ""),
        ("DTSTART", "19970714T17000"),
        ("DTSTART", "19970714T1700000"),
        ("DTSTART", "19970714 170000"),
        ("DTSTART", "19970714T1700ZZ"),
        ("DTSTART", "19970714T170000ZZ"),
        ("DTSTART", "19970714T240000Z"),
        ("SUMMARY", "a\\b"),
        ("SUMMARY", "a\\"),
    ])
    func `a value that its type does not allow is refused`(property: String, value: String) {
        let name = property.prefix { $0 != ";" }
        #expect(throws: IETF.RFC.`5545`.Error.invalid(String(name), value)) {
            _ = try IETF.RFC.`5545`.Object(Self.event(property + ":" + value))
        }
    }
}
