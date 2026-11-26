import io
import json
import re

GT = "/home/roger/gted/nlprep"
MP = GT + "/data/selection_markers.json"
markers = json.load(open(MP, encoding="utf-8"))
markers = [m for m in markers if m.get("source") != "全语料普查（2026-11-26）"]
INV = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
STOP = {"the", "a", "an", "and", "or", "of", "to", "in", "on", "for", "by",
        "with", "is", "are", "was", "were", "has", "have", "had", "be", "been",
        "we", "they", "it", "this", "that", "these", "those", "where", "when",
        "if", "then", "so", "as", "at", "from", "such", "math", "ref"}
MAP = {
    "we can": "continuation", "we use": "continuation", "we see": "continuation",
    "we note": "continuation", "we remark": "continuation",
    "we need": "continuation", "we also": "continuation",
    "we further": "continuation", "we may": "continuation",
    "we prove": "conclusion", "we show": "conclusion",
    "there is": "conclusion", "there are": "conclusion",
    "there exists": "conclusion", "there exist": "conclusion",
    "for any": "premise", "for all": "premise", "for each": "premise",
    "for some": "premise", "for every": "premise",
    "one can": "continuation", "one has": "conclusion",
    "it suffices": "continuation", "it is easy": "continuation",
    "it is clear": "continuation", "it remains": "continuation",
    "as above": "continuation", "as before": "continuation",
    "as desired": "conclusion", "as required": "conclusion",
    "given that": "premise", "suppose that": "premise",
    "assume that": "premise", "let us": "premise",
    "in fact": "continuation", "in general": "continuation",
    "in this paper": "context", "in this section": "context",
    "in the sequel": "context", "the above": "continuation",
    "the following": "leadin", "on the contrary": "continuation",
    "by lemma": "conclusion", "by theorem": "conclusion",
    "by proposition": "conclusion", "by corollary": "conclusion",
    "by ref": "conclusion", "by the": "conclusion",
    "to show": "leadin", "to prove": "leadin",
    "consider the": "premise", "define the": "definition",
    "denote by": "definition", "fix a": "premise", "given a": "premise",
    "let us now": "premise", "then the following": "leadin",
}
added, dropped = [], 0
seen = set()
for key in ("conn", "open2", "open3"):
    for phrase, n in sorted((INV.get(key) or {}).items(), key=lambda kv: -kv[1]):
        phrase = phrase.strip()
        if phrase in seen or n < 500 or len(phrase.split()) < 2:
            continue
        seen.add(phrase)
        words = phrase.split()
        if any(w in ("math", "ref") for w in words):
            dropped += 1
            continue
        if words[-1] in STOP:
            dropped += 1
            continue
        if phrase in {m["example"] for m in markers}:
            continue
        kind = MAP.get(phrase)
        if kind is None:
            dropped += 1
            continue
        markers.append({"id": "cand-" + re.sub(r"[^a-z0-9]+", "-", phrase).strip("-"),
                        "kind": kind, "position": "initial",
                        "regex": "^" + re.escape(phrase) + r"\b",
                        "meaning": "全语料普查候选", "example": phrase,
                        "certainty": "candidate",
                        "source": "全语料普查（2026-11-26）",
                        "condition": "", "s4": "pending", "s5": "pending"})
        added.append(phrase)
json.dump(markers, open(MP, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(MP, "a", encoding="utf-8").write("\n")
print("added:", len(added), "| dropped:", dropped, "| total:", len(markers))
print("added:", added)
