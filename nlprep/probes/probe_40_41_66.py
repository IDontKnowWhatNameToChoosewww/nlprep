#!/usr/bin/env python3
"""Probes for the three data-destruction defects (#40, #41, #66).

Each probe is red now and must be green after the fix.  Run:
    python3 nlprep/probes/probe_40_41_66.py
Exit code 0 = all green.
"""
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(HERE))
SCRIPTS = os.path.join(GTED, "nlprep", "scripts")
sys.path.insert(0, SCRIPTS)

RESULTS = []


def check(label, ok, detail=""):
    RESULTS.append((label, ok, detail))
    print("  %-52s %s%s" % (label, "green" if ok else "RED",
                            ("  " + detail) if detail and not ok else ""))


# ---------------------------------------------------------------- #41 -----
def probe_41():
    """A corrupt answers file must not be silently replaced."""
    import pending_names as P
    tmp = tempfile.mkdtemp()
    answers = os.path.join(tmp, "answers.json")
    with open(answers, "w", encoding="utf-8") as fh:
        fh.write('{"names": {"keepme": {"action": "ignore"}}, "papers": ')
    merge = os.path.join(tmp, "merge.json")
    json.dump({"items": [{"name": "zzz", "action": "ignore",
                          "class": "", "body": "", "note": ""}]},
              open(merge, "w"))
    P.ANSWERS_PATH = answers
    with open(answers, encoding="utf-8") as fh:
        before = fh.read()

    class A:
        pass
    A.merge = merge
    code = 1
    try:
        code = P.do_merge(A())
    except SystemExit as exc:
        code = exc.code or 0
    except Exception as exc:                                   # noqa: BLE001
        code = "raised:%s" % type(exc).__name__
    with open(answers, encoding="utf-8") as fh:
        after = fh.read()
    check("#41 corrupt answers file is not overwritten",
          after == before or code not in (0, None),
          "code=%r, file changed=%s" % (code, after != before))


# ---------------------------------------------------------------- #40 -----
def probe_40():
    """A paper that raises must not become a name called __error__."""
    import pending_names as P
    tmp = tempfile.mkdtemp()
    os.makedirs(os.path.join(tmp, "9999.99999"), exist_ok=True)
    with open(os.path.join(tmp, "manifest.tsv"), "w", encoding="utf-8") as fh:
        fh.write("arxiv_id\tx\tx\tx\tx\troot_tex\n")
        fh.write("9999.99999\tx\tx\tx\tx\tmain.tex\n")

    def boom(_path):
        raise RuntimeError("normalize exploded")

    old = P.N.read_source
    P.N.read_source = boom
    try:
        agg = P.collect(1, tmp)
    finally:
        P.N.read_source = old
    check("#40 a failing paper never becomes a name",
          "__error__" not in agg,
          "aggregated names: %s" % list(agg)[:4])


# ---------------------------------------------------------------- #66 -----
def probe_66():
    """A corrupt TeX cache must not be overwritten in silence."""
    tmp = tempfile.mkdtemp()
    cache = os.path.join(tmp, "tex_names.json")
    with open(cache, "w", encoding="utf-8") as fh:
        fh.write('{"names": {"old": {"kind": "other"}}, ')
    names = os.path.join(tmp, "names.txt")
    with open(names, "w", encoding="utf-8") as fh:
        fh.write("\\zzz\n")
    r = subprocess.run([sys.executable, os.path.join(SCRIPTS, "tex_oracle.py"),
                        "--build", cache, "--names", names, "--no-tree"],
                       capture_output=True, text=True)
    said = (r.stdout + r.stderr).lower()
    check("#66 a corrupt cache is refused or reported",
          r.returncode != 0 or "corrupt" in said or "unreadable" in said,
          "rc=%d, said: %r" % (r.returncode, said.strip()[:80]))


if __name__ == "__main__":
    print("probes for #40 / #41 / #66")
    probe_41()
    probe_40()
    probe_66()
    bad = [r for r in RESULTS if not r[1]]
    print("\n%d green, %d red" % (len(RESULTS) - len(bad), len(bad)))
    sys.exit(1 if bad else 0)
