public import IETF_RFC_2183

extension IETF.RFC.`2183`.Size: Encodable, Decodable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(Int.self)
        guard value >= 0 else {
            throw Error.negative(value)
        }
        self.init(bytes: Cardinal(UInt(value)))
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(bytes)
    }
}
