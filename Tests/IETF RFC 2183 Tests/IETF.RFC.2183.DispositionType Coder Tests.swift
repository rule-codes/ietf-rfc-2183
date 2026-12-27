#if Coder
    import IETF_RFC_2183
    import Byte
    import Coder
    import Cursor
    import Testing

    extension `IETF.RFC.2183.DispositionType Tests` {
        @Suite
        struct Coder {

            @Test
            func `the coder reads the token before the parameters`() throws {
                var input = [Byte](utf8: "attachment; filename=\"a.txt\"")[...]

                #expect(try IETF.RFC.`2183`.DispositionType.coder.parse(&input) == .attachment)
                #expect(input == [Byte](utf8: "; filename=\"a.txt\"")[...])
            }

            @Test
            func `the coder stops at a space`() throws {
                var input = [Byte](utf8: "inline text")[...]

                #expect(try IETF.RFC.`2183`.DispositionType.coder.parse(&input) == .inline)
                #expect(input == [Byte](utf8: " text")[...])
            }

            @Test
            func `an extension token is accepted as written`() throws {
                var input = [Byte](utf8: "X-Custom\r\n")[...]

                #expect(try IETF.RFC.`2183`.DispositionType.coder.parse(&input).rawValue == "X-Custom")
                #expect(input == [Byte](utf8: "\r\n")[...])
            }

            @Test
            func `a missing token restores the cursor`() {
                var input = [Byte](utf8: "; filename=\"a.txt\"")[...]

                #expect(throws: IETF.RFC.`2183`.DispositionType.Error.empty) {
                    try IETF.RFC.`2183`.DispositionType.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "; filename=\"a.txt\"")[...])
            }

            @Test
            func `a disposition type round-trips through its encoded form`() throws {
                var bytes: [Byte] = []
                try IETF.RFC.`2183`.DispositionType.coder.serialize(IETF.RFC.`2183`.DispositionType.formData, into: &bytes)
                var encoded = bytes[...]

                #expect(encoded == [Byte](utf8: "form-data")[...])
                #expect(try IETF.RFC.`2183`.DispositionType.coder.parse(&encoded) == .formData)
                #expect(encoded.isEmpty)
            }

            @Test
            func `the coder stops at a byte outside US-ASCII`() throws {
                var input = [Byte](utf8: "inlineé")[...]

                #expect(try IETF.RFC.`2183`.DispositionType.coder.parse(&input) == .inline)
                #expect(input == [Byte](utf8: "é")[...])
            }
        }
    }
#endif
