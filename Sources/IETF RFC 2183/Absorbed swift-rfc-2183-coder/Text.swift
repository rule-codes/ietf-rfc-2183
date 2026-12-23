#if Coder
    import IETF_RFC_5322

    enum Text {
    }

    extension Text {
        static func isExtended(_ name: IETF.RFC.`2183`.ParameterName, _ value: IETF.RFC.`2183`.ParameterValue) -> Bool {
            name.description.hasSuffix("*")
                && !value.value.isEmpty
                && value.value.utf8.allSatisfy { $0 > 0x20 && $0 < 0x7F && !"()<>@,;:\\\"/[]?=".utf8.contains($0) }
        }

        static func quoted(_ value: String, to write: (Substring) -> Void) {
            write("\"")
            let bytes = value.utf8
            var start = bytes.startIndex
            for index in bytes.indices
            where bytes[index] == UInt8(ascii: "\"") || bytes[index] == UInt8(ascii: "\\") {
                write(value[start..<index])
                write("\\")
                start = index
            }
            write(value[start...])
            write("\"")
        }

        static func render(_ disposition: IETF.RFC.`2183`.ContentDisposition) -> String {
            var result = ""
            render(disposition) { result.append(contentsOf: $0) }
            return result
        }

        static func render(
            _ disposition: IETF.RFC.`2183`.ContentDisposition,
            to write: (Substring) -> Void
        ) {
            write(Substring(disposition.type.description))
            render(disposition.parameters, to: write)
        }

        static func render(_ parameters: IETF.RFC.`2183`.Parameters, to write: (Substring) -> Void) {
            if let filename = parameters.filename {
                write("; filename=")
                quoted(filename.value, to: write)
            }
            if let creationDate = parameters.creationDate {
                write("; creation-date=")
                quoted(creationDate.description, to: write)
            }
            if let modificationDate = parameters.modificationDate {
                write("; modification-date=")
                quoted(modificationDate.description, to: write)
            }
            if let readDate = parameters.readDate {
                write("; read-date=")
                quoted(readDate.description, to: write)
            }
            if let size = parameters.size {
                write("; size=")
                write(Substring(String(size.bytes)))
            }
            if let name = parameters.name {
                write("; name=")
                quoted(name.value, to: write)
            }
            for (key, value) in parameters.extensionParameters.sorted(by: {
                $0.key.description < $1.key.description
            }) {
                write("; ")
                write(Substring(key.description))
                write("=")
                if isExtended(key, value) {
                    write(Substring(value.value))
                } else {
                    quoted(value.value, to: write)
                }
            }
        }
    }
#endif
