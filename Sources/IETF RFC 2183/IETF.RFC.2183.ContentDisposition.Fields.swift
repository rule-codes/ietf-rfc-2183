import IETF_RFC_5322

extension IETF.RFC.`2183`.ContentDisposition {
    enum Fields {
    }
}

extension IETF.RFC.`2183`.ContentDisposition.Fields {
    static func trimmed(_ text: some StringProtocol) -> String {
        var slice = Substring(text)
        while let first = slice.first, first == " " || first == "\t" {
            slice = slice.dropFirst()
        }
        while let last = slice.last, last == " " || last == "\t" {
            slice = slice.dropLast()
        }
        return String(slice)
    }

    static func unquoted(_ value: String) -> String {
        guard value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") else {
            return value
        }
        var result = ""
        var escaped = false
        for character in value.dropFirst().dropLast() {
            if escaped {
                result.append(character)
                escaped = false
                continue
            }
            if character == "\\" {
                escaped = true
                continue
            }
            result.append(character)
        }
        return result
    }

    static func segments(_ text: String) -> (type: String, attributes: [String]) {
        var type: String?
        var attributes: [String] = []
        var current = ""
        var quoting = false
        var escaped = false

        for character in text {
            if escaped {
                current.append(character)
                escaped = false
                continue
            }
            if quoting, character == "\\" {
                current.append(character)
                escaped = true
                continue
            }
            if character == "\"" {
                quoting.toggle()
                current.append(character)
                continue
            }
            if character == ";", !quoting {
                if type == nil {
                    type = current
                } else {
                    attributes.append(current)
                }
                current = ""
                continue
            }
            current.append(character)
        }
        guard let type else { return (current, []) }
        attributes.append(current)
        return (type, attributes)
    }

    static func attributes(_ segments: some Swift.Sequence<String>) -> [String: String] {
        var raw: [String: String] = [:]
        for segment in segments {
            guard let equals = segment.firstIndex(of: "=") else { continue }
            let key = trimmed(segment[..<equals]).lowercased()
            guard !key.isEmpty else { continue }
            let value = trimmed(segment[segment.index(after: equals)...])
            guard !value.isEmpty else { continue }
            raw[key] = unquoted(value)
        }
        return raw
    }

    static func parameters(_ raw: [String: String]) -> IETF.RFC.`2183`.Parameters {
        var parameters = IETF.RFC.`2183`.Parameters()

        if let filename = raw[IETF.RFC.`2183`.ParameterName.filename.description] {
            do throws(IETF.RFC.`2183`.Filename.Error) {
                parameters.filename = try IETF.RFC.`2183`.Filename(filename)
            } catch {}
        }
        if let creationDate = raw[IETF.RFC.`2183`.ParameterName.creationDate.description] {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                parameters.creationDate = try IETF.RFC.`5322`.DateTime(creationDate)
            } catch {}
        }
        if let modificationDate = raw[IETF.RFC.`2183`.ParameterName.modificationDate.description] {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                parameters.modificationDate = try IETF.RFC.`5322`.DateTime(modificationDate)
            } catch {}
        }
        if let readDate = raw[IETF.RFC.`2183`.ParameterName.readDate.description] {
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                parameters.readDate = try IETF.RFC.`5322`.DateTime(readDate)
            } catch {}
        }
        if let size = raw[IETF.RFC.`2183`.ParameterName.size.description] {
            do throws(IETF.RFC.`2183`.Size.Error) {
                parameters.size = try IETF.RFC.`2183`.Size(size)
            } catch {}
        }
        if let name = raw[IETF.RFC.`2183`.ParameterName.name.description] {
            do throws(IETF.RFC.`2183`.ParameterValue.Error) {
                parameters.name = try IETF.RFC.`2183`.ParameterValue(name)
            } catch {}
        }

        for (key, value) in raw {
            guard let name = IETF.RFC.`2183`.ParameterName(rawValue: key) else { continue }
            guard !known.contains(name) else { continue }
            do throws(IETF.RFC.`2183`.ParameterValue.Error) {
                parameters.extensionParameters[name] = try IETF.RFC.`2183`.ParameterValue(value)
            } catch {}
        }

        return parameters
    }

    static let known: Set<IETF.RFC.`2183`.ParameterName> = [
        .filename,
        .creationDate,
        .modificationDate,
        .readDate,
        .size,
        .name,
    ]
}
