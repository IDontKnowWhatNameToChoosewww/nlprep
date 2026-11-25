#!/usr/bin/env python3
"""Render the prefilled selection gold set as a readable Markdown file.

The JSONL stays the machine view (the thing a person edits); this file is the
same 150 propositions with the sentence texts in place, so the review can be
done by reading instead of by opening sentences.jsonl.

    python3 out/selection-survey/gold_md.py --runs /tmp/sel100
    # -> out/selection-survey/gold_review.md
"""
import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
GOLD = os.path.join(GTED, "nlprep", "data", "selection_gold.jsonl")
OUT = os.path.join(HERE, "gold_review.md")

ROLE_ZH = {"premise": "前提", "leadin": "引导", "conclusion": "结论",
           "continuation": "接续", "item": "条目", "definition": "定义",
           "formula": "公式句", "reference": "引用句", "other": "未定"}
WHY_ZH = {"notation-introduction": "记号引入", "definition": "定义",
          "fix": "固定对象", "convention": "约定"}


def texts_for(paper, runs):
    path = os.path.join(runs, paper, "sentences.jsonl")
    out = {}
    if not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8"):
        if line.strip():
            s = json.loads(line)
            out[s["sid"]] = s.get("text") or ""
    return out


def mark(keep):
    return "✅" if keep else "❌"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--runs", default="/tmp/sel100")
    a = ap.parse_args(argv)
    rows = [json.loads(l) for l in open(GOLD, encoding="utf-8") if l.strip()]
    by_paper = {}
    by_paper_order = {}
    for r in rows:
        by_paper.setdefault(r["paper"], texts_for(r["paper"], a.runs))
        if r["paper"] in by_paper_order:
            continue
        path = os.path.join(a.runs, r["paper"], "sentences.jsonl")
        order = []
        if os.path.exists(path):
            for line in open(path, encoding="utf-8"):
                if line.strip():
                    order.append(json.loads(line))
        by_paper_order[r["paper"]] = order

    purposes = {}
    for r in rows:
        purposes[r["purpose"]] = purposes.get(r["purpose"], 0) + 1

    lines = []
    add = lines.append
    add("# 选句标准集：预填稿（150 个命题）\n")
    add("这份文件是 `nlprep/data/selection_gold.jsonl` 的可读版：同样的 150 个命题，"
        "每个句子都带原文。**要改的是 JSONL**；这里只用来读和判断。\n")
    add("## 规则（先读这十条）\n")
    add("选句只回答一件事：**这个命题要成立、要读懂，必须留下哪些句子**。"
        "规则来自 `SELECTION-PLAN.md` §1，这里按“留什么、丢什么”重写一遍。\n")
    add("| # | 规则 | 留 | 丢 |")
    add("|--:|:--|:--|:--|")
    add("| 1 | 按命题选，条目并回 | 命题自己的句子；`\\begin{enumerate}` 里的条目并回命题 | 不并回正文里的列表（`prose` 的条目） |")
    add("| 2 | 按用途归类 | `assertion`、`definition`、`setup`、`notation`、`open` 五类 | `remark`、`proof`、`prose`、`caption`、`acknowledgments` 不作为命题；`main` 这类认不出的进待办 |")
    add("| 3 | 未断言另标 | `open`（猜想/问题）保留，但写 `asserted: false` | — |")
    add("| 4 | 命题内给每句标角色 | 前提、引导、结论、接续、条目、定义 | 都判不了就写 `other`，**不猜** |")
    add("| 5 | 带上正文里的上下文 | 命题之前、同一节或上级节里，`Let/Denote/We denote/Fix/Throughout…` 的句子 | 别节、别处、只是顺带提到的句子 |")
    add("| 6 | 约定按作用域生效 | `Throughout/From now on/Unless otherwise` 的句子，作用域是它的节及下级节 | `In this section` 不算全局约定 |")
    add("| 7 | 沿引用带上目标 | `\\ref` 指向的命题/条目/公式所在句子 | 只是 `\\cite` 的外部文献；对不上的标签只记 `unresolved_refs`，**不猜** |")
    add("| 8 | 后置定义留在句内 | 句子里有 `, where MATHn` 就标 `has_where`，不另找上下文 | — |")
    add("| 9 | 引述与引言重述 | 引言里的命题标 `in_introduction`；后文重合度 ≥0.8 标 `restated_by`，**两条都留** | 标题里的 `\\cite` 已丢，`quoted` 一律 `null`，不判定 |")
    add("| 10 | 脚注独立保留 | 命题里锚定的、切分已解析的脚注块 | `pending` 的块（浮动体、条件公式）只计数，不带 |")
    add("")
    add("**每一句怎么判 `keep`**：")
    add("")
    add("| 句子 | keep | 理由 |")
    add("|:--|:--|:--|")
    add("| 命题里的前提、结论、条目 | ✅ | 缺了命题就不完整 |")
    add("| 纯公式句、纯引用句 | ✅（跟着前一句） | 公式本身是内容；`role` 记为 `formula`/`reference` |")
    add("| 记号、约定、`Fix`、`Let …` 的正文句 | ✅ | 命题里用的符号在这里定义 |")
    add("| 与被引目标相关的句子 | ✅ | 规则 7 带上的目标 |")
    add("| 致谢、章节导览、图表说明、重复的引言重述 | ❌ | 对形式化没有信息 |")
    add("| 与命题无关的旧记号、别节上下文 | ❌ | 带进来只会增加噪声 |")
    add("")
    add("**怎么改**（数据在 `nlprep/data/selection_gold.jsonl`，本文件只读）：\n")
    add("- 每句/每个条目/每条目标都有 `keep`：留 `true`，不留 `false`；")
    add("- `role` 不对就改：`premise` 前提、`leadin` 引导（`Then` 单独成句）、"
        "`conclusion` 结论、`continuation` 接续（`Moreover` 等）、`item` 条目、"
        "`definition` 定义、`formula` 公式句、`reference` 引用句、`other` 判不了；")
    add("- 这一条标完：`reviewed` → `true`，`by` → `\"person\"`。\n")
    add("**怎么定位**：目录编号就是 JSONL 的行号（从 0 起）；"
        "`gold_build.py --todo` 列未标行号，`--show 7 --text` 看第 7 条。\n")
    add("图例：✅ = 预填为保留，❌ = 预填为不保留。下面每条前面都是同一套字段。\n")
    add("## 分布\n")
    add("| 用途 | 条数 |")
    add("|:--|--:|")
    for k, v in sorted(purposes.items(), key=lambda kv: -kv[1]):
        add("| %s | %d |" % (k, v))
    add("")
    add("## 目录\n")
    for i, r in enumerate(rows):
        add("%3d. [%s · %s · %s](#%d)  %s" % (i, r["paper"], r["id"],
                                             r["purpose"], i + 1,
                                             "reviewed" if r.get("reviewed")
                                             else ""))
    add("")

    for i, r in enumerate(rows):
        t = by_paper.get(r["paper"], {})
        add("---\n")
        add('<a id="%d"></a>' % (i + 1))
        add("### %d. %s · `%s` · %s%s\n" % (i + 1, r["paper"], r["id"],
                                            r["purpose"],
                                            "" if not r.get("reviewed")
                                            else " · 已标"))
        scope = r.get("section_scope") or []
        add("**位置**：%s　**节路径**：%s　**断言**：%s\n" %
            (r.get("section") or "（无）", scope, r.get("asserted")))
        if r.get("flags", {}).get("in_introduction"):
            add("**在引言里**；`restated_by`: %s\n" %
                (r["flags"].get("restated_by") or "—"))
        # the surrounding prose, longer than the context list itself
        all_sents = by_paper_order.get(r["paper"], [])
        pos = {s["sid"]: k for k, s in enumerate(all_sents)}
        sids = [x["sid"] for x in r["sentences"]] + \
               [sid for it in r["items"] for sid in it["sids"]]
        if sids:
            first, last = pos.get(sids[0]), pos.get(sids[-1])
            if first is not None and last is not None:
                picked = {c["sid"] for c in r["context"]} | \
                         {c["sid"] for c in (r.get("conventions") or [])}
                window = []
                for k in range(max(0, first - 5), min(len(all_sents), last + 3)):
                    s = all_sents[k]
                    if s.get("env") != "prose":
                        continue
                    if r["sentences"] and s["sid"] in {x["sid"] for x in r["sentences"]}:
                        continue
                    window.append((k, s))
                if window:
                    add("**前后的正文**（同一篇里命题附近的正文句，便于判断上下文该不该带）：\n")
                    add("| 位置 | 句号 | 已在上下文 | 原文 |")
                    add("|:--|:--|:--:|:--|")
                    for k, s in window:
                        where = ("之前第 %d 句" % (first - k)) if k < first \
                            else ("之后第 %d 句" % (k - last))
                        add("| %s | `%s` | %s | %s |" %
                            (where, s["sid"], "是" if s["sid"] in picked else "",
                             (s.get("text") or "").replace("|", "\\|")))
                    add("")
        if r["sentences"]:
            add("| 句号 | 角色 | 保留 | 原文 |")
            add("|:--|:--|:--:|:--|")
            for s in r["sentences"]:
                add("| `%s` | %s (%s) | %s | %s |" %
                    (s["sid"], s.get("role"), ROLE_ZH.get(s.get("role"), ""),
                     mark(s.get("keep")), (t.get(s["sid"]) or "").replace("|", "\\|")))
            add("")
        if r["items"]:
            add("**条目**（并回本命题）：\n")
            for it in r["items"]:
                add("- `%s` %s" % (it["unit"], mark(it.get("keep"))))
                for sid in it["sids"]:
                    add("  - `%s` %s" % (sid, t.get(sid) or ""))
            add("")
        if r["context"]:
            add("**上下文**：\n")
            for c in r["context"]:
                add("- `%s` %s（%s）" % (c["sid"], WHY_ZH.get(c.get("why"),
                                                              c.get("why")),
                                        mark(c.get("keep"))))
                add("  > %s" % (t.get(c["sid"]) or ""))
            add("")
        if r.get("conventions"):
            add("**约定**：\n")
            for c in r["conventions"]:
                add("- `%s` 作用域 %s %s" % (c["sid"], c.get("scope"),
                                            mark(c.get("keep"))))
                add("  > %s" % (t.get(c["sid"]) or ""))
            add("")
        if r["carried"]:
            add("**带上的目标**：\n")
            for c in r["carried"]:
                add("- %s `%s`（%s）%s" % (c.get("kind"), c.get("target"),
                                          c.get("formula") or "", mark(c.get("keep"))))
                for sid in c.get("sids") or []:
                    add("  - `%s` %s" % (sid, t.get(sid) or ""))
            add("")
        if r["footnotes"]:
            add("**脚注**：%s\n" % ", ".join("%s→%s" % (f["ref"], f["block"])
                                            for f in r["footnotes"]))
        if not r["sentences"] and not r["items"]:
            add("（这个命题没有句子？检查切分。）\n")

    add("---\n")
    add("生成：`python3 out/selection-survey/gold_md.py`；数据源 "
        "`nlprep/data/selection_gold.jsonl`。")
    text = "\n".join(lines) + "\n"
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(text)
    print("wrote %s (%d lines, %d bytes)" % (OUT, text.count("\n"), len(text)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
