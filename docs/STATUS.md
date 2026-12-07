# Arbeitsstand und Übergabe

Stand: 07.12.2026

## Aktueller Stand

- Inkognito ergänzt die vorhandene lokale Erkennung optional durch einen lokalen Ollama-Dienst. In den Einstellungen können installierte Modelle abgefragt und ausgewählt werden; `qwen3.5:9b` ist die Vorauswahl. Ollama und das Modell werden separat installiert und gestartet. Vor der Erkennung wird das Modell auf lokales GGUF-Format geprüft.
- Modellvorschläge müssen geprüft werden. Die Erkennungsqualität hängt auch vom gewählten Modell ab. Die Modellwahl ist implementiert; ein separater vollständiger Wechseltest zwischen mehreren Modellen ist hier nicht dokumentiert.
- Der vereinbarte Zielstandard für schutzwürdige und lesbar bleibende Inhalte steht in `docs/schutz-und-lesbarkeit.md`. Er beschreibt ein Ziel, keine vollständig nachgewiesene Eigenschaft der App.
- Der Implementierungsstand wurde in `fe805ef` und `4c2f090` gesichert. Eine vorherige Python-Cachedatei unter `experiments/pii-comparison/__pycache__/` ist unversioniert und kein Bestandteil der Änderungen.

## Prüfergebnisse und Grenzen

- Der Xcode-Build und `bash quality/detection/run.sh` liefen nach den letzten Codeänderungen erfolgreich. Die gezielten Regressionen verwenden teilweise Teststubs und sind kein vollständiger App-, OCR- oder Exporttest.
- Oliver testete mit `qwen3.5:9b` ein synthetisches neunseitiges PDF in mehreren Durchläufen. Im letzten vorliegenden Export waren die zuvor beanstandeten Stellen für Paarname, Auftrags- und Rechnungsnummer, Formularwerte und Belegnummer visuell abgedeckt. Die zuletzt fälschlich geschwärzte Rechnungsüberschrift und der Firmenname waren lesbar. Die lokalen Testdateien liegen unter `_local/texte/` und sind nicht Bestandteil des Repositorys.
- Die Diagnosen eines vorherigen Durchlaufs zeigten geladene eigene Regeln. Der beobachtete Gesamterfolg darf daher nicht Qwen allein zugeschrieben werden. Ein Vergleich mit und ohne Ollama wurde laut Oliver bereits durchgeführt; Einzelheiten und Ergebnisse dieses Vergleichs sind hier nicht dokumentiert.
- Die letzte Exportprüfung fand mit `pdftotext` keinen auslesbaren Dokumenttext. Das belegt für sich genommen nicht, dass keine anderen eingebetteten Inhalte existieren. OCR- und weitere Exportwege sind nicht vollständig geprüft.
- Ein sichtbarer Personenname auf einer Quittung ist noch fachlich zu beurteilen. Allgemeine Geschäftskontakte und einige nicht personenbezogene Datumsangaben wurden teilweise zusätzlich geschwärzt. Das weicht vom angestrebten Lesbarkeitsziel ab.
- Ein einzelner synthetischer Stress-Test und vier zuvor von Oliver erfolgreich geprüfte PDFs sind kein repräsentativer Qualitätsnachweis. Ein damaliger isolierter Adaptertest mit vier Texten zeigte auch Auslassungen; siehe `quality/detection/ergebnis-2026-12-06.md`.

## Bei der Fortsetzung

1. `git status --short --branch` und diesen Stand prüfen. Eigene Regeln und lokale Dateien nur gezielt und mit Blick auf ihren vertraulichen Inhalt verwenden.
2. Einen getrennten Modellwechsel- und Fehlertest durchführen: installierte Modelle aktualisieren und wechseln, gespeicherte Auswahl prüfen sowie Verhalten bei fehlendem Modell und nicht laufendem Ollama testen. Keine Cloud-Modelle für vertrauliche Texte verwenden.
3. Die Behandlung beruflicher Personennamen und allgemeiner Geschäftskontakte festlegen und anhand erfundener Soll-/Nicht-Soll-Fälle prüfen. Nicht personenbezogene Datumsfelder gezielt auf übermäßige Schwärzung prüfen.
4. Den Testbestand erweitern: native PDFs, gescannte PDFs, Bilder/OCR, unterschiedliche Layouts und mehrere Seiten. Fehlstellen und unnötige Schwärzungen getrennt erfassen; Auswirkungen eigener Regeln kenntlich machen.
5. Den vollständigen Review- und Exportweg prüfen, insbesondere die Übernahme von Treffern, visuelle Abdeckung und mögliche auslesbare oder eingebettete Originaldaten. Die Testanleitung steht in `quality/detection/README.md`.
6. Für eine installierbare Version die App erneut bauen und prüfen. Der zuletzt verwendete Debug-Build unter `/private/tmp/inkognito-cached-build/` ist temporär und keine veröffentlichte Distribution; die bestehende App unter Programme wurde nicht durch diesen Build ersetzt.
