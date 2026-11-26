import io
import json
import re

GT = "/home/roger/gted/nlprep"
INV = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
MP = GT + "/data/selection_markers.json"
markers = json.load(open(MP, encoding="utf-8"))
have = {m["regex"] for m in markers}

# explicit phrase -> kind; anything not here and not covered by a specific
# first-word rule is dropped (no role mapping)
EXPLICIT = {
    "we have": "conclusion", "we get": "conclusion", "we obtain": "conclusion",
    "we deduce": "conclusion", "we conclude": "conclusion",
    "we claim": "conclusion", "we show": "conclusion", "we prove": "conclusion",
    "we see": "continuation", "we note": "continuation",
    "we remark": "continuation", "we use": "continuation",
    "we need": "continuation", "we may": "continuation",
    "we can": "continuation", "we will": "leadin", "we now": "leadin",
    "we first": "leadin", "we also": "continuation", "we further": "continuation",
    "it follows": "conclusion", "it remains": "continuation",
    "it suffices": "continuation", "it is easy": "continuation",
    "it is clear": "continuation", "it is well known": "continuation",
    "there is": "conclusion", "there are": "conclusion",
    "there exists": "conclusion", "there exist": "conclusion",
    "one can": "continuation", "one obtains": "conclusion",
    "one has": "conclusion",
    "for any": "premise", "for all": "premise", "for each": "premise",
    "for every": "premise", "for some": "premise",
    "by the": "conclusion", "by lemma": "conclusion",
    "by theorem": "conclusion", "by proposition": "conclusion",
    "by corollary": "conclusion", "by ref": "conclusion",
    "in particular": "continuation", "in addition": "continuation",
    "in other words": "continuation", "in general": "continuation",
    "in fact": "continuation", "in this section": "context",
    "in this paper": "context", "in the sequel": "context",
    "on the other hand": "continuation", "on the contrary": "continuation",
    "as above": "continuation", "as before": "continuation",
    "as usual": "continuation", "as a result": "conclusion",
    "as a consequence": "conclusion", "as required": "conclusion",
    "as desired": "conclusion",
    "the following": "leadin", "the above": "continuation",
    "to prove": "leadin", "to show": "leadin",
    "such that": None, "so that": None,
    "let us": "premise", "suppose that": "premise", "assume that": "premise",
    "given that": "premise", "without loss": "premise",
    "note that": "continuation", "observe that": "continuation",
    "recall that": "continuation", "notice that": "continuation",
    "remark that": "continuation",
    "define": "definition", "we define": "definition",
    "throughout this paper": "convention", "throughout the paper": "convention",
    "from now on": "convention", "unless otherwise": "convention",
}
SPECIFIC_FIRST = {"let": "premise", "assume": "premise", "suppose": "premise",
                  "fix": "premise", "choose": "premise", "take": "premise",
                  "consider": "premise", "given": "premise",
                  "then": "conclusion", "hence": "conclusion",
                  "therefore": "conclusion", "thus": "conclusion",
                  "consequently": "conclusion", "define": "definition",
                  "denote": "definition", "throughout": "convention",
                  "henceforth": "convention"}
GENERIC = {"we", "it", "this", "there", "one", "they", "these", "those", "the",
           "a", "an", "in", "on", "of", "and", "is", "are", "as", "for", "by",
           "so", "now", "to", "with", "at", "from", "that", "such"}

added = []
seen = set()
for key in ("conn", "open2", "open3"):
    for phrase, n in sorted((INV.get(key) or {}).items(), key=lambda kv: -kv[1]):
        phrase = phrase.strip()
        if phrase in seen or n < 200 or len(phrase.split()) < 2:
            continue
        seen.add(phrase)
        rx = "^" + re.escape(phrase) + r"\b"
        if any(rx in h for h in have):
            continue
        kind = EXPLICIT.get(phrase)
        if kind is None:
            words = phrase.split()
            if words[0] in SPECIFIC_FIRST and words[0] not in GENERIC:
                kind = SPECIFIC_FIRST[words[0]]
            elif words[0] in SPECIFIC_FIRST and words[0] in GENERIC:
                kind = SPECIFIC_FIRST[words[0]]
            else:
                continue
        if kind is None:
            continue
        ident = "cand-" + re.sub(r"[^a-z0-9]+", "-", phrase).strip("-")
        markers.append({"id": ident, "kind": kind, "position": "initial",
                        "regex": rx, "meaning": "全语料普查候选",
                        "example": phrase, "certainty": "candidate",
                        "source": "全语料普查（2026-11-26）",
                        "condition": "", "s4": "pending", "s5": "pending"})
        have.add(rx)
        added.append((phrase, n, kind))

json.dump(markers, open(MP, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(MP, "a", encoding="utf-8").write("\n")
print("added candidates:", len(added), "| total:", len(markers))
print("top added:", added[:12])
