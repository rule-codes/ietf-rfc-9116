extension IETF.RFC.`9116`.File {
    enum Name: String, CaseIterable {
        case contact = "Contact"
        case expires = "Expires"
        case encryption = "Encryption"
        case acknowledgments = "Acknowledgments"
        case languages = "Preferred-Languages"
        case canonical = "Canonical"
        case policy = "Policy"
        case hiring = "Hiring"
    }
}

extension IETF.RFC.`9116`.File.Name {
    init?(_ text: some StringProtocol) {
        for name in Self.allCases where Self.equalIgnoringCase(name.rawValue.utf8, text.utf8) {
            self = name
            return
        }
        return nil
    }

    static func equalIgnoringCase(_ left: String.UTF8View, _ right: some Swift.Collection<Swift.UInt8>) -> Bool {
        left.elementsEqual(right) { a, b in
            (a >= 0x41 && a <= 0x5A ? a | 0x20 : a) == (b >= 0x41 && b <= 0x5A ? b | 0x20 : b)
        }
    }
}
