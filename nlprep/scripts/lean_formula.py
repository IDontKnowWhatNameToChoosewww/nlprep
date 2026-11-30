#!/usr/bin/env python3
"""Translate structure trees (ask_structure.py answers) into Lean 4 propositions and
optionally check them with the Lean binary.

    python3 lean_formula.py --answers OUT/structure_answers.json --out trees.lean
    python3 lean_formula.py --answers OUT/structure_answers.json --out trees.lean --check

Each leaf becomes an opaque atom (P1, P2, ...) so the formula is a pure proposition over
atoms; the atom-to-leaf-text map is written next to the declarations as comments.  This
checks the *shape* (connectives, arity, binder syntax), not the mathematical content.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys

DEFAULT_LEAN = os.path.expanduser(
    "~/.elan/toolchains/leanprover--lean4---v4.30.0-rc2/bin/lean")


class Translator:
    def __init__(self):
        self.atoms = {}          # P1 -> leaf text
        self.n = 0

    def atom(self, text):
        self.n += 1
        name = "P%d" % self.n
        self.atoms[name] = " ".join((text or "").split())[:160]
        return name

    def node(self, node):
        if not isinstance(node, dict):
            return self.atom("<malformed>")
        typ = node.get("type")
        kids = [self.node(c) for c in node.get("children") or []]
        if typ == "leaf":
            return self.atom(node.get("text"))
        if typ == "implies":
            return "(%s → %s)" % (kids[0], kids[1]) if len(kids) >= 2 \
                else self.atom("<implies with %d children>" % len(kids))
        if typ in ("and", "subject"):
            return "(" + " ∧ ".join(kids) + ")" if kids else self.atom("<empty and>")
        if typ == "or":
            return "(" + " ∨ ".join(kids) + ")" if kids else self.atom("<empty or>")
        if typ == "iff":
            return "(%s ↔ %s)" % (kids[0], kids[1]) if len(kids) >= 2 \
                else self.atom("<iff with %d children>" % len(kids))
        if typ == "not":
            return "(¬ %s)" % kids[0] if kids else self.atom("<empty not>")
        if typ in ("forall", "exists"):
            q = "∀" if typ == "forall" else "∃"
            binds = node.get("binds") or ["x"]
            body = kids[0] if kids else self.atom("<empty %s>" % typ)
            return "(%s %s : Nat, %s)" % (q, " ".join(str(b) for b in binds), body)
        return self.atom("<unknown %r>" % (typ,))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--answers", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--lean", default=os.environ.get("LEAN", DEFAULT_LEAN))
    ap.add_argument("--only-structure", action="store_true", default=True)
    a = ap.parse_args(argv)
    doc = json.load(open(a.answers, encoding="utf-8"))
    answers = doc.get("answers") or {}
    tr = Translator()
    checks = []
    for key, rec in answers.items():
        if rec.get("kind") != "structure":
            continue
        checks.append((key, "#check %s" % tr.node(rec["structure"])))
    lines = ["set_option linter.unusedVariables false", ""]
    for name, text in tr.atoms.items():
        lines.append("-- %s: %s" % (name, text.replace("\n", " ")))
    for name in tr.atoms:
        lines.append("opaque %s : Prop" % name)
    lines.append("")
    for key, check in checks:
        lines.append("-- %s" % key)
        lines.append(check)
    text = "\n".join(lines) + "\n"
    open(a.out, "w", encoding="utf-8").write(text)
    print("wrote %s (%d structures, %d atoms)" % (a.out, len(checks), len(tr.atoms)))
    if not a.check:
        return 0
    r = subprocess.run([a.lean, a.out], capture_output=True, text=True,
                       timeout=300)
    print("lean rc", r.returncode)
    if r.returncode:
        print(r.stdout or r.stderr)
        return r.returncode
    return 0


if __name__ == "__main__":
    sys.exit(main())
