#!/usr/bin/env python3
"""Survey: what do the sentences that must be kept look like?  100 papers from newarticle/."""
import sys, os, re, json, collections, multiprocessing as mp
sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
GTED = "/home/roger/gted"

PURPOSE = [
    ("assertion",  r"theorem|lemma|proposition|corollary|claim|fact|observation|property|statement|principle|sublemma|addendum|scholium|criterion|formula"),
    ("definition", r"definition|construction|defn"),
    ("setup",      r"assumption|hypothes|setup|set-up|setting|situation|standing|condition"),
    ("notation",   r"notation|convention|terminolog"),
    ("open",       r"conjecture|question|problem|exercise|open"),
    ("remark",     r"remark|example|note|warning|caution|digression|comment|exercise"),
    ("proof",      r"^proof"),
]
def purpose(env):
    e = (env or "").lower()
    if e in ("prose", "item", ""): return e or "prose"
    for name, pat in PURPOSE:
        if re.search(pat, e): return name
    return "other"

def render(s, by, limit=40):
    def f(m):
        r = by.get(m.group(0))
        if not r: return m.group(0)
        if r["kind"] == "ref":
            return "[%s:%s]" % (r.get("ref_kind") or "ref", (r.get("ref_target") or "")[:24])
        e = (r.get("expanded") or "").replace("\n", " ")
        return "$" + (e[:limit] + "…" if len(e) > limit else e) + "$"
    return re.sub(r"(?:MATH|REF)\d+", f, s)

def one(args):
    pid, tex = args
    try:
        import latex2nl as L, normalize as N
        L.use_canonical_names()
        src = N.read_source(tex)
        if not src.strip():
            return pid, {"error": "empty"}
        norm = N.Normalizer(paper=pid).normalize(src, N.local_styles(tex, src))
        c = L.LatexToNL(); c.canonical = True
        r = c.convert(norm)
        F = r["formulas"]; by = {f["id"]: f for f in F}
        S = r["sentences"]
        sents = []
        for s in S:
            sents.append({"sid": s["sid"], "unit": s["unit"], "env": s.get("env"), "section": s.get("section") or "",
                          "title": s.get("title"), "text": s["text"], "shown": render(s["text"], by),
                          "formulas": s["formulas"], "words": s.get("words") or len(s.get("tokens") or [])})
        forms = {f["id"]: {"kind": f["kind"], "role": f.get("role"), "label": f.get("label"),
                           "ref_kind": f.get("ref_kind"), "ref_target": f.get("ref_target"),
                           "defines": bool(re.search(r":=|\\coloneqq|=:|\\eqqcolon|\\stackrel\{\\mathrm\{def\}\}", f.get("expanded") or "")),
                           "top": (f.get("top_relation") or {}).get("symbol")} for f in F}
        raw = open(tex, encoding="utf-8", errors="replace").read()
        fns = re.findall(r"\\footnote\s*\{((?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*)\}", raw)
        return pid, {"sentences": sents, "formulas": forms, "footnotes": [" ".join(x.split())[:200] for x in fns]}
    except Exception as exc:
        return pid, {"error": repr(exc)[:200]}

def main():
    rows = {}
    with open(GTED + "/newarticle/manifest.tsv", encoding="utf-8") as fh:
        next(fh)
        for l in fh:
            p = l.rstrip("\n").split("\t")
            if len(p) >= 6: rows[p[0]] = p[5]
    ids = sorted(rows)[::56][:100]
    jobs = [(pid, "%s/newarticle/%s/%s" % (GTED, pid, rows[pid])) for pid in ids]
    with mp.Pool(16) as pool:
        out = dict(pool.map(one, jobs, chunksize=1))
    json.dump(out, open("/tmp/survey_keep_raw.json", "w"), ensure_ascii=False)
    print("papers", len(out), "| errors", sum(1 for v in out.values() if "error" in v))
    for k, v in out.items():
        if "error" in v: print("  ", k, v["error"])

if __name__ == "__main__":
    main()
