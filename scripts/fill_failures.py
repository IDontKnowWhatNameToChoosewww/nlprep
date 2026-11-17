import json, os, sys

# the checkout this script lives in, never a hard-coded home directory: moving
# the repository must not write a second corpus under ~/gted
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.environ.get("GTED_NEWARTICLE") or os.path.join(ROOT, "newarticle")
WORK = os.path.dirname(os.path.abspath(__file__))

recs = [json.loads(l) for l in open(os.path.join(WORK, "works.jsonl"), encoding="utf-8")]
by_id = {}
for r in recs:
    if r["arxiv_id"]:
        by_id.setdefault(r["arxiv_id"], []).append(r)

fail_path = os.path.join(WORK, "failures.txt")
if not os.path.exists(fail_path):
    sys.exit("no failures.txt in %s: run download.py first" % WORK)
fails = [l.split("\t")[0] for l in open(fail_path, encoding="utf-8")
         .read().splitlines() if l.strip()]
missing = [a for a in fails if a not in by_id]
if missing:
    # a stale failures.txt (an id the harvest no longer has) must not abort the
    # whole fill halfway through
    print("skipping %d ids that are not in works.jsonl: %s"
          % (len(missing), ", ".join(missing[:5])))
for aid in fails:
    if aid not in by_id:
        continue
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
    # atomic: download.py trusts this file as "already done", so a truncated
    # one at the final path would make the paper look fetched for ever
    final = os.path.join(d, "meta.json")
    tmp = final + ".tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=1)
    os.replace(tmp, final)
print("filled %d of %d" % (len(fails) - len(missing), len(fails)))
