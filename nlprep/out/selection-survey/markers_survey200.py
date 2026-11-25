#!/usr/bin/env python3
"""Survey the keyword table on the 200-paper sample, and mine new candidates.

Two questions:
  1. how often does each keyword already in data/selection_markers.json occur?
  2. which openings of a statement (or a prose sentence, for the context table)
     are not covered by any keyword, and how often do they occur?

The second answer is the candidate list for growing the table; nothing is added
to the table here.
"""
import json
import os
import re
import sys
from collections import Counter, OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
LIST = os.path.join(HERE, "papers200.txt")
OUT = os.path.join(HERE, "markers_report_200.md")
CANDS = os.path.join(HERE, "markers_candidates.json")
COUNTS = os.path.join(HERE, "markers_counts_200.json")
SCOPE = sys.argv[1] if len(sys.argv) > 1 else "/tmp/sel200"

LABEL_RE = re.compile(r"^\s*(?:\((?:\w{1,4})\)|[A-Za-z0-9]{1,4}\.)\s+")
WORD = re.compile(r"^[A-Za-z][A-Za-z'-]*")
ROLE_KINDS = ("premise", "conclusion", "continuation", "leadin", "definition")
CTX_KINDS = ("context", "convention")


def main():
    markers = json.load(open(MARKERS, encoding="utf-8"))
    ids = open(LIST, encoding="utf-8").read().split()
    counts = OrderedDict((m["id"], [0, []]) for m in markers)
    openings = Counter()
    phrases = Counter()
    examples = {}
    context_openings = Counter()
    context_examples = {}
    sentences = covered = prose = prose_covered = 0
    patterns = [(m, re.compile(m["regex"], re.I)) for m in markers]
    for pid in ids:
        path = os.path.join(SCOPE, pid, "sentences.jsonl")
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
            hits = []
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
                    hits.append(m["id"])
            if is_prose:
                prose += 1
                if any(m["kind"] in CTX_KINDS for m, _ in patterns
                       if m["id"] in hits):
                    prose_covered += 1
                else:
                    body = LABEL_RE.sub("", text)
                    w = WORD.match(body)
                    if w:
                        key = w.group(0).lower()
                        context_openings[key] += 1
                        if key not in context_examples:
                            context_examples[key] = [text[:110]]
                        elif len(context_examples[key]) < 2:
                            context_examples[key].append(text[:110])
            else:
                sentences += 1
                if any(m["kind"] in ROLE_KINDS for m, _ in patterns
                       if m["id"] in hits):
                    covered += 1
                else:
                    body = LABEL_RE.sub("", text)
                    w = WORD.match(body)
                    if w:
                        key = w.group(0).lower()
                        openings[key] += 1
                        if key not in examples:
                            examples[key] = [text[:110]]
                        elif len(examples[key]) < 2:
                            examples[key].append(text[:110])
                    words = re.findall(r"[A-Za-z][A-Za-z'-]*", body)[:3]
                    for n in (2, 3):
                        if len(words) >= n:
                            key = " ".join(x.lower() for x in words[:n])
                            phrases[key] += 1
                            if key not in examples:
                                examples[key] = [text[:110]]
                            elif len(examples[key]) < 2:
                                examples[key].append(text[:110])

    rows = ["# 关键词表：200 篇抽样", "",
            "样本 `papers200.txt`（200 篇，与第一批 100 篇不相交）；"
            "运行目录 `%s`。" % SCOPE, "",
            "## 已有词表", "",
            "| 关键词 | 类别 | 出现 | 例句 |", "|:--|:--|--:|:--|"]
    for m in markers:
        n, ex = counts[m["id"]]
        rows.append("| `%s` | %s | %d | %s |" % (
            m["regex"], m["kind"], n,
            " / ".join(x.replace("|", "\\|") for x in ex)))
    rows += ["", "## 覆盖", "",
             "| 面 | 被现有词覆盖 | 总句数 | 覆盖率 |", "|:--|--:|--:|--:|",
             "| 陈述句（角色词） | %d | %d | %.1f%% |" % (
                 covered, sentences, 100.0 * covered / max(1, sentences)),
             "| 正文（上下文词） | %d | %d | %.1f%% |" % (
                 prose_covered, prose, 100.0 * prose_covered / max(1, prose)), ""]
    rows += ["## 陈述句里没被覆盖的开头（候选）", "",
             "| 开头 | 次数 | 例句 |", "|:--|--:|:--|"]
    for w, n in openings.most_common(30):
        rows.append("| `%s` | %d | %s |" % (
            w, n, " / ".join(x.replace("|", "\\|") for x in examples.get(w, []))))
    rows += ["## 陈述句里没被覆盖的两词/三词开头（候选）", "",
             "| 开头 | 次数 | 例句 |", "|:--|--:|:--|"]
    for w, n in phrases.most_common(40):
        rows.append("| `%s` | %d | %s |" % (
            w, n, " / ".join(x.replace("|", "\\|") for x in examples.get(w, []))))
    rows += ["", "## 正文里没被覆盖的开头（候选）", "",
             "| 开头 | 次数 | 例句 |", "|:--|--:|:--|"]
    for w, n in context_openings.most_common(30):
        rows.append("| `%s` | %d | %s |" % (
            w, n, " / ".join(x.replace("|", "\\|")
                             for x in context_examples.get(w, []))))
    open(OUT, "w", encoding="utf-8").write("\n".join(rows) + "\n")
    json.dump({"markers": {k: v[0] for k, v in counts.items()},
               "statement_openings": dict(openings.most_common(60)),
               "prose_openings": dict(context_openings.most_common(60)),
               "statement_phrases": dict(phrases.most_common(80))},
              open(CANDS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    json.dump({k: v[0] for k, v in counts.items()},
              open(COUNTS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("200 papers: statements %d (covered %d, %.1f%%), prose %d (covered %d, %.1f%%)"
          % (sentences, covered, 100.0 * covered / max(1, sentences),
             prose, prose_covered, 100.0 * prose_covered / max(1, prose)))
    print("top uncovered statement openings:",
          ", ".join("%s=%d" % kv for kv in openings.most_common(10)))
    print("top uncovered prose openings:",
          ", ".join("%s=%d" % kv for kv in context_openings.most_common(10)))
    print("report:", OUT, "| candidates:", CANDS)


if __name__ == "__main__":
    main()
