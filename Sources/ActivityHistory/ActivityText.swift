import Foundation

/// Formatting for short, untrusted fields in a human-readable history.
/// These helpers remove control and format scalars. Redact secrets before calling them.
public enum ActivityText {
    /// Keep the first nonblank line. Never include a following line of response data.
    public static func firstLine(_ input: String, maxCharacters: Int, maxBytes: Int) -> String? {
        guard maxCharacters > 0, maxBytes > 0 else { return nil }
        var text = ""
        for scalar in input.unicodeScalars {
            if scalar == "\n" || scalar == "\u{2028}" || scalar == "\u{2029}" {
                if !text.isEmpty {
                    break
                }
                continue
            }
            guard isVisible(scalar) else { continue }
            if text.isEmpty, CharacterSet.whitespaces.contains(scalar) {
                continue
            }
            guard scalar.utf8.count <= maxBytes - text.utf8.count else { break }
            text.unicodeScalars.append(scalar)
        }
        let result = String(text.prefix(maxCharacters)).trimmingCharacters(in: .whitespaces)
        return result.isEmpty ? nil : result
    }

    /// Collapse whitespace across lines and mark truncation with an ellipsis when it fits.
    /// The character limit applies to input, the byte limit includes the marker.
    public static func summary(_ input: String, maxCharacters: Int, maxBytes: Int) -> String {
        guard maxCharacters > 0, maxBytes > 0 else { return "" }
        var prefix = ""
        for scalar in input.unicodeScalars {
            guard scalar.utf8.count <= maxBytes - prefix.utf8.count else { break }
            prefix.unicodeScalars.append(scalar)
        }
        let truncated = prefix.utf8.count < input.utf8.count || prefix.count > maxCharacters
        let words = String(prefix.prefix(maxCharacters)).unicodeScalars.map { scalar in
            CharacterSet.whitespacesAndNewlines.contains(scalar) ? Unicode.Scalar(" ") : scalar
        }.filter(isVisible)
        var result = String(String.UnicodeScalarView(words)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        if truncated, maxBytes >= 3 {
            while result.utf8.count > maxBytes - 3 {
                result.removeLast()
            }
            result += "…"
        }
        return result
    }

    private static func isVisible(_ scalar: Unicode.Scalar) -> Bool {
        !CharacterSet.controlCharacters.contains(scalar) && scalar.properties.generalCategory != .format
    }
}
