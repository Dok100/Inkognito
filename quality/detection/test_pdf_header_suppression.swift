// swiftc -parse-as-library Inkognito/DocumentTextHeuristics.swift Inkognito/PDFTextContextSupport.swift Inkognito/PDFHeaderSuppressionSupport.swift scripts/test_pdf_header_suppression.swift -o /tmp/inkognito-header-tests && /tmp/inkognito-header-tests
import Foundation

struct DetectedSpan { let category: String; let text: String; let start: Int; let end: Int }
struct NativePDFPageTextLine { let text: String; let range: NSRange }
enum NativePDFContextAnalyzer {
    static func normalizedComparableText(_ text: String) -> String { text.lowercased() }
    static func pageTextLines(in text: String) -> [NativePDFPageTextLine] { [] }
}

@main struct PDFHeaderTests {
    static func finding(_ value: String, in text: String, occurrence: Int = 0, category: String = "private_person") -> DetectedSpan {
        var position = text.startIndex
        var range: Range<String.Index>!
        for _ in 0...occurrence {
            range = text.range(of: value, range: position..<text.endIndex)!
            position = range.upperBound
        }
        return DetectedSpan(category: category, text: value, start: text.distance(from: text.startIndex, to: range.lowerBound), end: text.distance(from: text.startIndex, to: range.upperBound))
    }

    static func main() {
        let form = "INKOGNITO / TESTFÄLLE\nVorname: Jona\nNachname: Feldmann\nGeburtsdatum: 08.02.1982\nE-Mail: jona.feldmann@example.org\nTelefon: 07131 555 0187"
        for name in ["Jona", "Feldmann"] {
            precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding(name, in: form), in: form))
        }
        let addressForm = "Vorname: Lea\nNachname: Bergmann\nStraße: Tulpenweg 7\nPLZ und Ort: 64831 Neustadt\nE-Mail: lea.bergmann@example.org\nTelefon: 07131 555 0284"
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("64831 Neustadt", in: addressForm, category: "private_address"), in: addressForm))
        let repeated = "Geschäftsführung: Nora Falk\nFirma GmbH\nTelefon: 0123\n\n\n\nVorname: Nora Falk\nE-Mail: nora.falk@example.org"
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Nora Falk", in: repeated), in: repeated))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Nora Falk", in: repeated, occurrence: 1), in: repeated))
        let badOffset = DetectedSpan(category: "private_person", text: "Nora Falk", start: 0, end: 9)
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(badOffset, in: repeated))
        let invoice = "NORDLICHT TECHNIK GMBH\nServiceplatz 8, 20599 Hafenstadt\nTelefon: 0800 123 456\nRechnungsempfänger:\nFrau Elisa Brandt\nTelefon: 0800 123 456\n41998 Lindenhagen"
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("0800 123 456", in: invoice, category: "private_phone"), in: invoice))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("0800 123 456", in: invoice, occurrence: 1, category: "private_phone"), in: invoice))
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("20599 Hafenstadt", in: invoice, category: "private_address"), in: invoice))
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("20599", in: invoice, category: "private_address"), in: invoice))
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Hafenstadt", in: invoice, category: "private_address"), in: invoice))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("41998", in: invoice, category: "private_address"), in: invoice))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Lindenhagen", in: invoice, category: "private_address"), in: invoice))
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Hafenstadt", in: invoice, category: "private_person"), in: invoice))
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("Serviceplatz 8, 20599 Hafenstadt", in: invoice, category: "private_address"), in: invoice))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("41998 Lindenhagen", in: invoice, category: "private_address"), in: invoice))
        let inline = "Elektrowelt24 GmbH · Hafenallee 9 · 28195 Weserbrueck\nBestellt durch: Jonas Weber\nEheleute\nJonas und Nina Weber\nAhornweg 21\n24589 Lindenried"
        precondition(PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("28195", in: inline, category: "private_address"), in: inline))
        precondition(!PDFHeaderSuppressionSupport.shouldSuppressHeaderLikeFinding(finding("24589", in: inline, category: "private_address"), in: inline))
        print("PDF-Unterdrückung: getrennte Felder, Wiederholungen und ungültige Offsets OK")
    }
}
