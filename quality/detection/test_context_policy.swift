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
        for value in ["Auftragsnummer: AB-2026-77881", "Rechnung RE-2026-0042", "Belegnummer: Q15-984"] {
            precondition(PIIDetectionContextPolicy.labeledDocumentIdentifier(in: value) != nil)
        }
        precondition(PIIDetectionContextPolicy.labeledDocumentIdentifier(in: "Rechnung:") == nil)
        for value in ["Jonas Weber\nEheleute", "77881\nKreditkarte", "Sylvia Kern\nLieferadresse"] {
            precondition(PIIDetectionContextPolicy.crossesStructuralLabel(in: value, start: 0, end: value.count))
        }
        precondition(!PIIDetectionContextPolicy.crossesStructuralLabel(in: "Jonas und Nina Weber", start: 0, end: 20))
        let formLine = "Hausnr.: 3\nPLZ: 74224\nOrt: Beispielstadt"
        let house = PIIDetectionContextPolicy.exactSubrange(of: "3", in: formLine, start: 0, end: 10)!
        precondition(house.0 == 9 && house.1 == 10)
        let postcode = PIIDetectionContextPolicy.exactSubrange(of: "74224", in: formLine, start: 16, end: 25)!
        precondition(postcode.0 == 16 && postcode.1 == 21)
        precondition(PIIDetectionContextPolicy.exactSubrange(of: "3", in: "3 und 3", start: 0, end: 7) == nil)
        precondition(PIIDetectionContextPolicy.receiptIdentifier(in: "Zuzahlungsquittung gem. § 61 SGB V Nr. Q15-984") == "Q15-984")
        precondition(PIIDetectionContextPolicy.receiptIdentifier(in: "Die Nummer Q15-984") == nil)
        print("Formularkontext: PLZ-Ort und ausgewählte Datumsfelder OK")
    }
}
