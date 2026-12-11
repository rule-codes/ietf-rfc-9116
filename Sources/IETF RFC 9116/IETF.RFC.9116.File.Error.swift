extension IETF.RFC.`9116`.File {
    // UNFROZEN: new parse and validation failures add cases
    public enum Error: Swift.Error, Hashable, Sendable {
        case contactMissing
        case expiresMissing
        case expiresRepeated(line: Int)
        case languagesRepeated(line: Int)
        case field(line: Int?)
        case address(line: Int)
        case insecure(line: Int?)
        case date(line: Int)
        case language(line: Int)
        case signature
    }
}
