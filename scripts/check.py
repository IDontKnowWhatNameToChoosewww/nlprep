import json, os

# the same corpus location the other scripts use: the checkout, not ~/gted
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
root = os.environ.get("GTED_NEWARTICLE") or os.path.join(ROOT, "newarticle")
bad, n, total_files = [], 0, 0
for d in sorted(os.listdir(root)):
    p = os.path.join(root, d, "meta.json")
    if not os.path.exists(p):
        continue
    m = json.load(open(p, encoding="utf-8"))
    if not m["tex_files"]:
        continue
    n += 1
    ok = False
    for t in m["tex_files"]:
        total_files += 1
        try:
            s = open(os.path.join(root, d, t), encoding="utf-8", errors="ignore").read()
        except Exception:
            continue
        if "\\documentclass" in s or "\\begin{document}" in s:
            ok = True
            break
    if not ok:
        bad.append(d)
print("papers_with_tex=%d tex_files=%d no_documentclass=%d"
      % (n, total_files, len(bad)))
if bad:
    print("no documentclass (first 20):", bad[:20])
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                           "check_bad.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(bad) + "\n")
    print("full list: %s/check_bad.txt"
          % os.path.dirname(os.path.abspath(__file__)))
# nothing checked is not a pass: with no meta.json in the tree this is the
# state the corpus is in, and the old script printed 0 / 0 and exited 0
if n == 0:
    print("checked nothing: no paper with a meta.json and a tex file under %s"
          % root)
    raise SystemExit(2)
if bad:
    raise SystemExit(1)
