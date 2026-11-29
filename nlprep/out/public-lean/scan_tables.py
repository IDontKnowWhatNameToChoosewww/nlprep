"""Scan the README (and a blueprint, if any) of every candidate repository for a
paper-number -> declaration table, without touching the GitHub API."""
import concurrent.futures as cf
import json
import os
import re
import subprocess
import sys

BASE = "/home/roger/gted/nlprep/out/public-lean"
CATALOG = os.path.join(BASE, "math_formalization_with_repo.json")
OUT = os.path.join(BASE, "readme_tables.json")

NUM = re.compile(r"\b(Theorem|Lemma|Proposition|Corollary|Definition|Claim|Remark)"
                 r"\s*~?\s*(\d+(?:\.\d+)?|[IVX]+)\b", re.I)
DECL = re.compile(r"`([A-Za-z_][A-Za-z0-9_'.]*\.[A-Za-z_][A-Za-z0-9_']*)`")
LEANREF = re.compile(r"\\lean\{([^}]*)\}")
LEANLABEL = re.compile(r"\\label\{([^}]*)\}")


def get(url, tries=3):
    for i in range(tries):
        r = subprocess.run(["curl", "-sL", "-m", "30", "-A", "Mozilla/5.0",
                            "-w", "\n%{http_code}", url],
                           capture_output=True, text=True)
        body = r.stdout
        code = body.rsplit("\n", 1)[-1].strip() if "\n" in body else ""
        text = body.rsplit("\n", 1)[0] if "\n" in body else body
        if code == "200" and len(text) > 40:
            return text
        if code in ("404", "403"):
            return None
    return None


def mapping_lines(text):
    """Lines that pair a printed number with a declaration name."""
    out = []
    for line in text.split("\n"):
        if NUM.search(line) and DECL.search(line):
            out.append(line.strip()[:200])
    return out


def one(row):
    repo = row.get("repo") or ""
    m = re.match(r"https?://github\.com/([^/]+)/([^/#?]+)", repo)
    if not m:
        return None
    ns, name = m.group(1), m.group(2).rstrip(".git")
    raw = "https://raw.githubusercontent.com/%s/%s/HEAD/" % (ns, name)
    rec = {"id": row["id"], "title": row["title"], "repo": repo,
           "published": row.get("published"), "category": row.get("primary_category")}
    for label, path in (("readme", "README.md"), ("lean_readme", "lean/README.md"),
                        ("blueprint", "blueprint/src/content.tex")):
        text = get(raw + path)
        if text is None:
            continue
        if label == "blueprint":
            lean_pairs = len(LEANREF.findall(text))
            rec["blueprint_lean"] = lean_pairs
            rec["blueprint_labels"] = len(LEANLABEL.findall(text))
        else:
            lines = mapping_lines(text)
            rec[label + "_lines"] = len(lines)
            if lines:
                rec[label + "_examples"] = lines[:3]
    return rec


def main():
    rows = json.load(open(CATALOG, encoding="utf-8"))
    print("候选仓库 %d 个" % len(rows), flush=True)
    out = []
    done = 0
    with cf.ThreadPoolExecutor(max_workers=16) as pool:
        for rec in pool.map(one, rows):
            done += 1
            if rec:
                out.append(rec)
            if done % 50 == 0:
                print("  %d/%d" % (done, len(rows)), flush=True)
    json.dump(out, open(OUT, "w"), ensure_ascii=False, indent=1)
    tables = [r for r in out if r.get("readme_lines") or r.get("lean_readme_lines")]
    bp = [r for r in out if r.get("blueprint_lean")]
    print("\n有 README 对照表（至少一行“编号 + 声明名”）：%d 篇" % len(tables))
    print("有 blueprint 且带 \\lean{}：%d 篇" % len(bp))
    for r in sorted(tables, key=lambda x: -((x.get("readme_lines") or 0)
                                           + (x.get("lean_readme_lines") or 0)))[:15]:
        print("  %-11s readme=%-3s lean_readme=%-3s %s"
              % (r["id"], r.get("readme_lines"), r.get("lean_readme_lines"),
                 r["repo"]))
    print("\n-> %s" % OUT)


if __name__ == "__main__":
    main()
