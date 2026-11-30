#!/usr/bin/env python3
"""Independent span answers from several prompt variants, then agreement.

    python3 ask_spans_ensemble.py --items FILE --limit 50 --k 3

Each sentence is asked K times with different prompt wordings; every answer passes the
relaxed validator of ask_spans.py (only locatability is a hard rule).  The script keeps
the answer with the highest mean pairwise atom agreement and records that agreement.
"""
import argparse
import concurrent.futures as cf
import itertools
import json
import os
import re
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ask_spans as A  # noqa: E402
import pending_names as P  # noqa: E402

PROMPTS = [
    A.PROMPT,
    """Split each sentence into clauses first: semicolons, ", and hence", "but", "while"
and similar boundaries usually start a new atomic proposition.  Then for each clause give
the predicate and its ordered arguments as exact substrings.  Spans of different clauses
must not overlap; copy every MATHn/REFn into exactly one of them.
Return {"answers":[{"id":"<id>","atoms":[{"predicate":"...","arguments":[{"role":"...","text":"..."}]}]}]}.
sentences:""",
    """For each sentence: (1) find the finite verb or copula of each atomic proposition;
(2) make that verb phrase the predicate; (3) put the subject, object, complements and
adverbials around it as arguments, each copied exactly.  Return one atom per proposition.
Return {"answers":[{"id":"<id>","atoms":[{"predicate":"...","arguments":[{"role":"...","text":"..."}]}]}]}.
sentences:""",
]


def atoms_key(atom):
    pred = (atom.get("predicate") or "").lower()
    return set(re.findall(r"[a-z]+", pred))


def match(a1, a2):
    p1, p2 = atoms_key(a1), atoms_key(a2)
    if p1 and p2 and len(p1 & p2) / len(p1 | p2) < 0.5:
        return False
    args1 = {(x["role"], x["text"].lower()) for x in a1["arguments"]}
    args2 = {(x["role"], x["text"].lower()) for x in a2["arguments"]}
    if not args1 and not args2:
        return True
    if not args1 or not args2:
        return False
    return len(args1 & args2) / len(args1 | args2) >= 0.5


def agreement(ans1, ans2):
    a1 = ans1.get("atoms") or []
    a2 = ans2.get("atoms") or []
    if not a1 and not a2:
        return 1.0
    used = set()
    matched = 0
    for x in a1:
        for j, y in enumerate(a2):
            if j in used:
                continue
            if match(x, y):
                used.add(j)
                matched += 1
                break
    return matched / float(max(len(a1), len(a2)))


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--items", required=True)
    ap.add_argument("--out", default=None)
    ap.add_argument("--limit", type=int, default=50)
    ap.add_argument("--k", type=int, default=3)
    ap.add_argument("--workers", type=int, default=6)
    ap.add_argument("--same", action="store_true",
                    help="use the same prompt for every repeat (sampling noise)")
    a = ap.parse_args(argv)
    items = [json.loads(l) for l in open(os.path.join(HERE, a.items),
                                         encoding="utf-8") if l.strip()][:a.limit]
    out = a.out or os.path.join(HERE, "ensemble.json")
    cfg = P.backend_config(None)
    lock = threading.Lock()
    results = {}

    def ask(item, variant):
        base = PROMPTS[0] if a.same else PROMPTS[variant]
        prompt = "\n".join([base] + [json.dumps(
            {"id": item["id"], "text": item["text"]}, ensure_ascii=False)])
        try:
            raw = P.call_model(cfg, prompt, timeout=600)
        except Exception as e:  # noqa
            return item["id"], variant, None, repr(e)
        got = P._json_from(raw) or {}
        rec = next((x for x in got.get("answers") or []
                    if str(x.get("id")) == item["id"]), None)
        if rec is None:
            return item["id"], variant, None, "no answer"
        parsed, probs = A.validate(item["text"], rec)
        return item["id"], variant, parsed, probs

    jobs = [(it, v) for it in items for v in range(a.k)]
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        for ident, variant, parsed, probs in pool.map(lambda j: ask(*j), jobs):
            with lock:
                results.setdefault(ident, {})[variant] = parsed

    summary = {"sentences": len(items), "k": a.k, "rows": []}
    for it in items:
        answers = [results.get(it["id"], {}).get(v) for v in range(a.k)]
        good = [x for x in answers if x]
        if not good:
            summary["rows"].append({"id": it["id"], "agreement": None})
            continue
        pair = [agreement(x, y) for x, y in itertools.combinations(good, 2)]
        mean = sum(pair) / len(pair) if pair else 1.0
        best = max(good, key=lambda x: sum(agreement(x, y) for y in good))
        summary["rows"].append({"id": it["id"], "agreement": round(mean, 3),
                                "atoms": len(best.get("atoms") or [])})
    vals = [r["agreement"] for r in summary["rows"] if r["agreement"] is not None]
    summary["mean_agreement"] = round(sum(vals) / len(vals), 3) if vals else None
    summary["unanimous"] = sum(1 for v in vals if v == 1.0)
    summary["no_answer"] = sum(1 for r in summary["rows"]
                               if r["agreement"] is None)
    json.dump(summary, open(out, "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)
    print(json.dumps({k: summary[k] for k in
                      ("sentences", "k", "mean_agreement", "unanimous",
                       "no_answer")}, ensure_ascii=False, indent=1))
    print("->", out)


if __name__ == "__main__":
    main()
