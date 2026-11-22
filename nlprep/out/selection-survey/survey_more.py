import json, re, collections, sys
sys.path.insert(0, "/tmp")
from survey_keep import purpose
D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
R = json.load(open("/tmp/survey_keep_agg.json", encoding="utf-8"))
print("footnote examples:", R["footnote_examples"][:4])
print("titles:", R["title_examples"][:6])
print("link openings:", R["units_opening_with_link_examples"][:4])
# how many kept units are followed by a proof? how many papers have each purpose?
pap = collections.defaultdict(set); main_thm = collections.Counter()
for pid, v in D.items():
    for s in v["sentences"]:
        pap[purpose(s["env"])].add(pid)
        if (s.get("title") or "") and re.search(r"main", s.get("title") or "", re.I): main_thm[pid] += 1
print("papers containing each purpose:", {k: len(v) for k, v in pap.items()})
# intro restated theorems: assertion units in the first section titled Introduction
intro = collections.Counter()
for pid, v in D.items():
    U = collections.OrderedDict()
    for s in v["sentences"]: U.setdefault(s["unit"].split("/item")[0], []).append(s)
    for base, ss in U.items():
        if purpose(ss[0]["env"]) == "assertion":
            intro["intro" if re.match(r"(?i)\s*introduction", ss[0]["section"] or "") else "body"] += 1
print("assertion units in Introduction vs body:", dict(intro))
# where … late definition: examples
ex = []
for pid, v in D.items():
    for s in v["sentences"]:
        if purpose(s["env"]) == "assertion" and re.search(r",\s+where\b", s["text"]) and len(s["shown"]) < 220 and len(ex) < 3:
            ex.append((pid, s["shown"]))
print("where-examples:", ex)
# convention scope examples (Throughout ...)
cv = []
for pid, v in D.items():
    for s in v["sentences"]:
        if purpose(s["env"]) in ("prose",) and re.match(r"(?i)(throughout|henceforth|from now on|unless otherwise)", s["text"]) and len(s["shown"]) < 200 and len(cv) < 5:
            cv.append((pid, s["section"][:30], s["shown"]))
print("conventions:", cv)
cnt = sum(1 for pid, v in D.items() for s in v["sentences"] if purpose(s["env"]) == "prose" and re.match(r"(?i)(throughout|henceforth|from now on|unless otherwise)", s["text"]))
cnt2 = sum(1 for pid, v in D.items() for s in v["sentences"] if purpose(s["env"]) == "prose" and re.match(r"(?i)in this (section|paper|note|chapter)", s["text"]))
print("Throughout/Henceforth/From now on/Unless:", cnt, "| In this section/paper:", cnt2)
