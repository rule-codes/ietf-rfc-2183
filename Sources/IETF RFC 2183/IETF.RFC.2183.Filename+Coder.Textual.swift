#if Coder
    public import Coder

    extension IETF.RFC.`2183`.Filename: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`2183`.Filename.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "RFC 2183 file name", text: text, reason: error)
            }
        }

        public var coded: Swift::String { value }
    }
#endif
