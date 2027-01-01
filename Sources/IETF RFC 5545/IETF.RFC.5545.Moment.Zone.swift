extension IETF.RFC.`5545`.Moment {

    public struct Zone: Sendable, Hashable {

        public var identifier: String

        public init(identifier: String) {
            self.identifier = identifier
        }
    }
}
