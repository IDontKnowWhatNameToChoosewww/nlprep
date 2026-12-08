import os
import re

PID = "2106.08119"
LEAN_DIR = ("/home/roger/formal-overlap/formal-papers-2021/arxiv/%s"
            "/Papers/arxiv_2106_08119" % PID)

DECL = re.compile(
    r"(?:^|\n)\s*(?:(?:private|protected|noncomputable|scoped|local)\s+)*"
    r"(?:@\[[^\]]*\]\s+)?"
    r"(theorem|lemma|def|abbrev|structure|inductive|class|instance)\s+"
    r"([A-Za-z_][A-Za-z0-9_\.']*)")

# gather declarations: (file, name, body_text)
files = sorted(f for f in os.listdir(LEAN_DIR) if f.endswith(".lean"))
decls = []  # (file, name, body)
for fname in files:
    text = open(os.path.join(LEAN_DIR, fname), encoding="utf-8").read()
    ms = list(DECL.finditer(text))
    for i, m in enumerate(ms):
        start = m.end()
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        body = text[start:end]
        decls.append((fname.replace(".lean", ""), m.group(2), body))

# short name set (after last dot)
def short(name):
    return name.rsplit(".", 1)[-1]

names = {short(d[1]) for d in decls}

# edges: declaration -> referenced declarations (in the paper namespace)
def refs(body):
    found = set()
    for n in names:
        if re.search(r"\b%s\b" % re.escape(n), body):
            found.add(n)
    return found

# map short -> (file, full)
by_short = {}
for f, name, _ in decls:
    by_short.setdefault(short(name), []).append((f, name))

MAIN = re.compile(r"hasQuadSolution|hasNonzero|exists_eta|psd_relaxation|posDef"
                  r"|fourier_integral_ne_zero|re_polar_pos")

edges = []
for f, name, body in decls:
    for r in refs(body):
        if r != short(name):
            edges.append((name, r))

print("total decls:", len(decls))
print("total edges (decl -> decl refs):", len(edges))
print()
# focus: dependencies of the main theorems
print("=== MAIN theorem dependencies ===")
for f, name, body in decls:
    if not MAIN.search(name):
        continue
    deps = sorted(r for r in refs(body) if r != short(name))
    print("%s.%s" % (f, name))
    for d in deps:
        print("    -> %s" % d)
    print()
