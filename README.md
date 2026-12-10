# ietf-rfc-9116

Use this package when you publish or read a `security.txt` file, which tells security researchers where to report a vulnerability. Start from `IETF.RFC.`9116`.File`: read one from text with `IETF.RFC.`9116`.File(_:)`, or make one from values and write it with `description`. Serve it at `IETF.RFC.`9116`.path`. This package does not make or check an OpenPGP signature.

## Laws

- A file has at least one `Contact` and exactly one `Expires`. `Preferred-Languages` appears at most once. Every other field of the specification may repeat.
- A field name is read without regard to case and written as the specification spells it.
- `Contact`, `Encryption`, `Acknowledgments`, `Canonical`, `Policy` and `Hiring` hold a URI with a scheme. A URI with the scheme `http` is refused, because a web address must use `https`.
- `Expires` is a date and time of RFC 3339. `Preferred-Languages` is a list of language tags of RFC 5646, separated by commas.
- A field the specification does not name is kept in `extensions`, in the order read, and written after the others.
- Comment lines and blank lines are skipped. A line ends with LF or CRLF. A file is written with LF.
- The cleartext of a signed file is read: the armor header and the signature are skipped and dash escapes are undone. A signed message without its signature block is refused.
- A refused file gives the rule it breaks and, where there is one, the line, counted from 1.
- A written file reads back as the same file.
