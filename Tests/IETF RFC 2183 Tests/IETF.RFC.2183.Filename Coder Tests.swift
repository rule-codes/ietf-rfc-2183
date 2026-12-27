#if Coder
    import IETF_RFC_2183
    import Byte
    import Coder
    import Cursor
    import Testing

    extension `IETF.RFC.2183.Filename Tests` {
        @Suite
        struct Coder {

            @Test
            func `the coder stops at the semicolon and leaves the rest`() throws {
                var input = [Byte](utf8: "report.pdf; size=1024")[...]

                let filename = try IETF.RFC.`2183`.Filename.coder.parse(&input)

                #expect(filename.rawValue == "report.pdf")
                #expect(input == [Byte](utf8: "; size=1024")[...])
            }

            @Test
            func `the coder stops at the line break`() throws {
                var input = [Byte](utf8: "photo.jpg\r\nContent-Type: image/jpeg")[...]

                #expect(try IETF.RFC.`2183`.Filename.coder.parse(&input).rawValue == "photo.jpg")
                #expect(input == [Byte](utf8: "\r\nContent-Type: image/jpeg")[...])
            }

            @Test
            func `an unsafe filename restores the cursor`() {
                var input = [Byte](utf8: "../etc/passwd; size=1")[...]

                #expect(throws: IETF.RFC.`2183`.Filename.Error.containsPathTraversal("../etc/passwd")) {
                    try IETF.RFC.`2183`.Filename.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "../etc/passwd; size=1")[...])
            }

            @Test
            func `an empty filename restores the cursor`() {
                var input = [Byte](utf8: "; size=1")[...]

                #expect(throws: IETF.RFC.`2183`.Filename.Error.empty) {
                    try IETF.RFC.`2183`.Filename.coder.parse(&input)
                }
                #expect(input == [Byte](utf8: "; size=1")[...])
            }

            @Test
            func `a filename round-trips through its encoded form`() throws {
                let filename = try IETF.RFC.`2183`.Filename("my document.pdf")

                var bytes: [Byte] = []
                try IETF.RFC.`2183`.Filename.coder.serialize(filename, into: &bytes)
                var encoded = bytes[...]

                #expect(encoded == [Byte](utf8: "my document.pdf")[...])
                #expect(try IETF.RFC.`2183`.Filename.coder.parse(&encoded) == filename)
                #expect(encoded.isEmpty)
            }

            @Test(arguments: ["\r", "\n", ";"])
            func `CR, LF and a semicolon each end the filename`(ending: String) throws {
                var input = [Byte](utf8: "a.txt" + ending)[...]

                #expect(try IETF.RFC.`2183`.Filename.coder.parse(&input).rawValue == "a.txt")
                #expect(input == [Byte](utf8: ending)[...])
            }
        }
    }
#endif
