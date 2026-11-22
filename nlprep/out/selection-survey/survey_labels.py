#!/usr/bin/env python3
"""Survey part 2: are statement labels reachable, and how are theorem envs declared?

For the same 100 papers:

* parse every ``\\newtheorem``/``\\newtheorem*`` declaration in the source:
  name, shared counter (inheritance), display name, whether the display name is empty;
* normalize the paper (no models) and look at where ``\\label{...}`` sits:
  next to ``\\begin{statement}`` (a statement label) or next to a display;
* check whether those labels survive into the artifacts (formulas.json labels);
* count how many ``\\ref`` targets in the survey data resolve to a statement label.

Writes /tmp/survey_labels.json.
"""
import json
import multiprocessing as mp
import os
import re
import sys

GTED = "/home/roger/gted"
sys.path.insert(0, GTED + "/nlprep/scripts")
import latex2nl as L  # noqa: E402
import normalize as N  # noqa: E402

NEWTHM = re.compile(r"\\newtheorem\*?\s*\{([^{}]+)\}\s*(?:\[([^\]]*)\])?\s*\{([^{}]*)\}")
STMT = re.compile(r"\\begin\{statement\}\{[^{}]*\}")
LABEL = re.compile(r"\\label\{([^{}]*)\}")


def one(job):
    pid, tex = job
    try:
        src = N.read_source(tex)
        decls = [(m.group(1), m.group(2) or "", m.group(3).strip())
                 for m in NEWTHM.finditer(src)]
        n = N.Normalizer(paper=pid)
        norm = n.normalize(src)
        stmt_labels, disp_labels, loose = [], [], 0
        for m in LABEL.finditer(norm):
            before = norm[max(0, m.start() - 120):m.start()]
            after = norm[m.end():m.end() + 80]
            if stmt_before(before):
                stmt_labels.append(m.group(1))
            elif "\\begin{display}" in after[:40]:
                disp_labels.append(m.group(1))
            else:
                loose += 1
        return pid, {"decls": decls, "stmt_labels": stmt_labels,
                     "disp_labels": disp_labels, "loose": loose,
                     "error": None}
    except Exception as exc:  # noqa: BLE001
        return pid, {"error": repr(exc)[:160]}


def stmt_before(before: str) -> bool:
    """True when the last ``\\begin{statement}`` is the closest environment."""
    s = before.rfind("\\begin{statement}")
    if s < 0:
        return False
    for other in ("\\end{statement}", "\\begin{display}", "\\end{display}",
                  "\\begin{proof}"):
        if before.rfind(other) > s:
            return False
    return True


def main():
    rows = {}
    with open(GTED + "/newarticle/manifest.tsv", encoding="utf-8") as fh:
        next(fh)
        for line in fh:
            p = line.rstrip("\n").split("\t")
            if len(p) >= 6:
                rows[p[0]] = p[5]
    ids = sorted(rows)[::56][:100]
    jobs = [(pid, "%s/newarticle/%s/%s" % (GTED, pid, rows[pid])) for pid in ids]
    with mp.Pool(16) as pool:
        out = dict(pool.map(one, jobs, chunksize=1))

    raw = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
    decls = Counter = {}
    import collections
    stats = collections.Counter()
    empty_names = collections.Counter()
    inherited = collections.Counter()
    by_name = {}
    for pid, v in out.items():
        if v.get("error"):
            stats["errors"] += 1
            continue
        for name, counter, display in v["decls"]:
            stats["decls"] += 1
            by_name.setdefault(name, set()).add(pid)
            if counter:
                inherited[name] += 1
                stats["with_counter"] += 1
            if not display or re.fullmatch(r"[\s$\\!{}\\,.;:]*", display):
                empty_names[name] += 1
                stats["empty_display"] += 1
        stats["stmt_labels"] += len(v["stmt_labels"])
        stats["disp_labels"] += len(v["disp_labels"])
        stats["loose_labels"] += v["loose"]
        # labels that survive into formulas.json (survey raw)
        form_labels = {f.get("label") for f in raw[pid]["formulas"].values()
                       if f.get("label")} if pid in raw else set()
        stats["stmt_labels_in_artifacts"] += len(set(v["stmt_labels"]) & form_labels)
        stats["disp_labels_in_artifacts"] += len(set(v["disp_labels"]) & form_labels)
        # ref targets that resolve to a statement label
        all_labels = set(v["stmt_labels"]) | set(v["disp_labels"])
        for f in raw.get(pid, {}).get("formulas", {}).values():
            if f.get("kind") == "ref":
                t = (f.get("ref_target") or "").strip()
                if t and t in set(v["stmt_labels"]):
                    stats["refs_to_stmt_labels"] += 1
                elif t and t in all_labels:
                    stats["refs_to_any_label"] += 1
                elif t and f.get("ref_kind") in ("ref", "eqref", "cref", "Cref"):
                    stats["refs_unresolved"] += 1

    res = {
        "papers": len(out),
        "stats": dict(stats),
        "empty_display_names": dict(empty_names.most_common(12)),
        "inherited_counters": dict(inherited.most_common(12)),
        "declared_names": {k: len(v) for k, v in sorted(by_name.items())[:40]},
        "declared_names_total": len(by_name),
    }
    json.dump(res, open("/tmp/survey_labels.json", "w"), ensure_ascii=False, indent=1)
    print(json.dumps(res, ensure_ascii=False, indent=1)[:3000])


if __name__ == "__main__":
    main()
