import Foundation

enum DetectionSource: String { case model, pattern, mixed, ollama }
struct DetectedSpan { let id = UUID(); let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: DetectionSource }

@main struct NameSanitizationTests {
    static func main() {
        for value in ["Lea", "Bergmann"] {
            let input = DetectedSpan(category: "private_person", text: value, start: 5, end: 5 + value.count, confidence: 0.98, source: .pattern)
            let output = PIIDetectorSpanSanitizationSupport.sanitizeSpans([input])
            precondition(output.count == 1 && output[0].text == value && output[0].start == input.start && output[0].end == input.end)
        }
        print("Namensfelder: Werte überstehen die Trefferbereinigung")
    }
}
