public import IETF_RFC_2183
import IETF_RFC_5322
import IETF_RFC_5322_Foundation_Integration

extension IETF.RFC.`2183`.Parameters: Encodable, Decodable {

    fileprivate struct Coded: Encodable, Decodable {
        let filename: IETF.RFC.`2183`.Filename?
        let creationDate: IETF.RFC.`5322`.DateTime?
        let modificationDate: IETF.RFC.`5322`.DateTime?
        let readDate: IETF.RFC.`5322`.DateTime?
        let size: IETF.RFC.`2183`.Size?
        let name: IETF.RFC.`2183`.ParameterValue?
        let extensionParameters: [String: String]?
    }

    public init(from decoder: any Decoder) throws {
        let coded = try Coded(from: decoder)

        var extensionParameters: [IETF.RFC.`2183`.ParameterName: IETF.RFC.`2183`.ParameterValue] = [:]
        for (key, value) in coded.extensionParameters ?? [:] {
            extensionParameters[try IETF.RFC.`2183`.ParameterName(key)] = try IETF.RFC.`2183`.ParameterValue(value)
        }

        self.init(
            filename: coded.filename,
            creationDate: coded.creationDate,
            modificationDate: coded.modificationDate,
            readDate: coded.readDate,
            size: coded.size,
            name: coded.name,
            extensionParameters: extensionParameters
        )
    }

    public func encode(to encoder: any Encoder) throws {
        var raw: [String: String] = [:]
        for (key, value) in extensionParameters {
            raw[key.description] = value.value
        }
        try Coded(
            filename: filename,
            creationDate: creationDate,
            modificationDate: modificationDate,
            readDate: readDate,
            size: size,
            name: name,
            extensionParameters: raw.isEmpty ? nil : raw
        ).encode(to: encoder)
    }
}

extension IETF.RFC.`2183`.Parameters.Coded {
    fileprivate enum CodingKeys: String, CodingKey {
        case filename
        case creationDate = "creation-date"
        case modificationDate = "modification-date"
        case readDate = "read-date"
        case size
        case name
        case extensionParameters = "extension-parameters"
    }
}
