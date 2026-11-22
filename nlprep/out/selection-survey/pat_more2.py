#!/usr/bin/env python3
"""Second pass: unit-level coverage, the missing bare-subject pattern, anaphora."""
import importlib.util
import json
import re
import sys
from collections import Counter, OrderedDict

sys.path.insert(0, "/tmp")
spec = importlib.util.spec_from_file_location(
    "pat_mine", "/home/roger/gted/nlprep/out/selection-survey/pat_mine.py")
pm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pm)
D, KEEP, comp = pm.D, pm.KEEP, pm.comp

# sentence level
kept = 0
unmatched = 0
bare_subject = []       # "The X is …" with no placeholder in the subject
adjunct_first = []
imperative = []
ana = Counter()
twoq = 0
QCODES = {"Q1", "Q2", "Q3", "Q4", "Q5", "Q6", "Q7", "Q8", "Q9", "Q10", "Q11"}
units = OrderedDict()
for pid, v in D.items():
    for s in v["sentences"]:
        pu = pm.purpose(s["env"])
        base = s["unit"].split("/item")[0]
        if pu in KEEP:
            units.setdefault((pid, base), []).append(s)
        if pu not in KEEP:
            continue
        kept += 1
        low = s["text"].lower()
        codes = [c for c, _n, _k, rx in comp if rx.search(low)]
        if not codes:
            unmatched += 1
            if re.match(r"^(the|a|an|any|every|each|all)\b.{0,80}\b(is|are|was|were)\b", low) \
                    and "math" not in low.split(" is ")[0]:
                bare_subject.append((pid, s["text"][:120]))
            elif re.match(r"^(by|using|under|with|in|from|since|as)\b", low):
                adjunct_first.append((pid, s["text"][:120]))
            elif re.match(r"^(take|choose|consider|note|observe|recall|see|apply|write|denote)\b", low):
                imperative.append((pid, s["text"][:120]))
        if re.match(r"^(it|this|these|those|such|here|the latter|the former)\b", low):
            ana[re.match(r"^(it|this|these|those|such|here|the latter|the former)", low).group(1)] += 1
        if len(set(codes) & QCODES) >= 2:
            twoq += 1

unit_other = 0
unit_first_other = 0
for key, ss in units.items():
    first_codes = [c for c, _n, _k, rx in comp if rx.search(ss[0]["text"].lower())]
    if not first_codes:
        unit_first_other += 1
    if not any(any(rx.search(s["text"].lower()) for c, _n, _k, rx in comp) for s in ss):
        unit_other += 1

out = {
    "kept_sentences": kept,
    "unmatched_sentences": unmatched,
    "units": len(units),
    "units_first_sentence_unmatched": unit_first_other,
    "units_all_sentences_unmatched": unit_other,
    "bare_subject_no_formula": [len(bare_subject), bare_subject[:4]],
    "adjunct_first": [len(adjunct_first), adjunct_first[:3]],
    "imperative_first": [len(imperative), imperative[:3]],
    "anaphora": dict(ana),
    "two_quantifier_sentences": twoq,
}
print(json.dumps({k: (v[0] if isinstance(v, list) else v) for k, v in out.items()},
                 ensure_ascii=False, indent=1))
json.dump(out, open("/tmp/pat_more2.json", "w"), ensure_ascii=False, indent=1)
