extension IETF.RFC.`5545` {

    public struct Stream: Sendable, Hashable {

        public var objects: [Object]

        public init(objects: [Object]) {
            self.objects = objects
        }
    }
}

extension IETF.RFC.`5545`.Stream {

    public init(_ text: some StringProtocol) throws(IETF.RFC.`5545`.Error) {
        let components = try IETF.RFC.`5545`.Component.all(in: text)
        var objects: [IETF.RFC.`5545`.Object] = []
        objects.reserveCapacity(components.count)
        for component in components {
            objects.append(try IETF.RFC.`5545`.Object(component))
        }
        self.init(objects: objects)
    }
}

extension IETF.RFC.`5545`.Stream: CustomStringConvertible {

    public var description: String {
        objects.map(\.description).joined()
    }
}
