import json, re, collections, sys, random
sys.path.insert(0, "/tmp")
from survey_keep import purpose
D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
random.seed(7)
units = collections.defaultdict(list)
for pid, v in D.items():
    U = collections.OrderedDict()
    for s in v["sentences"]:
        U.setdefault(s["unit"].split("/item")[0], []).append(s)
    for base, ss in U.items():
        pu = purpose(ss[0]["env"])
        if ss[0]["env"] == "taller": pu = "taller"
        units[pu].append((pid, ss))
def show(ss, n=4, cut=260):
    return " ‖ ".join(x["shown"] for x in ss[:n])[:cut]
PATS = {
 "A1 Let … be … . Then …": lambda t: re.match(r"let\b", t[0]) and any(re.match(r"then\b", x) for x in t[1:]),
 "A2 Let … be …, then/and … (one sentence)": lambda t: re.match(r"let\b.*\b(then|and)\b", t[0]) and len(t) == 1,
 "A3 Suppose/Assume … . Then …": lambda t: re.match(r"(suppose|assume)\b", t[0]),
 "A4 If …, then …": lambda t: re.match(r"if\b", t[0]),
 "A5 For all/every … (quantified)": lambda t: re.match(r"for (all|any|every|each)\b", t[0]),
 "A6 There exists … (existence)": lambda t: re.match(r"there (exists?|is|are)\b", t[0]),
 "A7 The following are equivalent / items": lambda t: re.search(r"the following (are equivalent|hold|conditions)", " ".join(t)),
 "A8 X is/has … (bare assertion)": lambda t: re.match(r"(the|a|an|every|each)\b", t[0]) and not re.search(r"\bif\b", t[0]),
 "A9 formula-only claim": lambda t: re.match(r"(math)\d+", t[0]),
 "A10 Under the assumptions of / In the setting of …": lambda t: re.match(r"(under|in the (setting|situation)|with the (notation|assumptions)|as in)\b", t[0]),
 "A11 … if and only if …": lambda t: re.search(r"\b(if and only if|iff)\b", " ".join(t)),
}
DPATS = {
 "D1 Let … . We say / X is called … if …": lambda t: re.search(r"\b(we say|is called|are called|is said to be|we call)\b", " ".join(t)),
 "D2 A/An <noun> is … (definitional is)": lambda t: re.match(r"(a|an)\b", t[0]) and re.search(r"\b(is|are) (a|an)\b", t[0]),
 "D3 Let/We define/Define X := …": lambda t: re.search(r"\b(define|we define|let)\b", t[0]),
 "D4 Given …, … (parametrised)": lambda t: re.match(r"given\b", t[0]),
 "D5 item list of conditions": lambda t: len(t) > 1 and re.match(r"\(?([ivx]+|[a-z]|\d+)[\).]", t[1]),
}
out = {}
for name, f in list(PATS.items()):
    hits = [(pid, ss) for pid, ss in units["assertion"] if f([x["text"].lower() for x in ss])]
    pick = [h for h in hits if len(show(h[1])) < 260]
    random.shuffle(pick)
    out[name] = (len(hits), [(pid, ss[0]["env"], show(ss)) for pid, ss in pick[:3]])
for name, f in list(DPATS.items()):
    hits = [(pid, ss) for pid, ss in units["definition"] if f([x["text"].lower() for x in ss])]
    pick = [h for h in hits if len(show(h[1])) < 260]
    random.shuffle(pick)
    out[name] = (len(hits), [(pid, ss[0]["env"], show(ss)) for pid, ss in pick[:3]])
for pu in ("notation", "setup", "open"):
    pick = [(pid, ss) for pid, ss in units[pu] if len(show(ss)) < 260]
    random.shuffle(pick)
    out["X " + pu] = (len(units[pu]), [(pid, ss[0]["env"], show(ss)) for pid, ss in pick[:3]])
json.dump(out, open("/tmp/survey_keep_ex.json", "w"), ensure_ascii=False, indent=1)
for k, (n, ex) in out.items():
    print("\n%s  [%d units]" % (k, n))
    for e in ex: print("   %s (%s): %s" % e)
print("\ntotals:", {k: len(v) for k, v in units.items()})
