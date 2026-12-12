extension IETF.RFC.`9116`.File: CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(256)
        func write(_ name: Name, _ value: some CustomStringConvertible) {
            text += name.rawValue
            text += ": "
            text += value.description
            text += "\n"
        }
        for address in contact { write(.contact, address) }
        write(.expires, expires)
        for address in encryption { write(.encryption, address) }
        for address in acknowledgments { write(.acknowledgments, address) }
        if !languages.isEmpty {
            text += Name.languages.rawValue
            text += ": "
            for (index, language) in languages.enumerated() {
                if index > 0 { text += ", " }
                text += language.description
            }
            text += "\n"
        }
        for address in canonical { write(.canonical, address) }
        for address in policy { write(.policy, address) }
        for address in hiring { write(.hiring, address) }
        for field in extensions {
            text += field.name
            text += ": "
            text += field.value
            text += "\n"
        }
        return text
    }
}
