import json, os, sys

def find_tex(dest):
    """Same rule as download.find_tex, kept local so this script stands alone."""
    out = []
    for root, _dirs, files in os.walk(dest):
        for f in files:
            if f.lower().endswith((".tex", ".ltx")):
                out.append(os.path.join(root, f))
    return out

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
# the second column is the reason the download failed; it was thrown away and
# every row written as "e-print 404", which turned a broken pipe into a permanent
# 404 for papers that had in fact downloaded since (REVIEW.md 三.1)
rows = [l.split("\t") for l in open(fail_path, encoding="utf-8")
        .read().splitlines() if l.strip()]
fails = [r[0] for r in rows]
reason_of = {r[0]: (r[1] if len(r) > 1 else "") for r in rows}
missing = [a for a in fails if a not in by_id]
if missing:
    # a stale failures.txt (an id the harvest no longer has) must not abort the
    # whole fill halfway through
    print("skipping %d ids that are not in works.jsonl: %s"
          % (len(missing), ", ".join(missing[:5])))
stale = 0
for aid in fails:
    if aid not in by_id:
        continue
    rec = by_id[aid][0]
    d = os.path.join(OUT, aid.replace("/", "_"))
    if find_tex(d):
        # the paper has its sources now: rewriting meta.json here would turn a
        # good paper into a permanent 404 (five such rows exist in failures.txt)
        stale += 1
        continue
    os.makedirs(d, exist_ok=True)
    reason = reason_of.get(aid, "")
    if "404" in reason:
        status, retry = "arxiv source unavailable (e-print 404)", False
    else:
        status = "download failed: %s" % (reason or "unknown")
        retry = True
    meta = {
        "arxiv_id": aid, "arxiv_url": "https://arxiv.org/abs/" + aid,
        "doi": rec["doi"], "title": rec["title"], "authors": rec["authors"],
        "publication_date": rec["date"],
        "journals": [r["journal"] for r in by_id[aid]],
        "volume": rec["volume"], "issue": rec["issue"],
        "pages": [rec["first_page"], rec["last_page"]],
        "tex_files": [], "has_tex": False, "status": status,
    }
    if retry:
        meta["retry"] = True
    # atomic: download.py trusts this file as "already done", so a truncated
    # one at the final path would make the paper look fetched for ever
    final = os.path.join(d, "meta.json")
    tmp = final + ".tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=1)
    os.replace(tmp, final)
print("filled %d of %d, skipped %d that already have their sources"
      % (len(fails) - len(missing) - stale, len(fails), stale))
