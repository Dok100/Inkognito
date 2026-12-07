// Ausführung: swiftc -parse-as-library Inkognito/OllamaDetectionSupport.swift scripts/test_ollama_spans.swift -o /tmp/inkognito-ollama-tests && /tmp/inkognito-ollama-tests
import Foundation

enum DetectionSource { case ollama }
struct DetectedSpan {
    let category: String
    let text: String
    let start: Int
    let end: Int
    let confidence: Float
    let source: DetectionSource
}
enum HMDError: LocalizedError {
    case message(String)
    var errorDescription: String? { if case let .message(value) = self { return value }; return nil }
}

@main struct OllamaSpanTests {
    static func main() {
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Vorname: Jona") == "Jona")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("E-MaiI: timo.berg@example.org") == "timo.berg@example.org")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Nora Falk") == "Nora Falk")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Zahlbar bis: 31.12.2026") == "31.12.2026")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Ort: 73462 Westheim") == "73462 Westheim")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Straße: Tulpenweg 7") == "Tulpenweg 7")
        precondition(OllamaDetectionSupport.valueWithoutFieldLabel("Strasse: Tulpenweg 7") == "Tulpenweg 7")
        precondition(OllamaDetectionSupport.isWeekdayRange("montags bis freitags"))
        precondition(!OllamaDetectionSupport.isWeekdayRange("14. März"))

        let text = "Äpfel: Jona\nVorname: Jona\nVersicherungsnr.: VS 713 509 28"
        let names = OllamaDetectionSupport.spans(for: "Jona", category: "private_person", in: text)
        precondition(names.count == 2)
        for span in names {
            let start = text.index(text.startIndex, offsetBy: span.start)
            let end = text.index(text.startIndex, offsetBy: span.end)
            precondition(String(text[start..<end]) == "Jona")
        }
        let number = OllamaDetectionSupport.spans(for: "VS 713 509 28", category: "private_date", in: text)
        precondition(number.count == 1 && number[0].category == "account_number")
        let addressText = "Straße: Tulpenweg 7"
        let address = OllamaDetectionSupport.valueWithoutFieldLabel(addressText)
        let addressSpans = OllamaDetectionSupport.spans(for: address, category: "private_address", in: addressText)
        precondition(addressSpans.count == 1 && addressSpans[0].start == "Straße: ".count && addressSpans[0].end == addressText.count)
        let multiline = "Birkenstrasse 5\nOrt: 73462 Westheim"
        let values = OllamaDetectionSupport.valuesWithoutAddressLabels(multiline, category: "private_address")
        precondition(values == ["Birkenstrasse 5", "73462 Westheim"])
        let ranges = values.flatMap { OllamaDetectionSupport.spans(for: $0, category: "private_address", in: multiline) }
        precondition(ranges.count == 2 && ranges[1].start == "Birkenstrasse 5\nOrt: ".count && ranges[1].end == multiline.count)
        precondition(OllamaDetectionSupport.valuesWithoutAddressLabels("Birkenstrasse 5\n73462 Westheim", category: "private_address") == ["Birkenstrasse 5\n73462 Westheim"])
        print("Ollama-Textbereiche und Feldregeln: OK")
    }
}
