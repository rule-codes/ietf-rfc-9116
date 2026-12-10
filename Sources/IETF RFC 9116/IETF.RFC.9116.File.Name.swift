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

        init?(_ text: some StringProtocol) {
            let lowered = text.lowercased()
            for name in Self.allCases where name.rawValue.lowercased() == lowered {
                self = name
                return
            }
            return nil
        }
    }
}
