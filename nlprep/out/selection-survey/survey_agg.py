import json, re, collections, sys
sys.path.insert(0, "/tmp")
from survey_keep import purpose
D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
R = {}                       # results to dump
tot = collections.Counter()
env_purpose = collections.Counter(); env_names = collections.defaultdict(collections.Counter)
units_by_purpose = collections.defaultdict(list)     # purpose -> list of (pid, [sentences])
prose_all = []
for pid, v in D.items():
    S = v["sentences"]; tot["papers"] += 1; tot["sentences"] += len(S)
    units = collections.OrderedDict()
    for s in S:
        base = s["unit"].split("/item")[0]
        units.setdefault(base, []).append(s)
    for base, ss in units.items():
        env = ss[0]["env"]
        pu = purpose(env)
        if pu == "item":            # a prose list: its env is item
            pu = "prose"
        env_purpose[pu] += len(ss)
        env_names[pu][env] += len(ss)
        units_by_purpose[pu].append((pid, ss))
    for s in S:
        if purpose(s["env"]) in ("prose", "item"):
            prose_all.append((pid, s))
R["totals"] = dict(tot)
R["sentences_by_purpose"] = env_purpose.most_common()
R["env_names"] = {k: c.most_common(25) for k, c in env_names.items()}
# ---------- statement units ----------
KEEP = ("assertion", "definition", "setup", "notation", "open")
def first_word_class(t):
    w = t.split()
    if not w: return "empty"
    t0 = t.lower()
    pats = [
        ("Let …", r"^let\b"), ("Suppose / Assume …", r"^(suppose|assume)\b"),
        ("For all / any / every / each …", r"^for (all|any|every|each)\b"), ("For <other> …", r"^for\b"),
        ("If …", r"^if\b"), ("Given …", r"^given\b"), ("Fix …", r"^fix\b"),
        ("There exists / There is …", r"^there (exist|exists|is|are)\b"),
        ("Then / Moreover / In particular …", r"^(then|moreover|in particular|furthermore|conversely|hence|thus|consequently)\b"),
        ("It / This / These …", r"^(it|this|these|they)\b"),
        ("We say / We call / We define …", r"^we (say|call|define|write|denote)\b"),
        ("A/An <noun> … is called / is said …", r"^(a|an)\b.*\b(is called|is said to be|is a|we call)\b"),
        ("The / A <noun> …", r"^(the|a|an)\b"),
        ("Under / With / In the setting …", r"^(under|with|in the setting|in the situation|as in)\b"),
        ("formula first", r"^(math|ref)\d+"),
        ("(i) / (a) item label", r"^\(?([ivx]+|[a-z]|\d+)[\).]"),
    ]
    for name, p in pats:
        if re.search(p, t0): return name
    return "other: " + w[0]
shape = collections.Counter(); shape_ex = collections.defaultdict(list)
nsent = collections.Counter(); has_items = 0; total_units = 0
inside = collections.Counter(); inside_ex = collections.defaultdict(list)
INSIDE = [
    ("then … (conclusion marker)", r"\bthen\b"),
    ("if and only if / iff", r"\b(if and only if|iff)\b"),
    ("the following are equivalent / hold", r"\bthe following (are equivalent|hold|statements|conditions)\b"),
    ("there exists / there is", r"\bthere (exists?|is|are)\b"),
    ("unique", r"\bunique(ly)?\b"),
    ("for all / any / every / each", r"\bfor (all|any|every|each)\b"),
    ("such that", r"\bsuch that\b"),
    ("satisfying / with", r"\b(satisfying|satisfies)\b"),
    ("is called / is said to be / we say", r"\b(is called|are called|is said to be|we say|we call)\b"),
    ("cites another result [cite:]", r"\[cite:"),
    ("refers to a label [ref:]", r"\[ref:"),
    ("not / no / does not", r"\b(not|no|never)\b"),
    ("at most / at least / finitely many", r"\b(at most|at least|finitely many|infinitely many)\b"),
    ("in particular", r"\bin particular\b"),
    ("where … (late definition)", r",?\s+where\b"),
    ("respectively", r"\brespectively\b"),
]
words_all = []
by_purpose_shapes = collections.defaultdict(collections.Counter)
for pu in KEEP:
    for pid, ss in units_by_purpose[pu]:
        total_units += 1
        nsent[min(len(ss), 6)] += 1
        has_items += any("/item" in s["unit"] for s in ss)
        k = first_word_class(ss[0]["text"])
        shape[(pu, k)] += 1; by_purpose_shapes[pu][k] += 1
        if len(shape_ex[(pu, k)]) < 3 and len(ss[0]["shown"]) < 230:
            shape_ex[(pu, k)].append((pid, ss[0]["env"], " ‖ ".join(x["shown"] for x in ss[:3])[:330]))
        joined = " ".join(x["shown"] for x in ss).lower()
        for name, p in INSIDE:
            if re.search(p, joined):
                inside[(pu, name)] += 1
                if len(inside_ex[(pu, name)]) < 2 and len(joined) < 260:
                    inside_ex[(pu, name)].append((pid, " ‖ ".join(x["shown"] for x in ss)[:260]))
        for s in ss: words_all.append(s["words"])
R["units"] = {"total": total_units, "sentences_per_unit": sorted(nsent.items()), "with_items": has_items}
R["units_by_purpose"] = {pu: len(units_by_purpose[pu]) for pu in units_by_purpose}
R["opening"] = {pu: by_purpose_shapes[pu].most_common() for pu in KEEP}
R["opening_examples"] = {"%s|%s" % k: v for k, v in shape_ex.items()}
R["inside"] = {pu: [(n, inside[(pu, n)]) for n, _ in INSIDE] for pu in KEEP}
R["inside_examples"] = {"%s|%s" % k: v for k, v in inside_ex.items()}
ws = sorted(words_all); R["words"] = {"n": len(ws), "median": ws[len(ws)//2], "p90": ws[int(len(ws)*.9)], "max": ws[-1]}
# ---------- context in prose ----------
CTX = [
    ("convention", r"^(throughout|henceforth|from now on|in this (section|paper|note|chapter)|in what follows|unless (otherwise )?stated|we (will )?(always )?assume (throughout|that all)|all .* are assumed)"),
    ("fix", r"^(fix|we fix|let us fix)\b"),
    ("prose definition (we say / is called …)", r"\b(we say|we call|is called|are called|is said to be|are said to be|is defined (to be|as)|we define|is termed|we refer to .* as)\b"),
    ("notation intro (Let / Denote / Write …)", r"^(let|denote|write|we write|we denote|we let|we use the notation|define)\b"),
]
ctx = collections.Counter(); ctx_ex = collections.defaultdict(list)
ctx_papers = collections.defaultdict(set)
for pid, s in prose_all:
    t = s["shown"]; tl = s["text"].lower()
    hit = False
    for name, p in CTX:
        if re.search(p, tl):
            ctx[name] += 1; ctx_papers[name].add(pid); hit = True
            if len(ctx_ex[name]) < 4 and len(t) < 200: ctx_ex[name].append((pid, t))
            break
    if not hit:
        f = D[pid]["formulas"]
        if any((f.get(x) or {}).get("defines") for x in s["formulas"]):
            n = "definition by formula (:=)"
            ctx[n] += 1; ctx_papers[n].add(pid)
            if len(ctx_ex[n]) < 4 and len(t) < 200: ctx_ex[n].append((pid, t))
R["prose_sentences"] = len(prose_all)
R["context"] = [(k, v, len(ctx_papers[k])) for k, v in ctx.most_common()]
R["context_examples"] = ctx_ex
# ---------- references from kept units ----------
labels = {}
for pid, v in D.items():
    for s in v["sentences"]:
        pass
refstat = collections.Counter(); ref_ex = []
for pu in KEEP:
    for pid, ss in units_by_purpose[pu]:
        F = D[pid]["formulas"]
        for s in ss:
            for fid in s["formulas"]:
                f = F.get(fid) or {}
                if f.get("kind") != "ref": continue
                if f.get("ref_kind") == "cite": refstat["cite (external result)"] += 1
                else:
                    t = (f.get("ref_target") or "").lower()
                    if re.match(r"(eq|e:|eqn|equation)", t): refstat["ref to an equation"] += 1
                    elif re.match(r"(thm|th|lem|lm|prop|pr|cor|co|def|df|dfn|defn|conj|claim|rem|ex)[:.\-_]", t): refstat["ref to a statement / definition"] += 1
                    elif re.match(r"(sec|ss|subsec|sect|s:|ch|app)", t): refstat["ref to a section"] += 1
                    else: refstat["ref, kind unknown from label"] += 1
R["refs_in_kept_units"] = refstat.most_common()
# anaphora: kept units whose first sentence opens with a pronoun or link word
ana = 0; ana_ex = []
for pu in KEEP:
    for pid, ss in units_by_purpose[pu]:
        if re.match(r"(it|this|these|they|then|moreover|in particular|furthermore|conversely|hence|thus|consequently)\b", ss[0]["text"].lower()):
            ana += 1
            if len(ana_ex) < 5: ana_ex.append((pid, ss[0]["env"], ss[0]["shown"][:200]))
R["units_opening_with_link"] = ana; R["units_opening_with_link_examples"] = ana_ex
# titles
titles = collections.Counter(); title_ex = []
for pu in KEEP:
    for pid, ss in units_by_purpose[pu]:
        t = ss[0].get("title")
        if t:
            k = "cited source in title" if re.search(r"cite|\[|et al|[A-Z][a-z]+(,| and)", t) else "named result" if re.search(r"(theorem|lemma|conjecture|principle|formula|criterion)", t, re.I) else "other title"
            titles[k] += 1
            if len(title_ex) < 6: title_ex.append((pid, ss[0]["env"], t[:80]))
R["titles"] = titles.most_common(); R["title_examples"] = title_ex
# footnotes
fn = collections.Counter(); fn_ex = []
for pid, v in D.items():
    for t in v["footnotes"]:
        fn["footnotes"] += 1
        if re.search(r"\b(we (denote|write|use)|denotes|stands for|is defined|we call|means that|notation)\b", t, re.I):
            fn["footnotes that define notation"] += 1
            if len(fn_ex) < 5: fn_ex.append((pid, t[:180]))
    if v["footnotes"]: fn["papers with footnotes"] += 1
R["footnotes"] = dict(fn); R["footnote_examples"] = fn_ex
json.dump(R, open("/tmp/survey_keep_agg.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps({k: R[k] for k in ("totals", "sentences_by_purpose", "units", "units_by_purpose", "words", "prose_sentences", "context", "refs_in_kept_units", "units_opening_with_link", "titles", "footnotes")}, ensure_ascii=False, indent=0)[:4000])
