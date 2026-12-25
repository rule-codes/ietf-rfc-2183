#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2183`.ContentDisposition: ASCII.Parseable {}

    extension IETF.RFC.`2183`.ContentDisposition: ASCII.Serializable,
        Binary.Serializable
    {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Text.render(value) { Scan.append($0, into: &buffer) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Text.render(value) { Scan.append($0, into: &buffer) }
        }
    }

    extension IETF.RFC.`2183`.ContentDisposition: CustomStringConvertible {

        public var description: String { Text.render(self) }
    }
#endif
