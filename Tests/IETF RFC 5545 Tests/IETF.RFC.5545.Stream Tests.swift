import Foundation
import IETF_RFC_5545
import Testing

@Suite
struct `IETF.RFC.5545.Stream Tests` {

    @Test
    func `Two calendars one after the other are read and written as they were`() throws(IETF.RFC.`5545`.Error) {
        let calendar = "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:a\r\nEND:VCALENDAR\r\n"
        let stream = try IETF.RFC.`5545`.Stream(calendar + calendar)
        #expect(stream.objects == [IETF.RFC.`5545`.Object(producer: "a"), IETF.RFC.`5545`.Object(producer: "a")])
        #expect(stream.description == calendar + calendar)
    }

    @Test(arguments: [
        ("", IETF.RFC.`5545`.Error.unbalanced("")),
        ("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:a\r\nEND:VCALENDAR\r\nEND:VCALENDAR\r\n", .unbalanced("END:VCALENDAR")),
        ("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:a\r\nEND:VCALENDAR\r\nBEGIN:VCALENDAR\r\n", .unbalanced("BEGIN:VCALENDAR")),
        ("BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:a\r\nEND:VCALENDAR\r\nBEGIN:VCARD\r\nEND:VCARD\r\n", .component("VCARD")),
    ])
    func `A stream with a part that is no calendar is refused`(text: String, error: IETF.RFC.`5545`.Error) {
        #expect(throws: error) { _ = try IETF.RFC.`5545`.Stream(text) }
    }

    @Test
    func `Every sample is there`() {
        #expect(Sample.names(in: "valid").count == 81)
        #expect(Sample.names(in: "invalid").count == 21)
        #expect(Set(Sample.differences.keys).isSubset(of: Sample.names(in: "valid") + Sample.names(in: "invalid")))
    }

    @Test(arguments: Sample.names(in: "valid"))
    func `a sample that ical4j holds valid is read, unless a reason is listed`(name: String) throws {
        let verdict = try Sample.verdict(name)
        switch Sample.differences[name] {
        case nil: #expect(verdict == .accept)
        case .zonedDate: #expect(verdict == .reject(.timeZone("DTSTART")))
        case .missing(let property): #expect(verdict == .reject(.missing(property)))
        case .repeated(let property): #expect(verdict == .reject(.repeated(property)))

        case .escape(let property):
            guard case .reject(.invalid(property, let value)) = verdict else {
                Issue.record("\(verdict)")
                return
            }
            #expect(value.contains("\\\""))

        case .emptyLines, .unread: Issue.record("no reason for a valid sample")
        }
    }

    @Test(arguments: Sample.names(in: "invalid"))
    func `a sample that ical4j holds invalid is refused, unless a reason is listed`(name: String) throws {
        let verdict = try Sample.verdict(name)
        if Sample.differences[name] == nil {
            #expect(verdict != .accept)
        } else {
            #expect(verdict == .accept)
        }
    }
}

enum Sample {

    enum Verdict: Equatable {
        case accept
        case reject(IETF.RFC.`5545`.Error)
    }

    static let folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "Fixtures/ical4j")

    static func names(in part: String) -> [String] {
        do {
            let found = try FileManager.default.contentsOfDirectory(atPath: folder.appending(path: part).path)
            return found.sorted().map { part + "/" + $0 }
        } catch {
            return []
        }
    }

    static func verdict(_ name: String) throws -> Verdict {
        let text = String(decoding: try Data(contentsOf: folder.appending(path: name)), as: UTF8.self)
        do throws(IETF.RFC.`5545`.Error) {
            let stream = try IETF.RFC.`5545`.Stream(text)
            #expect(try IETF.RFC.`5545`.Stream(stream.description) == stream)
            return .accept
        } catch {
            return .reject(error)
        }
    }
}

extension Sample {

    enum Reason: Equatable {
        case zonedDate
        case missing(String)
        case repeated(String)
        case escape(String)
        case emptyLines
        case unread
    }

    static let differences: [String: Reason] = [
        "valid/Belgische32feestdagen.ics": .missing("DTSTAMP"),
        "valid/Christian32Holidays.ics": .escape("DESCRIPTION"),
        "valid/Misc.History.ics": .escape("SUMMARY"),
        "valid/THFC.ics": .escape("DESCRIPTION"),
        "valid/Packers.ics": .missing("DTSTAMP"),
        "valid/bitfire1.ics": .missing("PRODID"),
        "valid/friday13-NOT.ics": .missing("UID"),
        "valid/friday13.ics": .missing("UID"),
        "valid/google_aus_holidays.ics": .zonedDate,
        "valid/incoming.ics": .repeated("UID"),
        "valid/japan_west.ics": .zonedDate,
        "valid/mansour.ics": .missing("UID"),
        "valid/miked.ics": .missing("DTSTAMP"),
        "valid/sunbird_sample.ics": .escape("SUMMARY"),
        "invalid/boeing.ics": .unread,
        "invalid/groupwise.ics": .unread,
        "invalid/korganizer-lowercase.ics": .emptyLines,
        "invalid/korganizer.ics": .emptyLines,
        "invalid/lastfm.ics": .emptyLines,
        "invalid/sogo-geo-escaped-semicolon.ics": .unread,
        "invalid/twinkle.ics": .unread,
        "invalid/twinkle_orig.ics": .unread,
        "invalid/talios.ics": .unread,
        "invalid/tmeher.ics": .unread,
    ]
}
