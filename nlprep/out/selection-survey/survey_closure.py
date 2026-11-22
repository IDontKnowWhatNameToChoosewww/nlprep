#!/usr/bin/env python3
"""Survey part 2: the reference closure of a statement, and its context demand.

Reads /tmp/survey_keep_raw.json (survey_keep.py) -- no pipeline run needed.
Writes /tmp/survey_closure.json.
"""
import json
import re
from collections import Counter, OrderedDict, defaultdict

D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))

STATEMENT = {"assertion", "definition", "notation", "setup", "open", "remark"}


def purpose(env):
    e = (env or "").lower()
    if e in ("prose", "item", ""):
        return e or "prose"
    for name, pat in [
        ("assertion", r"theorem|lemma|proposition|corollary|claim|fact|observation|property|statement|principle|sublemma|addendum|scholium|criterion|formula"),
        ("definition", r"definition|construction|defn"),
        ("setup", r"assumption|hypothes|setup|set-up|setting|situation|standing|condition"),
        ("notation", r"notation|convention|terminolog"),
        ("open", r"conjecture|question|problem|exercise|open"),
        ("remark", r"remark|example|note|warning|caution|digression|comment|exercise"),
        ("proof", r"^proof"),
    ]:
        if re.search(pat, e):
            return name
    return "other"


out = {"papers": len(D)}
direct = Counter()          # statement units with 0,1,2... refs to other units
edges = 0
target_kind = Counter()     # what the reference points at (by target unit's purpose)
eq_targets = 0
unresolved = 0
stmt_units = 0
ctx_hits = Counter()
ctx_need = Counter()
ctx_sent_total = 0
CTX = re.compile(r"(?i)\b(we denote|we write|we call|we say|is called|is said to be|"
                 r"let .{0,40}\bdenote|throughout|henceforth|from now on|"
                 r"unless otherwise|we put|we set|we define|is defined as|"
                 r"for the rest of|in the sequel)")

for pid, v in D.items():
    sents = v["sentences"]
    forms = v["formulas"]
    units = OrderedDict()
    for s in sents:
        base = s["unit"].split("/item")[0]
        units.setdefault(base, []).append(s)
    # formula id -> unit, and label -> unit
    fid_unit, label_unit = {}, {}
    for base, ss in units.items():
        for s in ss:
            for fid in s.get("formulas") or []:
                fid_unit[fid] = base
                f = forms.get(fid) or {}
                if f.get("label"):
                    label_unit[f["label"]] = base
    for base, ss in units.items():
        pu = purpose(ss[0]["env"])
        if pu not in STATEMENT:
            continue
        stmt_units += 1
        targets = []
        for s in ss:
            for fid in s.get("formulas") or []:
                f = forms.get(fid) or {}
                if f.get("kind") != "ref":
                    continue
                tgt = (f.get("ref_target") or "").strip()
                if not tgt:
                    continue
                if tgt in label_unit:
                    targets.append(label_unit[tgt])
                elif f.get("ref_kind") in ("ref", "eqref", "cref", "Cref"):
                    unresolved += 1
        targets = [t for t in targets if t != base]
        direct[len(set(targets))] += 1
        edges += len(set(targets))
        # what kind of unit each target is
        for t in set(targets):
            env = units[t][0]["env"] if t in units else ""
            target_kind[purpose(env)] += 1
    # context sentences before each statement unit, same section
    by_section = defaultdict(list)
    for base, ss in units.items():
        by_section[(ss[0]["section"], base)] = ss
    order = list(units)
    for i, base in enumerate(order):
        ss = units[base]
        if purpose(ss[0]["env"]) not in STATEMENT:
            continue
        sec = ss[0]["section"]
        need = 0
        for j in range(i - 1, -1, -1):
            prev = units[order[j]]
            if prev[0]["section"] != sec:
                break
            env = prev[0]["env"]
            if purpose(env) == "prose" and CTX.search(prev[0]["text"]):
                need += 1
        ctx_need[min(need, 5)] += 1
        ctx_sent_total += need

out.update({
    "statement_units": stmt_units,
    "edges": edges,
    "refs_to_units": direct,
    "target_purpose": target_kind,
    "unresolved_refs": unresolved,
    "context_sentences_before": ctx_need,
    "context_sentences_total": ctx_sent_total,
})
json.dump(out, open("/tmp/survey_closure.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps(out, ensure_ascii=False, indent=1))
