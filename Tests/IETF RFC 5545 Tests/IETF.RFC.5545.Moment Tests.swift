import IETF_RFC_5545
import Testing

@Suite
struct `IETF.RFC.5545.Moment Tests` {

    @Test
    func `A calendar as Apple writes it is read with its zone and written with it`() throws {
        try Self.expect(
            producer: "-//Apple Inc.//macOS 15.0//EN",
            zone: "Europe/Amsterdam",
            start: "DTSTART;TZID=Europe/Amsterdam:20260105T093000",
            end: "DTEND;TZID=Europe/Amsterdam:20260105T103000"
        )
    }

    @Test
    func `A calendar as Google writes it is read with its zone and written with it`() throws {
        try Self.expect(
            producer: "-//Google Inc//Google Calendar 70.9054//EN",
            zone: "America/New_York",
            start: "DTSTART;TZID=America/New_York:20260105T093000",
            end: "DTEND;TZID=America/New_York:20260105T103000"
        )
    }

    @Test
    func `A calendar as Outlook writes it is read with its zone and written with it`() throws {
        try Self.expect(
            producer: "Microsoft Exchange Server 2010",
            zone: "W. Europe Standard Time",
            start: "DTSTART;TZID=W. Europe Standard Time:20260105T093000",
            end: "DTEND;TZID=W. Europe Standard Time:20260105T103000"
        )
        let quoted = Self.text(
            producer: "Microsoft Exchange Server 2010",
            zone: "W. Europe Standard Time",
            start: "DTSTART;TZID=\"W. Europe Standard Time\":20260105T093000",
            end: "DTEND;TZID=\"W. Europe Standard Time\":20260105T103000"
        )
        let object = try IETF.RFC.`5545`.Object(quoted)
        #expect(object.events.first?.start == .zoned(try Self.moment(hour: 9), .init(identifier: "W. Europe Standard Time")))
    }

    @Test
    func `A zone with a comma and a colon in its name is written between quotes`() throws {
        try Self.expect(
            producer: "Microsoft Exchange Server 2010",
            zone: "(UTC+01:00) Amsterdam, Berlin",
            start: "DTSTART;TZID=\"(UTC+01:00) Amsterdam, Berlin\":20260105T093000",
            end: "DTEND;TZID=\"(UTC+01:00) Amsterdam, Berlin\":20260105T103000"
        )
    }

    @Test(arguments: [
        "DTSTART;TZID=Europe/Paris:20260105T093000Z",
        "DTSTART;TZID=Europe/Paris;VALUE=DATE:20260105",
        "DTSTART;TZID=Europe/Paris:20260105",
        "DTSTART;TZID=Europe/Paris,Europe/London:20260105T093000",
    ])
    func `A zone where the document allows none is refused`(line: String) {
        #expect(throws: IETF.RFC.`5545`.Error.timeZone("DTSTART")) {
            _ = try IETF.RFC.`5545`.Object(Self.text(producer: "a", zone: "Europe/Paris", start: line, end: "SUMMARY:a"))
        }
    }

    private static func expect(producer: String, zone: String, start: String, end: String) throws {
        let text = text(producer: producer, zone: zone, start: start, end: end)
        let object = try IETF.RFC.`5545`.Object(text)
        let identifier = IETF.RFC.`5545`.Moment.Zone(identifier: zone)
        #expect(object.events.first?.start == .zoned(try moment(hour: 9), identifier))
        #expect(object.events.first?.end == .zoned(try moment(hour: 10), identifier))
        let written = object.description
        #expect(written.contains(start + "\r\n"))
        #expect(written.contains(end + "\r\n"))
        #expect(written.contains("TZID:" + zone + "\r\n"))
        #expect(try IETF.RFC.`5545`.Object(written) == object)
    }

    private static func moment(hour: Int) throws -> Calendar.Gregorian.Moment {
        try Calendar.Gregorian.Moment(year: 2026, month: 1, day: 5, hour: hour, minute: 30, second: 0)
    }

    private static func text(producer: String, zone: String, start: String, end: String) -> String {
        [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:" + producer,
            "BEGIN:VTIMEZONE",
            "TZID:" + zone,
            "BEGIN:STANDARD",
            "DTSTART:19701025T030000",
            "TZOFFSETFROM:+0200",
            "TZOFFSETTO:+0100",
            "END:STANDARD",
            "END:VTIMEZONE",
            "BEGIN:VEVENT",
            "UID:1@example.com",
            "DTSTAMP:20260101T120000Z",
            start,
            end,
            "END:VEVENT",
            "END:VCALENDAR",
            "",
        ]
        .joined(separator: "\r\n")
    }
}
