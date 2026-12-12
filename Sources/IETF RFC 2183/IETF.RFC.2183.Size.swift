import ASCII
public import Byte

extension IETF.RFC.`2183` {

    public struct Size: Hashable, Sendable, Comparable {

        public let bytes: Int

        init(__unchecked bytes: Int) {
            self.bytes = bytes
        }

        public init(bytes: Cardinal) {
            let count = Int(bitPattern: bytes)
            precondition(count >= 0, "a size above Int.max octets")
            self.init(__unchecked: count)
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
        try self.init(digits: string.utf8.lazy.map(Byte.init(bitPattern:)))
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

    init<Bytes: Swift::Collection>(digits bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.invalidFormat("")
        }
        var value = 0
        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
            }
            guard code.isDigit else {
                throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
            }
            let (shifted, high) = value.multipliedReportingOverflow(by: 10)
            let (sum, carry) = shifted.addingReportingOverflow(Int(byte.underlying &- 0x30))
            guard !high, !carry else {
                throw Error.invalidFormat(String(decoding: bytes, as: UTF8.self))
            }
            value = sum
        }
        self.init(__unchecked: value)
    }
}
