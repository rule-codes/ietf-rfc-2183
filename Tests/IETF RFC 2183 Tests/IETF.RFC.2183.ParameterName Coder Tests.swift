#if Coder
    import IETF_RFC_2183
    import Byte
    import Coder
    import Cursor
    import Testing

    @Suite
    struct `IETF.RFC.2183.ParameterName Tests` {

        @Test
        func `an empty name is refused`() {
            #expect(throws: IETF.RFC.`2183`.ParameterName.Error.empty) {
                try IETF.RFC.`2183`.ParameterName("")
            }
        }

        @Test
        func `names that differ only in case are one member of a set`() throws {
            let names: Swift.Set<IETF.RFC.`2183`.ParameterName> = [.filename, try IETF.RFC.`2183`.ParameterName("FileName")]

            #expect(names.count == 1)
        }
    }

    extension `IETF.RFC.2183.ParameterName Tests` {
        @Suite
        struct Coder {

            @Test
            func `the coder stops before the equals sign`() throws {
                var input = [Byte](utf8: "filename=\"a.txt\"")[...]

                #expect(try IETF.RFC.`2183`.ParameterName.coder.parse(&input) == .filename)
                #expect(input == [Byte](utf8: "=\"a.txt\"")[...])
            }

            @Test
            func `a parameter name compares without regard to case`() throws {
                var input = [Byte](utf8: "Creation-Date=")[...]

                let name = try IETF.RFC.`2183`.ParameterName.coder.parse(&input)

                #expect(name == .creationDate)
                #expect(name.rawValue == "Creation-Date")
            }

            @Test
            func `a missing name restores the cursor`() {
                var input = [Byte](utf8: "=value")[...]

                #expect(throws: IETF.RFC.`2183`.ParameterName.Error.empty) {
                    try IETF.RFC.`2183`.ParameterName.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "=value")[...])
            }

            @Test
            func `a parameter name round-trips through its encoded form`() throws {
                let name = try IETF.RFC.`2183`.ParameterName("x-token")

                var bytes: [Byte] = []
                try IETF.RFC.`2183`.ParameterName.coder.serialize(name, into: &bytes)
                var encoded = bytes[...]

                #expect(encoded == [Byte](utf8: "x-token")[...])
                #expect(try IETF.RFC.`2183`.ParameterName.coder.parse(&encoded) == name)
                #expect(encoded.isEmpty)
            }
        }
    }
#endif
