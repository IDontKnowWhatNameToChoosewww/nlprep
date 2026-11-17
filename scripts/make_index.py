import csv, json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.environ.get("GTED_NEWARTICLE") or os.path.join(ROOT, "newarticle")
WORK = os.path.dirname(os.path.abspath(__file__))

rows = []
missing = []
for name in sorted(os.listdir(OUT)):
    p = os.path.join(OUT, name)
    mp = os.path.join(p, "meta.json")
    if not os.path.isdir(p):
        continue
    if not os.path.exists(mp):
        missing.append(name)
        continue
    m = json.load(open(mp, encoding="utf-8"))
    texs = [t for t in m.get("tex_files", [])]
    total = sum(os.path.getsize(os.path.join(p, t)) for t in texs if os.path.exists(os.path.join(p, t)))
    rows.append({
        "arxiv_id": m["arxiv_id"],
        "journal": "; ".join(m["journals"]),
        "year": (m.get("publication_date") or "")[:4],
        "publication_date": m.get("publication_date"),
        "title": m["title"],
        "authors": "; ".join(m.get("authors") or []),
        "doi": m.get("doi"),
        "volume": m.get("volume"),
        "pages": "-".join([x for x in (m.get("pages") or []) if x]),
        "n_tex": len(texs),
        "tex_bytes": total,
        "main_tex": texs[0] if texs else "",
        "arxiv_url": m["arxiv_url"],
    })

rows.sort(key=lambda r: (r["journal"], r["year"], r["arxiv_id"]))
csvp = os.path.join(ROOT, "newarticle_index.csv")
if not rows:
    # an empty csv looks like a complete index with no papers.  Refuse, and do
    # not touch the file that is there: the corpus has no meta.json left, so
    # this is the expected state today, not an error to paper over.
    print("no rows: %d directories scanned, %d without meta.json "
          "-- csv not written"
          % (len([n for n in os.listdir(OUT)
                  if os.path.isdir(os.path.join(OUT, n))]), len(missing)))
    if missing:
        with open(os.path.join(WORK, "index_missing.txt"), "w",
                  encoding="utf-8") as f:
            f.write("\n".join(missing) + "\n")
        print("missing list: %s/index_missing.txt" % WORK)
    raise SystemExit(2)
tmp = csvp + ".tmp"
with open(tmp, "w", encoding="utf-8-sig", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)
os.replace(tmp, csvp)
print("papers=%d missing_meta=%d rows=%d csv=%s"
      % (len(rows), len(missing), len(rows), csvp))
print("total tex MB=%.1f" % (sum(r["tex_bytes"] for r in rows) / 1e6))

import collections
c = collections.Counter(r["journal"] for r in rows)
for k, v in c.most_common():
    print("%-45s %d" % (k, v))
y = collections.Counter(r["year"] for r in rows)
print(sorted(y.items()))
if missing:
    with open(os.path.join(WORK, "index_missing.txt"), "w",
              encoding="utf-8") as f:
        f.write("\n".join(missing) + "\n")
    print("missing=%d (first 20): %s" % (len(missing), missing[:20]))
    print("full list: %s/index_missing.txt" % WORK)
