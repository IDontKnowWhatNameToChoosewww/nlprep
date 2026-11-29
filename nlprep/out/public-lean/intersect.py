import json, os, re, collections, ast

OUT = "/home/roger/gted/nlprep/out/public-lean"
d = json.load(open(os.path.join(OUT, "site_papers.json"), encoding="utf-8"))
items = d if isinstance(d, list) else (d.get("papers") or list(d.values())[0])


def tags(it):
    t = it.get("tags")
    if isinstance(t, list):
        return t
    try:
        return ast.literal_eval(t or "[]")
    except Exception:
        return []


def base(i):
    return re.sub(r"v\d+$", "", str(i or ""))


T = collections.Counter()
tagc = collections.Counter()
for it in items:
    for t in tags(it):
        tagc[t] += 1
    T["all"] += 1
    if it.get("repo"):
        T["with repo"] += 1
print("Papers With Lean: %d 篇；有仓库 %d 篇" % (T["all"], T["with repo"]))
print("标签前 15:", tagc.most_common(15))
cats = collections.Counter((it.get("primary_category") or "") for it in items)
print("主分类前 10:", cats.most_common(10))

# 我们的语料
ours = {}
man = "/home/roger/gted/newarticle/manifest.tsv"
for line in open(man, encoding="utf-8"):
    c = line.rstrip("\n").split("\t")
    if c and re.match(r"^\d{4}\.\d{4,5}$", c[0]):
        ours[c[0]] = "newarticle"
for name in os.listdir("/home/roger/gted/articles"):
    if re.match(r"^\d{4}\.\d{4,5}$", name):
        ours.setdefault(name, "articles")
for name in os.listdir("/home/roger/gted/byhandarticles"):
    m = re.search(r"(\d{4}\.\d{4,5})", name)
    if m:
        ours.setdefault(m.group(1), "byhandarticles")
meta = "/home/roger/gted/meta.jsonl"
if os.path.exists(meta):
    for line in open(meta, encoding="utf-8"):
        try:
            r = json.loads(line)
        except ValueError:
            continue
        if r.get("arxiv_id"):
            ours.setdefault(base(r["arxiv_id"]), "meta")
print("\n我们语料里的 arXiv id: %d" % len(ours))

hit = [it for it in items if base(it.get("id")) in ours]
print("交集: %d 篇" % len(hit))
for it in hit:
    print("  %-12s %-14s repo=%s\n      %s\n      tags=%s\n      lean_note=%s"
          % (it["id"], ours[base(it["id"])], it.get("repo") or "-",
             it["title"][:90], tags(it), (it.get("lean_note") or "")[:140]))

# 只看"形式化这篇论文本身"的：有仓库、标签含 formalization、数学分类
math = [it for it in items if it.get("repo") and "formalization" in tags(it)
        and (it.get("primary_category") or "").startswith("math")]
print("\n有仓库 + 标签含 formalization + 主分类 math.*: %d 篇" % len(math))
json.dump({"total": len(items), "with_repo": T["with repo"],
           "corpus_ids": len(ours), "intersection": [it["id"] for it in hit],
           "math_formalization_with_repo": len(math)},
          open(os.path.join(OUT, "summary.json"), "w"), ensure_ascii=False, indent=1)
json.dump([{k: it.get(k) for k in ("id", "title", "published", "primary_category",
                                   "repo", "tags", "lean_note")} for it in math],
          open(os.path.join(OUT, "math_formalization_with_repo.json"), "w"),
          ensure_ascii=False, indent=1)
print("-> summary.json, math_formalization_with_repo.json")
