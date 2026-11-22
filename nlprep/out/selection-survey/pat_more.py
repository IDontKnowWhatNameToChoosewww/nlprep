#!/usr/bin/env python3
"""Continue the pattern survey: unmatched statements, pattern overlap, anaphora.

Reads the same raw data as pat_mine.py (100 papers) and the pattern list from it.
Writes /tmp/pat_more.json.
"""
import importlib.util
import json
import re
import sys
from collections import Counter, defaultdict

sys.path.insert(0, "/tmp")
spec = importlib.util.spec_from_file_location(
    "pat_mine", "/home/roger/gted/nlprep/out/selection-survey/pat_mine.py")
pm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pm)          # runs the mining once; harmless

D, KEEP, comp = pm.D, pm.KEEP, pm.comp

# ---- per-sentence matched codes ---------------------------------------
matched = Counter()          # (paper, sid) -> list of codes
assertions = []              # kept statements
ctx = []
for pid, v in D.items():
    for s in v["sentences"]:
        pu = pm.purpose(s["env"])
        low = s["text"].lower()
        codes = [c for c, _n, _k, rx in comp if rx.search(low)]
        matched[(pid, s["sid"])] = codes
        if pu in KEEP:
            assertions.append((pid, s, codes))
        elif pu == "prose":
            ctx.append((pid, s, codes))

# ---- 1. statements no pattern covers ---------------------------------
other = [(pid, s) for pid, s, codes in assertions if not codes]
print("kept sentences:", len(assertions), "| unmatched:", len(other), "| %.1f%%"
      % (100.0 * len(other) / max(1, len(assertions))))

heads = Counter()
HEAD_RE = [
    ("By … / preposition", r"^(by|for|from|in|on|under|with|at|to|after|before|since|because|using|via)\b"),
    ("formula first", r"^math\d+"),
    ("Write/Denote/Set", r"^(write|denote|set|put|define|let)\b"),
    ("X is/are", r"^[a-z].{0,60}\b(is|are|was|were)\b"),
    ("If/Then/Suppose", r"^(if|then|suppose|assume|when)\b"),
    ("The/A/Any", r"^(the|a|an|any|every|each|all)\b"),
    ("sentence starts with a verb", r"^(take|choose|consider|note|observe|recall|see|apply)\b"),
    ("quoted/other", r".*"),
]
for pid, s in other:
    low = s["text"].lower()
    for name, pat in HEAD_RE:
        if re.search(pat, low):
            heads[name] += 1
            break

# ---- 2. overlap between the fuzzy patterns ---------------------------
pairs = Counter()
for pid, s, codes in assertions:
    cs = sorted(set(codes))
    for i in range(len(cs)):
        for j in range(i + 1, len(cs)):
            pairs[(cs[i], cs[j])] += 1
top_pairs = pairs.most_common(12)

# ---- 3. anaphora and scope signals -----------------------------------
ana = Counter()
ana_units = set()
multi_q = 0
qs = Counter()
QCODES = {"Q1", "Q2", "Q3", "Q4", "Q5", "Q6", "Q7", "Q8", "Q9", "Q10", "Q11"}
for pid, s, codes in assertions:
    low = s["text"].lower()
    m = re.match(r"^(it|this|these|those|such|here|there|the latter|the former)\b", low)
    if m:
        ana[m.group(1)] += 1
        ana_units.add((pid, s["unit"].split("/item")[0]))
    nq = len(set(codes) & QCODES)
    if nq >= 2:
        multi_q += 1
        qs[tuple(sorted(set(codes) & QCODES))] += 1

out = {
    "kept_sentences": len(assertions),
    "ctx_sentences": len(ctx),
    "unmatched": len(other),
    "unmatched_heads": dict(heads),
    "top_overlaps": [["%s+%s" % p, n] for p, n in top_pairs],
    "anaphora_openings": dict(ana),
    "anaphora_units": len(ana_units),
    "sentences_with_2plus_quantifiers": multi_q,
    "quantifier_pairs": [["+".join(p), n] for p, n in qs.most_common(6)],
}
print(json.dumps(out, ensure_ascii=False, indent=1))
json.dump(out, open("/tmp/pat_more.json", "w"), ensure_ascii=False, indent=1)
