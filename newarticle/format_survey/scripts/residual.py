#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""What is left once a paper's own environment declarations are applied?

For every paper: environments used, minus the ones the paper declares itself
(\\newtheorem family, \\newenvironment family, old-style \\def\\x / \\def\\endx).
The remainder comes from the kernel, a class or a package, so it cannot be
expanded from the paper and is the only thing a table has to cover.

    python3 residual.py CORPUS [--out DIR] [--workers 16]
"""
import argparse
import collections
import json
import multiprocessing as mp
import os
import random
import re
import signal
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = HERE
while GTED != os.path.dirname(GTED) and not os.path.isdir(
        os.path.join(GTED, "nlprep", "scripts")):
    GTED = os.path.dirname(GTED)
if not os.path.isdir(os.path.join(GTED, "nlprep", "scripts")):
    GTED = "/home/roger/gted"
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import latex2nl as L            # noqa: E402
import normalize as N           # noqa: E402
import survey_formats as SF     # noqa: E402

NAME_MAP = N.build_name_map(json.load(open(SF.ENV_PATH, encoding="utf-8")))
NAME = r"\{\s*([A-Za-z@*]+)\s*\}"
THEOREM = re.compile(
    r"\\(?:newtheorem|spnewtheorem|newmdtheoremenv|newtcbtheorem|newproof|"
    r"newdefinition|newclaim|theoremstyle\s*\{[^}]*\}\s*\\newtheorem)\*?\s*"
    r"(?:\[[^\]]*\]\s*)?" + NAME)
DECLTHM = re.compile(r"\\declaretheorem\s*(?:\[[^\]]*\]\s*)?\{([^}]*)\}")
ENVIRON = re.compile(
    r"\\(?:newenvironment|renewenvironment|provideenvironment|"
    r"NewDocumentEnvironment|RenewDocumentEnvironment|ProvideDocumentEnvironment|"
    r"NewEnviron|newtcolorbox|newmdenv|newlist|newfloat|DeclareFloatingEnvironment|"
    r"newcases|lstnewenvironment|newsavebox)\*?\s*(?:\[[^\]]*\]\s*)?" + NAME)
OLDSTYLE = re.compile(r"\\(?:def|gdef|let)\s*\\end([A-Za-z@]+)")
CORPUS = None


class Timeout(Exception):
    pass


def _alarm(_s, _f):
    raise Timeout()


def one(job):
    pid, root = job
    signal.signal(signal.SIGALRM, _alarm)
    signal.alarm(60)
    try:
        tex = os.path.join(CORPUS, pid, root)
        text = L.strip_comments(N.read_source(tex))
        extra = list(N.local_styles(tex, text))
        base = os.path.join(CORPUS, pid)
        for f in os.listdir(base):                  # author-shipped classes
            if f.endswith(".cls"):
                extra.append(os.path.join(base, f))
        decl_text = text
        for p in extra:
            try:
                with open(p, encoding="utf-8", errors="replace") as fh:
                    t = L.strip_comments(fh.read())
            except OSError:
                continue
            decl_text += "\n" + t
            if p.endswith(".sty"):
                text += "\n" + t
        s = SF.survey(text, NAME_MAP)
        thm = set(m.group(1) for m in THEOREM.finditer(decl_text))
        for m in DECLTHM.finditer(decl_text):
            thm |= set(x.strip() for x in m.group(1).split(",") if x.strip())
        env = set(m.group(1) for m in ENVIRON.finditer(decl_text))
        env |= set(m.group(1) for m in OLDSTYLE.finditer(decl_text))
        return {"id": pid, "envs": dict(s["envs"]), "thm": sorted(thm),
                "env": sorted(env)}
    except Timeout:
        return {"id": pid, "error": "timeout"}
    except Exception as exc:                        # noqa: BLE001
        return {"id": pid, "error": type(exc).__name__}
    finally:
        signal.alarm(0)


def main(argv=None):
    global CORPUS
    ap = argparse.ArgumentParser()
    ap.add_argument("corpus")
    ap.add_argument("--out")
    ap.add_argument("--workers", type=int, default=16)
    a = ap.parse_args(argv)
    CORPUS = os.path.abspath(a.corpus)
    with open(os.path.join(CORPUS, "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        jobs = [(p[0], p[5]) for p in (l.rstrip("\n").split("\t") for l in fh)
                if len(p) >= 6]
    with mp.Pool(a.workers, maxtasksperchild=200) as pool:
        recs = list(pool.imap_unordered(one, jobs, chunksize=8))
    bad = [r for r in recs if "error" in r]
    recs = sorted((r for r in recs if "error" not in r), key=lambda r: r["id"])
    n = len(recs)
    print("papers=%d failed=%d" % (n, len(bad)))

    occ = collections.Counter()
    pairs = collections.Counter()
    names = collections.defaultdict(set)
    res_df = collections.Counter()
    res_occ = collections.Counter()
    per_paper = []
    for r in recs:
        thm, env = set(r["thm"]), set(r["env"])
        left = set()
        for name, k in r["envs"].items():
            b = name.rstrip("*")
            if name in thm or b in thm:
                h = "own_theorem"
            elif name in env or b in env:
                h = "own_environment"
            else:
                h = "not_declared"
                res_df[name] += 1
                res_occ[name] += k
                left.add(name)
            occ[h] += k
            pairs[h] += 1
            names[h].add(name)
        per_paper.append(left)
    tot = sum(occ.values())
    print("\n=== where the environments a paper uses are defined ===")
    for h in ("own_theorem", "own_environment", "not_declared"):
        print("  %-16s distinct names %5d   pairs %6d   occurrences %8d %5.1f%%"
              % (h, len(names[h]), pairs[h], occ[h], 100.0 * occ[h] / tot))
    all_names = set().union(*names.values())
    only_own = all_names - names["not_declared"]
    print("  all names %d; never used without a declaration: %d"
          % (len(all_names), len(only_own)))

    print("\n=== the remainder (not declared by the paper): %d names ==="
          % len(res_df))
    rtot = sum(res_occ.values())
    for lo, hi, label in ((1, 1, "1 paper"), (2, 9, "2-9"), (10, 55, "10-55"),
                          (56, 10 ** 9, ">=1% of papers")):
        ks = [x for x in res_df if lo <= res_df[x] <= hi]
        print("  %-16s %5d names  %5.1f%% of remainder occurrences"
              % (label, len(ks), 100.0 * sum(res_occ[x] for x in ks) / rtot))
    in_table = [x for x in res_df if x in NAME_MAP]
    print("  already in the table: %d names, %.1f%% of remainder occurrences"
          % (len(in_table), 100.0 * sum(res_occ[x] for x in in_table) / rtot))
    cls = collections.Counter()
    for x in in_table:
        cls[NAME_MAP[x][0]] += 1
    print("  table classes hit: %s" % dict(cls))
    missing = [(x, res_df[x]) for x in res_df if x not in NAME_MAP]
    missing.sort(key=lambda kv: -kv[1])
    print("  not in the table: %d names; >=1%%: %d; 10-55: %d; 2-9: %d; once: %d"
          % (len(missing), sum(1 for _, v in missing if v >= 56),
             sum(1 for _, v in missing if 10 <= v < 56),
             sum(1 for _, v in missing if 2 <= v < 10),
             sum(1 for _, v in missing if v == 1)))
    print("  top 70 missing: " + ", ".join("%s:%d" % kv for kv in missing[:70]))

    ranked = [x for x, _ in res_df.most_common()]
    print("\n=== papers whose whole remainder is inside the top-K names ===")
    for k in (25, 50, 75, 100, 150, 200, 300, 500, len(ranked)):
        have = set(ranked[:k])
        full = sum(1 for s in per_paper if s <= have)
        print("  K=%-5d %5d  %5.1f%%" % (k, full, 100.0 * full / n))

    random.seed(11)
    order = list(range(n))
    random.shuffle(order)
    seen, f = set(), collections.Counter()
    print("\n=== growth of the remainder (random order, seed 11) ===")
    print("  papers  names  in>=1%  in>=3_papers")
    marks = {13, 50, 100, 200, 500, 1000, 2000, 3000, 4000, 5000, n}
    for i, idx in enumerate(order, 1):
        seen |= per_paper[idx]
        f.update(per_paper[idx])
        if i in marks:
            print("  %6d  %5d  %6d  %12d"
                  % (i, len(seen),
                     sum(1 for v in f.values() if v >= max(2, i / 100.0)),
                     sum(1 for v in f.values() if v >= 3)))

    if a.out:
        os.makedirs(a.out, exist_ok=True)
        with open(os.path.join(a.out, "remainder.tsv"), "w",
                  encoding="utf-8") as fh:
            fh.write("env\tpapers\toccurrences\ttable_class\n")
            for x, c in res_df.most_common():
                fh.write("%s\t%d\t%d\t%s\n"
                         % (x, c, res_occ[x], NAME_MAP.get(x, ("",))[0]))
        print("\nwrote remainder.tsv -> " + a.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
