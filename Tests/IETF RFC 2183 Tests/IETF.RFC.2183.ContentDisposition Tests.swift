import Byte
import IETF_RFC_2183
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.2183.ContentDisposition Tests` {

    @Test
    func `an inline disposition carries no parameters`() {
        let disposition = IETF.RFC.`2183`.ContentDisposition.inline()

        #expect(disposition.type == .inline)
        #expect(disposition.filename == nil)
        #expect(disposition.parameters == IETF.RFC.`2183`.Parameters())
    }

    @Test
    func `the attachment factory agrees with the grammar`() throws {
        #expect(
            try IETF.RFC.`2183`.ContentDisposition(#"attachment; filename="report.pdf"; size=1048576"#)
                == .attachment(
                    filename: try IETF.RFC.`2183`.Filename("report.pdf"),
                    size: IETF.RFC.`2183`.Size(bytes: 1_048_576)
                )
        )
    }

    @Test
    func `the form-data factory agrees with the grammar`() throws {
        #expect(
            try IETF.RFC.`2183`.ContentDisposition(#"form-data; name="avatar"; filename="photo.jpg""#)
                == .formData(
                    name: try IETF.RFC.`2183`.ParameterValue("avatar"),
                    filename: try IETF.RFC.`2183`.Filename("photo.jpg")
                )
        )
    }

    @Test
    func `dates and extension parameters travel on the parameters`() throws {
        let date = try IETF.RFC.`5322`.DateTime("Mon, 1 Jan 2024 12:00:00 +0000")
        let disposition = IETF.RFC.`2183`.ContentDisposition(
            type: .attachment,
            parameters: .init(
                creationDate: date,
                extensionParameters: [try IETF.RFC.`2183`.ParameterName("x-token"): try IETF.RFC.`2183`.ParameterValue("abc")]
            )
        )

        #expect(disposition.creationDate == date)
        #expect(
            disposition.parameters.extensionParameters[
                try IETF.RFC.`2183`.ParameterName("X-Token")
            ]?.value == "abc"
        )
    }
}

extension `IETF.RFC.2183.ContentDisposition Tests` {
    @Suite
    struct `IETF.RFC.2183.ContentDisposition from text` {

        @Test
        func `reads a bare disposition type`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("inline")

            #expect(disposition.type == .inline)
            #expect(disposition.parameters == IETF.RFC.`2183`.Parameters())
        }

        @Test
        func `reads a quoted filename and a size`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(
                #"attachment; filename="report.pdf"; size=1024"#
            )

            #expect(disposition.type == .attachment)
            #expect(disposition.filename?.value == "report.pdf")
            #expect(disposition.size?.bytes == 1024)
        }

        @Test
        func `reads over bytes`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(
                ascii: [Byte](utf8: #"form-data; name="avatar"; filename="photo.jpg""#)
            )

            #expect(disposition.type == .formData)
            #expect(disposition.name?.value == "avatar")
            #expect(disposition.filename?.value == "photo.jpg")
        }

        @Test
        func `folds the case of the type and parameter names`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(#"ATTACHMENT; FILENAME="a.txt""#)

            #expect(disposition.type == .attachment)
            #expect(disposition.filename?.value == "a.txt")
        }

        @Test
        func `a semicolon inside a quoted value does not split the parameter`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(#"attachment; filename="a;b.txt""#)

            #expect(disposition.filename?.value == "a;b.txt")
        }

        @Test
        func `an escaped quote inside a quoted value is unescaped`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(
                #"attachment; filename="file\"with\"quotes.txt""#
            )

            #expect(disposition.filename?.value == #"file"with"quotes.txt"#)
        }

        @Test
        func `reads the RFC 5322 dates`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(
                #"attachment; creation-date="Wed, 12 Feb 1997 16:29:51 -0500""#
            )

            #expect(disposition.creationDate == (try IETF.RFC.`5322`.DateTime("Wed, 12 Feb 1997 16:29:51 -0500")))
        }

        @Test
        func `unknown parameters land in the extension parameters`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("inline; x-token=abc")

            #expect(disposition.parameters.extensionParameters[try IETF.RFC.`2183`.ParameterName("x-token")]?.value == "abc")
        }

        @Test
        func `an unsafe filename is dropped rather than accepted`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(#"attachment; filename="../etc/passwd""#)

            #expect(disposition.filename == nil)
        }

        @Test
        func `RFC 2183 §2 and RFC 2045 §5.1: a name carrying CR or LF is dropped rather than accepted`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("form-data; name=\"a\r\nX-Injected: 1\"")

            #expect(disposition.name == nil)
        }

        @Test
        func `RFC 2183 §2 and RFC 2045 §5.1: an extension value carrying a control byte is dropped rather than accepted`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("inline; x-token=\"a\u{1}b\"; x-other=ok")

            #expect(disposition.parameters.extensionParameters.count == 1)
            #expect(disposition.parameters.extensionParameters[try IETF.RFC.`2183`.ParameterName("x-token")] == nil)
        }

        @Test
        func `reads the modification and read dates`() throws {
            let modified = "Mon, 1 Jan 2024 12:00:00 +0000"
            let read = "Tue, 2 Jan 2024 12:00:00 +0000"
            let disposition = try IETF.RFC.`2183`.ContentDisposition(
                #"attachment; modification-date="\#(modified)"; read-date="\#(read)""#
            )

            #expect(disposition.modificationDate == (try IETF.RFC.`5322`.DateTime(modified)))
            #expect(disposition.readDate == (try IETF.RFC.`5322`.DateTime(read)))
            #expect(disposition.creationDate == nil)
            #expect(disposition.parameters.extensionParameters.isEmpty)
        }

        @Test(arguments: ["creation-date=soon", "modification-date=soon", "read-date=soon", "size=many"])
        func `a date or size that does not read is dropped`(parameter: String) throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("attachment; \(parameter)")

            #expect(disposition == .attachment())
        }

        @Test(arguments: ["x-token", "=abc", " =abc", "x-token=", "x-token= ", ""])
        func `a parameter without a name or a value is skipped`(parameter: String) throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("inline; \(parameter); size=1")

            #expect(disposition.size?.bytes == 1)
            #expect(disposition.parameters.extensionParameters.isEmpty)
        }

        @Test
        func `spaces and tabs around a type, a name and a value are left out`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(" \tinline\t ;\tname \t=\t field ")

            #expect(
                disposition
                    == IETF.RFC.`2183`.ContentDisposition(
                        type: .inline,
                        parameters: .init(name: try IETF.RFC.`2183`.ParameterValue("field"))
                    )
            )
        }

        @Test(arguments: [(#""""#, ""), (#"""#, #"""#), (#"a"b""#, #"a"b""#), (#""a"b"#, #""a"b"#)])
        func `a value loses its quotation marks only as a pair around it`(written: String, read: String) throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("form-data; name=\(written)")

            #expect(disposition.name?.value == read)
        }

        @Test
        func `RFC 822 §3.3: a quoted-pair keeps its second character`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(#"form-data; name="a\\\";b"; size=1"#)

            #expect(disposition.name?.value == #"a\";b"#)
            #expect(disposition.size?.bytes == 1)
        }

        @Test
        func `a backslash outside a quoted string does not escape`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition(#"form-data; name=a\; size=1"#)

            #expect(disposition.name?.value == #"a\"#)
            #expect(disposition.size?.bytes == 1)
        }

        @Test
        func `an empty disposition type is refused`() {
            #expect(throws: IETF.RFC.`2183`.ContentDisposition.Error.emptyDispositionType) {
                try IETF.RFC.`2183`.ContentDisposition(#"; filename="x.txt""#)
            }
        }

        @Test
        func `a disposition type that is not a token is refused`() {
            #expect(throws: IETF.RFC.`2183`.ContentDisposition.Error.invalidFormat(#"in line; filename="x.txt""#)) {
                try IETF.RFC.`2183`.ContentDisposition(#"in line; filename="x.txt""#)
            }
        }

        @Test
        func `a parameter whose name is not a token is skipped`() throws {
            let disposition = try IETF.RFC.`2183`.ContentDisposition("inline; x token=abc; x-token=def")

            #expect(disposition.parameters.extensionParameters.count == 1)
            #expect(disposition.parameters.extensionParameters[try IETF.RFC.`2183`.ParameterName("x-token")]?.value == "def")
        }

        @Test
        func `non-ASCII input is refused`() {
            #expect(throws: IETF.RFC.`2183`.ContentDisposition.Error.invalidFormat("attachment; filename=\"é.txt\"")) {
                try IETF.RFC.`2183`.ContentDisposition("attachment; filename=\"é.txt\"")
            }
        }
    }

    @Test
    func `the dates of a disposition are the dates of its parameters`() throws {
        let modified = try IETF.RFC.`5322`.DateTime("Mon, 1 Jan 2024 12:00:00 +0000")
        let read = try IETF.RFC.`5322`.DateTime("Tue, 2 Jan 2024 12:00:00 +0000")
        let disposition = IETF.RFC.`2183`.ContentDisposition.attachment(modificationDate: modified, readDate: read)

        #expect(disposition.modificationDate == modified)
        #expect(disposition.readDate == read)
    }
}
