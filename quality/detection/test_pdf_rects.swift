import Foundation
import PDFKit

struct Source { var label: String { "Test" } }
struct DetectedSpan { let category: String; let text: String; let start: Int; let end: Int; let confidence: Float; let source: Source }
struct ReviewFindingCandidate { let category: String; let snippet: String; let source: Source; let confidence: Float; let rects: [CGRect] }

@main struct PDFRectangleTests {
    static func main() {
        guard let doc = PDFDocument(url: URL(fileURLWithPath: "fixtures/realistic/dokumente.pdf")),
              let page = doc.page(at: 1), let text = page.string else { fatalError("Test-PDF fehlt") }
        let matches = text.ranges(of: "Martin Sommer")
        precondition(matches.count == 2)
        let range = matches[1]
        guard let selection = page.selection(for: NSRange(range, in: text)) else { fatalError("PDF-Textauswahl fehlt") }
        let rect = selection.bounds(for: page)
        precondition(rect.width > 0 && rect.height > 0)
        let start = text.distance(from: text.startIndex, to: range.lowerBound)
        let span = DetectedSpan(category: "private_person", text: "Martin Sommer", start: start, end: start + "Martin Sommer".count, confidence: 1, source: Source())
        let result = PDFReviewContextSupport.expandedContextRects(for: span, baseRects: [rect], pageText: text, on: page)
        precondition(result.count == 1 && abs(result[0].width - rect.width) < 0.1)
        print("PDF-Rechtecke: wiederholter Name erweitert keine Rückfragen-Zeile")
    }
}
