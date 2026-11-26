import json
import re

GT = "/home/roger/gted/nlprep"
P = GT + "/data/selection_markers.json"
INV = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
markers = json.load(open(P, encoding="utf-8"))

# a broader discourse-marker lexicon (PDTB-style + mathematical writing)
LEX = {
    # premise
    "provided that": "premise", "assuming that": "premise",
    "suppose for contradiction": "premise", "for the sake of contradiction": "premise",
    "by contradiction": "premise", "without loss of generality": "premise",
    "let us assume": "premise", "we may assume": "premise",
    "we can assume": "premise", "we shall assume": "premise",
    "if necessary": "premise", "if needed": "premise",
    "in either case": "premise", "in both cases": "premise",
    "in this case": "premise", "in the case": "premise",
    # conclusion
    "in view of": "conclusion", "in light of": "conclusion",
    "by virtue of": "conclusion", "thanks to": "conclusion",
    "as a consequence of": "conclusion", "as a result of": "conclusion",
    "it is known": "conclusion", "it is well known": "conclusion",
    "it is easy to see": "conclusion", "it is clear that": "conclusion",
    "we conclude that": "conclusion", "we deduce that": "conclusion",
    "this completes the proof": "conclusion", "as claimed": "conclusion",
    "as announced": "conclusion", "the claim follows": "conclusion",
    "the result follows": "conclusion", "we are done": "conclusion",
    "conversely": "conclusion", "respectively": None,
    # continuation
    "on the one hand": "continuation", "in contrast": "continuation",
    "by contrast": "continuation", "for instance": "continuation",
    "in summary": "continuation", "to summarize": "continuation",
    "more precisely": "continuation", "to be precise": "continuation",
    "in the same way": "continuation", "in a similar way": "continuation",
    "along the same lines": "continuation", "in particular case": "continuation",
    "it remains to": "continuation", "it suffices to": "continuation",
    "we now turn": "continuation", "we turn to": "continuation",
    "as a matter of fact": "continuation", "in addition to": "continuation",
    "apart from": "continuation", "besides": "continuation",
    # leadin
    "we proceed": "leadin", "we begin": "leadin", "we start": "leadin",
    "first we": "leadin", "next we": "leadin", "finally we": "leadin",
    "the remainder of": "leadin", "the rest of": "leadin",
    # context / convention
    "from now on we": "convention", "in what follows": "convention",
    "for the remainder": "convention", "in the rest": "convention",
    "as always": "convention", "by convention": "convention",
    # definition
    "we say that": "definition", "is defined as": "definition",
    "is defined to be": "definition", "we call": "definition",
    "we denote by": "definition",
    # drop
    "for example": None, "for instance example": None,
}

existing = {re.sub(r"\\(.)", r"\1", m["regex"].replace("\\b", "").lstrip("^"))
            for m in markers}
added, dropped = [], 0
seen = set()
for key in ("conn", "open2", "open3"):
    for phrase, n in sorted((INV.get(key) or {}).items(), key=lambda kv: -kv[1]):
        phrase = phrase.strip()
        if phrase in seen or n < 50:
            continue
        seen.add(phrase)
        if phrase in existing:
            continue
        kind = LEX.get(phrase)
        if kind is None and phrase not in LEX:
            continue
        if kind is None:
            dropped += 1
            continue
        markers.append({"id": "ex-" + re.sub(r"[^a-z0-9]+", "-", phrase).strip("-"),
                        "kind": kind, "position": "initial",
                        "regex": "^" + re.escape(phrase) + r"\b",
                        "meaning": "扩展词典候选", "example": phrase,
                        "certainty": "candidate",
                        "source": "全语料普查·扩展（2026-11-26）",
                        "condition": "", "s4": "pending", "s5": "pending"})
        added.append((phrase, n, kind))

json.dump(markers, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(P, "a", encoding="utf-8").write("\n")
print("added:", len(added), "| dropped:", dropped, "| total:", len(markers))
for a in added[:30]:
    print("  ", a)
