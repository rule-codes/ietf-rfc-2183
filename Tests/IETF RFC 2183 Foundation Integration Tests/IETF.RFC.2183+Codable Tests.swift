import Foundation
import IETF_RFC_2183
import IETF_RFC_2183_Foundation_Integration
import IETF_RFC_5322
import IETF_RFC_5322_Foundation_Integration
import Testing

@Suite
struct `IETF.RFC.2183+Codable Tests` {

    @Test
    func `a disposition type codes as its text form`() throws {
        let type = IETF.RFC.`2183`.DispositionType.attachment

        let encoded = try JSONEncoder().encode(type)

        #expect(String(decoding: encoded, as: UTF8.self) == #""attachment""#)
        #expect(try JSONDecoder().decode(IETF.RFC.`2183`.DispositionType.self, from: encoded) == type)
    }

    @Test
    func `a size codes as its octet count`() throws {
        let size = IETF.RFC.`2183`.Size(bytes: 1024)

        let encoded = try JSONEncoder().encode(size)

        #expect(String(decoding: encoded, as: UTF8.self) == "1024")
        #expect(try JSONDecoder().decode(IETF.RFC.`2183`.Size.self, from: encoded) == size)
    }

    @Test
    func `a negative size is refused`() {
        #expect(throws: IETF.RFC.`2183`.Size.Error.negative(-1)) {
            try JSONDecoder().decode(IETF.RFC.`2183`.Size.self, from: Data("-1".utf8))
        }
    }

    @Test
    func `a content disposition round-trips through JSON`() throws {
        let disposition = IETF.RFC.`2183`.ContentDisposition(
            type: .attachment,
            parameters: .init(
                filename: try IETF.RFC.`2183`.Filename("report.pdf"),
                creationDate: try IETF.RFC.`5322`.DateTime("Mon, 1 Jan 2024 12:00:00 +0000"),
                size: IETF.RFC.`2183`.Size(bytes: 1024),
                name: try IETF.RFC.`2183`.ParameterValue("document"),
                extensionParameters: [try IETF.RFC.`2183`.ParameterName("x-token"): try IETF.RFC.`2183`.ParameterValue("abc")]
            )
        )

        let encoded = try JSONEncoder().encode(disposition)

        #expect(
            try JSONDecoder().decode(IETF.RFC.`2183`.ContentDisposition.self, from: encoded)
                == disposition
        )
    }

    @Test
    func `a disposition type that is not a token fails to decode`() {
        #expect(throws: IETF.RFC.`2183`.DispositionType.Error.self) {
            try JSONDecoder().decode(IETF.RFC.`2183`.DispositionType.self, from: Data(#""in line""#.utf8))
        }
    }

    @Test
    func `an invalid filename fails to decode`() {
        #expect(throws: IETF.RFC.`2183`.Filename.Error.self) {
            try JSONDecoder().decode(IETF.RFC.`2183`.Filename.self, from: Data(#""../x""#.utf8))
        }
    }

    @Test
    func `RFC 2183 §2 and RFC 2045 §5.1: a parameter value carrying CR LF fails to decode`() {
        #expect(throws: IETF.RFC.`2183`.ParameterValue.Error.self) {
            try JSONDecoder().decode(IETF.RFC.`2183`.ParameterValue.self, from: Data(#""a\r\nb""#.utf8))
        }
    }

    @Test
    func `a parameter name codes as its text`() throws {
        let name = try IETF.RFC.`2183`.ParameterName("x-token")

        let encoded = try JSONEncoder().encode(name)

        #expect(String(decoding: encoded, as: UTF8.self) == #""x-token""#)
        #expect(try JSONDecoder().decode(IETF.RFC.`2183`.ParameterName.self, from: encoded) == name)
    }

    @Test
    func `a content disposition without parameters decodes with none`() throws {
        let decoded = try JSONDecoder().decode(IETF.RFC.`2183`.ContentDisposition.self, from: Data(#"{"type":"inline"}"#.utf8))

        #expect(decoded == .inline())
    }

    @Test
    func `parameters without extensions decode with none`() throws {
        let decoded = try JSONDecoder().decode(IETF.RFC.`2183`.Parameters.self, from: Data("{}".utf8))

        #expect(decoded == IETF.RFC.`2183`.Parameters())
    }
}
