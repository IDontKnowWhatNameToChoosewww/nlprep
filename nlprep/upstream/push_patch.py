#!/usr/bin/env python3
"""Adapt the selection files for a checkout of the upstream repository.

The files are written in gted against gted's layout; this script rewrites the few
places where that layout differs, so the same sources can be dropped into
yuejingrui/Latex-Natural-Language-Preprocessor:

    python3 push_patch.py /path/to/upstream-checkout

Five edits, each checked before it is made (a source string that does not appear
exactly once stops the script instead of changing the wrong place):

  1. selection.py     the header cites SELECTION-PLAN.md, which is not shipped;
                      it ships as SELECTION.md
  2. ask_select.py    imports the author's pipeline/scripts/pending_names.py and
                      runs ../../scripts/selection.py
  3. probe_select.py  no absolute paths: the repository root comes from __file__
                      and the temporary directory from tempfile
  4. issue_kinds.json the seven select:* ledger kinds are added
  5. tests/run_all.py registers probe_select

The files themselves must already be in place (see SELECTION-UPSTREAM.md §7).
"""
import json
import os
import sys

KTABLE = "data/issue_kinds.json"


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(text)


def sub(text, old, new, what, expect=1):
    """Replace ``old`` where it must appear exactly ``expect`` times.

    Running the script twice must not fail or change anything, so an edit whose
    result is already in place is left alone.
    """
    if old not in text and new in text:
        print("    %-28s already in place" % what)
        return text
    n = text.count(old)
    if n != expect:
        raise SystemExit("%s: expected %d occurrence(s), found %d\n---\n%s"
                         % (what, expect, n, old[:200]))
    return text.replace(old, new)


def patch_selection(root):
    path = os.path.join(root, "scripts", "selection.py")
    s = read(path)
    s = sub(s,
            """Implements rules 1-11 of SELECTION-PLAN.md, under its first principle: only
structural facts and sentence-initial triggers are decided here, and everything
else becomes a question in selection_llm_todo.json.""",
            """Implements rules 1-11 of SELECTION.md: only structural facts and
sentence-initial triggers are decided here, and everything else becomes a
question in selection_llm_todo.json.""",
            "selection.py header")
    # 规则数目在文件头也写了一遍；推过去的版本没有 SELECTION-PLAN 的章节号
    s = sub(s, "python3 selection.py --run OUT",
            "python3 scripts/selection.py --run OUT", "selection.py usage line",
            expect=2)
    write(path, s)
    print("  selection.py      header and usage line")


def patch_ask_select(root):
    path = os.path.join(root, "pipeline", "scripts", "ask_select.py")
    s = read(path)
    s = sub(s,
            """HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import pending_names as P  # noqa: E402""",
            """HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

# pending_names lives beside this script (pipeline/scripts); selection.py does
# not -- it is a repository script, two levels up
import pending_names as P  # noqa: E402
SCRIPTS = os.path.join(os.path.dirname(os.path.dirname(HERE)), "scripts")""",
            "ask_select.py imports")
    s = sub(s, 'os.path.join(HERE, "selection.py")',
            'os.path.join(SCRIPTS, "selection.py")', "ask_select.py merge path")
    s = sub(s, "python3 ask_select.py --run OUT",
            "python3 pipeline/scripts/ask_select.py --run OUT",
            "ask_select.py usage line", expect=3)
    write(path, s)
    print("  ask_select.py     import path and selection.py call")


def patch_probe(root):
    path = os.path.join(root, "tests", "probe_select.py")
    s = read(path)
    s = sub(s,
            '''GTED = "/home/roger/gted"
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "selection.py")''',
            '''HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SCRIPT = os.path.join(ROOT, "scripts", "selection.py")''',
            "probe_select.py paths")
    s = sub(s, 'tmp = "/tmp/probe_select"',
            "tmp = tempfile.mkdtemp(prefix=\"probe_select-\")",
            "probe_select.py temp directory")
    if "import tempfile" not in s:
        # this replacement contains its own source text, so it needs a guard
        s = sub(s, "import subprocess\nimport sys\n",
                "import subprocess\nimport sys\nimport tempfile\n",
                "probe_select.py imports tempfile")
    # 原先先 rmtree 再 makedirs；mkdtemp 已经建好目录，退出时负责清理
    s = sub(s, """shutil.rmtree(tmp, ignore_errors=True)
os.makedirs(tmp)
""", """atexit.register(shutil.rmtree, tmp, True)
""", "probe_select.py temp dir handling")
    # "import atexit" sits inside its own replacement, so it needs an explicit
    # guard: the skip inside sub() cannot tell this edit apart from an applied one
    if "import atexit" not in s:
        s = sub(s, "import shutil\n", "import atexit\nimport shutil\n",
                "probe_select.py imports atexit")
    write(path, s)
    print("  probe_select.py   paths from __file__, tempfile")


def patch_kinds(root):
    path = os.path.join(root, KTABLE)
    table = json.loads(read(path))
    kinds = table["kinds"]
    source = os.environ.get("GTED_KINDS")
    if not source:
        raise SystemExit("set GTED_KINDS to gted's data/issue_kinds.json")
    mine = json.loads(read(source))["kinds"]
    added = []
    for name, entry in mine.items():
        if name.startswith("select:") and name not in kinds:
            kinds[name] = entry
            added.append(name)
    write(path, json.dumps(table, ensure_ascii=False, indent=2) + "\n")
    print("  issue_kinds.json  added %d kinds: %s"
          % (len(added), ", ".join(sorted(added)) or "(none)"))


def patch_run_all(root):
    path = os.path.join(root, "tests", "run_all.py")
    s = read(path)
    s = sub(s, 'PROBES = ["probe_split", "probe_envs", "probe_brace", "probe_part",\n'
               '          "probe_audit", "probe_review"]',
            'PROBES = ["probe_split", "probe_envs", "probe_brace", "probe_part",\n'
            '          "probe_audit", "probe_review", "probe_select"]',
            "run_all.py probe list")
    write(path, s)
    print("  tests/run_all.py  probe_select registered")


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) != 1:
        raise SystemExit(__doc__.strip().splitlines()[0] +
                         "\n\nusage: push_patch.py /path/to/upstream-checkout")
    root = os.path.abspath(argv[0])
    for rel in ("scripts/selection.py", "pipeline/scripts/ask_select.py",
                "tests/probe_select.py", KTABLE, "tests/run_all.py"):
        if not os.path.exists(os.path.join(root, rel)):
            raise SystemExit("missing %s under %s; copy the files first "
                             "(SELECTION-UPSTREAM.md §7)" % (rel, root))
    print("patching %s" % root)
    patch_selection(root)
    patch_ask_select(root)
    patch_probe(root)
    patch_kinds(root)
    patch_run_all(root)
    print("done")
    return 0


if __name__ == "__main__":
    sys.exit(main())
