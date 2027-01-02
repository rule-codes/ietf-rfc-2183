#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`2183`.ContentDisposition {
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`2183`.ContentDisposition.Coder {
        public typealias Output = IETF.RFC.`2183`.ContentDisposition

        public typealias Failure = IETF.RFC.`2183`.ContentDisposition.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take { byte in
                let code = byte.bitPattern
                return code != 0x0D && code != 0x0A
            }
            do throws(Failure) {
                return try IETF.RFC.`2183`.ContentDisposition(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            Text.render(output) { Scan.append($0, into: &buffer) }
        }
    }

    extension IETF.RFC.`2183`.ContentDisposition.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`2183`.ContentDisposition.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`2183`.ContentDisposition.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
