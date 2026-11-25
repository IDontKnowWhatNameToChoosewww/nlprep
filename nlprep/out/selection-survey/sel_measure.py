"""Selection-relevant measurements on /tmp/sel100 (current splitter)."""
import json, os, re, collections, sys

OUT = "/tmp/sel100"
papers = open("/home/roger/gted/nlprep/out/selection-survey/papers.txt").read().split()

PURPOSE = [
    ("assertion",  r"theorem|lemma|proposition|corollary|claim|fact|observation|property|statement|principle|sublemma|addendum|scholium|criterion|formula"),
    ("definition", r"definition|construction|defn"),
    ("setup",      r"assumption|hypothes|setup|set-up|setting|situation|standing|condition"),
    ("notation",   r"notation|convention|terminolog"),
    ("open",       r"conjecture|question|problem|exercise|open"),
    ("remark",     r"remark|example|note|warning|caution|digression|comment"),
    ("proof",      r"^proof"),
]
KEEP = {"assertion", "definition", "setup", "notation", "open"}
def purpose(env):
    e = (env or "").lower().rstrip("*")
    if e in ("prose", "item", ""): return "prose"
    if e in ("caption", "footnote"): return e
    for name, pat in PURPOSE:
        if re.search(pat, e): return name
    return "other"

CONTEXT = re.compile(r"^(?:let|denote|write|define|fix|throughout|henceforth|from now on|unless otherwise)\b|\bwe say\b|\bis called\b", re.I)
CONVENTION = re.compile(r"^(?:throughout|henceforth|from now on|unless otherwise stated)\b", re.I)

def load(pid):
    d = os.path.join(OUT, pid)
    p = os.path.join(d, "sentences.jsonl")
    if not os.path.exists(p): return None
    S = [json.loads(l) for l in open(p, encoding="utf-8")]
    F = json.load(open(os.path.join(d, "formulas.json"), encoding="utf-8"))
    F = F["formulas"] if isinstance(F, dict) else F
    cb = os.path.join(d, "content_blocks.json")
    B = json.load(open(cb, encoding="utf-8")) if os.path.exists(cb) else []
    B = B.get("content_blocks", B) if isinstance(B, dict) else B
    st = json.load(open(os.path.join(d, "split_status.json"), encoding="utf-8"))
    return S, F, B, st

T = collections.Counter()
per = {}
other_envs = collections.Counter()
unres_kind = collections.Counter()
whole_pending = []
for pid in papers:
    r = load(pid)
    if r is None:
        whole_pending.append((pid, "no output")); continue
    S, F, B, st = r
    T["papers_ok"] += 1
    T["sentences"] += len(S)
    if len(S) < 10:
        reasons = sorted({b.get("reason") for b in B if b.get("status") == "pending"})
        whole_pending.append((pid, "%d sentences; %s" % (len(S), ",".join(map(str, reasons)))))
    T["content_kind:" + "prose"] += sum(1 for s in S if s.get("content_kind", "prose") == "prose")
    T["content_kind:formula_only"] += sum(1 for s in S if s.get("content_kind") == "formula_only")
    T["content_kind:reference_only"] += sum(1 for s in S if s.get("content_kind") == "reference_only")
    T["has_section_scope"] += sum(1 for s in S if s.get("section_scope"))
    T["has_enclosing_units"] += sum(1 for s in S if s.get("enclosing_units"))
    # units
    units = collections.OrderedDict()
    for s in S:
        units.setdefault(s["unit"], []).append(s)
    props = collections.OrderedDict()   # rule 1: merge /item inside statement envs only
    for u, ss in units.items():
        pu = purpose(ss[0].get("env"))
        base = re.sub(r"/item\d+$", "", u)
        if pu in KEEP and base != u:
            T["stmt_item_units"] += 1
            props.setdefault(base, {"purpose": pu, "sents": [], "items": 0})
            props[base]["sents"] += ss; props[base]["items"] += 1
        elif pu in KEEP:
            props.setdefault(u, {"purpose": pu, "sents": [], "items": 0})
            props[u]["sents"] += ss
        elif pu == "prose" and base != u:
            T["prose_item_units"] += 1
        if pu == "other":
            other_envs[(ss[0].get("env") or "").lower()] += 1
    T["propositions"] += len(props)
    for v in props.values():
        T["prop:" + v["purpose"]] += 1
        T["prop_sentences"] += len(v["sents"])
        if v["items"]: T["prop_with_items"] += 1
        if any("introduction" in " ".join(map(str, s.get("section_scope") or [])).lower()
               or "introduction" in (s.get("section") or "").lower() for s in v["sents"][:1]):
            T["prop_in_intro"] += 1
    # rule 5 / 6: prose context
    for s in S:
        if purpose(s.get("env")) == "prose":
            if CONTEXT.search(s["text"]): T["prose_context"] += 1
            if CONVENTION.search(s["text"]): T["prose_convention"] += 1
    # rule 7: references
    unit_ids = set(units)
    labels = {f.get("label") for f in F if f.get("label")}
    T["formula_labels"] += len(labels)
    for f in F:
        if f["kind"] != "ref": continue
        rk = f.get("ref_kind") or "ref"
        if rk not in ("ref",):
            T["refs_other:" + rk] += 1; continue
        targets = [t.strip() for t in (f.get("ref_target") or "").split(",") if t.strip()]
        rr = {x.get("label") for x in (f.get("resolved_references") or []) if isinstance(x, dict)}
        for t in targets:
            T["ref_targets"] += 1
            if t in unit_ids: T["ref:unit"] += 1
            elif any(u.startswith(t + "/") for u in unit_ids): T["ref:unit_item"] += 1
            elif t in rr or t in labels: T["ref:formula"] += 1
            else:
                T["ref:unresolved"] += 1
                k = re.match(r"([A-Za-z]+)[:.\-_]", t)
                unres_kind[(k.group(1).lower() if k else "(no prefix)")] += 1
    # rule 10: footnotes
    T["blocks"] += len(B)
    for b in B:
        T["block:%s/%s" % (b.get("kind"), b.get("status"))] += 1

print("=== 范围")
print("papers ok %d / %d, sentences %d" % (T["papers_ok"], len(papers), T["sentences"]))
print("整篇或几乎整篇没切出来:", len(whole_pending))
for p, why in whole_pending: print("   ", p, why[:120])
print("\n=== content_kind")
for k in ("prose", "formula_only", "reference_only"): print("  %-15s %d" % (k, T["content_kind:" + k]))
print("\n=== 结构字段")
print("  section_scope 非空 %d / enclosing_units 非空 %d" % (T["has_section_scope"], T["has_enclosing_units"]))
print("\n=== 规则 1/2/3：命题")
print("  命题数 %d（句子 %d），带条目 %d；陈述环境里的 /item 单元 %d；正文里的 /item 单元 %d（不并入）" % (
    T["propositions"], T["prop_sentences"], T["prop_with_items"], T["stmt_item_units"], T["prose_item_units"]))
for k in ("assertion", "definition", "setup", "notation", "open"): print("    %-10s %d" % (k, T["prop:" + k]))
print("  用途归不了类的单元 %d，环境名前 15：%s" % (sum(other_envs.values()), other_envs.most_common(15)))
print("  在 Introduction 里的命题 %d" % T["prop_in_intro"])
print("\n=== 规则 5/6：正文上下文")
print("  上下文候选句 %d，其中约定句 %d" % (T["prose_context"], T["prose_convention"]))
print("\n=== 规则 7：引用闭包（\\ref 类）")
n = T["ref_targets"] or 1
for k in ("unit", "unit_item", "formula", "unresolved"):
    print("  %-12s %6d  %5.1f%%" % (k, T["ref:" + k], 100.0 * T["ref:" + k] / n))
print("  公式标签总数 %d；其它引用类型 %s" % (T["formula_labels"], {k[11:]: v for k, v in T.items() if k.startswith("refs_other:")}))
print("  对不上的前缀：", unres_kind.most_common(12))
print("\n=== 规则 10：内容块")
print("  ", {k[6:]: v for k, v in sorted(T.items()) if k.startswith("block:")})
json.dump({"totals": T, "whole_pending": whole_pending, "other_envs": other_envs.most_common(40),
           "unresolved_prefix": unres_kind.most_common(40)}, open(OUT + "/_measure.json", "w"), indent=1, ensure_ascii=False)
