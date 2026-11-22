#!/usr/bin/env python3
"""Survey part 2b: statement-scoped references and what they can resolve to."""
import json
import re
from collections import Counter, OrderedDict, defaultdict

D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
L = json.load(open("/tmp/survey_labels.json", encoding="utf-8"))
# labels per paper were not stored; recompute the statement label set is not
# possible here, so this script only reports what the raw data can see:
# how many refs a statement unit holds, and whether its target is known.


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


STATEMENT = {"assertion", "definition", "notation", "setup", "open", "remark"}
tot = Counter()
per_ref_kind = Counter()
targets = Counter()
per_paper = Counter()
for pid, v in D.items():
    units = OrderedDict()
    for s in v["sentences"]:
        units.setdefault(s["unit"].split("/item")[0], []).append(s)
    for base, ss in units.items():
        if purpose(ss[0]["env"]) not in STATEMENT:
            continue
        n = 0
        for s in ss:
            for fid in s.get("formulas") or []:
                f = v["formulas"].get(fid) or {}
                if f.get("kind") != "ref":
                    continue
                n += 1
                tot["refs"] += 1
                per_ref_kind[f.get("ref_kind") or "?"] += 1
                t = (f.get("ref_target") or "").strip()
                if not t:
                    targets["empty"] += 1
                elif f.get("ref_kind") in ("cite", "citep", "citet", "parencite"):
                    targets["external_cite"] += 1
                else:
                    targets["local_label"] += 1
        per_paper[pid] += n
        tot["units_with_refs"] += 1 if n else 0
        tot["refs_total_units"] += 1

out = {"statement_units": tot["refs_total_units"],
       "units_with_refs": tot["units_with_refs"],
       "refs_in_statement_units": tot["refs"],
       "by_ref_kind": dict(per_ref_kind),
       "target_class": dict(targets),
       "papers_with_refs": len(per_paper)}
print(json.dumps(out, ensure_ascii=False, indent=1))
json.dump(out, open("/tmp/survey_stmt_refs.json", "w"), ensure_ascii=False, indent=1)
