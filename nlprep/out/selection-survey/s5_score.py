#!/usr/bin/env python3
"""S5 score: per marker, how often the model agrees with the marker's role.

    python3 s5_score.py --items s5_items.json --answers s5_answers.json

Decision (S5): answered >= 10 and agreement >= 0.95 -> s5 pass (certain stays);
answered >= 10 and agreement < 0.95 -> demote to candidate, s5 = 0.xx;
answered < 10 -> s5 = insufficient, keep certainty, note it.
"""
import argparse
import hashlib
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
MARKERS = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
OUT = os.path.join(HERE, "s5_report.md")


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--items", default="s5_items.json")
    ap.add_argument("--answers", default="s5_answers.json")
    a = ap.parse_args(argv)
    items = json.load(open(os.path.join(HERE, a.items), encoding="utf-8"))["items"]
    ans = {x["id"]: x["role"] for x in
           json.load(open(os.path.join(HERE, a.answers), encoding="utf-8"))["answers"]}
    markers = json.load(open(MARKERS, encoding="utf-8"))
    by_id = {m["id"]: m for m in markers}
    rows, demoted, passed, insuff = [], [], [], []
    for mid, samples in items.items():
        m = by_id.get(mid)
        if not m:
            continue
        n = ok = abst = 0
        for s in samples:
            ident = hashlib.sha1((s["marker"] + "|" + s["paper"] + "|" +
                                  s["sid"] + "|" + s["text"]).encode("utf-8")
                                 ).hexdigest()[:16]
            role = ans.get(ident)
            if role is None:
                continue
            if role == "abstain":
                abst += 1
                continue
            n += 1
            ok += 1 if role == s["kind"] else 0
        rate = ok / n if n else 0
        if n < 10:
            m["s5"] = "insufficient (%d answered)" % n
            insuff.append(mid)
            verdict = "insufficient"
        elif rate >= 0.95:
            m["s5"] = round(rate, 3)
            passed.append(mid)
            verdict = "pass"
        else:
            m["s5"] = round(rate, 3)
            if m.get("certainty") == "certain":
                m["certainty"] = "candidate"
                m["audit"] = "S5 %.0f%% (%d/%d)" % (100 * rate, ok, n)
                demoted.append(mid)
            verdict = "demote"
        rows.append((mid, m["kind"], m.get("certainty"), n, ok, rate, abst,
                     verdict))
    json.dump(markers, open(MARKERS, "w", encoding="utf-8"), ensure_ascii=False,
              indent=1)
    open(MARKERS, "a", encoding="utf-8").write("\n")
    md = ["# S5：每个词的语义精确率（模型判角色）", "",
          "样本来自 600 篇（`papers600.txt`），每词最多 20 句；模型按 7 类判，"
          "与词表标注一致的算对，`abstain` 不计。", "",
          "| 词 | 类别 | 现状态 | 答 | 对 | 精确率 | abstain | 决定 |",
          "|:--|:--|:--|--:|--:|--:|--:|:--|"]
    for mid, kind, cert, n, ok, rate, abst, verdict in sorted(
            rows, key=lambda r: (r[5], -r[3])):
        md.append("| `%s` | %s | %s | %d | %d | %.1f%% | %d | %s |"
                  % (mid, kind, cert, n, ok, 100 * rate, abst, verdict))
    md += ["", "## 汇总", "", "| 项 | 数 |", "|:--|--:|",
           "| 通过（≥95%%，n≥10） | %d |" % len(passed),
           "| 降为 candidate（<95%%） | %d |" % len(demoted),
           "| 样本不足 | %d |" % len(insuff), ""]
    open(OUT, "w", encoding="utf-8").write("\n".join(md) + "\n")
    print("pass", len(passed), "demote", len(demoted), "insufficient", len(insuff))
    for mid, kind, cert, n, ok, rate, abst, verdict in rows:
        if verdict != "pass" and n:
            print("  %-30s %-12s %d/%d = %.0f%%" % (mid, kind, ok, n, 100 * rate))


if __name__ == "__main__":
    main()
