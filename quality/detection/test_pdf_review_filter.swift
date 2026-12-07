import Foundation
import PDFKit

enum DetectionSource { case pattern; var label: String { "Test" } }
struct DetectedSpan: Identifiable {
    let id = UUID(); let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: DetectionSource
}
struct ReviewFindingCandidate { let category: String; let snippet: String; let source: DetectionSource; let confidence: Float; let pageIndex: Int?; let rects: [CGRect] }
struct NativePDFPageTextLine { let text: String; let range: NSRange }
enum NativePDFContextAnalyzer {
    static func normalizedComparableText(_ text: String) -> String { text.lowercased() }
    static func pageTextLines(in text: String) -> [NativePDFPageTextLine] { [] }
}
enum OCRNormalizer {
    static func translateRange(start: Int, end: Int, map: [Int], originalCount: Int) -> (Int, Int) { (start + 1, end + 1) }
}
enum PDFPageTextSource {
    case nativeText(String)
    var text: String { if case let .nativeText(text) = self { return text }; return "" }
}

@main struct ReviewFilterTest {
    static func span(_ value: String, category: String, in text: String) -> DetectedSpan {
        let range = text.range(of: value)!
        return DetectedSpan(category: category, text: value, start: text.distance(from: text.startIndex, to: range.lowerBound), end: text.distance(from: text.startIndex, to: range.upperBound), confidence: 1, source: .pattern)
    }
    static func run(page: PDFPage, spans: [DetectedSpan], modelSpans: [DetectedSpan] = []) async -> PDFPageDetectionReviewResult {
        let text = page.string!
        return await PDFDetectionReviewSupport.resolvePageDetections(
            spans: modelSpans, source: .nativeText(text), page: page, offsetMap: [], contextualSupplementalSpans: spans,
            ocrSupplemental: ([], []), suppressHeaderLikeFinding: PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(_:in:),
            boundingRects: { span, source, page in
                let start = source.text.index(source.text.startIndex, offsetBy: span.start)
                let end = source.text.index(source.text.startIndex, offsetBy: span.end)
                guard let selection = page.selection(for: NSRange(start..<end, in: source.text)) else { return [] }
                return [selection.bounds(for: page)]
            }, rectsViaOCRFallback: { _, _ in [] }
        )
    }
    static func main() async {
        let doc = PDFDocument(url: URL(fileURLWithPath: "fixtures/realistic/dokumente.pdf"))!
        let invoice = doc.page(at: 0)!, text = invoice.string!
        let invoiceResult = await run(page: invoice, spans: [span("20599 Hafenstadt", category: "private_address", in: text), span("20599", category: "private_address", in: text), span("Hafenstadt", category: "private_address", in: text), span("0800 123 456", category: "private_phone", in: text), span("41998 Lindenhagen", category: "private_address", in: text)])
        let invoiceValues = invoiceResult.reviewCandidates.map(\.snippet)
        precondition(invoiceValues == ["41998 Lindenhagen"])

        // Die Diagnose zeigte getrennte Modelltreffer; simulierte Normalisierung
        // verschiebt sie um ein Zeichen und darf die Absenderfilterung nicht umgehen.
        let fragments = ["20599", "Hafenstadt"].map { value in
            let original = span(value, category: "private_address", in: text)
            return DetectedSpan(category: original.category, text: original.text, start: original.start - 1, end: original.end - 1, confidence: 1, source: .pattern)
        }
        let modelResult = await run(page: invoice, spans: [], modelSpans: fragments)
        precondition(modelResult.reviewCandidates.isEmpty)

        let form = doc.page(at: 2)!, formText = form.string!
        let city = PIIDetectionContextPolicy.labeledPostalCity(in: "PLZ und Ort: 64831 Neustadt")!
        let formResult = await run(page: form, spans: [span("Lea", category: "private_person", in: formText), span("Bergmann", category: "private_person", in: formText), span(city, category: "private_address", in: formText)])
        precondition(formResult.reviewCandidates.map(\.snippet) == ["Lea", "Bergmann", city])
        precondition(formResult.reviewCandidates[0].rects[0].width > 0)
        print("PDF-Review: Absenderfilter, Formularort und Originalpositionen OK")
    }
}
