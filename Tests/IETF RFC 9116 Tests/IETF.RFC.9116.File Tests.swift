import IETF_RFC_9116
import Testing

@Suite struct `IETF.RFC.9116.File Tests` {
    static let example = """
        # Our security address
        Contact: mailto:security@example.com

        # Our OpenPGP key
        Encryption: https://example.com/pgp-key.txt
        Acknowledgments: https://example.com/hall-of-fame.html
        Preferred-Languages: en, es, fr
        Canonical: https://example.com/.well-known/security.txt
        Policy: https://example.com/security-policy.html
        Hiring: https://example.com/jobs.html
        Expires: 2031-12-31T18:37:07Z
        CSAF: https://example.com/.well-known/csaf/provider-metadata.json
        """

    @Test func `a file is read field by field, and comments and blank lines are skipped`() throws {
        let file = try IETF.RFC.`9116`.File(Self.example)
        #expect(file.contact.map(\.description) == ["mailto:security@example.com"])
        #expect(file.expires.description == "2031-12-31T18:37:07Z")
        #expect(file.encryption.map(\.description) == ["https://example.com/pgp-key.txt"])
        #expect(file.acknowledgments.count == 1)
        #expect(file.languages.map(\.description) == ["en", "es", "fr"])
        #expect(file.canonical.count == 1)
        #expect(file.policy.count == 1)
        #expect(file.hiring.count == 1)
        #expect(file.extensions.map(\.name) == ["CSAF"])
        #expect(IETF.RFC.`9116`.path == "/.well-known/security.txt")
    }

    @Test func `a field name is read without regard to case, and line ends may be CRLF`() throws {
        let file = try IETF.RFC.`9116`.File("CONTACT: tel:+1-201-555-0123\r\nexpires: 2031-12-31T18:37:07Z\r\n")
        #expect(file.contact.map(\.description) == ["tel:+1-201-555-0123"])
    }

    @Test func `a written file reads back as the same file`() throws {
        let written = try IETF.RFC.`9116`.File(Self.example).description
        #expect(written.hasPrefix("Contact: mailto:security@example.com\nExpires: 2031-12-31T18:37:07Z\n"))
        #expect(written.contains("Preferred-Languages: en, es, fr\n"))
        #expect(try IETF.RFC.`9116`.File(written).description == written)
    }

    @Test func `the cleartext of a signed file is read, without its dash escapes`() throws {
        let signed = """
            -----BEGIN PGP SIGNED MESSAGE-----
            Hash: SHA256

            Contact: https://example.com/report
            - Expires: 2031-12-31T18:37:07Z
            -----BEGIN PGP SIGNATURE-----

            invented
            -----END PGP SIGNATURE-----
            """
        let file = try IETF.RFC.`9116`.File(signed)
        #expect(file.contact.map(\.description) == ["https://example.com/report"])
        #expect(file.expires.description == "2031-12-31T18:37:07Z")
        #expect(throws: IETF.RFC.`9116`.File.Error.signature) {
            try IETF.RFC.`9116`.File("-----BEGIN PGP SIGNED MESSAGE-----\n\nContact: https://example.com\n")
        }
    }

    @Test func `every header before the cleartext of a signed file is skipped`() throws {
        let file = try IETF.RFC.`9116`.File(
            """
            -----BEGIN PGP SIGNED MESSAGE-----
            Hash: SHA256
            Hash: SHA512

            Contact: https://example.com/report
            Expires: 2031-12-31T18:37:07Z
            -----BEGIN PGP SIGNATURE-----
            """
        )
        #expect(file.extensions.isEmpty)
        #expect(file.description == "Contact: https://example.com/report\nExpires: 2031-12-31T18:37:07Z\n")
    }

    @Test func `a file is written with one line for each field, in the order of the specification`() throws {
        let written = try IETF.RFC.`9116`.File(Self.example).description
        #expect(
            written == """
                Contact: mailto:security@example.com
                Expires: 2031-12-31T18:37:07Z
                Encryption: https://example.com/pgp-key.txt
                Acknowledgments: https://example.com/hall-of-fame.html
                Preferred-Languages: en, es, fr
                Canonical: https://example.com/.well-known/security.txt
                Policy: https://example.com/security-policy.html
                Hiring: https://example.com/jobs.html
                CSAF: https://example.com/.well-known/csaf/provider-metadata.json

                """
        )
    }

    @Test func `the last line is read with and without a line end, and an empty text has no contact`() throws {
        let text = "Contact: https://example.com/report\nExpires: 2031-12-31T18:37:07Z"
        #expect(try IETF.RFC.`9116`.File(text) == IETF.RFC.`9116`.File(text + "\n"))
        #expect(throws: IETF.RFC.`9116`.File.Error.contactMissing) { try IETF.RFC.`9116`.File("") }
    }

    @Test func `a file that breaks a rule of the specification is refused with the rule and the line`() {
        let expires = "Expires: 2031-12-31T18:37:07Z\n"
        let contact = "Contact: https://example.com/report\n"
        func refused(_ text: String) -> IETF.RFC.`9116`.File.Error? {
            do throws(IETF.RFC.`9116`.File.Error) {
                _ = try IETF.RFC.`9116`.File(text)
                return nil
            } catch {
                return error
            }
        }
        #expect(refused(expires) == .contactMissing)
        #expect(refused(contact) == .expiresMissing)
        #expect(refused(contact + expires + expires) == .expiresRepeated(line: 3))
        #expect(refused(contact + expires + "Preferred-Languages: en\nPreferred-Languages: nl\n") == .languagesRepeated(line: 4))
        #expect(refused(contact + expires + "no colon here\n") == .field(line: 3))
        #expect(refused(contact + expires + "Policy:\n") == .field(line: 3))
        #expect(refused("Contact: security@example.com\n" + expires) == .address(line: 1))
        #expect(refused("Contact: https://example.com/a report\n" + expires) == .address(line: 1))
        #expect(refused("Contact: http://example.com/report\n" + expires) == .insecure(line: 1))
        #expect(refused(contact + "Expires: tomorrow\n") == .date(line: 2))
        #expect(refused(contact + expires + "Preferred-Languages: en,, nl\n") == .language(line: 3))
        #expect(refused(contact + expires + "Preferred-Languages: en, n_l\n") == .language(line: 3))
    }

    @Test func `a file made from values needs a contact and no web address without TLS`() throws {
        let expires = try IETF.RFC.`3339`.DateTime("2031-12-31T18:37:07Z")
        #expect(throws: IETF.RFC.`9116`.File.Error.contactMissing) {
            try IETF.RFC.`9116`.File(contact: [], expires: expires)
        }
        #expect(throws: IETF.RFC.`9116`.File.Error.insecure(line: nil)) {
            try IETF.RFC.`9116`.File(
                contact: [try IETF.RFC.`3986`.URI("mailto:security@example.com")],
                expires: expires,
                policy: [try IETF.RFC.`3986`.URI("http://example.com/policy")]
            )
        }
        #expect(throws: IETF.RFC.`9116`.File.Error.field(line: nil)) {
            try IETF.RFC.`9116`.File.Field(name: "Bad:Name", value: "x")
        }
    }

    @Test func `an unnamed field is kept in the order read and written after the others, with LF line ends`() throws {
        let file = try IETF.RFC.`9116`.File(
            "Zeta: 1\r\nContact: https://example.com/report\r\nAlpha: 2\r\nExpires: 2031-12-31T18:37:07Z\r\n"
        )
        #expect(file.extensions.map(\.name) == ["Zeta", "Alpha"])
        #expect(file.description == "Contact: https://example.com/report\nExpires: 2031-12-31T18:37:07Z\nZeta: 1\nAlpha: 2\n")
    }
}
