public import Byte

extension IETF.RFC.`2183` {

    public struct Size: Hashable, Sendable, Comparable {

        public let bytes: Cardinal

        public init(bytes: Cardinal) {
            self.bytes = bytes
        }
    }
}

extension IETF.RFC.`2183`.Size {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.bytes < rhs.bytes
    }
}

extension IETF.RFC.`2183`.Size {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        guard let bytes = Cardinal(text) else {
            throw Error.invalidFormat(text)
        }
        self.init(bytes: bytes)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(validating: String(decoding: bytes, as: UTF8.self))
    }

    @usableFromInline
    init(validating string: String) throws(Error) {
        try self.init(string)
    }
}
