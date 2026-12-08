import Foundation

enum DetectionSource { case pattern }
struct DetectedSpan { let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: DetectionSource }
struct TextAnonymizationResult { let anonymizedText: String; let replacementCount: Int; let placeholders: [String: String] }
struct TextRestorationResult { let restoredText: String; let replacementCount: Int; let unresolvedPlaceholders: [String]; let suspiciousTokens: [String] }

@main struct ClipboardRoundtripTests {
    static func main() {
        for prefix in ["wohne in der ", "lebe in der ", "wohne in dem "] {
            let value = prefix + "Birkenstraße 12"
            let text = "Ich \(value), 74229 Sommerfeld."
            let broad = DetectedSpan(category: "private_address", text: value, start: 4, end: 4 + value.count, confidence: 1, source: .pattern)
            let result = PIIDetectorPlaceholderSupport.placeholderize(text: text, spans: [broad])
            precondition(result.anonymizedText == "Ich \(prefix)[ADRESSE_1], 74229 Sommerfeld.")
            precondition(result.placeholders["[ADRESSE_1]"] == "Birkenstraße 12")
            let rewritten = "Meine Anschrift lautet: [ADRESSE_1]."
            let restored = PIIDetectorPlaceholderSupport.restorePlaceholders(in: rewritten, placeholders: result.placeholders)
            precondition(restored.restoredText == "Meine Anschrift lautet: Birkenstraße 12.")
            precondition(PIIDetectorPlaceholderSupport.restorePlaceholders(in: result.anonymizedText, placeholders: result.placeholders).restoredText == text)
        }
        let original = "In der Au 3"
        let span = DetectedSpan(category: "private_address", text: original, start: 0, end: original.count, confidence: 1, source: .pattern)
        let result = PIIDetectorPlaceholderSupport.placeholderize(text: original, spans: [span])
        precondition(result.placeholders["[ADRESSE_1]"] == original)
        print("Zwischenablage: Satzteile bleiben erhalten, Adressen werden korrekt zurückübersetzt")
    }
}
