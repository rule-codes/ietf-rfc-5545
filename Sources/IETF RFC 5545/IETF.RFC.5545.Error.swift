extension IETF.RFC.`5545` {

    public enum Error: Swift::Error, Equatable {

        case malformed(_ line: String)

        case unbalanced(_ line: String)

        case component(_ name: String)

        case missing(_ property: String)

        case repeated(_ property: String)

        case version(_ value: String)

        case invalid(_ property: String, _ value: String)

        case timeZone(_ property: String)
    }
}

extension IETF.RFC.`5545`.Error: Swift.Hashable {}
