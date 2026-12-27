import IETF_RFC_3339
import IETF_RFC_3986
import IETF_RFC_5646

extension IETF.RFC.`9116`.File {
    public init(_ text: some StringProtocol) throws(Error) {
        var contact: [IETF.RFC.`3986`.URI] = []
        var expires: IETF.RFC.`3339`.DateTime?
        var encryption: [IETF.RFC.`3986`.URI] = []
        var acknowledgments: [IETF.RFC.`3986`.URI] = []
        var languages: [IETF.RFC.`5646`.Tag]?
        var canonical: [IETF.RFC.`3986`.URI] = []
        var policy: [IETF.RFC.`3986`.URI] = []
        var hiring: [IETF.RFC.`3986`.URI] = []
        var extensions: [Field] = []

        for (number, line) in try Self.lines(of: text) {
            guard let colon = line.firstIndex(of: ":") else { throw .field(line: number) }
            let name = line[..<colon]
            let value = line[line.index(after: colon)...].drop(while: { $0 == " " || $0 == "\t" })
            guard Field.isName(name), Field.isValue(value) else { throw .field(line: number) }
            switch Name(name) {
            case .contact: contact.append(try Self.address(value, line: number))
            case .encryption: encryption.append(try Self.address(value, line: number))
            case .acknowledgments: acknowledgments.append(try Self.address(value, line: number))
            case .canonical: canonical.append(try Self.address(value, line: number))
            case .policy: policy.append(try Self.address(value, line: number))
            case .hiring: hiring.append(try Self.address(value, line: number))

            case .expires:
                guard expires == nil else { throw .expiresRepeated(line: number) }
                do {
                    expires = try IETF.RFC.`3339`.DateTime(value)
                } catch {
                    throw .date(line: number)
                }

            case .languages:
                guard languages == nil else { throw .languagesRepeated(line: number) }
                languages = try Self.tags(value, line: number)

            case nil:
                extensions.append(try Field(name: String(name), value: String(value)))
            }
        }
        guard !contact.isEmpty else { throw .contactMissing }
        guard let expires else { throw .expiresMissing }
        try self.init(
            contact: contact,
            expires: expires,
            encryption: encryption,
            acknowledgments: acknowledgments,
            languages: languages ?? [],
            canonical: canonical,
            policy: policy,
            hiring: hiring,
            extensions: extensions
        )
    }
}

extension IETF.RFC.`9116`.File {
    static let signed = "-----BEGIN PGP SIGNED MESSAGE-----"
    static let signature = "-----BEGIN PGP SIGNATURE-----"

    static func lines(of text: some StringProtocol) throws(Error) -> [(Int, Substring)] {
        var rest = Substring(String(text))
        var kept: [(Int, Substring)] = []
        kept.reserveCapacity(rest.utf8.reduce(1) { $1 == 0x0A ? $0 &+ 1 : $0 })
        var number = 0
        var isLast = false
        var isSigned = false
        var isHeader = false
        var isClosed = false
        while !isLast {
            var line = rest
            if let end = rest.firstIndex(where: \.isNewline) {
                line = rest[..<end]
                rest = rest[rest.index(after: end)...]
            } else {
                isLast = true
            }
            number += 1
            if number == 1, line == signed {
                isSigned = true
                isHeader = true
                continue
            }
            if isHeader {
                if line.isEmpty { isHeader = false }
                continue
            }
            if isSigned, line == signature {
                isClosed = true
                break
            }
            if isSigned, line.hasPrefix("- ") { line = line.dropFirst(2) }
            if line.isEmpty || line.first == "#" { continue }
            kept.append((number, line))
        }
        guard isSigned == isClosed else { throw .signature }
        return kept
    }

    static func address(_ value: Substring, line: Int) throws(Error) -> IETF.RFC.`3986`.URI {
        let address: IETF.RFC.`3986`.URI
        do {
            address = try IETF.RFC.`3986`.URI(value)
        } catch {
            throw .address(line: line)
        }
        guard address.scheme != nil else { throw .address(line: line) }
        guard !isInsecure(address) else { throw .insecure(line: line) }
        return address
    }

    static func tags(_ value: Substring, line: Int) throws(Error) -> [IETF.RFC.`5646`.Tag] {
        let parts = value.split(separator: ",", omittingEmptySubsequences: false)
        var tags: [IETF.RFC.`5646`.Tag] = []
        tags.reserveCapacity(parts.count)
        for part in parts {
            let trimmed = part.drop(while: { $0 == " " || $0 == "\t" })
            let end = trimmed.lastIndex(where: { $0 != " " && $0 != "\t" })
            guard let end else { throw .language(line: line) }
            do {
                tags.append(try IETF.RFC.`5646`.Tag(trimmed[...end]))
            } catch {
                throw .language(line: line)
            }
        }
        return tags
    }
}
