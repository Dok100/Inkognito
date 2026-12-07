#!/usr/bin/env python3
"""Erzeugt Testdateien ausschließlich aus den erfundenen Testdaten."""
import json
from pathlib import Path
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas

root = Path(__file__).resolve().parents[2]
fixtures = root / "fixtures" / "realistic"
cases = json.loads((fixtures / "cases.json").read_text(encoding="utf-8"))
pdf = canvas.Canvas(str(fixtures / "dokumente.pdf"), pagesize=A4)
for case in cases:
    pdf.setTitle("Inkognito: erfundene Testdokumente")
    y = A4[1] - 75
    for index, line in enumerate(case["text"].split("\n")):
        pdf.setFont("Helvetica-Bold" if index == 0 else "Helvetica", 11 if index == 0 else 10)
        if case["id"] == "formular" and ": " in line:
            label, value = line.split(": ", 1)
            pdf.drawString(65, y, label + ":")
            pdf.drawString(240, y, value)
        else:
            pdf.drawString(65, y, line)
        y -= 18 if line else 11
    pdf.showPage()
pdf.save()
print(f"Erstellt: {fixtures / 'dokumente.pdf'}")
