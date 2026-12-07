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
        let couple = "Bestellt durch: Jonas Weber\nEheleute\nJonas und Nina Weber\nAhornweg 21\n24589 Lindenried"
        let coupleSpans = NativePDFContextAnalyzer.contextualSupplementalSpans(in: couple)
        guard let pair = coupleSpans.first(where: { $0.category == "private_person" && $0.text == "Jonas und Nina Weber" }) else { fatalError("Paarname nicht vollständig erkannt") }
        let pairStart = couple.index(couple.startIndex, offsetBy: pair.start)
        let pairEnd = couple.index(couple.startIndex, offsetBy: pair.end)
        precondition(String(couple[pairStart..<pairEnd]) == pair.text)
        let identifiers = "Rechnung RE-2026-0042\nAuftragsnummer: AB-2026-77881\nZuzahlungsquittung gem. § 61 SGB V Nr. Q15-984\nKreditkarte: XXXX XXXX XXXX 4242"
        let identifierSpans = NativePDFContextAnalyzer.contextualSupplementalSpans(in: identifiers)
        for value in ["RE-2026-0042", "AB-2026-77881", "Q15-984"] {
            guard let found = identifierSpans.first(where: { $0.category == "account_number" && $0.text == value }) else { fatalError("Kennung fehlt: \(value)") }
            let start = identifiers.index(identifiers.startIndex, offsetBy: found.start)
            let end = identifiers.index(identifiers.startIndex, offsetBy: found.end)
            precondition(String(identifiers[start..<end]) == value)
        }
        let negative = NativePDFContextAnalyzer.contextualSupplementalSpans(in: "Eheleute\nJonas und Nina Weber\nWeitere Informationen")
        precondition(!negative.contains(where: { $0.text == "Jonas und Nina Weber" }))
        print("Native PDF-Kontextanalyse: Formularort und Paarname mit Originalposition erkannt")
    }
}
