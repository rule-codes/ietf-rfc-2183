#if Coder
    import Coder
    import IETF_RFC_2183
    import Testing

    @Suite struct `IETF.RFC.2183.Filename+Coder.Textual Tests` {

        @Test func `a file name is coded as its text`() throws {
            #expect(try IETF.RFC.`2183`.Filename(coded: "report.pdf").coded == "report.pdf")
        }

        @Test func `a text that is no file name is refused with the reason`() throws {
            let text = "../report.pdf"
            let reason = try #require(throws: IETF.RFC.`2183`.Filename.Error.self) { try IETF.RFC.`2183`.Filename(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "RFC 2183 file name", text: text, reason: reason)) { try IETF.RFC.`2183`.Filename(coded: text) }
        }
    }
#endif
