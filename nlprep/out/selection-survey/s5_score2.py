#!/usr/bin/env python3
"""Score the extra S5 targets (context/convention/leadin) and update the table."""
import hashlib
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
P = os.path.join(GTED, "nlprep", "data", "selection_markers.json")


def key(it):
    return hashlib.sha1((it["marker"] + "|" + it["paper"] + "|" + it["sid"] +
                         "|" + it["text"]).encode("utf-8")).hexdigest()[:16]


def main():
    base = json.load(open(os.path.join(HERE, "s5_items.json"),
                          encoding="utf-8"))["items"]
    extra = json.load(open(os.path.join(HERE, "s5_extra_items.json"),
                           encoding="utf-8"))["items"]
    ans = {x["id"]: x["role"] for x in
           json.load(open(os.path.join(HERE, "s5_answers.json"),
                          encoding="utf-8"))["answers"]}
    markers = json.load(open(P, encoding="utf-8"))
    by_id = {m["id"]: m for m in markers}
    updated = []
    for mid, rows in extra.items():
        m = by_id.get(mid)
        if not m:
            continue
        samples = (base.get(mid) or []) + rows
        n = ok = abst = 0
        for s in samples:
            role = ans.get(key(s))
            if role is None:
                continue
            if role == "abstain":
                abst += 1
                continue
            n += 1
            if s["kind"] in ("context", "convention"):
                ok += 1 if role == "yes" else 0
            else:
                ok += 1 if role == s["kind"] else 0
        rate = ok / n if n else 0
        if n < 10:
            m["s5"] = "insufficient (%d answered)" % n
        else:
            m["s5"] = round(rate, 3)
            if rate < 0.95 and m["certainty"] == "certain":
                m["certainty"] = "candidate"
                m["audit"] = "S5 %.0f%% (%d/%d)" % (100 * rate, ok, n)
        updated.append((mid, m["kind"], n, ok, rate, abst, m["certainty"]))
    json.dump(markers, open(P, "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)
    open(P, "a", encoding="utf-8").write("\n")
    print("updated", len(updated))
    for mid, kind, n, ok, rate, abst, cert in updated:
        print("  %-30s %-12s %d/%d = %.0f%% abst=%d -> %s"
              % (mid, kind, ok, n, 100 * rate, abst, cert))


if __name__ == "__main__":
    main()
