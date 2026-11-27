#!/usr/bin/env python3
"""Score selection.py against the certain standard set (data/selection_gold.jsonl).

The standard set holds structural facts only (gold_certain.py).  Every check here
is a definitional expectation, so any mismatch is a code bug, not a matter of
judgement.  The AI review is kept as evidence and is not scored.
"""
import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "selection.py")
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
OUT = os.path.join(HERE, "gold_score.json")
DROP_ENV = {"remark", "example", "note", "proof", "prose", "item", "caption",
            "footnote", "acknowledgments", "acknowledgements"}
MD = os.path.join(HERE, "gold_score.md")


def load(path, default=None):
    if not os.path.exists(path):
        return default
    if path.endswith(".jsonl"):
        return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
    return json.load(open(path, encoding="utf-8"))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", default="/tmp/sel100")
    ap.add_argument("--answers", default=None)
    a = ap.parse_args(argv)
    gold = load(GOLD)
    # A run directory with nothing in it used to pass every negative check
    # ("never selected") vacuously and then overwrite the archived result.
    if not os.path.isdir(a.runs):
        print("no run directory: %s" % a.runs)
        return 2
    missing = [g["paper"] for g in gold if not g.get("skipped")
               and not os.path.exists(os.path.join(a.runs, g["paper"],
                                                   "sentences.jsonl"))]
    if missing:
        print("%d papers have no sentences.jsonl under %s (e.g. %s); run sel_run.py first"
              % (len(missing), a.runs, ", ".join(missing[:3])))
        return 2
    stats = {}
    fails = []

    def bump(k, ok, detail=""):
        s = stats.setdefault(k, [0, 0])
        s[0] += 1
        s[1] += 1 if ok else 0
        if not ok and len(fails) < 30:
            fails.append("[%s] %s" % (k, detail))

    for g in gold:
        pid = g["paper"]
        if g.get("skipped"):
            continue
        run = os.path.join(a.runs, pid)
        cmd = [sys.executable, SCRIPT, "--run", run, "--paper", pid]
        if a.answers:
            cmd += ["--answers", a.answers]
        subprocess.run(cmd, capture_output=True, text=True)
        rows = load(os.path.join(run, "selection.jsonl"), [])
        todo = (load(os.path.join(run, "selection_llm_todo.json"), {}) or {}).get("items") or []
        by_id = {r["id"]: r for r in rows}
        roles = {}
        for r in rows:
            for s in r.get("sentences") or []:
                roles[s["sid"]] = s
        # 1. content_kind -> role
        for sid, want in (g.get("kinds") or {}).items():
            if sid in roles:
                bump("kind", roles[sid].get("role") == want,
                     "%s %s got %r want %r" % (pid, sid, roles[sid].get("role"), want))
            else:
                bump("kind-not-selected", True)
        # 2. items: merged iff the base is a proposition
        for it in g.get("items") or []:
            if it["base"] in by_id:
                got = [x for x in by_id[it["base"]]["items"]
                       if x["unit"] == it["unit"]]
                bump("item", bool(got) and got[0]["sids"] == it["sids"],
                     "%s %s" % (pid, it["unit"]))
            else:
                env = (it.get("env") or "").lower().rstrip("*")
                if env in DROP_ENV:
                    bump("item-dropped", True)
                else:
                    bump("item-asked", any(q["kind"] == "purpose"
                                           and q["unit"] in (it["base"], it["unit"])
                                           for q in todo),
                         "%s %s base not a prop and no purpose question"
                         % (pid, it["unit"]))
        # 3. references of selected sentences
        for ref in g.get("refs") or []:
            if ref["sid"] not in roles:
                continue
            hit = None
            for r in rows:
                for c in r.get("carried") or []:
                    if c.get("ref") == ref["ref"] and c.get("target") == ref["target"]:
                        hit = c
            target = ref["target"]
            want = ref.get("want")
            if want is None:                      # older gold file
                if ref.get("item") or ref.get("base"):
                    want = "item"
                elif ref.get("unit"):
                    want = "unit"
                elif ref.get("formula"):
                    want = "formula"
                else:
                    want = "unresolved"
            if want == "unresolved":
                bump("ref-unresolved", hit is None,
                     "%s %s %s" % (pid, ref["sid"], target))
            else:
                bump("ref", bool(hit) and hit.get("kind") == want,
                     "%s %s %s got %r want %r" % (pid, ref["sid"], target,
                                                  hit and hit.get("kind"), want))
        # 4. footnotes
        for fn in g.get("footnotes") or []:
            found = any(fn["ref"] == f.get("ref")
                        for r in rows for f in r.get("footnotes") or [])
            if any(fn["ref"] == fid for r in rows
                   for s in (r.get("sentences") or [])
                   for fid in (roles.get(s["sid"], {}).get("formulas") or [])):
                bump("footnote", found, "%s %s" % (pid, fn["ref"]))
        # 5. conventions
        for c in g.get("conventions") or []:
            attached = any(c["sid"] == x.get("sid") for r in rows
                           for x in r.get("conventions") or [])
            if c["scope"] is None:
                asked = any(q["kind"] == "convention_scope" and q["sid"] == c["sid"]
                            for q in todo)
                bump("convention-asked", asked and not attached,
                     "%s %s" % (pid, c["sid"]))
            else:
                # only propositions whose scope falls inside the convention's
                # scope must carry it; when none does, the check is vacuous
                inside = [r for r in rows
                          if list(c["scope"])
                          == list(r.get("section_scope") or [])[:len(c["scope"])]]
                bumped = all(any(c["sid"] == x.get("sid")
                                 for x in r.get("conventions") or [])
                             for r in inside)
                bump("convention", bumped, "%s %s inside=%d"
                     % (pid, c["sid"], len(inside)))
        # 6. introduction flag
        for unit in g.get("intro") or []:
            if unit in by_id:
                bump("intro", bool((by_id[unit].get("flags") or {})
                                   .get("in_introduction")), "%s %s" % (pid, unit))
        # 7. has_where
        for sid in g.get("has_where") or []:
            if sid in roles:
                bump("has_where", bool(roles[sid].get("has_where")),
                     "%s %s" % (pid, sid))

    res = {k: {"checked": v[0], "ok": v[1],
               "rate": round(v[1] / v[0], 3) if v[0] else 1.0}
           for k, v in sorted(stats.items())}
    total = sum(v["checked"] for v in res.values())
    ok = sum(v["ok"] for v in res.values())
    res["all"] = {"checked": total, "ok": ok,
                  "rate": round(ok / total, 3) if total else 1.0}
    batch = os.path.join(HERE, "select_100.json")
    if os.path.exists(batch):
        b = json.load(open(batch, encoding="utf-8"))
        res["hundred"] = {"propositions": b.get("propositions"),
                          "llm_pending": b.get("llm_pending"),
                          "roles_pending": b.get("roles_pending"),
                          "identical_twice": b.get("identical_twice"),
                          "skipped": b.get("skipped")}
    json.dump(res, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    lines = ["# 机械判定 vs 确定无疑的标准集", "",
             "标准集只含结构事实（`data/selection_gold.jsonl`，由 `gold_certain.py` 生成），"
             "任何不一致都是代码错。", "",
             "| 类别 | 通过 / 检查 | 比率 |", "|:--|--:|--:|"]
    for k, v in res.items():
        if k in ("all", "hundred"):
            continue
        lines.append("| %s | %d / %d | %.1f%% |" % (k, v["ok"], v["checked"],
                                                    100.0 * v["rate"]))
    lines.append("| **合计** | **%d / %d** | **%.1f%%** |"
                 % (res["all"]["ok"], res["all"]["checked"],
                    100.0 * res["all"]["rate"]))
    if fails:
        lines += ["", "## 前几条不一致", ""] + ["- " + f for f in fails[:20]]
    open(MD, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(json.dumps({"all": res["all"], "by_kind": {
        k: v for k, v in res.items() if k not in ("all", "hundred")},
        "hundred": res.get("hundred")}, ensure_ascii=False, indent=1)[:1800])
    return 0


if __name__ == "__main__":
    sys.exit(main())
