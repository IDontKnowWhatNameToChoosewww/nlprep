#!/usr/bin/env python3
"""Build the human check sheet for DepCCG's subject/predicate/object on prose.

Picks 50 sentences of running text (the ones paragraph selection has to judge),
shows the sentence next to what DepCCG made of it, and leaves three columns blank
for a person: 判断 (对 / 部分对 / 错), 缺什么, 备注.

    python3 depccg_review.py /tmp/dm --out nlprep/out/depccg-review
"""
import argparse
import json
import os
import random
import re

KEEP_ENV = ("prose", "item")


def load_jsonl(path):
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("run")
    ap.add_argument("--out", default="nlprep/out/depccg-review")
    ap.add_argument("--n", type=int, default=50)
    ap.add_argument("--seed", type=int, default=20261129)
    a = ap.parse_args(argv)

    sents = {s["sid"]: s for s in load_jsonl(os.path.join(a.run, "sentences.jsonl"))}
    parses = load_jsonl(os.path.join(a.run, "parses.jsonl"))

    pool = []
    for p in parses:
        s = sents.get(p["sid"])
        if not s:
            continue
        if (s.get("env") or "").lower() not in KEEP_ENV:
            continue
        if s.get("content_kind") in ("formula_only", "reference_only"):
            continue
        text = s.get("text") or ""
        if len(text.split()) < 5:
            continue
        pool.append((p, s))

    random.Random(a.seed).shuffle(pool)
    pick = pool[:a.n]

    os.makedirs(a.out, exist_ok=True)
    lines = [
        "# DepCCG 主谓宾核对（%d 句正文）" % len(pick),
        "",
        "每一条只做三件事：读原句、看 DepCCG 切出的主语 / 谓语 / 宾语、在 `判定` 处写一个词。",
        "",
        "| 判定 | 含义 |",
        "|:--|:--|",
        "| `对` | 三项都对，这句的骨架可用 |",
        "| `部分对` | 有一项错或空，另两项可用 |",
        "| `错` | 骨架不可用：主宾颠倒、整句并成一块、宾语其实是补语等 |",
        "",
        "`缺什么` 一栏从这里挑一个：`宾语空`、`补语当宾语`、`虚主语`、`that 从句未拆`、"
        "`公式当名词`、`被动式`、`其它`。",
        "",
        "---",
        "",
    ]
    for n, (p, s) in enumerate(pick, 1):
        # spans 存的是词元下标区间 [起, 止)，不是文字；在这里换回原句片段
        toks = s.get("tokens") or []

        def span_text(key):
            span = (p.get("spans") or {}).get(key)
            if not span or len(span) != 2:
                return "（空）"
            lo, hi = span
            return " ".join(toks[lo:hi]) or "（空）"

        flags = [k for k in ("imperative", "expletive", "fragment")
                 if (p.get("spans") or {}).get(k)]
        lines += [
            "### %d. %s" % (n, s.get("sid")),
            "",
            "原句：%s" % (s.get("text") or ""),
            "",
            "- 主语：%s" % span_text("subject"),
            "- 谓语：%s" % span_text("predicate"),
            "- 宾语：%s" % span_text("object"),
            "- 判定：`____`　缺什么：`____`　备注：",
            "",
        ]
        if flags:
            lines.insert(-1, "- DepCCG 自己标的：%s" % "、".join(flags))

    lines += ["---", "", "## 汇总（看完后填）", "",
              "| 判定 | 句数 |", "|:--|--:|",
              "| 对 |  |", "| 部分对 |  |", "| 错 |  |",
              "| 宾语为空 | %d |" % sum(1 for p, _ in pick
                                      if not (p.get("spans") or {}).get("object")),
              "",
              "## 三类已知错误在这 50 句里各出现几次", "",
              "| 类型 | 次数 | 例 |", "|:--|--:|:--|",
              "| 系表补语被当宾语 |  |  |",
              "| `that` 从句未拆 |  |  |",
              "| 虚主语 |  |  |",
              ""]

    path = os.path.join(a.out, "depccg-review-50.md")
    open(path, "w", encoding="utf-8").write("\n".join(lines))

    # 同时留一份机器可读的，便于以后重算
    json.dump([{"sid": p["sid"], "unit": p["unit"], "text": s.get("text"),
                "spans": p.get("spans"), "root": (p.get("tree") or {}).get("cat"),
                "log_prob": p.get("log_prob")}
               for p, s in pick],
              open(os.path.join(a.out, "depccg-review-50.json"), "w",
                   encoding="utf-8"), ensure_ascii=False, indent=1)
    print("池子 %d 句，取 %d 句 -> %s" % (len(pool), len(pick), path))

    # 顺手给一份统计，便于对比三类已知错误
    empty = sum(1 for p, _ in pick if not (p.get("spans") or {}).get("object"))
    imper = sum(1 for p, _ in pick if (p.get("spans") or {}).get("imperative"))
    expl = sum(1 for p, _ in pick if (p.get("spans") or {}).get("expletive"))
    print("其中祈使句 %d、虚主语句 %d" % (imper, expl))
    print("这 %d 句里宾语为空: %d" % (len(pick), empty))


if __name__ == "__main__":
    main()
