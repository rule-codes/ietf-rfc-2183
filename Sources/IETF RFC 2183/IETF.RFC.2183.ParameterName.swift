public import Byte

extension IETF.RFC.`2183` {

    public struct ParameterName: Sendable {

        public let rawValue: String

        public init(
            __unchecked: (),
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`2183`.ParameterName: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: IETF.RFC.`2183`.ParameterName, rhs: IETF.RFC.`2183`.ParameterName) -> Bool {
        lhs.folded == rhs.folded
    }
}

extension IETF.RFC.`2183`.ParameterName {

    var folded: String {
        rawValue.lowercased()
    }
}

extension IETF.RFC.`2183`.ParameterName: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2183`.ParameterName: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`2183`.ParameterName {

    public init(_ string: some StringProtocol) throws(Error) {
        try Self.validate(string.utf8.lazy.map(Byte.init(bitPattern:)))
        self.init(__unchecked: (), rawValue: String(string))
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

        switch IETF.RFC.`2183`.Token.validate(bytes) {
        case .none:
            return

        case .some(.empty):
            throw Error.empty

        case .some(.notASCII):
            throw Error.notASCII(String(decoding: bytes, as: UTF8.self))

        case .some(.invalidCharacter(let code)):
            throw Error.invalidCharacter(String(decoding: bytes, as: UTF8.self), code: code)
        }
    }
}

extension IETF.RFC.`2183`.ParameterName {

    public static let filename: Self = .init(__unchecked: (), rawValue: "filename")

    public static let creationDate: Self = .init(__unchecked: (), rawValue: "creation-date")

    public static let modificationDate: Self = .init(__unchecked: (), rawValue: "modification-date")

    public static let readDate: Self = .init(__unchecked: (), rawValue: "read-date")

    public static let size: Self = .init(__unchecked: (), rawValue: "size")

    public static let name: Self = .init(__unchecked: (), rawValue: "name")
}
