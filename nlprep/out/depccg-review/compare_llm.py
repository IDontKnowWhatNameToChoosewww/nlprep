import collections
import csv
import json
import os

PS = "/tmp/ps100"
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


def load(p):
    return [json.loads(l) for l in open(p, encoding="utf-8") if l.strip()]


def span_text(toks, span):
    if not span or len(span) != 2:
        return ""
    return " ".join(toks[span[0]:span[1]]).lower()


def dep_kind(rec, parse):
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


def para_kind(kinds):
    if not kinds:
        return None
    c = collections.Counter(kinds)
    return max(c, key=lambda k: (PRIORITY.get(k, 0), c[k]))


def main():
    sents = {r["sid"]: r for r in load(os.path.join(PS, "sentences.jsonl"))}
    parses = {p["sid"]: p for p in load(os.path.join(PS, "parses.jsonl"))}
    llm = json.load(open(os.path.join(PS, "sentkind_answers.json"), encoding="utf-8"))
    dep = {}
    for sid, s in sents.items():
        if sid in parses:
            dep[sid] = dep_kind(s, parses[sid])
    both = [(llm[sid], dep[sid]) for sid in llm if sid in dep]
    sent_ok = sum(1 for a, b in both if a == b)
    conf = collections.Counter(both)
    # paragraph aggregation
    by_para_llm = collections.defaultdict(list)
    by_para_dep = collections.defaultdict(list)
    for sid, k in llm.items():
        by_para_llm[sents[sid]["unit"]].append(k)
    for sid, k in dep.items():
        by_para_dep[sents[sid]["unit"]].append(k)
    human = {}
    with open(os.path.join(SURVEY, "prose_human_sample100.csv"),
              encoding="utf-8") as fh:
        for r in csv.DictReader(fh):
            if r["kind"].strip():
                human[r["id"]] = r["kind"].strip()
    for name, table in (("llm", by_para_llm), ("dep", by_para_dep)):
        ok = n = 0
        for pid, lab in human.items():
            pred = para_kind(table.get(pid, []))
            if pred is None:
                continue
            n += 1
            ok += pred == lab
        print("paragraph %s: %d/%d = %.1f%%" % (name, ok, n, 100.0 * ok / n))
    print("sentence llm vs dep: %d/%d = %.1f%%"
          % (sent_ok, len(both), 100.0 * sent_ok / len(both)))
    print("sentence confusion:", dict(conf.most_common(12)))
    out = {"sentences": len(sents), "llm_answers": len(llm),
           "sentence_agreement": round(sent_ok / len(both), 3),
           "sentence_confusion": {"%s->%s" % k: v for k, v in conf.most_common()},
           "paragraph_llm": None, "paragraph_dep": None}
    for name, table in (("llm", by_para_llm), ("dep", by_para_dep)):
        ok = n = 0
        for pid, lab in human.items():
            pred = para_kind(table.get(pid, []))
            if pred is not None:
                n += 1
                ok += pred == lab
        out["paragraph_" + name] = round(ok / n, 3) if n else None
    json.dump(out, open(os.path.join(SURVEY, "depccg_vs_llm_100.json"), "w",
                        encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps(out, ensure_ascii=False, indent=1)[:600])


if __name__ == "__main__":
    main()
