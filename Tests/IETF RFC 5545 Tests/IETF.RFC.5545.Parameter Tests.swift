import IETF_RFC_5545
import Testing

@Suite
struct `IETF.RFC.5545.Parameter Tests` {

    @Test(arguments: [
        ("George Herman \"Babe\" Ruth", "George Herman ^'Babe^' Ruth"),
        ("Pittsburgh Pirates\n115 Federal St", "Pittsburgh Pirates^n115 Federal St"),
        ("2^10", "2^^10"),
        ("^n", "^^n"),
        ("^", "^^"),
        ("a;\"b\",c:\n", "\"a;^'b^',c:^n\""),
    ])
    func `a value is written encoded and read back as it was`(value: String, encoded: String) throws {
        try Self.expect(value: value, writtenAs: encoded)
    }

    @Test(arguments: ["one\r\ntwo\rthree", "one\ntwo\nthree"])
    func `every line break is written as one and read as a line feed`(value: String) throws {
        let text = Self.stream(values: [value])
        #expect(text.contains("X-P=one^ntwo^nthree:x"))
        #expect(try Self.values(in: text) == ["one\ntwo\nthree"])
    }

    @Test(arguments: [
        ("^x", "^x"),
        ("^N", "^N"),
        ("a^", "a^"),
        ("^^'", "^'"),
        ("^^^'", "^\""),
        ("\"^'a,b^'\"", "\"a,b\""),
    ])
    func `only the three sequences are decoded`(encoded: String, value: String) throws {
        #expect(try Self.values(in: Self.stream(parameter: encoded)) == [value])
    }

    @Test
    func `a long value is folded and read back as it was`() throws {
        let values = [String(repeating: "é\"\n^", count: 60), "b"]
        #expect(try Self.values(in: Self.stream(values: values)) == values)
    }

    private static func expect(value: String, writtenAs encoded: String) throws {
        let text = stream(values: [value])
        #expect(text == stream(parameter: encoded))
        #expect(try values(in: text) == [value])
    }

    private static func stream(parameter: String) -> String {
        "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:a\r\nBEGIN:X-C\r\nX-A;X-P=" + parameter
            + ":x\r\nEND:X-C\r\nEND:VCALENDAR\r\n"
    }

    private static func stream(values: [String]) -> String {
        var object = IETF.RFC.`5545`.Object(producer: "a")
        object.components = [
            IETF.RFC.`5545`.Component(
                name: "X-C",
                properties: [
                    IETF.RFC.`5545`.Property(name: "X-A", parameters: [.init(name: "X-P", values: values)], value: "x")
                ]
            )
        ]
        return IETF.RFC.`5545`.Stream(objects: [object]).description
    }

    private static func values(in text: String) throws -> [String]? {
        let object = try IETF.RFC.`5545`.Object(text)
        return object.components.first?.properties.first?.parameters.first?.values
    }
}
