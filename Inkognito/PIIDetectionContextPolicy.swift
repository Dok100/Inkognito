import Foundation

enum PIIDetectionContextPolicy {
    nonisolated static func labeledPersonName(in line: String) -> String? {
        let pattern = #"(?i)^\s*(?:vorname|nachname|familienname)\s*:\s*([\p{L}][\p{L}'’ .\-]{0,79}?)\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..<line.endIndex, in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        let value = String(line[range]).trimmingCharacters(in: .whitespacesAndNewlines)
        let ignored = ["unbekannt", "keine", "keiner", "keine angabe", "nicht angegeben", "entfällt", "entfaellt"]
        return ignored.contains(value.lowercased()) ? nil : value
    }

    nonisolated static func labeledPostalCity(in line: String) -> String? {
        let pattern = #"(?i)^\s*(?:plz|postleitzahl)\s*(?:und|/)\s*ort\s*:\s*(\d{5}\s+[^\n,;]+?)\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..<line.endIndex, in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[range])
    }

    nonisolated static func isNonPersonalDateField(in text: String, start: Int, end: Int) -> Bool {
        guard start >= 0, end > start, end <= text.count else { return false }
        let lower = text.index(text.startIndex, offsetBy: start)
        let upper = text.index(text.startIndex, offsetBy: end)
        let prefix = text[..<lower].split(separator: "\n", omittingEmptySubsequences: false).last.map(String.init) ?? ""
        let fieldAndValue = prefix + text[lower..<upper]
        return fieldAndValue.range(of: #"(?i)^\s*(?:zahlbar\s+bis|ausgefüllt\s+am|ausgefuellt\s+am)\s*:"#, options: .regularExpression) != nil
    }
}
