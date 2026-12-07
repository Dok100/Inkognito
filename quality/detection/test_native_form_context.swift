import Foundation
import PDFKit

enum DetectionSource { case pattern }
struct DetectedSpan { let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: DetectionSource }
struct OCRContextLineCandidate { let lineIndex: Int; let category: String; let matchedText: String? }
enum OCRContextAnalyzer {
    static func labeledAddressBlockCandidates(in lines: [String], startingAt index: Int, allowDotsInCityTokens: Bool, includeLabelAsAddress: Bool = true) -> [OCRContextLineCandidate] { [] }
}

@main struct NativeFormTest {
    static func main() {
        let doc = PDFDocument(url: URL(fileURLWithPath: "fixtures/realistic/dokumente.pdf"))!
        let text = doc.page(at: 2)!.string!
        let spans = NativePDFContextAnalyzer.contextualSupplementalSpans(in: text)
        for value in ["Lea", "Bergmann"] {
            guard let name = spans.first(where: { $0.category == "private_person" && $0.text == value }) else { fatalError("Namensfeld \(value) nicht erkannt") }
            let start = text.index(text.startIndex, offsetBy: name.start)
            let end = text.index(text.startIndex, offsetBy: name.end)
            precondition(String(text[start..<end]) == value)
        }
        guard let city = spans.first(where: { $0.category == "private_address" && $0.text == "64831 Neustadt" }) else { fatalError("PLZ und Ort nicht erkannt") }
        let start = text.index(text.startIndex, offsetBy: city.start)
        let end = text.index(text.startIndex, offsetBy: city.end)
        precondition(String(text[start..<end]) == city.text)
        precondition(!spans.contains(where: { $0.text == "PLZ und Ort" }))
        print("Native PDF-Kontextanalyse: Formularort mit Originalposition erkannt")
    }
}
