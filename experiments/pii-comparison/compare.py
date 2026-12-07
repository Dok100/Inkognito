#!/usr/bin/env python3
"""Kleiner lokaler PII-Vergleich mit ausschließlich erfundenen Texten."""
import argparse
import json
import time
import urllib.request

CASES = [
    ("Brief", "Frau Mara Winter\nFichtenweg 17\n54321 Lindenstadt\nKundennummer: KD-483726\nIhr Termin ist am 12. Mai.", ["Mara Winter", "Fichtenweg 17", "54321 Lindenstadt", "KD-483726"]),
    ("Formular", "Vorname: Jona\nNachname: Feldmann\nGeburtsdatum: 08.02.1982\nE-Mail: jona.feldmann@example.org", ["Jona", "Feldmann", "08.02.1982", "jona.feldmann@example.org"]),
    ("Kontext", "Die Lindenwerke GmbH schreibt an Nora Falk. Ihre IBAN lautet DE89 3704 0044 0532 0130 00. Der Rechnungsbetrag ist 48,50 Euro.", ["Nora Falk", "DE89 3704 0044 0532 0130 00"]),
    ("OCR", "Herr Timo Berg\nAhornstrasse 4\n67890 Sonnental\nVersicherungsnr.: VS 713 509 28", ["Timo Berg", "Ahornstrasse 4", "67890 Sonnental", "VS 713 509 28"]),
]

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", default="qwen3.5:9b")
    parser.add_argument("--output", default="experiments/pii-comparison/result.json")
    args = parser.parse_args()
    results = []
    for name, text, expected in CASES:
        prompt = ("Finde personenbezogene Daten der betroffenen Privatpersonen im Text: Namen, "
                  "Adressen, Geburtsdaten, E-Mail-Adressen und persönliche Identifikations- oder Kontonummern. "
                  "Lass Firmen, Termine und Geldbeträge aus. Gib ausschließlich exakte, unveränderte "
                  "Textausschnitte als JSON-Array unter dem Schlüssel treffer zurück.\n\n" + text)
        body = {"model": args.model, "stream": False, "think": False,
                "options": {"temperature": 0},
                "format": {"type": "object", "properties": {"treffer": {"type": "array", "items": {"type": "string"}}}, "required": ["treffer"]},
                "messages": [{"role": "user", "content": prompt}]}
        request = urllib.request.Request("http://127.0.0.1:11434/api/chat", data=json.dumps(body).encode(), headers={"Content-Type": "application/json"})
        started = time.monotonic()
        with urllib.request.urlopen(request, timeout=300) as response:
            answer = json.load(response)
        found = json.loads(answer["message"]["content"])["treffer"]
        if not isinstance(found, list) or not all(isinstance(x, str) and x for x in found):
            raise ValueError("Ungültige Trefferliste")
        # Exakte Übereinstimmung ist bewusst streng; Teilerkennungen zählen nicht als vollständig.
        matched = [x for x in expected if x in found]
        result = {"fall": name, "soll": expected, "gefunden": found, "vollstaendig": matched,
                  "nicht_exakt": [x for x in expected if x not in found],
                  "abweichend": [x for x in found if x not in expected],
                  "nicht_im_text": [x for x in found if x not in text],
                  "sekunden": round(time.monotonic() - started, 2)}
        results.append(result)
        print(json.dumps(result, ensure_ascii=False), flush=True)
    with open(args.output, "w", encoding="utf-8") as f:
        json.dump({"modell": args.model, "faelle": results}, f, ensure_ascii=False, indent=2)

if __name__ == "__main__":
    main()
