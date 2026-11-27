#!/usr/bin/env python3
"""The expanded human sheet: the 40 already labelled plus 60 more (seed fixed)."""
import csv
import json
import os
import random

HERE = os.path.dirname(os.path.abspath(__file__))
ITEMS = os.path.join(HERE, "prose_items.json")
FORTY = os.path.join(HERE, "prose_human_sample.csv")
OUT = os.path.join(HERE, "prose_human_sample100.csv")
SEED = 20261127


def main():
    items = json.load(open(ITEMS, encoding="utf-8"))["items"]
    by_id = {it["id"]: it for it in items}
    done = {r["id"]: r for r in csv.DictReader(open(FORTY, encoding="utf-8"))
            if r["kind"].strip() and r["keep"].strip()}
    rng = random.Random(SEED)
    pool = [it for it in items if it["id"] not in done]
    extra = rng.sample(pool, 60)
    order = [by_id[i] for i in done] + extra
    with open(OUT, "w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["id", "paper", "unit", "section", "text", "kind", "keep"])
        for it in order:
            if it["id"] in done:
                r = done[it["id"]]
                w.writerow([it["id"], it["paper"], it["unit"], it["section"],
                            it["text"], r["kind"].strip(), r["keep"].strip()])
            else:
                w.writerow([it["id"], it["paper"], it["unit"], it["section"],
                            it["text"], "", ""])
    print("wrote", OUT, "| rows", len(order), "| filled", len(done),
          "| blank", len(extra))


if __name__ == "__main__":
    main()
