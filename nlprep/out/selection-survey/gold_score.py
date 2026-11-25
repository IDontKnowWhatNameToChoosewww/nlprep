#!/usr/bin/env python3
"""Score the machine prefill against the reviewed gold (SELECTION-PLAN §6).

Reads the prefill snapshot (gold_prefill.jsonl) and the canonical gold, and
writes out/selection-survey/gold_score.json + gold_score.md.

The reviewed file says by="AI": these numbers are prefill-vs-AI agreement, not
human accuracy.  Keep that distinction in the report.
"""
import argparse
import json
import os
import subprocess
import sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
PREFILL = os.path.join(HERE, "gold_prefill.jsonl")
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
OUT = os.path.join(HERE, "gold_score.json")
MD = os.path.join(HERE, "gold_score.md")


def load(path):
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--gold", default=GOLD)
    ap.add_argument("--live", action="store_true",
                    help="run select.py now instead of the prefill snapshot")
    ap.add_argument("--runs", default="/tmp/sel100")
    a = ap.parse_args(argv)
    if a.live:
        script = os.path.join(GTED, "nlprep", "scripts", "select.py")
        pre = []
        for paper in sorted({r["paper"] for r in load(a.gold)}):
            subprocess.run([sys.executable, script, "--run",
                            os.path.join(a.runs, paper), "--paper", paper],
                           capture_output=True, text=True)
            path = os.path.join(a.runs, paper, "selection.jsonl")
            if not os.path.exists(path):
                print("missing run:", paper)
                continue
            pre.extend(load(path))
    else:
        pre = load(PREFILL)
    gold = load(a.gold)
    pre_by = {(r["paper"], r["id"]): r for r in pre}
    gold_by = {(r["paper"], r["id"]): r for r in gold}
    common = set(pre_by) & set(gold_by)

    roles_total = roles_ok = roles_assigned = roles_assigned_ok = 0
    confusion = Counter()
    sent_keep = sent_total = 0
    ctx_keep = ctx_total = 0
    conv_keep = conv_total = 0
    carried_ok = carried_total = 0
    grouping_ok = grouping_total = 0
    closure_ok = closure_total = 0
    item_keep = item_total = 0
    for key in common:
        p, g = pre_by[key], gold_by[key]
        pr = {s["sid"]: s.get("role") for s in p["sentences"]}
        for s in g["sentences"]:
            roles_total += 1
            sent_total += 1
            sent_keep += bool(s.get("keep"))
            got = pr.get(s["sid"])
            same = got == s.get("role")
            if same:
                roles_ok += 1
            else:
                confusion[(got, s.get("role"))] += 1
            if got:
                roles_assigned += 1
                roles_assigned_ok += same
        for c in g["context"]:
            ctx_total += 1
            ctx_keep += bool(c.get("keep"))
        for c in g.get("conventions") or []:
            conv_total += 1
            conv_keep += bool(c.get("keep"))
        for it in g["items"]:
            item_total += 1
            item_keep += bool(it.get("keep"))
        pt = {c.get("target") for c in p.get("carried") or []}
        gt = {c.get("target") for c in g.get("carried") or []}
        carried_total += len(gt)
        carried_ok += len(pt & gt)
        # grouping: the proposition owns the same sentences (items and
        # sentences together; the item/sentence split may differ where a
        # lead-in sits inside an item unit)
        psid = {x["sid"] for x in p.get("sentences") or []} | \
               {sid for it in p.get("items") or [] for sid in it["sids"]}
        gsid = {x["sid"] for x in g.get("sentences") or []} | \
               {sid for it in g.get("items") or [] for sid in it["sids"]}
        grouping_total += 1
        grouping_ok += 1 if psid == gsid else 0
        # closure: every carried target points at at least one sentence
        for c in g.get("carried") or []:
            closure_total += 1
            closure_ok += 1 if c.get("sids") else 0

    res = {
        "propositions": len(common),
        "by": sorted({r.get("by") for r in gold}),
        "roles": {"total": roles_total, "match": roles_ok,
                  "assigned": roles_assigned,
                  "assigned_match": roles_assigned_ok,
                  "precision_assigned": round(roles_assigned_ok / roles_assigned, 3)
                  if roles_assigned else 0,
                  "coverage": round(roles_assigned / roles_total, 3)
                  if roles_total else 0,
                  "accuracy": round(roles_ok / roles_total, 3) if roles_total else 0,
                  "changes": dict(("%s->%s" % k, v)
                                  for k, v in confusion.most_common(12))},
        "keep": {
            "sentences": [sent_keep, sent_total],
            "context": [ctx_keep, ctx_total],
            "context_rate": round(ctx_keep / ctx_total, 3) if ctx_total else 0,
            "conventions": [conv_keep, conv_total],
            "items": [item_keep, item_total],
        },
        "carried": {"total": carried_total, "same_target": carried_ok},
        "grouping": {"propositions": grouping_ok, "total": grouping_total},
        "closure": {"carried": closure_total, "with_sentences": closure_ok},
    }
    batch = os.path.join(HERE, "select_100.json")
    if os.path.exists(batch):
        b = json.load(open(batch, encoding="utf-8"))
        res["hundred"] = {"propositions": b.get("propositions"),
                          "roles_pending": b.get("roles_pending"),
                          "identical_twice": b.get("identical_twice"),
                          "skipped": b.get("skipped")}
    json.dump(res, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    lines = ["# 预填 vs 复核（AI）", "",
             "复核文件 `by=\"AI\"`：下面是**一致性**，不是人工准确率。", "",
             "| 项 | 值 |", "|:--|:--|",
             "| 命题 | %d |" % res["propositions"],
             "| 角色一致（全部句子） | %d/%d = %.1f%% |" % (
                 roles_ok, roles_total, 100.0 * roles_ok / roles_total),
             "| **机械判定的精确率** | **%d/%d = %.1f%%** |" % (
                 roles_assigned_ok, roles_assigned,
                 100.0 * roles_assigned_ok / max(1, roles_assigned)),
             "| 覆盖（机械判定占全部） | %d/%d = %.1f%% |" % (
                 roles_assigned, roles_total,
                 100.0 * roles_assigned / max(1, roles_total)),
             "| 句子保留 | %d/%d |" % (sent_keep, sent_total),
             "| 上下文保留 | %d/%d = %.1f%% |" % (ctx_keep, ctx_total,
                                                  100.0 * ctx_keep / ctx_total),
             "| 约定保留 | %d/%d |" % (conv_keep, conv_total),
             "| 条目保留 | %d/%d |" % (item_keep, item_total),
             "| 引用目标一致 | %d/%d |" % (carried_ok, carried_total),
             "| 分组（条目并回同一命题） | %d/%d |" % (grouping_ok, grouping_total),
             "| 引用闭包（目标都有句子） | %d/%d |" % (closure_ok, closure_total), "",
             "## 角色改动最多的几类", "", "| 预填 → 复核 | 句数 |", "|:--|--:|"]
    for k, v in confusion.most_common(10):
        lines.append("| %s → %s | %d |" % (k[0], k[1], v))
    open(MD, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(json.dumps(res, ensure_ascii=False, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
