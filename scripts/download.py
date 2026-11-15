import io, json, os, queue, random, re, shutil, sys, tarfile, threading, time, urllib.request, urllib.error

HOME = os.path.expanduser("~")
OUT = os.path.join(HOME, "gted", "newarticle")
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
    todo = [a for a in sorted(by_id) if not os.path.exists(os.path.join(OUT, safe_dir(a), "meta.json"))]
    if len(sys.argv) > 1:
        todo = todo[: int(sys.argv[1])]
    print("total=%d pending=%d" % (len(by_id), len(todo)), flush=True)

    stats = {"ok": 0, "pdf_only": 0, "fail": 0, "note": 0}
    fails = []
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

    with open(os.path.join(WORK, "failures.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(fails))
    print("FINISHED ok=%d pdf_only=%d fail=%d elapsed=%.0fmin" % (stats["ok"], stats["pdf_only"], stats["fail"], (time.time() - t0) / 60), flush=True)


if __name__ == "__main__":
    main()
