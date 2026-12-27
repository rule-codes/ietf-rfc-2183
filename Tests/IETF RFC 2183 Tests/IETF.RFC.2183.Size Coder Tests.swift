#if Coder
    import IETF_RFC_2183
    import Byte
    import Coder
    import Cursor
    import Testing

    extension `IETF.RFC.2183.Size Tests` {
        @Suite
        struct Coder {

            @Test
            func `a size renders as decimal octets`() throws {
                let size = IETF.RFC.`2183`.Size(bytes: 524_288)

                #expect(size.description == "524288")
                #expect(size.rawValue == "524288")
                var bytes: [Byte] = []
                try IETF.RFC.`2183`.Size.coder.serialize(size, into: &bytes)
                #expect(bytes == [Byte](utf8: "524288"))
            }

            @Test
            func `a size reads back from its raw text`() throws {
                #expect(IETF.RFC.`2183`.Size(rawValue: "1024") == (IETF.RFC.`2183`.Size(bytes: 1024)))
                #expect(IETF.RFC.`2183`.Size(rawValue: "-1") == nil)
                #expect(IETF.RFC.`2183`.Size(rawValue: "many") == nil)
            }

            @Test
            func `the coder stops at the first non-digit`() throws {
                var input = [Byte](utf8: "42; name=\"x\"")[...]

                #expect(try IETF.RFC.`2183`.Size.coder.parse(&input).bytes == 42)
                #expect(input == [Byte](utf8: "; name=\"x\"")[...])
            }

            @Test
            func `a refused size restores the cursor`() {
                let digits = "\(UInt.max)0"
                let field = [Byte](utf8: digits + "; name=x")
                var input = field[...]

                #expect(throws: IETF.RFC.`2183`.Size.Error.invalidFormat(digits)) {
                    try IETF.RFC.`2183`.Size.coder.parse(&input)
                }
                #expect(input == field[...])
            }

            @Test
            func `the coder reads the digits 0 and 9`() throws {
                var input = [Byte](utf8: "9/0:")[...]

                #expect(try IETF.RFC.`2183`.Size.coder.parse(&input).bytes == 9)
                #expect(input == [Byte](utf8: "/0:")[...])
                input = input.dropFirst()
                #expect(try IETF.RFC.`2183`.Size.coder.parse(&input).bytes == 0)
                #expect(input == [Byte](utf8: ":")[...])
            }
        }
    }
#endif
