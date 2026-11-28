import Foundation

/// Version nach dem Muster `major.minor.patch`.
///
/// Bewusst eigener Typ statt String-Vergleich: "1.10.0" ist grösser als "1.9.0",
/// als Zeichenkette verglichen wäre es kleiner.
public struct SemanticVersion: Comparable, Equatable, Sendable, CustomStringConvertible {
    public let major: Int
    public let minor: Int
    public let patch: Int

    public init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    /// Nimmt `1.2.3` und `v1.2.3`, ebenso verkürzte Formen wie `1.2` oder `2`.
    public init?(_ string: String) {
        var text = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("v") || text.hasPrefix("V") {
            text.removeFirst()
        }
        // Ein Tag, der mit einem Trennzeichen beginnt, ist keine Version. Ohne diese
        // Prüfung würde "-1.0.0" beim Abschneiden der Vorabversion zu "1.0.0".
        guard !text.isEmpty, !text.hasPrefix("-"), !text.hasPrefix("+") else { return nil }

        // Vorabversionen und Build-Angaben abschneiden: 1.2.0-beta.1+build5
        let core = text.split(separator: "-", maxSplits: 1).first.map(String.init) ?? text
        let head = core.split(separator: "+", maxSplits: 1).first.map(String.init) ?? core

        let parts = head.split(separator: ".", omittingEmptySubsequences: false)
        guard !parts.isEmpty, parts.count <= 3 else { return nil }

        var numbers: [Int] = []
        for part in parts {
            guard let value = Int(part), value >= 0 else { return nil }
            numbers.append(value)
        }
        while numbers.count < 3 { numbers.append(0) }

        self.major = numbers[0]
        self.minor = numbers[1]
        self.patch = numbers[2]
    }

    public var description: String { "\(major).\(minor).\(patch)" }

    public static func < (lhs: SemanticVersion, rhs: SemanticVersion) -> Bool {
        (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
    }
}
