extension IETF.RFC.`9116`.File {
    @frozen
    public struct Field: Hashable, Sendable {
        public let name: String
        public let value: String

        public init(name: String, value: String) throws(IETF.RFC.`9116`.File.Error) {
            guard Self.isName(name), Self.isValue(value) else { throw .field(line: nil) }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`9116`.File.Field {
    static func isName(_ text: some StringProtocol) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy { $0 > 0x20 && $0 < 0x7F && $0 != 0x3A }
    }

    static func isValue(_ text: some StringProtocol) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy { $0 >= 0x20 && $0 != 0x7F }
    }
}
