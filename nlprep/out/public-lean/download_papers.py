"""Download a handful of papers into leanarticle/: the arXiv LaTeX source and the
Lean repository the paper itself points at.  No processing, no splitting."""
import gzip, io, json, os, re, shutil, subprocess, sys, tarfile, time, zipfile

ROOT = "/home/roger/gted/leanarticle"
META = "/home/roger/gted/nlprep/out/public-lean/repo_meta.json"
CATALOG = "/home/roger/gted/nlprep/out/public-lean/math_formalization_with_repo.json"
PICKS = ["2611.29848", "2611.28952", "2611.33504", "2611.32796", "2611.27001"]
UA = {"User-Agent": "Mozilla/5.0 (research corpus fetch; local use)"}


def sh(cmd, cwd=None, timeout=600):
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True,
                          timeout=timeout)


def fetch_arxiv(aid, dest, tries=5):
    os.makedirs(dest, exist_ok=True)
    log = []
    for i in range(tries):
        r = sh(["curl", "-sL", "-m", "180", "-A", UA["User-Agent"],
                "-o", os.path.join(dest, "_source"), "https://arxiv.org/e-print/" + aid])
        p = os.path.join(dest, "_source")
        if os.path.exists(p) and os.path.getsize(p) > 1000:
            break
        log.append("try %d rc=%s" % (i + 1, r.returncode))
        time.sleep(4 * (i + 1))
    else:
        return None, log + ["download failed"]
    raw = open(p, "rb").read()
    print("   %s: %d 字节, 头部 %r" % (aid, len(raw), raw[:8]))
    if raw[:4] == b"%PDF":
        open(os.path.join(dest, "paper.pdf"), "wb").write(raw)
        os.remove(p)
        return "pdf", log + ["arXiv 只给了 PDF"]
    if raw[:2] == b"\x1f\x8b":
        try:
            data = gzip.decompress(raw)
        except Exception:
            data = None
        if data is None:
            r = sh(["tar", "xzf", p, "-C", dest])
            os.remove(p)
            return "tar.gz", log + [r.stderr[-200:]]
        raw = data
    # 现在 raw 是 tar 或单个 tex
    if raw[:5] == b"ustar" or b".tex" in raw[:4000]:
        tf = tarfile.open(fileobj=io.BytesIO(raw))
        for m in tf.getmembers():
            name = os.path.basename(m.name)
            if not name or m.isdir():
                continue
            if not re.search(r"\.(tex|bbl|bib|sty|cls|clo|def|cfg|png|jpg|jpeg|pdf|eps)$",
                             name, re.I):
                continue
            src = tf.extractfile(m)
            if src is None:
                continue
            with open(os.path.join(dest, name), "wb") as fh:
                fh.write(src.read())
        return "tar", log
    if raw[:2] == b"PK":
        z = zipfile.ZipFile(io.BytesIO(raw))
        for n in z.namelist():
            base = os.path.basename(n)
            if base and re.search(r"\.(tex|bbl|bib|sty|cls)$", base, re.I):
                open(os.path.join(dest, base), "wb").write(z.read(n))
        return "zip", log
    open(os.path.join(dest, "main.tex"), "wb").write(raw)
    return "tex", log


def archive_digest(path):
    import hashlib
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def fetch_repo(owner, repo_name, dest, branch=None, tries=5):
    """codeload 的 tar.gz：本机 git 协议常被 TLS 断开，API 又有 60 次/小时限额，
    压缩包这条路两者都不碰。返回 (ok, 压缩包 sha256, 错误)。"""
    ref = "refs/heads/%s" % branch if branch else "HEAD"
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    for i in range(tries):
        if os.path.isdir(dest):
            shutil.rmtree(dest)
        os.makedirs(dest, exist_ok=True)
        url = "https://codeload.github.com/%s/%s/tar.gz/%s" % (owner, repo_name, ref)
        tgz = dest + ".tar.gz"
        r = sh(["curl", "-sL", "-m", "600", "-A", UA["User-Agent"], "-o", tgz, url])
        if os.path.exists(tgz) and os.path.getsize(tgz) > 2000:
            rr = sh(["tar", "xzf", tgz, "-C", dest, "--strip-components=1"])
            if rr.returncode == 0:
                digest = archive_digest(tgz)
                os.remove(tgz)
                return True, digest, None
        err = (r.stderr or "").strip()[-160:]
        print("   仓库下载失败（%d/%d）%s" % (i + 1, tries, err))
        time.sleep(5 * (i + 1))
    return False, None, "download failed"


def tree_stats(path):
    n = files = 0
    total = 0
    exts = {}
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if d not in (".git", ".lake", "__pycache__")]
        for name in names:
            p = os.path.join(base, name)
            files += 1
            total += os.path.getsize(p)
            ext = os.path.splitext(name)[1].lower() or "(none)"
            exts[ext] = exts.get(ext, 0) + 1
    return {"files": files, "bytes": total,
            "by_ext": dict(sorted(exts.items(), key=lambda kv: -kv[1])[:8])}


def main():
    os.makedirs(ROOT, exist_ok=True)
    meta = {c["id"]: c for c in json.load(open(META, encoding="utf-8"))}
    # 富化数据可能缺篇（API 限额）；用完整清单里的 repo 地址补上
    for row in json.load(open(CATALOG, encoding="utf-8")):
        c = meta.get(row["id"])
        if c is None:
            import re as _re
            m = _re.match(r"https?://github\.com/([^/]+)/([^/#?]+)", row.get("repo") or "")
            if not m:
                continue
            meta[row["id"]] = {"id": row["id"], "title": row["title"],
                               "published": row.get("published"),
                               "category": row.get("primary_category"),
                               "repo": row["repo"], "note": row.get("lean_note"),
                               "owner": m.group(1),
                               "repo_name": m.group(2).rstrip(".git"),
                               "size_kb": None, "license": None,
                               "default_branch": "main", "from": "catalog"}
    manifest = []
    for aid in PICKS:
        c = meta.get(aid)
        if not c:
            print("没有 %s 的元数据，跳过" % aid); continue
        if c.get("from") == "catalog":
            print("   元数据来自完整清单（富化数据里缺这一篇），分支按 main 试")
        d = os.path.join(ROOT, aid)
        tex = os.path.join(d, "tex")
        lean = os.path.join(d, "lean")
        print("\n== %s %s" % (aid, c["title"][:70]))
        if os.path.isdir(tex) and any(f.endswith(".tex") for f in os.listdir(tex)):
            kind, log = "already present", []
            print("   tex: 已存在，跳过")
        else:
            kind, log = fetch_arxiv(aid, tex)
            print("   tex: %s" % kind)
        ok, digest, err = fetch_repo(c["owner"], c["repo_name"], lean,
                                     c.get("default_branch"))
        print("   lean: %s" % (("ok sha256=" + digest[:12]) if ok else err))
        rec = {"arxiv_id": aid, "title": c["title"], "published": c["published"],
               "category": c["category"], "arxiv_url": "https://arxiv.org/abs/" + aid,
               "repo": c["repo"], "repo_ref": c.get("default_branch") or "HEAD",
               "repo_archive_sha256": digest, "license": c.get("license"),
               "repo_size_kb": c.get("size_kb"), "lean_note": c.get("note"),
               "tex_format": kind, "tex_log": log}
        if os.path.isdir(tex):
            rec["tex"] = tree_stats(tex)
            rec["tex_files"] = sorted(os.listdir(tex))
        if os.path.isdir(lean):
            rec["lean"] = tree_stats(lean)
        manifest.append(rec)
        json.dump(manifest, open(os.path.join(ROOT, "manifest.json"), "w"),
                  ensure_ascii=False, indent=1)
    print("\n完成 %d 篇 -> %s" % (len(manifest), os.path.join(ROOT, "manifest.json")))


if __name__ == "__main__":
    main()
