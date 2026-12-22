#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_2183
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        private static let disposition = IETF.RFC.`2183`.ContentDisposition(type: .attachment)
        private static let form = IETF.RFC.`2183`.ContentDisposition.formData(
            name: .init(__unchecked: (), rawValue: "upload"),
            filename: .init(__unchecked: (), rawValue: "quarterly \"report\" of 2026.txt")
        )
        // SAFETY: the counted suite is serialized; each test body empties the buffer it fills.
        nonisolated(unsafe) private static var bytes: [Byte] = {
            var made: [Byte] = []
            made.reserveCapacity(256)
            return made
        }()
        // SAFETY: the counted suite is serialized; each test body empties the buffer it fills.
        nonisolated(unsafe) private static var codes: [ASCII.Code] = {
            var made: [ASCII.Code] = []
            made.reserveCapacity(256)
            return made
        }()
        private static let field = [Byte](utf8: "attachment; filename=a.txt")
        private static let inline = [Byte](utf8: "inline")
        private static let filename = [Byte](utf8: "a.txt")
        private static let name = [Byte](utf8: "filename")
        private static let value = [Byte](utf8: "a")
        private static let size = [Byte](utf8: "42")

        @Test
        func `ContentDisposition parses a field into segments and parameters`() {
            Self.record("IETF.RFC.`2183`.ContentDisposition.init(ascii:)", expected: 5) {
                do { Benchmark.consume(try IETF.RFC.`2183`.ContentDisposition(ascii: Self.field)) } catch {}
            }
        }

        @Test
        func `ContentDisposition serializes into reserved bytes`() {
            Self.record(
                "IETF.RFC.`2183`.ContentDisposition.serialize(_: IETF.RFC.`2183`.ContentDisposition, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                Self.bytes.removeAll(keepingCapacity: true)
                IETF.RFC.`2183`.ContentDisposition.serialize(Self.disposition, into: &Self.bytes)
                Benchmark.consume(Self.bytes.count)
            }
        }

        @Test
        func `ContentDisposition with parameters serializes into reserved bytes`() {
            Self.record(
                "IETF.RFC.`2183`.ContentDisposition.serialize(_: IETF.RFC.`2183`.ContentDisposition, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                Self.bytes.removeAll(keepingCapacity: true)
                IETF.RFC.`2183`.ContentDisposition.serialize(Self.form, into: &Self.bytes)
                Benchmark.consume(Self.bytes.count)
            }
        }

        @Test
        func `ContentDisposition serializes into reserved ASCII codes`() {
            Self.record(
                "IETF.RFC.`2183`.ContentDisposition.serialize(_: IETF.RFC.`2183`.ContentDisposition, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                Self.codes.removeAll(keepingCapacity: true)
                IETF.RFC.`2183`.ContentDisposition.serialize(Self.disposition, into: &Self.codes)
                Benchmark.consume(Self.codes.count)
            }
        }

        @Test
        func `ContentDisposition with parameters serializes into reserved ASCII codes`() {
            Self.record(
                "IETF.RFC.`2183`.ContentDisposition.serialize(_: IETF.RFC.`2183`.ContentDisposition, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                Self.codes.removeAll(keepingCapacity: true)
                IETF.RFC.`2183`.ContentDisposition.serialize(Self.form, into: &Self.codes)
                Benchmark.consume(Self.codes.count)
            }
        }

        @Test
        func `DispositionType parses a token`() {
            Self.record("IETF.RFC.`2183`.DispositionType.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2183`.DispositionType(ascii: Self.inline)) } catch {}
            }
        }

        @Test
        func `Filename parses a name`() {
            Self.record("IETF.RFC.`2183`.Filename.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2183`.Filename(ascii: Self.filename)) } catch {}
            }
        }

        @Test
        func `ParameterName parses a token`() {
            Self.record("IETF.RFC.`2183`.ParameterName.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2183`.ParameterName(ascii: Self.name)) } catch {}
            }
        }

        @Test
        func `ParameterValue parses a value`() {
            Self.record("IETF.RFC.`2183`.ParameterValue.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2183`.ParameterValue(ascii: Self.value)) } catch {}
            }
        }

        @Test
        func `Size parses digits`() {
            Self.record("IETF.RFC.`2183`.Size.init(ascii:)", expected: 1) {
                do { Benchmark.consume(try IETF.RFC.`2183`.Size(ascii: Self.size)) } catch {}
            }
        }

        @Test
        func `Size parses its raw value`() {
            Self.record("IETF.RFC.`2183`.Size.init(rawValue:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2183`.Size(rawValue: "42"))
            }
        }

        @Test
        func `Header serializes the disposition and parses it as a 5322 value`() {
            Self.record("IETF.RFC.`2183`.ContentDisposition.header", expected: 81) {
                do { Benchmark.consume(try Self.disposition.header) } catch {}
            }
        }
    }
#endif
