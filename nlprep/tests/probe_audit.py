#!/usr/bin/env python3
"""Probes for the core defects that AUDIT.md section 2 used to list.

Each one is the reproduction from that table; the ones still open (27, 34) are not
asserted here, they stay listed in AUDIT.md.
"""
import sys

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import latex2nl as L  # noqa: E402
import normalize as N  # noqa: E402

RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok))
    print("  %-58s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if not ok else ""))


def run(tex, paper="p"):
    norm = N.Normalizer(paper=paper).normalize(tex)
    L.use_canonical_names()
    conv = L.LatexToNL()
    conv.canonical = True
    return norm, conv.convert(norm)


# 20: an unclosed unit env must not duplicate the text before it
norm, doc = run("\\begin{document}\nFirst. Second.\n\\begin{lemma}\nUnclosed\n\\end{document}\n")
texts = [s["text"] for s in doc["sentences"]]
check("20 an unclosed env does not duplicate the lead",
      len(texts) == len(set(texts)), str(texts))

# 21: an unclosed $$ must not abandon the rest of the scan
norm, doc = run("\\begin{document}\nWe have $$x=1 and $y$ here.\n\\end{document}\n")
check("21 an unclosed $$ still yields a formula", len(doc["formulas"]) >= 1,
      str(len(doc["formulas"])))

# 22: an unclosed display env must not become prose
norm, doc = run("\\begin{document}\n\\begin{equation}\\mathfrak{F}=1\n\\end{document}\n")
check("22 an unclosed display is not prose",
      not any("\\mathfrak" in s["text"] for s in doc["sentences"]),
      str([s["text"] for s in doc["sentences"]]))

# 23: definitions are meta, not text
norm, doc = run("\\begin{document}\n\\def\\foo{bar} Text.\n\\end{document}\n")
check("23 a \\def does not leak into the text", "\\def" not in norm, repr(norm))

# 24: adjacent placeholders must not merge
norm, doc = run("\\begin{document}\nSee \\ref{a}\\ref{b} now.\n\\end{document}\n")
text = doc["sentences"][0]["text"] if doc["sentences"] else ""
check("24 two refs side by side stay separate", "REF1REF2" not in text, text)

# 26: initials must not swallow a sentence boundary
norm, doc = run("\\begin{document}\nWe denote the set by A. This set is open.\n\\end{document}\n")
check("26 a single initial keeps the sentence boundary",
      len(doc["sentences"]) == 2, str([s["text"] for s in doc["sentences"]]))

# 28: a nested diagram leaves no control characters
norm, doc = run("\\begin{document}\n\\begin{tikzpicture}\\xymatrix{A \\ar[r] & B}"
                "\\end{tikzpicture}\nAfter.\n\\end{document}\n")
check("28 no control characters reach a sentence",
      not any("\x02" in s["text"] for s in doc["sentences"]),
      str([s["text"] for s in doc["sentences"]]))

# 33: an ellipsis makes a sequence
norm, doc = run("\\begin{document}\nWe have $a_1 \\ldots a_n$ here.\n\\end{document}\n")
check("33 an ellipsis makes a sequence",
      "sequence" in [f["role"] for f in doc["formulas"]],
      str([f["role"] for f in doc["formulas"]]))

# 36: a tag is kept as the formula's label
norm, doc = run("\\begin{document}\n\\begin{equation}\\tag{3}x=1\\end{equation}\n\\end{document}\n")
check("36 a \\tag becomes the formula label",
      any((f.get("label") or "") == "3" for f in doc["formulas"]),
      str([(f.get("label"), f["expanded"]) for f in doc["formulas"]]))

bad = [x for x in RESULTS if not x[1]]
print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
sys.exit(1 if bad else 0)
