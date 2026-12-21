public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`5545` {

    public enum Moment: Sendable, Hashable {

        case day(Calendar.Gregorian.Date)

        case utc(Calendar.Gregorian.Moment)

        case floating(Calendar.Gregorian.Moment)
    }
}

extension IETF.RFC.`5545`.Moment {

    func property(_ name: String) -> IETF.RFC.`5545`.Property {
        switch self {
        case .day(let date):
            IETF.RFC.`5545`.Property(
                name: name,
                parameters: [IETF.RFC.`5545`.Parameter(name: "VALUE", values: ["DATE"])],
                value: Self.text(date)
            )

        case .utc(let moment):
            IETF.RFC.`5545`.Property(name: name, value: Self.text(moment) + "Z")

        case .floating(let moment):
            IETF.RFC.`5545`.Property(name: name, value: Self.text(moment))
        }
    }

    init(_ property: IETF.RFC.`5545`.Property) throws(IETF.RFC.`5545`.Error) {
        guard property.parameter("TZID") == nil else { throw .timeZone(property.name) }
        let value = property.value.utf8
        self =
            if property.parameter("VALUE")?.first?.uppercased() == "DATE" || value.count == 8 {
                .day(try Self.date(property))
            } else if value.last == 0x5A {
                .utc(try Self.moment(property, form: .utc))
            } else {
                .floating(try Self.moment(property, form: .floating))
            }
    }
}

extension IETF.RFC.`5545`.Moment {

    static func text(_ date: Calendar.Gregorian.Date) -> String {
        digits(Int(date.year), count: 4) + digits(Int(date.month), count: 2) + digits(Int(date.day), count: 2)
    }

    static func text(_ moment: Calendar.Gregorian.Moment) -> String {
        text(moment.date) + "T" + digits(moment.hour.value, count: 2) + digits(moment.minute.value, count: 2)
            + digits(moment.second.value, count: 2)
    }

    static func date(_ property: IETF.RFC.`5545`.Property) throws(IETF.RFC.`5545`.Error) -> Calendar.Gregorian.Date {
        let bytes = Array(property.value.utf8)
        guard bytes.count == 8,
            let year = number(bytes[0..<4]),
            let month = number(bytes[4..<6]),
            let day = number(bytes[6..<8])
        else {
            throw .invalid(property.name, property.value)
        }
        do {
            return try Calendar.Gregorian.Date(
                year: Calendar.Gregorian.Year(year),
                month: Calendar.Gregorian.Month(month),
                day: day
            )
        } catch {
            throw .invalid(property.name, property.value)
        }
    }

    static func moment(
        _ property: IETF.RFC.`5545`.Property,
        form: Form
    ) throws(IETF.RFC.`5545`.Error) -> Calendar.Gregorian.Moment {
        let bytes = Array(property.value.utf8)
        let count = form == .utc ? 16 : 15
        guard bytes.count == count,
            bytes[8] == 0x54,
            form == .floating || bytes[15] == 0x5A,
            let year = number(bytes[0..<4]),
            let month = number(bytes[4..<6]),
            let day = number(bytes[6..<8]),
            let hour = number(bytes[9..<11]),
            let minute = number(bytes[11..<13]),
            let second = number(bytes[13..<15])
        else {
            throw .invalid(property.name, property.value)
        }
        do throws(Calendar.Gregorian.Moment.Error) {
            return try Calendar.Gregorian.Moment(
                year: year,
                month: month,
                day: day,
                hour: hour,
                minute: minute,
                second: second
            )
        } catch {
            throw .invalid(property.name, property.value)
        }
    }

    private static func digits(_ value: Int, count: Int) -> String {
        let text = String(min(max(value, 0), count == 4 ? 9999 : 99))
        return String(repeating: "0", count: count - text.count) + text
    }

    private static func number(_ bytes: ArraySlice<UInt8>) -> Int? {
        var value = 0
        for byte in bytes {
            guard (0x30...0x39).contains(byte) else { return nil }
            value = value * 10 + Int(byte - 0x30)
        }
        return value
    }
}
