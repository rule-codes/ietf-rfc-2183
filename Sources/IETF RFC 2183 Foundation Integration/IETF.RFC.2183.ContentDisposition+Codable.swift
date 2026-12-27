public import IETF_RFC_2183

extension IETF.RFC.`2183`.ContentDisposition: Encodable, Decodable {

    private struct Coded: Encodable, Decodable {
        let type: IETF.RFC.`2183`.DispositionType
        let parameters: IETF.RFC.`2183`.Parameters?
    }

    public init(from decoder: any Decoder) throws {
        let coded = try Coded(from: decoder)
        self.init(type: coded.type, parameters: coded.parameters ?? IETF.RFC.`2183`.Parameters())
    }

    public func encode(to encoder: any Encoder) throws {
        try Coded(type: type, parameters: parameters).encode(to: encoder)
    }
}
