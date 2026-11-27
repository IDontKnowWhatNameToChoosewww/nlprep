#!/usr/bin/env python3
"""Agreement between the filled human sheet and the model labels.

    python3 out/prose-survey/prose_agreement.py

Reads prose_human_sample.csv (kind/keep columns filled) and prose_answers.json;
prints the agreement on keep and on kind separately, writes prose_agreement.json,
and lists disagreements.  Rows left empty are reported as unfilled.
"""
import argparse
import csv
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(HERE, "prose_human_sample.csv")
ANSWERS = os.path.join(HERE, "prose_answers.json")
OUT = os.path.join(HERE, "prose_agreement.json")
KINDS = ("definition", "assertion", "setup", "argument", "navigation", "other")
KEEPS = ("yes", "no", "abstain")


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv", default=os.path.basename(CSV))
    a = ap.parse_args(argv)
    path = os.path.join(HERE, a.csv)
    answers = json.load(open(ANSWERS, encoding="utf-8"))
    rows = list(csv.DictReader(open(path, encoding="utf-8")))
    filled = [r for r in rows
              if r["kind"].strip() in KINDS and r["keep"].strip() in KEEPS]
    unpicked = [r["id"] for r in rows
                if not (r["kind"].strip() in KINDS
                        and r["keep"].strip() in KEEPS)]
    pairs = []
    for r in filled:
        a = answers.get(r["id"]) or {}
        if not a:
            continue
        pairs.append((r, a))
    keep_ok = sum(1 for r, a in pairs if r["keep"].strip() == a["keep"])
    kind_ok = sum(1 for r, a in pairs if r["kind"].strip() == a["kind"])
    keep_pairs = [(r, a) for r, a in pairs if r["keep"].strip() in ("yes", "no")
                  and a["keep"] in ("yes", "no")]
    keep_ok2 = sum(1 for r, a in keep_pairs if r["keep"].strip() == a["keep"])
    out = {
        "rows": len(rows), "filled": len(filled), "unfilled": unpicked,
        "compared": len(pairs),
        "keep_agreement": round(keep_ok / len(pairs), 3) if pairs else None,
        "keep_agreement_yes_no": round(keep_ok2 / len(keep_pairs), 3)
        if keep_pairs else None,
        "kind_agreement": round(kind_ok / len(pairs), 3) if pairs else None,
        "disagreements": [
            {"id": r["id"], "paper": r["paper"],
             "human": {"kind": r["kind"].strip(), "keep": r["keep"].strip()},
             "model": {"kind": a["kind"], "keep": a["keep"]}}
            for r, a in pairs
            if r["keep"].strip() != a["keep"]
            or r["kind"].strip() != a["kind"]],
    }
    out["csv"] = os.path.basename(path)
    json.dump(out, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps({k: out[k] for k in
                      ("rows", "filled", "compared", "keep_agreement",
                       "keep_agreement_yes_no", "kind_agreement")},
                     ensure_ascii=False, indent=1))
    print("unfilled ids:", ", ".join(unpicked) if unpicked else "none")
    print("disagreements:", len(out["disagreements"]), "->", OUT)


if __name__ == "__main__":
    main()
