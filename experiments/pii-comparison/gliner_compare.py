#!/usr/bin/env python3
"""GLiNER auf denselben erfundenen Beispielen wie compare.py auswerten."""
import importlib.util
import json
import time
from pathlib import Path

import torch
from gliner import GLiNER

path = Path(__file__).with_name("compare.py")
spec = importlib.util.spec_from_file_location("comparison_cases", path)
cases = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cases)

MODEL = "urchade/gliner_multi_pii-v1"
LABELS = ["person", "address", "date of birth", "email", "iban", "insurance number", "customer number"]
device = "mps" if torch.backends.mps.is_available() else "cpu"
model = GLiNER.from_pretrained(MODEL).to(device)
results = []
for name, text, expected in cases.CASES:
    started = time.monotonic()
    entities = model.predict_entities(text, LABELS, threshold=0.5)
    found = [entity["text"] for entity in entities]
    result = {"fall": name, "soll": expected, "gefunden": found,
              "vollstaendig": [x for x in expected if x in found],
              "nicht_exakt": [x for x in expected if x not in found],
              "abweichend": [x for x in found if x not in expected],
              "nicht_im_text": [x for x in found if x not in text],
              "sekunden": round(time.monotonic() - started, 2)}
    results.append(result)
    print(json.dumps(result, ensure_ascii=False), flush=True)
with open(Path(__file__).with_name("gliner-result.json"), "w", encoding="utf-8") as f:
    json.dump({"modell": MODEL, "device": device, "labels": LABELS, "threshold": 0.5, "faelle": results}, f, ensure_ascii=False, indent=2)
