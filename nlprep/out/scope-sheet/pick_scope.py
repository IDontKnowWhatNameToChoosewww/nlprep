#!/usr/bin/env python3
"""Pick sentences that carry quantifiers, for a scope-judgement sheet.

Only statements (theorem-like environments), never running prose: a scope
question only makes sense on a sentence that asserts something.
"""
import json
import os
import re
import sys

ROOTS = ["/home/roger/gted/leanarticle/dev", "/home/roger/gted/leanarticle/test"]
ENVS = ("theorem", "proposition", "lemma", "corollary", "claim", "definition")
UNIV = re.compile(r"\b(for (?:every|each|all|any)|for any|every|each|"
                  r"arbitrary|all)\b", re.I)
EXIST = re.compile(r"\b(there (?:is|are|exists?)|exists?|some|unique)\b", re.I)
NEG = re.compile(r"\b(no|not|never|none)\b", re.I)

extra = sys.argv[1] if len(sys.argv) > 1 else None
roots = ROOTS + ([extra] if extra and os.path.isdir(extra) else [])

out = []
for root in roots:
    for pid in sorted(os.listdir(root)):
        path = os.path.join(root, pid, "out", "sentences.jsonl")
        if not os.path.exists(path):
            continue
        for line in open(path, encoding="utf-8"):
            if not line.strip():
                continue
            s = json.loads(line)
            if (s.get("env") or "") not in ENVS:
                continue
            text = s.get("text") or ""
            if len(text) < 45 or len(text) > 300:
                continue
            u, e = len(UNIV.findall(text)), len(EXIST.findall(text))
            if u + e < 2:
                continue
            if s.get("content_kind") in ("formula_only", "reference_only"):
                continue
            out.append({"paper": pid, "sid": s["sid"], "unit": s.get("unit"),
                        "env": s.get("env"), "text": text,
                        "univ": u, "exist": e, "neg": len(NEG.findall(text)),
                        "section": s.get("section")})
print("候选 %d 句" % len(out))
per = {}
for o in out:
    per.setdefault(o["paper"], []).append(o)
for p, lst in sorted(per.items()):
    print("  %-12s %d" % (p, len(lst)))
pick = []
for p, lst in sorted(per.items()):
    lst.sort(key=lambda o: (-(o["univ"] + o["exist"]), len(o["text"])))
    pick.extend(lst[:7])
os.makedirs("/home/roger/gted/nlprep/out/scope-sheet", exist_ok=True)
json.dump(pick, open("/home/roger/gted/nlprep/out/scope-sheet/candidates.json", "w"),
          ensure_ascii=False, indent=1)
print("取出 %d 句 -> out/scope-sheet/candidates.json" % len(pick))
for o in pick:
    print("  %-11s %-6s u%d e%d %s" % (o["paper"], o["sid"], o["univ"], o["exist"],
                                       o["text"][:80]))
