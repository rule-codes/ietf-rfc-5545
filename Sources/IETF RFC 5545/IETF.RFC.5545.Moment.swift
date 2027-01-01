public import Calendar
public import Calendar_Gregorian

extension IETF.RFC.`5545` {

    public enum Moment: Sendable, Hashable {

        case day(Calendar.Gregorian.Date)

        case utc(Calendar.Gregorian.Moment)

        case floating(Calendar.Gregorian.Moment)

        case zoned(Calendar.Gregorian.Moment, Zone)
    }
}

extension IETF.RFC.`5545`.Moment {

    func write(_ name: String, into writer: inout IETF.RFC.`5545`.Folding.Writer) {
        writer.write(name)
        switch self {
        case .day(let date):
            writer.write(";VALUE=DATE:")
            writer.write(Self.text(date))

        case .utc(let moment):
            writer.write(":")
            writer.write(Self.text(moment))
            writer.write("Z")

        case .floating(let moment):
            writer.write(":")
            writer.write(Self.text(moment))

        case .zoned(let moment, let zone):
            writer.write(";")
            IETF.RFC.`5545`.Parameter(name: "TZID", values: [zone.identifier]).write(into: &writer)
            writer.write(":")
            writer.write(Self.text(moment))
        }
        writer.end()
    }

    init(_ property: IETF.RFC.`5545`.Property) throws(IETF.RFC.`5545`.Error) {
        let value = property.value.utf8
        let isDay = property.parameter("VALUE")?.first?.uppercased() == "DATE" || value.count == 8
        let isUTC = value.last == 0x5A
        if let identifiers = property.parameter("TZID") {
            guard !isDay, !isUTC, identifiers.count == 1, let identifier = identifiers.first else {
                throw .timeZone(property.name)
            }
            self = .zoned(try Self.moment(property, form: .floating), Zone(identifier: identifier))
        } else if isDay {
            self = .day(try Self.date(property))
        } else if isUTC {
            self = .utc(try Self.moment(property, form: .utc))
        } else {
            self = .floating(try Self.moment(property, form: .floating))
        }
    }
}

extension IETF.RFC.`5545`.Moment {

    static func text(_ date: Calendar.Gregorian.Date) -> String {
        let year = min(max(Int(date.year), 0), 9999)
        return pair(year / 100) + pair(year % 100) + pair(Int(date.month)) + pair(Int(date.day))
    }

    static func text(_ moment: Calendar.Gregorian.Moment) -> String {
        text(moment.date) + "T" + pair(moment.hour.value) + pair(moment.minute.value) + pair(moment.second.value)
    }

    static func date(_ property: IETF.RFC.`5545`.Property) throws(IETF.RFC.`5545`.Error) -> Calendar.Gregorian.Date {
        var bytes = property.value.utf8.makeIterator()
        guard let year = year(&bytes),
            let month = pair(&bytes),
            let day = pair(&bytes),
            bytes.next() == nil
        else {
            throw .invalid(property.name, property.value)
        }
        do {
            return try Calendar.Gregorian.Date(
                year: Calendar.Gregorian.Year(rawValue: year),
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
        var bytes = property.value.utf8.makeIterator()
        guard let year = year(&bytes),
            let month = pair(&bytes),
            let day = pair(&bytes),
            bytes.next() == 0x54,
            let hour = pair(&bytes),
            let minute = pair(&bytes),
            let second = pair(&bytes),
            form == .floating || bytes.next() == 0x5A,
            bytes.next() == nil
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

    private static func pair(_ value: Int) -> String {
        (value < 10 ? "0" : "") + String(value)
    }

    private static func year(_ bytes: inout String.UTF8View.Iterator) -> Int? {
        guard let century = pair(&bytes), let year = pair(&bytes) else { return nil }
        return century * 100 + year
    }

    private static func pair(_ bytes: inout String.UTF8View.Iterator) -> Int? {
        guard let tens = digit(&bytes), let ones = digit(&bytes) else { return nil }
        return tens * 10 + ones
    }

    private static func digit(_ bytes: inout String.UTF8View.Iterator) -> Int? {
        guard let byte = bytes.next(), (0x30...0x39).contains(byte) else { return nil }
        return Int(byte - 0x30)
    }
}
