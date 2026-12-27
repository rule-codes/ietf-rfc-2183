#if Coder
    import Byte
    import IETF_RFC_2183
    import Testing

    enum `IETF.RFC.2183.Extended Parameter Tests` {}

    extension `IETF.RFC.2183.Extended Parameter Tests` {

        @Suite
        struct Test {

            @Suite
            struct Unit {}
        }
    }

    extension `IETF.RFC.2183.Extended Parameter Tests`.Test.Unit {

        @Test
        func `an extended value is written unquoted and read back`() throws {
            let name = try IETF.RFC.`2183`.ParameterName("filename*")
            let value = try IETF.RFC.`2183`.ParameterValue("UTF-8''caf%C3%A9.pdf")
            let disposition = IETF.RFC.`2183`.ContentDisposition(
                type: .attachment,
                parameters: .init(extensionParameters: [name: value])
            )

            #expect(disposition.description == "attachment; filename*=UTF-8''caf%C3%A9.pdf")
            #expect(try IETF.RFC.`2183`.ContentDisposition(disposition.description) == disposition)
        }

        @Test
        func `a value that is no token stays quoted`() throws {
            let name = try IETF.RFC.`2183`.ParameterName("x*")
            let value = try IETF.RFC.`2183`.ParameterValue("a; b")
            let disposition = IETF.RFC.`2183`.ContentDisposition(
                type: .attachment,
                parameters: .init(extensionParameters: [name: value])
            )

            #expect(disposition.description == "attachment; x*=\"a; b\"")
        }

        @Test(arguments: [("", #"x*="""#), ("a b", #"x*="a b""#), ("!~", "x*=!~")])
        func `an extended value goes unquoted only where it is a token`(text: String, written: String) throws {
            let name = try IETF.RFC.`2183`.ParameterName("x*")
            let value = try IETF.RFC.`2183`.ParameterValue(text)
            let disposition = IETF.RFC.`2183`.ContentDisposition(
                type: .inline,
                parameters: .init(extensionParameters: [name: value])
            )

            #expect(disposition.description == "inline; \(written)")
        }
    }
#endif
