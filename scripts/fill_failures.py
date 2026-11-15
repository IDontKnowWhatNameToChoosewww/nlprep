import json, os, sys

HOME = os.path.expanduser("~")
OUT = os.path.join(HOME, "gted", "newarticle")
WORK = os.path.dirname(os.path.abspath(__file__))

recs = [json.loads(l) for l in open(os.path.join(WORK, "works.jsonl"), encoding="utf-8")]
by_id = {}
for r in recs:
    if r["arxiv_id"]:
        by_id.setdefault(r["arxiv_id"], []).append(r)

fails = [l.split("\t")[0] for l in open(os.path.join(WORK, "failures.txt"), encoding="utf-8").read().splitlines() if l.strip()]
for aid in fails:
    rec = by_id[aid][0]
    d = os.path.join(OUT, aid.replace("/", "_"))
    os.makedirs(d, exist_ok=True)
    meta = {
        "arxiv_id": aid, "arxiv_url": "https://arxiv.org/abs/" + aid,
        "doi": rec["doi"], "title": rec["title"], "authors": rec["authors"],
        "publication_date": rec["date"],
        "journals": [r["journal"] for r in by_id[aid]],
        "volume": rec["volume"], "issue": rec["issue"],
        "pages": [rec["first_page"], rec["last_page"]],
        "tex_files": [], "has_tex": False, "status": "arxiv source unavailable (e-print 404)",
    }
    json.dump(meta, open(os.path.join(d, "meta.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("filled", fails)
