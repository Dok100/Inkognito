import Foundation

enum PIIDetectionContextPolicy {
    nonisolated static func labeledDocumentIdentifier(in line: String) -> String? {
        let pattern = #"(?i)^\s*(?:auftragsnummer|rechnungsnummer|rechnung|rechnungs-nr\.?|belegnummer|buchungsnummer)\s*:?\s+([A-Z0-9][A-Z0-9/-]{3,})\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..<line.endIndex, in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[range])
    }

    nonisolated static func exactSubrange(of value: String, in text: String, start: Int, end: Int) -> (Int, Int)? {
        guard !value.isEmpty, start >= 0, end > start, end <= text.count else { return nil }
        let lower = text.index(text.startIndex, offsetBy: start)
        let upper = text.index(text.startIndex, offsetBy: end)
        let segment = text[lower..<upper]
        guard let match = segment.range(of: value, options: [.caseInsensitive]),
              segment[match.upperBound...].range(of: value, options: [.caseInsensitive]) == nil else { return nil }
        return (text.distance(from: text.startIndex, to: match.lowerBound), text.distance(from: text.startIndex, to: match.upperBound))
    }

    nonisolated static func receiptIdentifier(in line: String) -> String? {
        let pattern = #"(?i)^\s*(?:zuzahlungsquittung|quittung|beleg)\b[^\n]*?\b(?:nr\.?|nummer)\s*:?\s*([A-Z0-9][A-Z0-9/-]{3,})\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..<line.endIndex, in: line)),
              let range = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[range])
    }

    nonisolated static func crossesStructuralLabel(in text: String, start: Int, end: Int) -> Bool {
        guard start >= 0, end > start, end <= text.count else { return false }
        let lower = text.index(text.startIndex, offsetBy: start)
        let upper = text.index(text.startIndex, offsetBy: end)
        return text[lower..<upper].range(of: #"(?i)\n[ \t]*(?:lieferadresse|eheleute|kreditkarte)\s*:?(?:\s|$)"#, options: .regularExpression) != nil
    }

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
