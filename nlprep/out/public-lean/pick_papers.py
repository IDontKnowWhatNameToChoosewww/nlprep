"""Pick a few papers from the public list whose Lean repository is small enough to
clone, and record what we know about them before downloading anything."""
import json, os, re, subprocess, sys, time

OUT = "/home/roger/gted/nlprep/out/public-lean"
items = json.load(open(os.path.join(OUT, "math_formalization_with_repo.json"),
                       encoding="utf-8"))


def api(path):
    for i in range(4):
        r = subprocess.run(["curl", "-s", "-m", "40",
                            "-H", "Accept: application/vnd.github+json",
                            "https://api.github.com" + path],
                           capture_output=True, text=True)
        try:
            d = json.loads(r.stdout)
        except ValueError:
            time.sleep(3)
            continue
        if isinstance(d, dict) and d.get("message", "").startswith("API rate"):
            print("  速率限制，停下"); return None
        return d
    return None


def gh(url):
    m = re.match(r"https?://github\.com/([^/]+)/([^/#?]+)", url or "")
    if not m:
        return None
    owner, repo = m.group(1), m.group(2).rstrip(".git")
    d = api("/repos/%s/%s" % (owner, repo))
    if not d or "size" not in d:
        return None
    return {"owner": owner, "repo_name": repo, "size_kb": d["size"],
            "default_branch": d.get("default_branch"),
            "license": (d.get("license") or {}).get("spdx_id"),
            "pushed_at": d.get("pushed_at"), "stars": d.get("stargazers_count")}


rows = []
for it in sorted(items, key=lambda x: x.get("published") or "", reverse=True):
    repo = it.get("repo") or ""
    if "github.com" not in repo:
        continue
    rows.append(it)
    if len(rows) >= 40:
        break

print("查 GitHub 元数据（前 40 个仓库）")
cands = []
for it in rows:
    meta = gh(it["repo"])
    if not meta:
        continue
    if meta["size_kb"] > 3000:      # 太大的先排除
        continue
    cands.append({"id": it["id"], "title": it["title"],
                  "published": it["published"], "category": it["primary_category"],
                  "repo": it["repo"], "note": it.get("lean_note"), **meta})
    print("  %-11s %6s KB  %-8s %-5s %s"
          % (it["id"], meta["size_kb"], meta["license"] or "?", meta["default_branch"],
             it["repo"]))
cands.sort(key=lambda c: c["size_kb"])
json.dump(cands, open(os.path.join(OUT, "repo_meta.json"), "w"),
          ensure_ascii=False, indent=1)
print("\n可用候选 %d 个，最小的几个：%s"
      % (len(cands), [(c["id"], c["size_kb"]) for c in cands[:6]]))
