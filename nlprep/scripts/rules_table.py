#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build RULES.md from the code, and fail if the two drift apart.

The handling rules live in three places: the name lists in ``normalize.py``, the
environment classes in ``data/env_classes.json``, and a dozen regular
expressions inside ``_drop_bare``.  A hand-written summary of them goes stale the
first time a list changes, so the summary is generated here and ``--check``
compares it with the committed file.

    python3 rules_table.py                     # print the generated section
    python3 rules_table.py --write             # rewrite the marked section
    python3 rules_table.py --check             # exit 1 if RULES.md drifted
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(HERE))
DATA = os.path.join(GTED, "nlprep", "data")
DOC = os.path.join(GTED, "nlprep", "RULES.md")

BEGIN = "<!-- BEGIN GENERATED -->"
END = "<!-- END GENERATED -->"

#: the regular-expression rules, each with the literal that must still be in
#: normalize.py for the row to be true
REGEX_RULES = [
    (r"\@… (not \@startsection)", r"\\@(?!startsection)[A-Za-z@]*"),
    (r"\SavedStyle* (mathstyle placeholder)", r"\\SavedStyle[A-Za-z]*"),
    (r"\m@th glued to a letter (\m@thV)", r"\\m@th[A-Za-z]*"),
    (r"\ifnum\mathgroup=\X (font test)", r"\\ifnum\s*\\[A-Za-z@]+\s*=\s*\\[A-Za-z@]+"),
    (r"\the<counter>", r"\\the(?:equation|eqnarray|section"),
    (r"declared register names", r"for name in self.dimension_names"),
    (r"\big/\Big/\bigg/\Bigg (+l/m/r)", r"\\[bB]igg?[lrm]?"),
    (r"\ae \oe \aa \o", r"\\ae(?![A-Za-z@])"),
    (r"\dots \ldots \cdots \vdots \ddots", r"\\[lc]?dots(?![A-Za-z@])"),
    (r"\nicefrac / \mfrac -> \frac", r"\\nicefrac(?![A-Za-z@])"),
    (r"\colonequals / \coloneqq / \eqqcolon", r"\\coloneq(?:q|uals)?(?![A-Za-z@])"),
    (r"\SREF -> section sign", r"\\SREF(?![A-Za-z@])"),
    (r"brace group with a unit is a length",
     r"\{\s*[-+]?\d*\.?\d+\s*(?:pt|em|ex"),
]


def _names(seq) -> str:
    return ", ".join("`\\%s`" % n if not n.startswith("\\") else "`%s`" % n
                     for n in seq)


def collect() -> dict:
    sys.path.insert(0, HERE)
    import normalize as N

    env = json.load(open(N.ENV_PATH, encoding="utf-8"))
    answers = json.load(open(N.ANSWERS_PATH, encoding="utf-8"))
    acts = {}
    for name, rec in (answers.get("names") or {}).items():
        acts.setdefault(rec.get("action") or "?", []).append(name)
    paper_acts = {}
    for pid, recs in (answers.get("papers") or {}).items():
        for name, rec in recs.items():
            paper_acts.setdefault(rec.get("action") or "?", []).append(
                "%s:%s" % (pid, name))
    return {
        "bare_one": list(N.Normalizer.BARE_ONE),
        "bare_drop": list(N.Normalizer.BARE_DROP),
        "unwrap_one": list(N.Normalizer.UNWRAP_ONE),
        "plumbing": list(N.Normalizer.PLUMBING),
        "def_cmds": list(N.Normalizer.DEF_CMDS),
        "title_cmds": list(N.Normalizer.TITLE_CMDS),
        "classes": {k: list(v) for k, v in env["classes"].items()},
        "kinds": {k: list(v) for k, v in env["statement_kinds"].items()},
        "answers": {k: sorted(v) for k, v in acts.items()},
        "paper_answers": {k: sorted(v) for k, v in paper_acts.items()},
    }


def render(d: dict) -> str:
    out = []
    out.append("## 二、命令：各表里都有什么（本节目动生成，不要手改）\n")
    out.append("| 表 | 条数 | 内容 |")
    out.append("|:--|--:|:--|")
    rows = [
        ("`BARE_ONE`（丢名 + 最多 3 组参数）", d["bare_one"]),
        ("`BARE_DROP`（只丢名）", d["bare_drop"]),
        ("`UNWRAP_ONE`（留参数）", d["unwrap_one"]),
        ("`PLUMBING`（`@` 内部名）", d["plumbing"]),
        ("`DEF_CMDS`（读定义后丢）", d["def_cmds"]),
        ("`TITLE_CMDS`（连参数丢）", d["title_cmds"]),
    ]
    for label, names in rows:
        out.append("| %s | %d | %s |" % (label, len(names), _names(names)))
    out.append("")
    out.append("正则类（`_drop_bare` 里，不占表；`--check` 会确认每条正则还在代码里）：\n")
    out.append("| 规则 | 处理 |")
    out.append("|:--|:--|")
    for label, _literal in REGEX_RULES:
        out.append("| `%s` | 见表头动作 |" % label)
    out.append("")
    out.append("## 三、环境：十类（本节目动生成）\n")
    out.append("| 类 | 成员 |")
    out.append("|:--|:--|")
    for cls, names in d["classes"].items():
        out.append("| `%s` | %s |" % (cls, _names(names)))
    out.append("")
    out.append("命题的 kind（`statement_kinds`，共 %d 种）：%s\n"
               % (len(d["kinds"]),
                  "、".join("%s(%d)" % (k, len(v))
                            for k, v in d["kinds"].items())))
    out.append("## 四、答案库（本节目动生成）\n")
    out.append("| 范围 | 动作 | 条数 | 例子 |")
    out.append("|:--|:--|--:|:--|")
    for action, names in sorted(d["answers"].items()):
        out.append("| 全局 | `%s` | %d | %s |"
                   % (action, len(names), ", ".join(names[:8])))
    for action, names in sorted(d["paper_answers"].items()):
        out.append("| 按篇 | `%s` | %d | %s |"
                   % (action, len(names), ", ".join(names[:6])))
    return "\n".join(out)


def splice(text: str, section: str) -> str:
    if BEGIN not in text or END not in text:
        raise SystemExit("RULES.md is missing the generated markers")
    head, rest = text.split(BEGIN, 1)
    _old, tail = rest.split(END, 1)
    return head + BEGIN + "\n" + section + END + tail


def check(section: str) -> int:
    if not os.path.exists(DOC):
        print("RULES.md is missing")
        return 1
    text = open(DOC, encoding="utf-8").read()
    current = text.split(BEGIN, 1)[1].split(END, 1)[0]
    if current.strip() != ("\n" + section).strip():
        print("RULES.md 与代码不一致：运行 --write 重新生成")
        return 1
    # every documented regular expression must still be in the code
    src = open(os.path.join(HERE, "normalize.py"), encoding="utf-8").read()
    missing = [label for label, literal in REGEX_RULES if literal not in src]
    if missing:
        print("这些规则的正则已不在 normalize.py 里：", missing)
        return 1
    print("RULES.md 与代码一致（%d 张表，%d 条正则）"
          % (5, len(REGEX_RULES)))
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    section = render(collect())
    if a.check:
        return check(section)
    if a.write:
        text = open(DOC, encoding="utf-8").read()
        open(DOC, "w", encoding="utf-8").write(splice(text, section))
        print("written:", DOC)
        return 0
    print(section)
    return 0


if __name__ == "__main__":
    sys.exit(main())
