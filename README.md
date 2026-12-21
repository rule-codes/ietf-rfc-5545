# ietf-rfc-5545

Use this package when you write or read iCalendar text (`.ics`), as RFC 5545 defines it: a calendar object and its events. Start from `IETF.RFC.`5545`.Object`, which holds the product that wrote it (`producer`, its `PRODID`) and its `IETF.RFC.`5545`.Event` values. Write it as text with `description`, and read it back with `IETF.RFC.`5545`.Object(_:)`. Alarms, recurrence, time zones, to-dos and journals are not modelled yet; they are kept as they were read.

## Laws

- Text is written with CRLF line breaks. A line longer than 75 octets is folded: it goes on in a next line that begins with a space, and a character is never split across two lines.
- Reading unfolds a line break followed by a space or a tab, and accepts LF alone as a line break.
- `SUMMARY`, `DESCRIPTION`, `UID` and `PRODID` are text: a backslash, a semicolon, a comma and a line break are escaped when written and unescaped when read.
- A calendar is written as `VERSION:2.0`, then `PRODID`, then its other properties, its events and its other components, in that order. An event is written as `UID`, `DTSTAMP`, `DTSTART`, `DTEND`, `SUMMARY`, `DESCRIPTION`, then its other properties and components. A text in that order is read and written back unchanged.
- A property or a component that is not modelled is kept with its parameters and its value as written, and written back in its place in that order.
- `DTSTAMP` is a moment in UTC; a stamp without `Z` is refused. `DTSTART` and `DTEND` are a day (`VALUE=DATE`), a moment in UTC or a floating moment. A moment with `TZID` is refused.
- Seconds are whole: a fraction of a second is not written, and a moment read has none.
- The day is checked against its month and year, so `19970231` is refused.
- A calendar needs `VERSION:2.0` and `PRODID`; an event needs `UID` and `DTSTAMP`. A property that may appear once and appears twice is refused.
