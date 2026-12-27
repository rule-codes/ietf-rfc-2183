#if Coder
    import ASCII
    import Byte

    enum Scan {
    }

    extension Scan {
        static func append<Buffer: RangeReplaceableCollection<Byte>>(
            _ string: some StringProtocol,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map(Byte.init(bitPattern:)))
        }

        static func append<Buffer: RangeReplaceableCollection<ASCII.Code>>(
            _ string: some StringProtocol,
            into buffer: inout Buffer
        ) {
            buffer.append(contentsOf: string.utf8.lazy.map { ASCII.Code($0 & 0x7F) })
        }

        static func isTokenCharacter(_ byte: Byte) -> Bool {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                return false
            }
            return code.isVisible && !specials.contains(code)
        }

        static let specials: [ASCII.Code] = [
            .leftParenthesis,
            .rightParenthesis,
            .lessThanSign,
            .greaterThanSign,
            .commercialAt,
            .comma,
            .semicolon,
            .colon,
            .backslash,
            .quotationMark,
            .solidus,
            .leftSquareBracket,
            .rightSquareBracket,
            .questionMark,
            .equalsSign,
        ]
    }
#endif
