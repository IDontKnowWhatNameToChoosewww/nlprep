#!/usr/bin/env python3
"""Extended report for the prose survey: the tables PROSE-SURVEY.md asks for."""
import collections
import json
import os
import random

HERE = os.path.dirname(os.path.abspath(__file__))
ITEMS = os.path.join(HERE, "prose_items.json")
ANSWERS = os.path.join(HERE, "prose_answers.json")
OUT = os.path.join(HERE, "prose_report.json")
SAMPLE = os.path.join(HERE, "prose_human_sample.md")


def main():
    doc = json.load(open(ITEMS, encoding="utf-8"))
    answers = json.load(open(ANSWERS, encoding="utf-8"))
    items = doc["items"]
    tot_p = sum(v["prose_paragraphs"] for v in doc["per_paper"].values())
    keep = drop = abst = 0
    keep_sent = drop_sent = abst_sent = 0
    kind_n = collections.Counter()
    kind_keep = collections.Counter()
    feats = collections.Counter()
    keep_papers = collections.Counter()
    examples = collections.defaultdict(list)
    for it in items:
        a = answers.get(it["id"])
        if not a:
            abst += 1
            abst_sent += it["n_sentences"]
            continue
        kind_n[a["kind"]] += 1
        if a["keep"] == "yes":
            keep += 1
            keep_sent += it["n_sentences"]
            kind_keep[a["kind"]] += 1
            keep_papers[it["paper"]] += 1
            for f in ("has_define_formula", "has_def_words", "ctx_trigger_initial",
                      "after_last_statement", "in_introduction"):
                if it[f]:
                    feats[f] += 1
            if len(examples[a["kind"]]) < 3:
                examples[a["kind"]].append(
                    {"paper": it["paper"], "unit": it["unit"],
                     "section": it["section"], "text": it["text"][:220]})
        elif a["keep"] == "no":
            drop += 1
            drop_sent += it["n_sentences"]
        else:
            abst += 1
            abst_sent += it["n_sentences"]
    n_sent = sum(it["n_sentences"] for it in items)
    share = 100.0 * keep_sent / n_sent if n_sent else 0
    out = {
        "papers": len(doc["papers"]),
        "prose_paragraphs": tot_p,
        "untouched_paragraphs": len(items),
        "untouched_share": round(100.0 * len(items) / tot_p, 1),
        "untouched_sentences": n_sent,
        "answered": len(items) - abst,
        "keep_paragraphs": keep, "drop_paragraphs": drop,
        "abstain_paragraphs": abst,
        "keep_sentences": keep_sent, "drop_sentences": drop_sent,
        "abstain_sentences": abst_sent,
        "keep_sentence_share": round(share, 1),
        "kinds": dict(kind_n),
        "keep_by_kind": dict(kind_keep),
        "keep_features": dict(feats),
        "keep_papers": dict(keep_papers),
        "examples": {k: v for k, v in examples.items()},
    }
    json.dump(out, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)

    # fixed-seed human sample (40 paragraphs, no model answers shown)
    rng = random.Random(20261127)
    picked = rng.sample(items, min(40, len(items)))
    lines = ["# 正文调研人工样本（40 段，固定种子 20261127）", "",
             "不看模型答案，逐段填 kind / keep：", "",
             "| # | paper | section | text | kind | keep |",
             "|--:|:--|:--|:--|:--|:--|"]
    for i, it in enumerate(picked, 1):
        text = it["text"].replace("|", "\\|")[:260]
        lines.append("| %d | %s | %s | %s |  |  |"
                     % (i, it["paper"], (it["section"] or "")[:40], text))
    lines += ["", "kind ∈ definition/assertion/setup/argument/navigation/other；"
              "keep ∈ yes/no/abstain"]
    open(SAMPLE, "w", encoding="utf-8").write("\n".join(lines) + "\n")

    print(json.dumps({k: out[k] for k in
                      ("papers", "prose_paragraphs", "untouched_paragraphs",
                       "untouched_share", "untouched_sentences", "keep_paragraphs",
                       "drop_paragraphs", "abstain_paragraphs", "keep_sentences",
                       "keep_sentence_share", "keep_by_kind", "keep_features")},
                     ensure_ascii=False, indent=1))
    print("human sample ->", SAMPLE)


if __name__ == "__main__":
    main()
