import io, json, os, queue, random, re, shutil, sys, tarfile, threading, time, urllib.request, urllib.error

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.environ.get("GTED_NEWARTICLE") or os.path.join(ROOT, "newarticle")
WORK = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(WORK, "works.jsonl")
LOG_EVERY = 20

lock = threading.Lock()
pace_lock = threading.Lock()
last_start = [0.0]
backoff = [0.35]  # seconds between request starts


def pace():
    with pace_lock:
        now = time.time()
        wait = last_start[0] + backoff[0] - now
        if wait > 0:
            time.sleep(wait)
        last_start[0] = time.time()


def safe_dir(aid):
    return aid.replace("/", "_")


def fetch(aid, tries=5):
    url = "https://arxiv.org/e-print/" + aid
    for i in range(tries):
        pace()
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (math-corpus fetch; contact: local)"})
            with urllib.request.urlopen(req, timeout=120) as r:
                return r.read(), r.headers.get("content-type", "")
        except urllib.error.HTTPError as e:
            if e.code in (403, 429, 503):
                with pace_lock:
                    backoff[0] = min(backoff[0] * 2, 6.0)
                time.sleep(10 * (i + 1) + random.random() * 5)
            elif e.code == 404:
                raise
            else:
                time.sleep(3 * (i + 1))
        except Exception:
            time.sleep(3 * (i + 1))
    raise RuntimeError("failed after %d tries" % tries)


def extract(data, dest):
    """Extract an arXiv e-print payload into dest; return list of .tex files."""
    if data[:4] == b"%PDF":
        open(os.path.join(dest, "paper.pdf"), "wb").write(data)
        return []
    if data[:2] == b"\x1f\x8b":
        import gzip
        try:
            raw = gzip.decompress(data)
        except Exception:
            raw = b""
        if raw[:4] == b"%PDF":
            open(os.path.join(dest, "paper.pdf"), "wb").write(raw)
            return []
        buf = io.BytesIO(data)
        try:
            with tarfile.open(fileobj=buf, mode="r:gz") as tf:
                safe_extract(tf, dest)
            return find_tex(dest)
        except tarfile.TarError:
            pass
        # single gzipped file (usually one .tex)
        name = "main.tex"
        open(os.path.join(dest, name), "wb").write(raw or data)
        return [name]
    # uncompressed tar (rare) or plain tex
    buf = io.BytesIO(data)
    try:
        with tarfile.open(fileobj=buf, mode="r:") as tf:
            safe_extract(tf, dest)
        return find_tex(dest)
    except tarfile.TarError:
        open(os.path.join(dest, "main.tex"), "wb").write(data)
        return ["main.tex"]


def safe_extract(tf, dest):
    base = os.path.abspath(dest)
    for m in tf.getmembers():
        if m.issym() or m.islnk():
            continue
        p = os.path.abspath(os.path.join(dest, m.name))
        if not p.startswith(base + os.sep) and p != base:
            continue
        try:
            tf.extract(m, dest, filter="data")
        except TypeError:
            tf.extract(m, dest)


def find_tex(dest):
    out = []
    for root, _, files in os.walk(dest):
        for f in files:
            if f.lower().endswith((".tex", ".ltx")):
                out.append(os.path.relpath(os.path.join(root, f), dest))
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    recs = [json.loads(l) for l in open(SRC, encoding="utf-8")]
    by_id = {}
    for r in recs:
        if r["arxiv_id"]:
            by_id.setdefault(r["arxiv_id"], []).append(r)
    rest = [a for a in sys.argv[1:] if a != "--force"]
    force = "--force" in sys.argv
    have_manifest = os.path.exists(os.path.join(OUT, "manifest.tsv"))
    done_dirs = 0
    for a in by_id:
        jdir = os.path.join(OUT, safe_dir(a))
        if os.path.isdir(jdir) and (find_tex(jdir) or have_manifest):
            done_dirs += 1
    if done_dirs and not have_manifest:
        print("refusing: %s holds %d paper directories but no manifest.tsv; "
              "run newarticle/prep/make_manifest.py first, or move the "
              "directory away" % (OUT, done_dirs))
        return 2
    # the corpus is the set of directories that already hold their sources: a
    # meta.json was deleted from every one of them when the corpus was cleaned,
    # so keying "already downloaded" on it queued all 5,614 papers again and
    # each success rmtree'd the directory it belonged to
    pending_all = [a for a in sorted(by_id)
                   if force or not os.path.isdir(os.path.join(OUT, safe_dir(a)))
                   or not find_tex(os.path.join(OUT, safe_dir(a)))]
    present = len(by_id) - len(pending_all)
    print("total=%d present=%d pending=%d%s"
          % (len(by_id), present, len(pending_all),
             " (--force)" if force else ""), flush=True)
    todo = pending_all
    limit = next((int(a) for a in rest if a.isdigit()), None)
    if limit is not None:
        todo = todo[:limit]
    print("running=%d" % len(todo), flush=True)

    stats = {"ok": 0, "pdf_only": 0, "fail": 0, "note": 0}
    fails = []
    ok_ids = set()
    cnt = [0]

    def work(aid):
        rec = by_id[aid][0]
        jdir = os.path.join(OUT, safe_dir(aid))
        tmp = jdir + ".part"
        try:
            data, ctype = fetch(aid)
            if os.path.exists(tmp):
                shutil.rmtree(tmp, ignore_errors=True)
            os.makedirs(tmp, exist_ok=True)
            tex = extract(data, tmp)
            meta = {
                "arxiv_id": aid,
                "arxiv_url": "https://arxiv.org/abs/" + aid,
                "doi": rec["doi"],
                "title": rec["title"],
                "authors": rec["authors"],
                "publication_date": rec["date"],
                "journals": [r["journal"] for r in by_id[aid]],
                "volume": rec["volume"], "issue": rec["issue"],
                "pages": [rec["first_page"], rec["last_page"]],
                "tex_files": tex,
                "has_tex": bool(tex),
                "content_type": ctype,
                "bytes": len(data),
                "fetched_at": time.strftime("%Y-%m-%dT%H:%M:%S"),
            }
            with open(os.path.join(tmp, "meta.json"), "w", encoding="utf-8") as f:
                json.dump(meta, f, ensure_ascii=False, indent=1)
            if os.path.exists(jdir):
                shutil.rmtree(jdir, ignore_errors=True)
            os.rename(tmp, jdir)
            with lock:
                cnt[0] += 1
                ok_ids.add(aid)
                stats["ok" if tex else "pdf_only"] += 1
                if cnt[0] % LOG_EVERY == 0:
                    el = time.time() - t0
                    rate = cnt[0] / el
                    eta = (len(todo) - cnt[0]) / rate / 60 if rate else 0
                    print("done=%d/%d ok=%d pdf_only=%d fail=%d rate=%.2f/s eta=%.0fmin"
                          % (cnt[0], len(todo), stats["ok"], stats["pdf_only"], stats["fail"], rate, eta), flush=True)
        except Exception as e:
            with lock:
                cnt[0] += 1
                stats["fail"] += 1
                fails.append("%s\t%s" % (aid, e))
            print("FAIL %s: %s" % (aid, e), flush=True)
            shutil.rmtree(tmp, ignore_errors=True)

    t0 = time.time()
    q = queue.Queue()
    for a in todo:
        q.put(a)

    def runner():
        while True:
            try:
                a = q.get_nowait()
            except queue.Empty:
                return
            work(a)

    threads = [threading.Thread(target=runner, daemon=True) for _ in range(int(os.environ.get("THREADS", "6")))]
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    fail_path = os.path.join(WORK, "failures.txt")
    old_lines = []
    if os.path.exists(fail_path):
        try:
            with open(fail_path, encoding="utf-8") as f:
                old_lines = [l for l in f.read().splitlines() if l.strip()]
        except OSError:
            old_lines = []
    seen = {l.split("\t")[0] for l in fails}
    # an id that failed in an earlier run and downloaded now must leave the
    # file: fill_failures rewrites that paper's meta.json with no tex_files and
    # "404" on the strength of this line
    # an id whose directory holds sources is done, whatever this run's outcome
    # was: leaving it in the file lets fill_failures rewrite a good meta.json
    with_tex = {a for a in by_id if find_tex(os.path.join(OUT, safe_dir(a)))}
    gone = set(ok_ids) | with_tex
    merged = list(fails) + [l for l in old_lines
                            if l.split("\t")[0] not in seen
                            and l.split("\t")[0] not in gone]
    tmp = fail_path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(merged))
    os.replace(tmp, fail_path)
    print("FINISHED ok=%d pdf_only=%d fail=%d elapsed=%.0fmin" % (stats["ok"], stats["pdf_only"], stats["fail"], (time.time() - t0) / 60), flush=True)


if __name__ == "__main__":
    # the plan stage returns 2 when it refuses to run; without sys.exit that
    # code was thrown away and the script looked like a success
    sys.exit(main())
