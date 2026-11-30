#!/usr/bin/env python3
"""Ask the same sentence for its structure K times, then compare the structures.

    python3 ask_structure_ensemble.py --items FILE --limit 50 --k 3

Every answer passes ask_structure.validate (shape, locatable leaves, every MATHn used
exactly once).  Two structures are compared by their canonical form (node types, binds and
leaf texts), and a sentence's agreement is the mean pairwise score: 1.0 when the canonical
forms are equal, otherwise the mean of the leaf Jaccard and the node-type Jaccard.
"""
import argparse
import collections
import concurrent.futures as cf
import itertools
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ask_structure as S  # noqa: E402
import pending_names as P  # noqa: E402


def canon(node):
    typ = node.get("type")
    binds = tuple(sorted(str(b) for b in node.get("binds") or []))
    kids = tuple(canon(c) for c in node.get("children") or [])
    if typ == "leaf":
        return (typ, " ".join((node.get("text") or "").lower().split()))
    return (typ, binds, kids)


def leaves(node):
    if node.get("type") == "leaf":
        return [" ".join((node.get("text") or "").lower().split())]
    out = []
    for c in node.get("children") or []:
        out.extend(leaves(c))
    return out


def types(node):
    out = [node.get("type")]
    for c in node.get("children") or []:
        out.extend(types(c))
    return out


def jacc(a, b):
    a, b = set(a), set(b)
    if not a and not b:
        return 1.0
    return len(a & b) / len(a | b)


def score(s1, s2):
    if canon(s1) == canon(s2):
        return 1.0
    return (jacc(leaves(s1), leaves(s2)) + jacc(types(s1), types(s2))) / 2.0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--items", required=True)
    ap.add_argument("--out", default=None)
    ap.add_argument("--limit", type=int, default=50)
    ap.add_argument("--k", type=int, default=3)
    ap.add_argument("--workers", type=int, default=6)
    a = ap.parse_args(argv)
    items = [json.loads(l) for l in open(os.path.join(HERE, a.items),
                                         encoding="utf-8") if l.strip()][:a.limit]
    out = a.out or os.path.join(HERE, "structure_ensemble.json")
    cfg = P.backend_config(None)

    def ask(item):
        try:
            raw = P.call_model(cfg, S.prompt_for([item]), timeout=600)
        except Exception as e:  # noqa
            return item["id"], None, repr(e)
        got = P._json_from(raw) or {}
        rec = next((x for x in got.get("answers") or []
                    if str(x.get("id")) == item["id"]), None)
        if rec is None:
            return item["id"], None, "no answer"
        parsed, probs = S.validate(item["text"], rec)
        return item["id"], parsed, probs

    jobs = [it for it in items for _ in range(a.k)]
    results = collections.defaultdict(list)
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for ident, parsed, probs in pool.map(ask, jobs):
            results[ident].append(parsed if parsed else None)

    rows = []
    for it in items:
        good = [x for x in results[it["id"]] if x]
        if not good:
            rows.append({"id": it["id"], "agreement": None, "kinds": []})
            continue
        kinds = [x["kind"] for x in good]
        if all(k == "cannot" for k in kinds):
            mean = 1.0
        elif any(k == "cannot" for k in kinds):
            mean = 0.0
        else:
            pair = [score(x["structure"], y["structure"])
                    for x, y in itertools.combinations(good, 2)]
            mean = sum(pair) / len(pair) if pair else 1.0
        rows.append({"id": it["id"], "agreement": round(mean, 3),
                     "kinds": [x["kind"] for x in good],
                     "leaves": [leaves(x["structure"]) if x["kind"] == "structure"
                                else None for x in good]})
    vals = [r["agreement"] for r in rows if r["agreement"] is not None]
    summary = {"sentences": len(items), "k": a.k,
               "mean_agreement": round(sum(vals) / len(vals), 3) if vals else None,
               "unanimous": sum(1 for v in vals if v >= 0.999),
               "low": sum(1 for v in vals if v < 0.5),
               "no_answer": sum(1 for r in rows if r["agreement"] is None),
               "rows": rows}
    json.dump(summary, open(out, "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)
    print(json.dumps({k: summary[k] for k in
                      ("sentences", "k", "mean_agreement", "unanimous", "low",
                       "no_answer")}, ensure_ascii=False, indent=1))
    print("->", out)


if __name__ == "__main__":
    main()
