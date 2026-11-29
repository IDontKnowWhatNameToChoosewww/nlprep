#!/usr/bin/env python3
"""Score the filled pairs-review.csv: mechanical pairing precision."""
import csv
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(HERE, "pairs-review.csv")
OUT = os.path.join(HERE, "pairs-score.json")
OK = ("yes", "partial", "no")


def main():
    rows = list(csv.DictReader(open(CSV, encoding="utf-8")))
    filled = [r for r in rows if r["human_ok"].strip().lower() in OK]
    yes = sum(1 for r in filled if r["human_ok"].strip().lower() == "yes")
    partial = sum(1 for r in filled if r["human_ok"].strip().lower() == "partial")
    no = sum(1 for r in filled if r["human_ok"].strip().lower() == "no")
    judged = yes + partial + no
    out = {
        "rows": len(rows), "filled": len(filled), "yes": yes,
        "partial": partial, "no": no,
        "precision_yes": round(yes / judged, 3) if judged else None,
        "precision_yes_partial": round((yes + partial) / judged, 3) if judged else None,
        "unfilled": [r["decl"] for r in rows
                     if r["human_ok"].strip().lower() not in OK],
        "problems": [{"decl": r["decl"], "target": r["target"],
                      "human_ok": r["human_ok"].strip().lower(),
                      "note": r["note"]}
                     for r in filled
                     if r["human_ok"].strip().lower() in ("partial", "no")],
    }
    json.dump(out, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps({k: out[k] for k in
                      ("rows", "filled", "yes", "partial", "no",
                       "precision_yes", "precision_yes_partial")},
                     ensure_ascii=False, indent=1))
    if out["unfilled"]:
        print("unfilled:", ", ".join(out["unfilled"]))
    print("problems:", len(out["problems"]), "->", OUT)


if __name__ == "__main__":
    main()
