#if Coder
    import IETF_RFC_2183
    import ASCII
    import Binary
    import Byte
    import IETF_RFC_5322
    import Testing

    enum `Serialization Equivalence Tests` {}

    extension `Serialization Equivalence Tests` {
        @Suite
        struct `Serialization Equivalence` {

            @Test
            func `a content disposition serializes to the same octets through both verbs`() throws {
                let disposition = IETF.RFC.`2183`.ContentDisposition.attachment(
                    filename: try IETF.RFC.`2183`.Filename("document.pdf")
                )

                var ascii: [ASCII.Code] = []
                IETF.RFC.`2183`.ContentDisposition.serialize(disposition, into: &ascii)

                #expect(
                    ascii.map(\.byte) == [Byte](utf8: #"attachment; filename="document.pdf""#)
                )
                #expect([Byte](disposition) == [Byte](utf8: #"attachment; filename="document.pdf""#))
            }

            @Test
            func `parameters serialize every member in order, extensions sorted by name, through both verbs`() throws {
                let date = try IETF.RFC.`5322`.DateTime("Mon, 1 Jan 2024 12:00:00 +0000")
                let parameters = IETF.RFC.`2183`.Parameters(
                    filename: try IETF.RFC.`2183`.Filename("a.txt"),
                    creationDate: date,
                    modificationDate: date,
                    readDate: date,
                    size: IETF.RFC.`2183`.Size(bytes: 7),
                    name: try IETF.RFC.`2183`.ParameterValue("field"),
                    extensionParameters: [
                        try IETF.RFC.`2183`.ParameterName("x-b"): try IETF.RFC.`2183`.ParameterValue("2"),
                        try IETF.RFC.`2183`.ParameterName("x-a"): try IETF.RFC.`2183`.ParameterValue("1"),
                    ]
                )
                let expected =
                    #"; filename="a.txt"; creation-date="\#(date)"; modification-date="\#(date)"; read-date="\#(date)"; size=7; name="field"; x-a="1"; x-b="2""#

                var ascii: [ASCII.Code] = []
                IETF.RFC.`2183`.Parameters.serialize(parameters, into: &ascii)
                var bytes: [Byte] = []
                IETF.RFC.`2183`.Parameters.serialize(parameters, into: &bytes)

                #expect(ascii.map(\.byte) == [Byte](utf8: expected))
                #expect(bytes == [Byte](utf8: expected))
            }

            @Test
            func `a quoted value escapes its quotation marks and backslashes`() throws {
                let disposition = IETF.RFC.`2183`.ContentDisposition.formData(
                    name: try IETF.RFC.`2183`.ParameterValue(#""a\b""#)
                )
                let expected = #"form-data; name="\"a\\b\"""#

                #expect([Byte](disposition) == [Byte](utf8: expected))
                #expect(disposition.description == expected)
            }

            @Test
            func `the scalar parameters serialize to their raw text`() throws {
                #expect([Byte](IETF.RFC.`2183`.DispositionType.formData) == [Byte](utf8: "form-data"))
                #expect([Byte](try IETF.RFC.`2183`.Filename("photo.jpg")) == [Byte](utf8: "photo.jpg"))
                #expect([Byte](IETF.RFC.`2183`.Size(bytes: 1024)) == [Byte](utf8: "1024"))
                #expect([Byte](IETF.RFC.`2183`.ParameterName.creationDate) == [Byte](utf8: "creation-date"))
            }

            @Test
            func `a Content-Disposition header carries the rendered field body`() throws {
                let header = try IETF.RFC.`2183`.ContentDisposition.inline().header

                #expect(header.name == .contentDisposition)
                #expect(header.value.rawValue == "inline")
            }
        }
    }
#endif
