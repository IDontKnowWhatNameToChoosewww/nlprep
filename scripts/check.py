import json, os

root = os.path.join(os.path.expanduser("~"), "gted", "newarticle")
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
print("papers_with_tex=%d tex_files=%d no_documentclass=%d" % (n, total_files, len(bad)))
print(bad[:20])
