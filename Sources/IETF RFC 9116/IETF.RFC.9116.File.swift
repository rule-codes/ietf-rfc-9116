public import IETF_RFC_3339
public import IETF_RFC_3986
public import IETF_RFC_5646

extension IETF.RFC.`9116` {
    @frozen
    public struct File {
        public var contact: [IETF.RFC.`3986`.URI]
        public var expires: IETF.RFC.`3339`.DateTime
        public var encryption: [IETF.RFC.`3986`.URI]
        public var acknowledgments: [IETF.RFC.`3986`.URI]
        public var languages: [IETF.RFC.`5646`.Tag]
        public var canonical: [IETF.RFC.`3986`.URI]
        public var policy: [IETF.RFC.`3986`.URI]
        public var hiring: [IETF.RFC.`3986`.URI]
        public var extensions: [Field]

        public init(
            contact: [IETF.RFC.`3986`.URI],
            expires: IETF.RFC.`3339`.DateTime,
            encryption: [IETF.RFC.`3986`.URI] = [],
            acknowledgments: [IETF.RFC.`3986`.URI] = [],
            languages: [IETF.RFC.`5646`.Tag] = [],
            canonical: [IETF.RFC.`3986`.URI] = [],
            policy: [IETF.RFC.`3986`.URI] = [],
            hiring: [IETF.RFC.`3986`.URI] = [],
            extensions: [Field] = []
        ) throws(Error) {
            guard !contact.isEmpty else { throw .contactMissing }
            let isInsecure =
                contact.contains(where: Self.isInsecure) || encryption.contains(where: Self.isInsecure)
                || acknowledgments.contains(where: Self.isInsecure) || canonical.contains(where: Self.isInsecure)
                || policy.contains(where: Self.isInsecure) || hiring.contains(where: Self.isInsecure)
            guard !isInsecure else { throw .insecure(line: nil) }
            self.contact = contact
            self.expires = expires
            self.encryption = encryption
            self.acknowledgments = acknowledgments
            self.languages = languages
            self.canonical = canonical
            self.policy = policy
            self.hiring = hiring
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`9116`.File {
    static func isInsecure(_ address: IETF.RFC.`3986`.URI) -> Bool {
        address.scheme?.description == "http"
    }
}

extension IETF.RFC.`9116`.File: Swift.Equatable {}
extension IETF.RFC.`9116`.File: Swift.Hashable {}
