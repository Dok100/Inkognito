# Lokaler Erkennungstest

Vier vollständig erfundene Kurztexte vergleichen Ollama und GLiNER. Sie sind ein erster technischer Funktionstest, kein repräsentativer Qualitätsnachweis. Die Texte enthalten keine echten Nutzerdaten. Die Sollwerte beschreiben ausschließlich die jeweils zu schützenden Privatangaben.

`python3 experiments/pii-comparison/compare.py` ruft das lokale Ollama-Modell `qwen3.5:9b` über `127.0.0.1` auf und speichert `result.json`. Das Modell lässt sich mit `--model` auswählen. Keine Cloud-Modelle verwenden.

`python experiments/pii-comparison/gliner_compare.py` benötigt eine separate Python-Umgebung mit GLiNER und PyTorch. Beim ersten Lauf lädt GLiNER das Modell `urchade/gliner_multi_pii-v1` und seine Modellabhängigkeiten herunter. Die Auswertung läuft danach lokal. Das Skript speichert `gliner-result.json`.

Die Auswertung verlangt exakt gleiche Textausschnitte. Ein erkannter Wert mit zusätzlicher Anrede oder Feldbeschriftung erscheint daher als Abweichung, auch wenn der sensible Wert abgedeckt wird. Ergebnisse müssen deshalb zusätzlich inhaltlich geprüft werden. Laufzeiten enthalten beim ersten Ollama-Fall gegebenenfalls das Laden des Modells; GLiNER-Modellladezeiten sind nicht enthalten. Ein Geschwindigkeitsvergleich ist daraus nicht ableitbar.

Die bestehende Inkognito-Pipeline wird hier noch nicht ausgeführt. Für eine Entscheidung sind ein wesentlich größerer annotierter Datensatz, getrennte Messung von Fehlalarmen und Auslassungen sowie Tests des vollständigen OCR- und Exportwegs notwendig.
