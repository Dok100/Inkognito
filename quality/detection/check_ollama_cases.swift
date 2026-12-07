import Foundation

enum DetectionSource { case ollama }
struct DetectedSpan { let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: DetectionSource }
enum HMDError: LocalizedError {
    case message(String)
    var errorDescription: String? { if case let .message(value) = self { return value }; return nil }
}
struct Case: Decodable { let id: String; let title: String; let text: String; let expected: [String]; let preserve: [String] }

@main struct Check {
    static func positions(_ needle: String, in text: String) -> [Range<Int>] {
        guard !needle.isEmpty else { return [] }
        var result: [Range<Int>] = []
        var start = text.startIndex
        while let range = text.range(of: needle, range: start..<text.endIndex) {
            result.append(text.distance(from: text.startIndex, to: range.lowerBound)..<text.distance(from: text.startIndex, to: range.upperBound))
            start = range.upperBound
        }
        return result
    }

    static func main() async throws {
        let url = URL(fileURLWithPath: "fixtures/realistic/cases.json")
        let cases = try JSONDecoder().decode([Case].self, from: Data(contentsOf: url))
        var failures = 0
        for item in cases {
            print("\n\(item.title)")
            do {
                let spans = try await OllamaDetectionSupport.detect(item.text)
                let expectedRanges = Set(item.expected.flatMap { positions($0, in: item.text) })
                let missing = expectedRanges.filter { range in
                    !range.allSatisfy { index in spans.contains { $0.start <= index && index < $0.end } }
                }.sorted { $0.lowerBound < $1.lowerBound }
                let changed = item.preserve.filter { value in
                    positions(value, in: item.text).contains { range in spans.contains { $0.start < range.upperBound && range.lowerBound < $0.end } }
                }
                let unexpected = spans.filter { span in !expectedRanges.contains { $0.lowerBound < span.end && span.start < $0.upperBound } }
                func sample(_ range: Range<Int>) -> String {
                    let a = item.text.index(item.text.startIndex, offsetBy: range.lowerBound)
                    let b = item.text.index(item.text.startIndex, offsetBy: range.upperBound)
                    return String(item.text[a..<b])
                }
                print("Sollstellen vollständig abgedeckt: \(expectedRanges.count - missing.count)/\(expectedRanges.count)")
                if !missing.isEmpty { print("Unvollständig oder fehlend: \(missing.map(sample).joined(separator: ", "))") }
                if !changed.isEmpty { print("Zu schützende Lesbarkeit betroffen: \(changed.joined(separator: ", "))") }
                if !unexpected.isEmpty { print("Weitere Vorschläge: \(unexpected.map(\.text).joined(separator: ", "))") }
            } catch {
                print("Test nicht abgeschlossen: \(error.localizedDescription)")
                failures += 1
            }
        }
        if failures > 0 { throw HMDError.message("\(failures) Modellaufrufe konnten nicht abgeschlossen werden.") }
    }
}
