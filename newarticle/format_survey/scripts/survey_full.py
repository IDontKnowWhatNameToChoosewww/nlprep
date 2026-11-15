#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Full-corpus format survey with document frequencies.

One pass over manifest.tsv (root file + \\input + local .sty), in parallel.
Answers: how many names, how many of them matter, how many resolve to a
known function, and does anything saturate.

    python3 survey_full.py CORPUS --out DIR [--workers 16]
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
import time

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
LEX = N.build_lexicon()
KINDS = {n.lower(): v[1] for n, v in NAME_MAP.items() if v[0] == "statement"}

THM = re.compile(
    r"\\(?:newtheorem|spnewtheorem|newmdtheoremenv)\*?\s*"
    r"(?:\[[^\]]*\]\s*)?\{\s*([A-Za-z@*]+)\s*\}\s*(?:\[[^\]]*\]\s*)?\{")
DECL = re.compile(r"\\declaretheorem\s*(?:\[([^\]]*)\])?\s*\{\s*([A-Za-z@*,\s]+)\}")
NEWENV = re.compile(r"\\(?:re)?newenvironment\*?\s*\{\s*([A-Za-z@*]+)\s*\}")
CORPUS = None


def norm_title(title):
    t = re.sub(r"\\[A-Za-z]+\s*|[{}$~.:]", " ", title)
    return " ".join(re.findall(r"[A-Za-zÀ-ÿ]+", t.lower()))


def title_kind(title):
    for w in norm_title(title).split():
        if w in KINDS:
            return KINDS[w]
        if w.endswith("s") and w[:-1] in KINDS:
            return KINDS[w[:-1]]
    return None


class Timeout(Exception):
    pass


def _alarm(_s, _f):
    raise Timeout()


def one(job):
    pid, root = job
    rec = {"id": pid}
    signal.signal(signal.SIGALRM, _alarm)
    signal.alarm(60)
    try:
        tex = os.path.join(CORPUS, pid, root)
        text = L.strip_comments(N.read_source(tex))
        for sty in N.local_styles(tex, text):
            try:
                with open(sty, encoding="utf-8", errors="replace") as fh:
                    text += "\n" + L.strip_comments(fh.read())
            except OSError:
                pass
        s = SF.survey(text, NAME_MAP)
        thm = {}
        for m in THM.finditer(text):
            end = L.find_group_end(text, m.end() - 1)
            if end:
                thm[m.group(1)] = text[m.end(): end - 1][:80]
        for m in DECL.finditer(text):
            t = re.search(r"(?:name|title)\s*=\s*\{?([^,\]}]+)", m.group(1) or "")
            for name in m.group(2).split(","):
                if name.strip():
                    thm[name.strip()] = t.group(1) if t else name.strip()
        rec["envs"] = dict(s["envs"])
        rec["thm"] = thm
        rec["newenv"] = sorted(set(m.group(1) for m in NEWENV.finditer(text)))
        rec["display"] = sorted(s["display"])
        rec["lists"] = sorted(s["lists"])
        rec["off"] = sorted(set(s["math_cmds"]) - LEX - s["custom"])
        rec["n_custom"] = len(s["custom"])
        rec["n_math"] = len(s["math_cmds"])
    except Timeout:
        rec["error"] = "timeout"
    except Exception as exc:                      # noqa: BLE001
        rec["error"] = type(exc).__name__
    finally:
        signal.alarm(0)
    return rec


def classify(name, rec):
    """how one environment name in one paper gets its function"""
    if name in NAME_MAP:
        return "table"
    base = name.rstrip("*")
    title = rec["thm"].get(name, rec["thm"].get(base))
    if title is not None:
        return "thm_known" if title_kind(title) else "thm_new_title"
    if name in rec["newenv"] or base in rec["newenv"]:
        return "newenvironment"
    return "undeclared"


def main(argv=None):
    global CORPUS
    ap = argparse.ArgumentParser()
    ap.add_argument("corpus")
    ap.add_argument("--out", required=True)
    ap.add_argument("--workers", type=int, default=16)
    a = ap.parse_args(argv)
    CORPUS = os.path.abspath(a.corpus)
    os.makedirs(a.out, exist_ok=True)
    with open(os.path.join(CORPUS, "manifest.tsv"), encoding="utf-8") as fh:
        next(fh)
        jobs = [(p[0], p[5]) for p in (l.rstrip("\n").split("\t") for l in fh)
                if len(p) >= 6]
    t0 = time.time()
    with mp.Pool(a.workers, maxtasksperchild=200) as pool:
        recs = list(pool.imap_unordered(one, jobs, chunksize=8))
    wall = time.time() - t0
    bad = [r for r in recs if "error" in r]
    recs = sorted((r for r in recs if "error" not in r), key=lambda r: r["id"])
    n = len(recs)
    print("papers=%d  failed=%d  wall=%.0fs" % (n, len(bad), wall))
    for r in bad[:10]:
        print("  FAILED %s %s" % (r["id"], r["error"]))

    # ---- environment names: document frequency and how each is resolved
    df = collections.Counter()
    occ = collections.Counter()
    how_pairs = collections.Counter()
    how_occ = collections.Counter()
    how_by_name = collections.defaultdict(collections.Counter)
    papers_clean = {"table": 0, "table+thm": 0}
    for r in recs:
        kinds = set()
        for name, k in r["envs"].items():
            df[name] += 1
            occ[name] += k
            h = classify(name, r)
            how_pairs[h] += 1
            how_occ[h] += k
            how_by_name[name][h] += 1
            kinds.add(h)
        papers_clean["table"] += kinds <= {"table"}
        papers_clean["table+thm"] += kinds <= {"table", "thm_known"}
    tot_pairs, tot_occ = sum(how_pairs.values()), sum(how_occ.values())
    print("\n=== environment names: %d distinct, %d occurrences ==="
          % (len(df), tot_occ))
    for lo, hi, label in ((1, 1, "exactly 1 paper"), (2, 9, "2-9 papers"),
                          (10, 55, "10-55 papers"), (56, 10 ** 9, ">=1% of papers")):
        names = [x for x in df if lo <= df[x] <= hi]
        print("  %-18s %5d names  %5.1f%% of occurrences"
              % (label, len(names),
                 100.0 * sum(occ[x] for x in names) / tot_occ))
    print("\n=== how each (paper, name) gets its function ===")
    order = ["table", "thm_known", "thm_new_title", "newenvironment", "undeclared"]
    for h in order:
        print("  %-16s pairs %6d %5.1f%%   occurrences %7d %5.1f%%"
              % (h, how_pairs[h], 100.0 * how_pairs[h] / tot_pairs,
                 how_occ[h], 100.0 * how_occ[h] / tot_occ))
    print("  papers fully covered: table only %d (%.1f%%); table + own "
          "\\newtheorem %d (%.1f%%)"
          % (papers_clean["table"], 100.0 * papers_clean["table"] / n,
             papers_clean["table+thm"], 100.0 * papers_clean["table+thm"] / n))

    # ---- cost curve: add the K most common unresolved items, by hand
    def key_of(name, r):
        h = classify(name, r)
        if h in ("table", "thm_known"):
            return None
        if h == "thm_new_title":
            base = name.rstrip("*")
            return "title:" + norm_title(r["thm"].get(name, r["thm"].get(base, "")))
        return "env:" + name.rstrip("*")

    need = []
    key_papers = collections.Counter()
    for r in recs:
        ks = set(k for k in (key_of(x, r) for x in r["envs"]) if k)
        need.append(ks)
        key_papers.update(ks)
    ranked = [k for k, _ in key_papers.most_common()]
    curve = []
    print("\n=== cost curve: unresolved items %d; add the top K by hand ==="
          % len(ranked))
    for k in (0, 5, 10, 20, 50, 100, 200, len(ranked)):
        have = set(ranked[:k])
        full = sum(1 for ks in need if ks <= have)
        curve.append((k, full, 100.0 * full / n))
        print("  K=%-5d papers fully resolved %5d  %5.1f%%" % curve[-1])
    print("  top 25: " + ", ".join("%s:%d" % (k, key_papers[k]) for k in ranked[:25]))

    # ---- theorem titles
    titles = collections.Counter()
    title_papers = collections.Counter()
    for r in recs:
        seen = set()
        for name, title in r["thm"].items():
            if name in r["envs"] or name + "*" in r["envs"]:
                seen.add(norm_title(title))
        for t in seen:
            title_papers[t] += 1
    known_t = [t for t in title_papers if title_kind(t)]
    new_t = [t for t in title_papers if not title_kind(t)]
    print("\n=== printed titles of used \\newtheorem environments ===")
    print("  distinct titles %d: map to an existing kind %d, new %d"
          % (len(title_papers), len(known_t), len(new_t)))
    print("  new titles in >=1%% of papers: %d;  in exactly one paper: %d"
          % (sum(1 for t in new_t if title_papers[t] >= n / 100.0),
             sum(1 for t in new_t if title_papers[t] == 1)))
    print("  top new titles: " + ", ".join(
        "%s:%d" % (t or "(empty)", title_papers[t])
        for t in sorted(new_t, key=lambda t: -title_papers[t])[:30]))

    # ---- undeclared / newenvironment leftovers by document frequency
    left = collections.Counter()
    for name, c in how_by_name.items():
        k = c["undeclared"] + c["newenvironment"]
        if k:
            left[name] = k
    print("\n=== names with no table entry and no \\newtheorem: %d distinct ==="
          % len(left))
    print("  in >=1%% of papers: %d;  in exactly one paper: %d"
          % (sum(1 for v in left.values() if v >= n / 100.0),
             sum(1 for v in left.values() if v == 1)))
    print("  top: " + ", ".join("%s:%d" % kv for kv in left.most_common(40)))

    # ---- display / list spellings
    disp = collections.Counter()
    lists = collections.Counter()
    for r in recs:
        disp.update(r["display"])
        lists.update(r["lists"])
    print("\n=== display-math spellings: %d ===" % len(disp))
    print("  " + ", ".join("%s:%d" % kv for kv in disp.most_common()))
    print("=== list spellings: %d distinct; in >=1%% of papers: %d; once: %d ==="
          % (len(lists), sum(1 for v in lists.values() if v >= n / 100.0),
             sum(1 for v in lists.values() if v == 1)))

    # ---- math commands outside the lexicon
    off = collections.Counter()
    for r in recs:
        off.update(r["off"])
    print("\n=== math-mode commands outside the lexicon: %d distinct ===" % len(off))
    for lo, hi, label in ((1, 1, "exactly 1 paper"), (2, 9, "2-9"),
                          (10, 55, "10-55"), (56, 10 ** 9, ">=1% of papers")):
        print("  %-16s %5d" % (label, sum(1 for v in off.values() if lo <= v <= hi)))
    print("  top 60: " + ", ".join("%s:%d" % kv for kv in off.most_common(60)))
    per = sorted(len(r["off"]) for r in recs)
    print("  per paper: median=%d p90=%d max=%d; papers with none: %d (%.1f%%)"
          % (per[n // 2], per[int(n * .9)], per[-1],
             sum(1 for v in per if v == 0), 100.0 * sum(1 for v in per if v == 0) / n))

    # ---- growth, shuffled order
    random.seed(11)
    order_recs = recs[:]
    random.shuffle(order_recs)
    marks = [13, 50, 100, 200, 500, 1000, 2000, 3000, 4000, 5000, n]
    s_env, s_title, s_disp, s_off, s_left = set(), set(), set(), set(), set()
    f_env = collections.Counter()
    f_off = collections.Counter()
    rows = []
    for i, r in enumerate(order_recs, 1):
        s_env |= set(r["envs"])
        f_env.update(r["envs"].keys())
        for name, title in r["thm"].items():
            if name in r["envs"] or name + "*" in r["envs"]:
                s_title.add(norm_title(title))
        s_disp |= set(r["display"])
        s_off |= set(r["off"])
        f_off.update(r["off"])
        if i in marks:
            rows.append((i, len(s_env),
                         sum(1 for v in f_env.values() if v >= max(2, i / 100.0)),
                         len(s_title), len(s_disp), len(s_off),
                         sum(1 for v in f_off.values() if v >= max(2, i / 100.0))))
    print("\n=== growth (random order, seed 11) ===")
    print("  papers  env_names  env>=1%  thm_titles  display  off_lex  off>=1%")
    for row in rows:
        print("  %6d  %9d  %7d  %10d  %7d  %7d  %7d" % row)

    # ---- files
    with open(os.path.join(a.out, "env_names.tsv"), "w", encoding="utf-8") as fh:
        fh.write("env\tpapers\toccurrences\ttable\tthm_known\tthm_new_title\t"
                 "newenvironment\tundeclared\n")
        for name, c in df.most_common():
            h = how_by_name[name]
            fh.write("%s\t%d\t%d\t%s\n" % (name, c, occ[name], "\t".join(
                str(h[k]) for k in order)))
    with open(os.path.join(a.out, "theorem_titles.tsv"), "w",
              encoding="utf-8") as fh:
        fh.write("title\tpapers\tkind\n")
        for t, c in title_papers.most_common():
            fh.write("%s\t%d\t%s\n" % (t, c, title_kind(t) or ""))
    with open(os.path.join(a.out, "off_lexicon.tsv"), "w", encoding="utf-8") as fh:
        fh.write("command\tpapers\n")
        for c, k in off.most_common():
            fh.write("%s\t%d\n" % (c, k))
    with open(os.path.join(a.out, "display_spellings.tsv"), "w",
              encoding="utf-8") as fh:
        fh.write("spelling\tpapers\n")
        for c, k in disp.most_common():
            fh.write("%s\t%d\n" % (c, k))
    with open(os.path.join(a.out, "growth.tsv"), "w", encoding="utf-8") as fh:
        fh.write("papers\tenv_names\tenv_ge_1pct\tthm_titles\tdisplay\t"
                 "off_lexicon\toff_ge_1pct\n")
        for row in rows:
            fh.write("\t".join(str(x) for x in row) + "\n")
    with open(os.path.join(a.out, "coverage.tsv"), "w", encoding="utf-8") as fh:
        fh.write("added_by_hand\tpapers_fully_resolved\tpercent\n")
        for row in curve:
            fh.write("%d\t%d\t%.1f\n" % row)
    with open(os.path.join(a.out, "unresolved.tsv"), "w", encoding="utf-8") as fh:
        fh.write("item\tpapers\n")
        for k in ranked:
            fh.write("%s\t%d\n" % (k, key_papers[k]))
    print("\nwrote env_names.tsv theorem_titles.tsv off_lexicon.tsv "
          "display_spellings.tsv growth.tsv coverage.tsv unresolved.tsv -> " + a.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
