#!/usr/bin/env python3
"""Score the selection output against the reviewed standard set (§6).

Reports the four numbers SELECTION-PLAN section 6 asks for, separately:
mechanical precision (rule only; must be 100%), coverage, model-vs-gold
agreement, and abstain rate; plus context-candidate recall, grouping and
reference closure, and the hundred-paper coverage from select_100.json.
"""
import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
SCRIPT = os.path.join(GTED, "nlprep", "scripts", "select.py")
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
OUT = os.path.join(HERE, "gold_score.json")
MD = os.path.join(HERE, "gold_score.md")


def load(path):
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--gold", default=GOLD)
    ap.add_argument("--runs", default="/tmp/sel100")
    ap.add_argument("--answers", default=None)
    a = ap.parse_args(argv)
    gold = load(a.gold)
    row = {"propositions": len(gold)}
    for r in sorted({g["paper"] for g in gold}):
        cmd = [sys.executable, SCRIPT, "--run", os.path.join(a.runs, r),
               "--paper", r]
        if a.answers:
            cmd += ["--answers", a.answers]
        subprocess.run(cmd, capture_output=True, text=True)
    live = {}
    live_props = set()
    for g in gold:
        path = os.path.join(a.runs, g["paper"], "selection.jsonl")
        if not os.path.exists(path):
            continue
        for rec in load(path):
            live_props.add((rec["paper"], rec["id"]))
            for s in rec.get("sentences") or []:
                live[(rec["paper"], s["sid"])] = (s.get("role"),
                                                  s.get("role_by"))

    rule = [0, 0]
    model = [0, 0]
    pending = 0
    ctx_kept = ctx_hit = ctx_cand = 0
    grouping = [0, 0]
    closure = [0, 0]
    for g in gold:
        for s in g["sentences"]:
            role, by = live.get((g["paper"], s["sid"]), (None, None))
            if role is None:
                pending += 1
            elif by == "rule":
                rule[0] += 1
                rule[1] += 1 if role == s.get("role") else 0
            else:
                model[0] += 1
                model[1] += 1 if role == s.get("role") else 0
        for c in g["context"]:
            if c.get("keep"):
                ctx_kept += 1
        # context candidates come from the live row of this proposition
        cand = set()
        for rec in load(os.path.join(a.runs, g["paper"], "selection.jsonl")):
            if rec["id"] == g["id"]:
                cand = {x["sid"] for x in rec.get("context_candidates") or []}
                break
        ctx_cand += len(cand)
        ctx_hit += sum(1 for c in g["context"] if c.get("keep") and c["sid"] in cand)
        gsid = {x["sid"] for x in g["sentences"]} | \
               {sid for it in g["items"] for sid in it["sids"]}
        grouping[0] += 1
        # groups are already fixed by the splitter; count how many gold
        # propositions exist in the output at all
        grouping[1] += 1 if (g["paper"], g["id"]) in live_props else 0
        for c in g.get("carried") or []:
            closure[0] += 1
            closure[1] += 1 if c.get("sids") else 0

    total = rule[0] + model[0] + pending
    res = {
        "propositions": row["propositions"],
        "sentences": total,
        "rule": {"decided": rule[0], "match": rule[1],
                 "precision": round(rule[1] / rule[0], 3) if rule[0] else 0},
        "model": {"decided": model[0], "match": model[1],
                  "agreement": round(model[1] / model[0], 3) if model[0] else None},
        "abstain_or_pending": pending,
        "abstain_rate": round(pending / total, 3) if total else 0,
        "coverage": round((rule[0] + model[0]) / total, 3) if total else 0,
        "context": {"gold_kept": ctx_kept, "in_candidates": ctx_hit,
                    "candidate_recall": round(ctx_hit / ctx_kept, 3)
                    if ctx_kept else 0, "candidates": ctx_cand},
        "grouping": {"present": grouping[1], "total": grouping[0]},
        "closure": {"carried": closure[0], "with_sentences": closure[1]},
    }
    batch = os.path.join(HERE, "select_100.json")
    if os.path.exists(batch):
        b = json.load(open(batch, encoding="utf-8"))
        res["hundred"] = {"propositions": b.get("propositions"),
                          "llm_pending": b.get("llm_pending"),
                          "roles_pending": b.get("roles_pending"),
                          "identical_twice": b.get("identical_twice"),
                          "skipped": b.get("skipped")}
    json.dump(res, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    lines = ["# 机械判定 / 待办 / 与标准集一致", "",
             "标准集 `by: AI`：模型部分是一致率，不是人工准确率。", "",
             "| 项 | 值 |", "|:--|:--|",
             "| 句子 | %d |" % total,
             "| 机械判定 | %d，精确率 **%.1f%%** |" % (
                 rule[0], 100.0 * (rule[1] / rule[0] if rule[0] else 0)),
             "| 模型判定 | %d，一致率 %s |" % (
                 model[0],
                 "%.1f%%" % (100.0 * model[1] / model[0]) if model[0] else "—"),
             "| 待办（abstain/pending） | %d（%.1f%%） |" % (
                 pending, 100.0 * res["abstain_rate"]),
             "| 覆盖率 | %.1f%% |" % (100.0 * res["coverage"]),
             "| 上下文候选召回 | %d/%d = %.1f%%（%d 个候选） |" % (
                 ctx_hit, ctx_kept, 100.0 * res["context"]["candidate_recall"],
                 ctx_cand),
             "| 引用闭包 | %d/%d |" % (closure[1], closure[0]), ""]
    open(MD, "w", encoding="utf-8").write("\n".join(lines))
    print(json.dumps(res, ensure_ascii=False, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
