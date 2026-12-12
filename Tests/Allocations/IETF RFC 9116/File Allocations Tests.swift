#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_9116
    import Testing

    extension Allocations {
        // WHY: a literal that is never mutated after it is made.
        nonisolated(unsafe) static let securityText = """
            Contact: mailto:security@example.com
            Encryption: https://example.com/pgp-key.txt
            Preferred-Languages: en, es
            Expires: 2031-12-31T18:37:07Z
            """

        @Test
        func `File.init(_:) reads a file`() {
            Self.record("IETF.RFC.`9116`.File.init(_:)", expected: 47) {
                do {
                    Benchmark.consume(try IETF.RFC.`9116`.File(Self.securityText))
                } catch {}
            }
        }

        @Test
        func `File.init(contact:expires:) checks the addresses`() throws {
            let file = try IETF.RFC.`9116`.File(Self.securityText)
            Self.record(
                "IETF.RFC.`9116`.File.init(contact:expires:encryption:acknowledgments:languages:canonical:policy:hiring:extensions:)",
                expected: 0
            ) {
                do {
                    Benchmark.consume(
                        try IETF.RFC.`9116`.File(
                            contact: file.contact,
                            expires: file.expires,
                            encryption: file.encryption,
                            languages: file.languages
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `File.description writes a file`() throws {
            let file = try IETF.RFC.`9116`.File(Self.securityText)
            Self.record("IETF.RFC.`9116`.File.description", expected: 12) {
                Benchmark.consume(file.description)
            }
        }
    }
#endif
