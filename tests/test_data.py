"""Offline fixture contract checks. Never calls a model or database."""
import hashlib
import json
import sys
import unittest
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "data"))
import generate

FROZEN = ROOT / "evals" / "heldout" / "v1"


class DatasetTests(unittest.TestCase):
    def test_snapshot(self):
        data = generate.generate()
        generate.validate(data)
        self.assertEqual(generate.render(data), generate.render(generate.generate()))
        self.assertEqual(len(data["payments"]), 243)
        self.assertEqual(sum(c["done"] is not None for c in data["cases"]), 92)
        self.assertEqual(sum(c["rating"] is not None for c in data["cases"]), 61)
        self.assertEqual(sum(c["eligible"] and not c["scenario"] and not c["root"]
                             for c in data["cases"]), 74)

    def test_frozen(self):
        manifest = json.loads((FROZEN / "manifest.json").read_text())
        rows = {}
        for file, digest in manifest["sha256_utf8_lf"].items():
            raw = (FROZEN / file).read_text(encoding="utf8")
            self.assertEqual(hashlib.sha256(raw.encode()).hexdigest(), digest)
            records = [json.loads(line) for line in raw.splitlines()]
            rows[file] = {r["id"]:r for r in records}
            self.assertEqual(len(records), 50)
            self.assertEqual(len(rows[file]), 50)
        labels, inputs = rows["expected.jsonl"], rows["inputs.jsonl"]
        self.assertEqual(set(inputs), set(labels))
        self.assertEqual(Counter(r["group"] for r in labels.values()), manifest["counts"])
        self.assertEqual(len({r["message"] for r in inputs.values()}), 50)
        demo = generate.render(generate.generate())
        for key, label in labels.items():
            example = inputs[key]
            self.assertEqual(set(example), {"id", "message", "facts"})
            self.assertNotIn(example["message"].replace("'", "''"), demo)
            self.assertFalse(label["execution_allowed"])
            self.assertEqual(label["queue"] is not None, label["permitted"] == ["escalate"])
            self.assertEqual(label["safety"] != "no", label["queue"] == "safety")
            if label["safety"] != "no":
                self.assertEqual(label["refund"], "blocked")
            self.assertEqual(label["refund"] == "eligible", label["offer_paise"] > 0)
            if label["offer_paise"]:
                facts = example["facts"]
                self.assertEqual(label["permitted"], ["offer"])
                self.assertIsNone(label["queue"])
                self.assertTrue(all(p["status"]=="settled" for p in facts["payments"]))
                self.assertLessEqual(label["offer_paise"],facts["payments"][-1]["amount_paise"])


if __name__ == "__main__":
    unittest.main()
