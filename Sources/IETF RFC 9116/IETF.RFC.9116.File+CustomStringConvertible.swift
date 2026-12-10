extension IETF.RFC.`9116`.File: CustomStringConvertible {
    public var description: String {
        var lines: [String] = []
        func write(_ name: Name, _ values: [some CustomStringConvertible]) {
            for value in values { lines.append("\(name.rawValue): \(value)") }
        }
        write(.contact, contact)
        write(.expires, [expires])
        write(.encryption, encryption)
        write(.acknowledgments, acknowledgments)
        if !languages.isEmpty {
            lines.append("\(Name.languages.rawValue): " + languages.map(\.description).joined(separator: ", "))
        }
        write(.canonical, canonical)
        write(.policy, policy)
        write(.hiring, hiring)
        for field in extensions { lines.append("\(field.name): \(field.value)") }
        return lines.joined(separator: "\n") + "\n"
    }
}
