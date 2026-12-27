public import IETF_RFC_2183

extension IETF.RFC.`2183`.Size: Encodable, Decodable {

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        do {
            self.init(bytes: Cardinal(try container.decode(UInt.self)))
        } catch {
            throw Error.negative(try container.decode(Int.self))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(UInt(bytes))
    }
}
