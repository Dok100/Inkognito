# Erkennungstests

Alle Testdaten unter `fixtures/realistic/` sind erfunden. `cases.json` enthält die Texte und einen getrennten Lösungsschlüssel. Die vier Seiten von `dokumente.pdf` bilden Rechnung, Versicherungsbrief, Formular und Vertragsübersicht ab. `bildschirmfoto.png` ist ein gerendertes Bild der vierten PDF-Seite, mit dem sich der Bild- und OCR-Pfad manuell testen lässt. Die Inhalte sind bewusst knapp und ersetzen keinen repräsentativen Dokumentbestand.

## Automatische Regressionen

Im Projektverzeichnis ausführen:

```bash
bash quality/detection/run.sh
```

Die Tests prüfen die Ollama-Feldgrenzen und Unicode-Positionen, beschriftete PLZ-Ort-Felder und ausgewählte Datumsfelder, die PDF-Unterdrückung einzelner und wiederholter Namen sowie die gezielte Vermeidung der Erweiterung auf eine Rückfragen-Zeile. Zusätzliche Prüfungen verwenden den echten PDF-Text und kontrollieren, dass gefilterte Absenderangaben nicht erneut in die PDF-Prüfkandidaten gelangen. Die Tests bauen kleine Prüfprogramme mit Swift; einzelne Abhängigkeiten sind dabei durch Teststubs ersetzt. Sie prüfen **nicht** die komplette Erkennung, Bild-OCR, Benutzeroberfläche oder den Export.

## Optional: Qwen einzeln vergleichen

```bash
bash quality/detection/run.sh --ollama
```

Voraussetzung ist ein laufendes lokales Ollama mit dem lokalen Modell `qwen3.5:9b`. Es werden ausschließlich die erfundenen Texte aus `cases.json` an `127.0.0.1` gesendet. Der Bericht misst pro Fall, welche Sollstellen durch die von Qwen gelieferten Textbereiche vollständig abgedeckt werden, ob ausgewählte lesbare Stellen überdeckt werden und welche zusätzlichen Vorschläge entstehen. Das ist ein **Einzeltest des Ollama-Adapters**, kein Vergleich der gesamten Inkognito-Pipeline mit und ohne Ollama. Je nach Modellantwort können Ergebnisse variieren; Qualitätsabweichungen werden berichtet, nicht als bestandener Volltest gewertet. Ein nicht abgeschlossener Modellaufruf verursacht einen Fehlerstatus.

Die erwarteten Stellen enthalten nicht alle denkbaren schutzwürdigen Angaben. Insbesondere können auch Geschäfts- und Rechnungsdaten je nach Anwendungsfall vertraulich sein. Die Werte unter `preserve` dokumentieren nur die für diesen Test vereinbarte Auswahl.

## Manuelle Prüfung

`dokumente.pdf` und `bildschirmfoto.png` jeweils in Inkognito öffnen, Erkennung durchführen und mit `cases.json` vergleichen. Bei Bedarf denselben Durchlauf in den Einstellungen mit und ohne Ollama wiederholen. Fehlende Angaben, überbreite Bereiche, Bearbeitungszeit und manuelle Korrekturen getrennt dokumentieren. PDF- und PNG-Export visuell sowie auf auslesbare oder eingebettete Originaldaten prüfen. Das gerenderte PNG allein ist kein Nachweis, dass OCR oder Export korrekt funktionieren.

## Testdateien neu erzeugen

Mit installiertem Python-Paket `reportlab` und Poppler:

```bash
python3 quality/detection/generate_fixtures.py
pdftoppm -f 4 -l 4 -singlefile -png -r 144 fixtures/realistic/dokumente.pdf fixtures/realistic/bildschirmfoto
```
