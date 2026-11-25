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
    for r in rows:
        by_paper.setdefault(r["paper"], texts_for(r["paper"], a.runs))

    purposes = {}
    for r in rows:
        purposes[r["purpose"]] = purposes.get(r["purpose"], 0) + 1

    lines = []
    add = lines.append
    add("# 选句标准集：预填稿（150 个命题）\n")
    add("这份文件是 `nlprep/data/selection_gold.jsonl` 的可读版：同样的 150 个命题，"
        "每个句子都带原文。**要改的是 JSONL**；这里只用来读和判断。\n")
    add("## 怎么标\n")
    add("1. 读下面某个命题，决定每组句子留不留：")
    add("")
    add("| 文件里的字段 | 怎么写 |")
    add("|:--|:--|")
    add("| `keep` | 这句保留写 `true`，不保留写 `false` |")
    add("| `role` | 角色不对就改：`premise` 前提、`leadin` 引导、`conclusion` 结论、"
        "`continuation` 接续、`item` 条目、`definition` 定义、`formula` 公式句、"
        "`reference` 引用句 |")
    add("| `reviewed` | 这一条标完写 `true` |")
    add("| `by` | 这一条标完写 `\"person\"` |")
    add("")
    add("2. 定位：**目录编号就是 JSONL 的行号（从 0 起）**，在 md 里读到哪一条，"
        "就到 `nlprep/data/selection_gold.jsonl` 的第同一行去改；"
        "`gold_build.py --todo` 列出未标的行号，`--show 7 --text` 看第 7 条。")
    add("3. 这份 md 不需要回写；JSONL 是唯一的数据源，"
        "`gold_md.py` 随时可以按 JSONL 重新生成。\n")
    add("图例：✅ = 预填为保留，❌ = 预填为不保留；`·` 表示它和上一句同属一个命题。"
        "角色后面括号里是中文名。\n")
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
