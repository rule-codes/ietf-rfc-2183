import ASCII
public import Byte

extension IETF.RFC.`2183` {

    public struct Size: Hashable, Sendable, Comparable {

        public let bytes: Int

        init(__unchecked bytes: Int) {
            self.bytes = bytes
        }

        /// A size of `bytes` octets. A count above `Int.max` stops the program.
        public init(bytes: Cardinal) {
            let count = Int(bitPattern: bytes)
            precondition(count >= 0, "a size above Int.max octets")
            self.init(__unchecked: count)
        }
    }
}

extension IETF.RFC.`2183`.Size {

    /// Generic, so that an integer literal selects `init(bytes: Cardinal)`.
    @available(*, deprecated, message: "rewrite: .init(bytes: Cardinal(UInt($0)))")
    @_disfavoredOverload
    public init(bytes: some BinaryInteger) throws(Error) {
        let bytes = Int(clamping: bytes)
        guard bytes >= 0 else {
            throw Error.negative(bytes)
        }
        self.init(__unchecked: bytes)
    }
}

extension IETF.RFC.`2183`.Size {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.bytes < rhs.bytes
    }
}

extension IETF.RFC.`2183`.Size {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let string = String(decoding: bytes, as: UTF8.self)
        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidFormat(string)
            }
            guard code.isDigit else {
                throw Error.invalidFormat(string)
            }
        }
        guard let value = Int(string) else {
            throw Error.invalidFormat(string)
        }
        self.init(__unchecked: value)
    }
}
