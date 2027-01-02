# ietf-rfc-5545

An independent implementation of IETF RFC 5545. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you write or read iCalendar text (.ics), as RFC 5545 defines it: a stream of calendar objects and their events. `IETF.RFC.5545.Object` reads one calendar object; `IETF.RFC.5545.Stream` reads a file of one or more.

A time with a time zone (`TZID`) is read as `.zoned`, the local time and the zone's identifier; the `VTIMEZONE` that defines the zone is kept among the components, and the caller supplies it when writing. A `TZID` on a date or on a UTC time is refused, as the document forbids it.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5545", branch: "main")`
- `.product(name: "IETF RFC 5545", package: "ietf-rfc-5545")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5545` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5545

- `IETF.RFC.5545` (enum)
- `IETF.RFC.5545.Component` (struct)
- `IETF.RFC.5545.Error` (enum)
- `IETF.RFC.5545.Event` (struct)
- `IETF.RFC.5545.Moment` (enum)
- `IETF.RFC.5545.Moment.Zone` (struct)
- `IETF.RFC.5545.Object` (struct)
- `IETF.RFC.5545.Parameter` (struct)
- `IETF.RFC.5545.Property` (struct)
- `IETF.RFC.5545.Stream` (struct)
