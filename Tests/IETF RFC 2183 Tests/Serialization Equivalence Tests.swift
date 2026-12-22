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
            func `a quoted value escapes its quotation marks and backslashes`() {
                let disposition = IETF.RFC.`2183`.ContentDisposition.formData(
                    name: .init(__unchecked: (), rawValue: #""a\b""#)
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
