# iCalendar samples of ical4j

Source: https://github.com/ical4j/ical4j, `src/test/resources/samples/valid` and `samples/invalid`,
at commit `bae39aa1199230cdc554a1244dd2eb903fb30acf`. Licence: BSD-3-Clause, in `LICENSE.txt`.
No sample names other terms.

Changed: names and mail addresses of private persons are replaced by made-up ones.

Left out: `invalid/CalendarDataFile.ics`, one person's own calendar with the names and telephone
numbers of others.

The verdict is accept or reject. ical4j's `valid` folder is expected to be accepted and `invalid`
to be refused. Every file that differs is listed with its reason in `IETF.RFC.5545.Stream Tests.swift`:

- `timeZone`: the package does not read a time with a time zone (`TZID`) yet.
- `missing`: RFC 5545 requires `UID` and `DTSTAMP` in an event (section 3.6.1) and `PRODID` in a calendar (section 3.6).
- `repeated`: RFC 5545 allows one `UID` in an event (section 3.6.1).
- `escape`: RFC 5545 allows no escaped quotation mark in a text (section 3.3.11).
- `emptyLines`: ical4j refuses empty lines between content lines; the package passes over them.
- `unread`: the fault is in a value or a component that the package keeps as written and does not read.
