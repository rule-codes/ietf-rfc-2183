import ASCII
public import Byte

extension IETF.RFC.`2183` {

    public struct Filename: Hashable, Sendable {

        public let rawValue: String

        public init(
            __unchecked: (),
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2183`.Filename {

    public var value: String { rawValue }
}

extension IETF.RFC.`2183`.Filename: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(IETF.RFC.`2183`.Filename.Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2183`.Filename: CustomStringConvertible {

    public var description: String { rawValue }
}

extension IETF.RFC.`2183`.Filename {

    public init(_ string: some StringProtocol) throws(Error) {
        try Self.validate(string.utf8.lazy.map(Byte.init(bitPattern:)))
        try self.init(checking: String(string))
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

    static func validate<Bytes: Swift::Collection>(_ bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard !bytes.isEmpty else {
            throw Error.empty
        }

        for byte in bytes {

            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.notASCII(String(decoding: bytes, as: UTF8.self))
            }
            guard code.isVisible || code == ASCII.Code.space else {
                throw Error.containsControlCharacters(
                    String(decoding: bytes, as: UTF8.self),
                    byte: code
                )
            }
        }
    }

    init(checking value: String) throws(Error) {
        let dot = UInt8(ascii: ".")
        let slash = UInt8(ascii: "/")
        let backslash = UInt8(ascii: "\\")
        let bytes = value.utf8

        guard !zip(bytes, bytes.dropFirst()).contains(where: { $0 == dot && $1 == dot }) else {
            throw Error.containsPathTraversal(value)
        }

        guard !bytes.contains(slash), !bytes.contains(backslash) else {
            throw Error.containsPathSeparator(value)
        }

        guard bytes.first != slash, bytes.first != backslash else {
            throw Error.isAbsolutePath(value)
        }

        self.init(__unchecked: (), rawValue: value)
    }
}
