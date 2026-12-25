#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`2183`.Parameters: ASCII.Serializable,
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
#endif
