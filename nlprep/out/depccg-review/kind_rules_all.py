import collections
import csv
import glob
import json
import os

BASE = "/tmp/ps2"
SURVEY = "/home/roger/gted/nlprep/out/prose-survey"
DEF = ("we define", "we denote", "we call", "is called", "are called",
       "we say", "we write", "we set", "we put", "denote by", "stands for",
       "is defined", "we introduce")
NAV = ("this paper", "this section", "this chapter", "the paper",
       "in section", "in this paper", "in this section")
ARG = ("we prove", "we show", "we compute", "we deduce", "we obtain",
       "it follows", "hence", "thus", "therefore")
PRIORITY = {"definition": 4, "setup": 3, "navigation": 2, "argument": 1,
            "assertion": 0}


def load(path):
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def span_text(toks, span):
    if not span or len(span) != 2:
        return ""
    return " ".join(toks[span[0]:span[1]]).lower()


def sentence_kind(rec, parse):
    toks = rec.get("tokens") or []
    low = " ".join(toks).lower()
    sp = parse.get("spans") or {}
    subj = span_text(toks, sp.get("subject"))
    if sp.get("imperative") and toks and toks[0].lower() in (
            "let", "define", "denote", "write", "fix", "put", "set", "suppose",
            "assume", "choose", "take"):
        return "definition"
    if any(w in low for w in DEF):
        return "definition"
    if low.startswith(("throughout", "from now on", "unless otherwise")) or \
            low.startswith(("we assume", "we fix", "we suppose")):
        return "setup"
    if any(w in subj for w in ("paper", "section", "chapter")) or \
            any(w in low for w in NAV):
        return "navigation"
    pred = span_text(toks, sp.get("predicate"))
    if any(w in pred for w in ("prove", "show", "compute", "deduce", "obtain",
                               "follow", "hold")) or \
            any(w in low for w in ARG):
        return "argument"
    return "assertion"


def paragraph_kind(sents):
    if not sents:
        return None
    c = collections.Counter(sents)
    return max(c, key=lambda k: (PRIORITY.get(k, 0), c[k]))


def main():
    sents = {}
    parses = []
    for d in sorted(glob.glob(os.path.join(BASE, "c*"))):
        sp = os.path.join(d, "sentences.jsonl")
        pp = os.path.join(d, "parses.jsonl")
        if os.path.exists(sp):
            for r in load(sp):
                sents[r["sid"]] = r
        if os.path.exists(pp):
            parses.extend(load(pp))
    by_para = collections.defaultdict(list)
    for p in parses:
        s = sents.get(p["sid"])
        if s:
            by_para[s["unit"]].append(sentence_kind(s, p))
    model = {k: v["kind"] for k, v in json.load(open(
        os.path.join(SURVEY, "prose_answers.json"), encoding="utf-8")).items()}
    human = {}
    with open(os.path.join(SURVEY, "prose_human_sample100.csv"),
              encoding="utf-8") as fh:
        for r in csv.DictReader(fh):
            if r["kind"].strip():
                human[r["id"]] = r["kind"].strip()
    out = {"parsed_sentences": len(parses), "paragraphs_parsed": len(by_para)}
    for name, labels in (("model", model), ("human", human)):
        conf = collections.Counter()
        n = ok = 0
        for pid, lab in labels.items():
            pred = paragraph_kind(by_para.get(pid, []))
            if pred is None:
                continue
            conf[(lab, pred)] += 1
            n += 1
            ok += pred == lab
        out[name] = {"compared": n, "accuracy": round(ok / n, 3) if n else None,
                     "confusion": {"%s->%s" % k: v for k, v in conf.most_common()}}
    json.dump(out, open(os.path.join(SURVEY, "depccg_kind_rules_all.json"), "w",
                        encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps({k: (v if not isinstance(v, dict) else
                          {kk: vv for kk, vv in v.items() if kk != "confusion"})
                      for k, v in out.items()}, ensure_ascii=False, indent=1))
    print("human confusion:", out["human"]["confusion"])
    print("model confusion:", out["model"]["confusion"])


if __name__ == "__main__":
    main()
