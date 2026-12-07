# Schutz und Lesbarkeit bei der Erkennung

Diese Festlegung beschreibt das angestrebte Standardverhalten für Inkognito. Sie ist kein Nachweis, dass die aktuelle Erkennung alle Fälle bereits erfüllt. Automatische Treffer bleiben Vorschläge und müssen vor dem Export geprüft werden.

## Standard

| Inhalt | Zielverhalten | Grund |
| --- | --- | --- |
| Namen privater Personen, auch bei Paaransprachen und Wiederholungen | Schwärzen | Direkte Zuordnung zu Personen verhindern. |
| Private Adressen, Telefonnummern und E-Mail-Adressen | Schwärzen | Persönliche Kontakt- und Identifikationsdaten schützen. |
| Kunden-, Vertrags-, Versicherungs-, Auftrags- und Buchungsnummern | Vollständig schwärzen | Individuelle Zuordnung zu Kunden oder Vorgängen erschweren. |
| Rechnungs- und Belegnummern | Standardmäßig vollständig schwärzen | Die Kennung kann einen konkreten Vorgang zuordnen. Die Feldbezeichnung bleibt lesbar. |
| IBAN, Kontonummern und Zahlungsdaten | Schwärzen | Individuelle Bank- und Zahlungsangaben schützen. |
| Firmennamen, Firmenanschriften und allgemeine Servicekontakte | Grundsätzlich lesbar lassen | Der Absender liefert sachlichen Kontext. |
| Feldbezeichnungen, Beträge, Produktbeschreibungen und allgemeiner Sachtext | Grundsätzlich lesbar lassen | Der Inhalt des Dokuments soll verständlich bleiben. |
| Datumsangaben | Nach Kontext unterscheiden | Geburtsdaten schützen; allgemeine Rechnungs- und Erstellungsdaten können sichtbar bleiben. |

Die BIC und allgemeine Servicetelefonnummern müssen nicht grundsätzlich geschwärzt werden. Im Einzelfall können auch Geschäftsangaben vertraulich sein. Verbleibende Angaben können gemeinsam eine Person oder einen Vorgang erkennbar machen; die Sichtprüfung muss deshalb immer den konkreten Verwendungszweck berücksichtigen.

## Überprüfung und weitere Arbeit

- Rechnungs- und Auftragsnummern sowie Firmenköpfe anhand erfundener Testfälle prüfen. Die erwarteten Schutzstellen und lesbar bleibenden Bereiche vorab festlegen.
- Im Stress-Test muss der Paarname im Empfängerblock vollständig und die Auftragsnummer einschließlich ihres Präfixes geschwärzt sein. Der Firmenkopf und Feldbezeichnungen sollen lesbar bleiben.
- Ein optionales strengeres Profil für weitere Datumsangaben, Beträge oder Geschäftskontakte kann später geprüft werden. Zunächst soll der Standard zuverlässig funktionieren.
- OCR, PDF-Zuordnung und fertigen Export getrennt prüfen; ein einzelner erfolgreicher Test belegt keine allgemeine Erkennungsqualität.
