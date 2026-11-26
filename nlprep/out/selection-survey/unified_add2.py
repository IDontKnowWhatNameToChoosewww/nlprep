import io
import json
import re

GT = "/home/roger/gted/nlprep"
MP = GT + "/data/selection_markers.json"
markers = json.load(open(MP, encoding="utf-8"))
# drop the batch we just added, then re-add with a proper duplicate check
markers = [m for m in markers if m.get("source") != "全语料普查（2026-11-26）"]


def phrase_of(rx):
    s = rx
    if s.startswith("^"):
        s = s[1:]
    s = s.replace("\\b", "")
    s = re.sub(r"\\(.)", r"\1", s)
    return s.strip()


existing = {phrase_of(m["regex"]) for m in markers}
INV = json.load(open(GT + "/out/selection-survey/markers_inventory_all.json",
                     encoding="utf-8"))
exec(open(GT + "/out/selection-survey/unified_add.py", encoding="utf-8")
     .read().split("added = []")[0].split("MP = ")[0]) if False else None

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
    "it is clear": "continuation", "there is": "conclusion",
    "there are": "conclusion", "there exists": "conclusion",
    "there exist": "conclusion", "one can": "continuation",
    "one obtains": "conclusion", "one has": "conclusion",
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

added, seen = [], set()
for key in ("conn", "open2", "open3"):
    for phrase, n in sorted((INV.get(key) or {}).items(), key=lambda kv: -kv[1]):
        phrase = phrase.strip()
        if phrase in seen or n < 200 or len(phrase.split()) < 2:
            continue
        seen.add(phrase)
        if phrase in existing:
            continue
        kind = EXPLICIT.get(phrase)
        if kind is None:
            kind = SPECIFIC_FIRST.get(phrase.split()[0])
            if kind is None:
                continue
        ident = "cand-" + re.sub(r"[^a-z0-9]+", "-", phrase).strip("-")
        markers.append({"id": ident, "kind": kind, "position": "initial",
                        "regex": "^" + re.escape(phrase) + r"\b",
                        "meaning": "全语料普查候选", "example": phrase,
                        "certainty": "candidate",
                        "source": "全语料普查（2026-11-26）",
                        "condition": "", "s4": "pending", "s5": "pending"})
        existing.add(phrase)
        added.append((phrase, n, kind))
json.dump(markers, open(MP, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(MP, "a", encoding="utf-8").write("\n")
print("added:", len(added), "| total:", len(markers),
      "| certain:", sum(1 for m in markers if m["certainty"] == "certain"),
      "| candidate:", sum(1 for m in markers if m["certainty"] == "candidate"))
print("added list:", [a[0] for a in added])
