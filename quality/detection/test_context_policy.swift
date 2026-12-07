import Foundation

@main struct ContextPolicyTests {
    static func main() {
        precondition(PIIDetectionContextPolicy.labeledPersonName(in: "Vorname: Lea") == "Lea")
        precondition(PIIDetectionContextPolicy.labeledPersonName(in: "Nachname: Bergmann") == "Bergmann")
        precondition(PIIDetectionContextPolicy.labeledPersonName(in: "Vorname: keine Angabe") == nil)
        precondition(PIIDetectionContextPolicy.labeledPersonName(in: "Vorname: 123") == nil)
        for line in ["PLZ und Ort: 64831 Neustadt", "PLZ / Ort: 12345 Bad Neudorf", "Postleitzahl und Ort: 98765 Grünberg"] {
            precondition(PIIDetectionContextPolicy.labeledPostalCity(in: line) != nil)
        }
        precondition(PIIDetectionContextPolicy.labeledPostalCity(in: "PLZ und Ort: nicht bekannt") == nil)
        precondition(PIIDetectionContextPolicy.labeledPostalCity(in: "Firma: 64831 Neustadt") == nil)
        let dates = "Geburtsdatum: 08.02.1982\nAusgefüllt am: 12.06.2026\nZahlbar bis: 31.12.2026"
        func check(_ text: String, expected: Bool) {
            let range = dates.range(of: text)!
            let start = dates.distance(from: dates.startIndex, to: range.lowerBound)
            let end = dates.distance(from: dates.startIndex, to: range.upperBound)
            precondition(PIIDetectionContextPolicy.isNonPersonalDateField(in: dates, start: start, end: end) == expected)
        }
        check("08.02.1982", expected: false)
        check("12.06.2026", expected: true)
        check("Ausgefüllt am: 12.06.2026", expected: true)
        check("31.12.2026", expected: true)
        print("Formularkontext: PLZ-Ort und ausgewählte Datumsfelder OK")
    }
}
