#!/usr/bin/env python3
"""Measure the keyword table on a paper list and mine uncovered openings.

    python3 markers_survey.py --list papers300.txt --scope /tmp/sel300 \
        --report markers_report_300.md --cands markers_candidates_300.json

Counts every marker in data/selection_markers.json, then collects the sentence
openings (1-3 words) that no marker covers, with two examples each.
"""
import argparse
import json
import os
import re
from collections import Counter, OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
WORD = re.compile(r"^[A-Za-z][A-Za-z'-]*")
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")
CTX_KINDS = ("context", "convention")


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default="papers300.txt")
    ap.add_argument("--scope", default="/tmp/sel300")
    ap.add_argument("--report", default="markers_report_300.md")
    ap.add_argument("--cands", default="markers_candidates_300.json")
    ap.add_argument("--counts", default="markers_counts_300.json")
    ap.add_argument("--certain-only", action="store_true")
    a = ap.parse_args(argv)
    markers = json.load(open(MARKERS, encoding="utf-8"))
    if a.certain_only:
        markers = [m for m in markers if m.get("certainty", "certain") == "certain"]
    ids = open(os.path.join(HERE, a.list), encoding="utf-8").read().split()
    counts = OrderedDict((m["id"], [0, []]) for m in markers)
    openings, phrases, unk_ex = Counter(), Counter(), {}
    ctx_open, ctx_ex = Counter(), {}
    statements = covered = prose = prose_covered = 0
    patterns = [(m, re.compile(m["regex"], re.I)) for m in markers]
    for pid in ids:
        path = os.path.join(a.scope, pid, "sentences.jsonl")
        if not os.path.exists(path):
            continue
        for line in open(path, encoding="utf-8"):
            if not line.strip():
                continue
            s = json.loads(line)
            text = (s.get("text") or "").strip()
            if not text:
                continue
            is_prose = s.get("env") == "prose"
            hit = False
            for m, rx in patterns:
                if m["kind"] in ROLE_KINDS and is_prose:
                    continue
                if m["kind"] in CTX_KINDS and not is_prose:
                    continue
                target = text if m["position"] == "whole" else text.lower()
                if rx.search(target):
                    counts[m["id"]][0] += 1
                    if len(counts[m["id"]][1]) < 2:
                        counts[m["id"]][1].append(text[:110])
                    hit = True
            body = LABEL_RE.sub("", text)
            words = re.findall(r"[A-Za-z][A-Za-z'-]*", body)
            if is_prose:
                prose += 1
                if hit:
                    prose_covered += 1
                    continue
                if words:
                    ctx_open[words[0].lower()] += 1
                    key = " ".join(w.lower() for w in words[:2])
                    if len(words) >= 2:
                        ctx_ex.setdefault(key, [text[:110]])
            else:
                statements += 1
                if hit:
                    covered += 1
                    continue
                if words:
                    openings[words[0].lower()] += 1
                    for n in (2, 3):
                        if len(words) >= n:
                            key = " ".join(w.lower() for w in words[:n])
                            phrases[key] += 1
                            if key not in unk_ex:
                                unk_ex[key] = [text[:110]]
                            elif len(unk_ex[key]) < 2:
                                unk_ex[key].append(text[:110])
    rows = ["# 关键词表：%d 篇抽样" % len(ids), "",
            "表：`nlprep/data/selection_markers.json`（%d 条%s）。"
            % (len(markers), "，只算 certain" if a.certain_only else ""), "",
            "## 已有词表", "", "| 关键词 | 类别 | 出现 | 例句 |",
            "|:--|:--|--:|:--|"]
    for m in markers:
        n, ex = counts[m["id"]]
        rows.append("| `%s` | %s | %d | %s |" % (
            m["regex"], m["kind"], n,
            " / ".join(x.replace("|", "\\|") for x in ex)))
    rows += ["", "## 覆盖", "", "| 面 | 覆盖 | 总句 | 覆盖率 |",
             "|:--|--:|--:|--:|",
             "| 陈述句 | %d | %d | %.1f%% |" % (
                 covered, statements, 100.0 * covered / max(1, statements)),
             "| 正文 | %d | %d | %.1f%% |" % (
                 prose_covered, prose, 100.0 * prose_covered / max(1, prose)), ""]
    rows += ["## 陈述句未覆盖的两/三词开头", "", "| 开头 | 次数 | 例句 |",
             "|:--|--:|:--|"]
    for w, n in phrases.most_common(40):
        rows.append("| `%s` | %d | %s |" % (
            w, n, " / ".join(x.replace("|", "\\|") for x in unk_ex.get(w, []))))
    rows += ["", "## 正文未覆盖的开头", "", "| 开头 | 次数 | 例 |",
             "|:--|--:|:--|"]
    for w, n in ctx_open.most_common(25):
        rows.append("| `%s` | %d |  |" % (w, n))
    open(os.path.join(HERE, a.report), "w", encoding="utf-8").write(
        "\n".join(rows) + "\n")
    json.dump({k: v[0] for k, v in counts.items()},
              open(os.path.join(HERE, a.counts), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    print("papers %d | statements %d covered %d (%.1f%%) | prose %d covered %d (%.1f%%)"
          % (len(ids), statements, covered, 100.0 * covered / max(1, statements),
             prose, prose_covered, 100.0 * prose_covered / max(1, prose)))
    print("top uncovered phrases:", ", ".join("%s=%d" % kv
                                              for kv in phrases.most_common(12)))
    print("report:", a.report)


if __name__ == "__main__":
    main()
