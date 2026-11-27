#!/usr/bin/env python3
"""Prose survey: in 20 papers, how much of the prose that selection never touches
has to be kept?

    python3 prose_survey.py build      # sample 20 papers, collect untouched prose paragraphs
    python3 prose_survey.py ask        # model labels every paragraph (cached, resumable)
    python3 prose_survey.py report     # numbers -> prose_survey.json + stdout

Inputs are the split runs under /tmp/sel100 (sel_run.py) and the current
scripts/selection.py.  Nothing in the repository is changed except this
directory's own outputs.
"""
import collections
import concurrent.futures as cf
import hashlib
import json
import os
import re
import subprocess
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
NLPREP = os.path.dirname(os.path.dirname(HERE))
SEL = os.path.join(NLPREP, "scripts", "selection.py")
RUNS = "/tmp/sel100"
PAPERS = os.path.join(NLPREP, "out", "selection-survey", "papers.txt")
ITEMS = os.path.join(HERE, "prose_items.json")
ANSWERS = os.path.join(HERE, "prose_answers.json")
REPORT = os.path.join(HERE, "prose_survey.json")
sys.path.insert(0, os.path.join(NLPREP, "scripts"))

DEFINES = re.compile(r":=|\\coloneqq|=:|\\eqqcolon|\\stackrel\{\\mathrm\{def\}\}|"
                     r"\\overset\{\\mathrm\{def\}\}")
DEF_WORDS = re.compile(r"\b(we say|is called|are called|is said to be|we call|we define|"
                       r"we denote|denote by|is defined (?:as|by|to be)|stands for|"
                       r"we write|we put|we set)\b", re.I)
CTX_INITIAL = re.compile(r"^(Let|Denote|Write|Define|Fix|Throughout|Henceforth|"
                         r"From now on|Unless otherwise|We denote|We write|We define|"
                         r"We say)\b|\b(we say|is called)\b", re.I)

PROMPT = """You read paragraphs from the running text (not theorem environments) of
mathematical research papers. Formulas appear as MATHn, references as REFn.
For each paragraph answer two things.

kind -- what the paragraph mainly does:
  definition  defines a term, or introduces notation or an object used later
  assertion   states a mathematical result or fact (proved, quoted, or claimed)
  setup       fixes standing assumptions or conventions for what follows
  argument    is part of a proof, computation, derivation or example
  navigation  describes the paper, history, motivation, literature, or outline
  other       none of the above

keep -- would someone who extracts the paper's statements in order to formalize
them need this paragraph?  yes if it defines something, states a result, or fixes
an assumption that a statement relies on; no if it only argues, motivates,
surveys or guides.  Use abstain only when the text is too fragmentary.

Answer every id as JSON only:
{"answers":[{"id":"<id>","kind":"<kind>","keep":"yes|no|abstain"}]}

paragraphs:"""
KINDS = ("definition", "assertion", "setup", "argument", "navigation", "other")
BATCH = 10


def load_jsonl(path):
    return [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]


def sample():
    ids = open(PAPERS, encoding="utf-8").read().split()
    ok = []
    for pid in ids:
        p = os.path.join(RUNS, pid, "sentences.jsonl")
        if os.path.exists(p) and sum(1 for _ in open(p, encoding="utf-8")) >= 10:
            ok.append(pid)
    step = len(ok) / 20.0
    return [ok[int(i * step)] for i in range(20)]


def build():
    papers = sample()
    items = []
    per = {}
    for pid in papers:
        run = os.path.join(RUNS, pid)
        subprocess.run([sys.executable, SEL, "--run", run, "--paper", pid],
                       capture_output=True, text=True)
        S = load_jsonl(os.path.join(run, "sentences.jsonl"))
        P = load_jsonl(os.path.join(run, "selection.jsonl"))
        doc = json.load(open(os.path.join(run, "formulas.json"), encoding="utf-8"))
        F = doc["formulas"] if isinstance(doc, dict) else doc
        defining = {f["id"] for f in F if DEFINES.search(f.get("expanded") or "")}
        touched = set()
        first_prop = None
        order = {s["sid"]: i for i, s in enumerate(S)}
        prop_pos = []
        for p in P:
            for x in p["sentences"]:
                touched.add(x["sid"])
            for it in p["items"]:
                touched.update(it["sids"])
            for c in p.get("context_candidates") or []:
                touched.add(c["sid"])
            for c in p.get("conventions") or []:
                touched.add(c["sid"])
            for c in p.get("carried") or []:
                touched.update(c.get("sids") or [])
            sids = [x["sid"] for x in p["sentences"]] + \
                [s for it in p["items"] for s in it["sids"]]
            if sids:
                prop_pos.append(min(order[s] for s in sids))
        last_prop = max(prop_pos) if prop_pos else -1
        units = collections.OrderedDict()
        for s in S:
            units.setdefault(s["unit"], []).append(s)
        n_prose = n_untouched = 0
        for u, ss in units.items():
            env = (ss[0].get("env") or "").lower()
            if env not in ("prose", "item"):
                continue
            n_prose += 1
            if any(s["sid"] in touched for s in ss):
                continue
            if all(s.get("content_kind") in ("formula_only", "reference_only")
                   for s in ss):
                continue
            n_untouched += 1
            text = " ".join(s["text"] for s in ss)
            pos = order[ss[0]["sid"]]
            items.append({
                "id": hashlib.sha1(("%s|%s" % (pid, u)).encode()).hexdigest()[:12],
                "paper": pid, "unit": u, "sids": [s["sid"] for s in ss],
                "section": ss[0].get("section") or "",
                "n_sentences": len(ss), "text": text[:900],
                "has_define_formula": any(f in defining for s in ss
                                          for f in s.get("formulas") or []),
                "has_def_words": bool(DEF_WORDS.search(text)),
                "ctx_trigger_initial": any(CTX_INITIAL.search(s["text"]) for s in ss),
                "after_last_statement": pos > last_prop,
                "in_introduction": "introduction" in (ss[0].get("section") or "").lower(),
            })
        per[pid] = {"prose_paragraphs": n_prose, "untouched": n_untouched,
                    "propositions": len(P)}
    json.dump({"papers": papers, "per_paper": per, "items": items},
              open(ITEMS, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("papers %d, untouched prose paragraphs %d -> %s"
          % (len(papers), len(items), ITEMS))


def ask(workers=8):
    import pending_names as P
    doc = json.load(open(ITEMS, encoding="utf-8"))
    items = doc["items"]
    answers = json.load(open(ANSWERS, encoding="utf-8")) if os.path.exists(ANSWERS) else {}
    todo = [it for it in items if it["id"] not in answers]
    cfg = P.backend_config("")
    print("backend %s model %s | %d to ask of %d"
          % (cfg["backend"], cfg["model"], len(todo), len(items)), flush=True)
    lock = threading.Lock()

    def save():
        tmp = ANSWERS + ".tmp"
        json.dump(answers, open(tmp, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        os.replace(tmp, ANSWERS)

    def one(block):
        lines = [PROMPT]
        for it in block:
            lines.append(json.dumps({"id": it["id"], "section": it["section"][:80],
                                     "text": it["text"]}, ensure_ascii=False))
        try:
            text = P.call_model(cfg, "\n".join(lines), timeout=240)
        except Exception as exc:  # noqa: BLE001
            return {}, repr(exc)
        got = P._json_from(text) or {}
        out = {}
        ids = {it["id"] for it in block}
        for a in got.get("answers") or []:
            i = str(a.get("id") or "")
            k = str(a.get("kind") or "").strip()
            keep = str(a.get("keep") or "").strip()
            if i in ids and k in KINDS and keep in ("yes", "no", "abstain"):
                out[i] = {"kind": k, "keep": keep}
        return out, None

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=workers) as pool:
        for fut in cf.as_completed([pool.submit(one, b) for b in blocks]):
            out, err = fut.result()
            with lock:
                if err:
                    print("  batch failed:", err[:160], flush=True)
                answers.update(out)
                done += 1
                if done % 5 == 0 or done == len(blocks):
                    save()
                    print("  %d/%d batches, %d answers" % (done, len(blocks), len(answers)),
                          flush=True)
    save()
    print("answers %d / %d" % (len(answers), len(items)))


def report():
    doc = json.load(open(ITEMS, encoding="utf-8"))
    items = doc["items"]
    answers = json.load(open(ANSWERS, encoding="utf-8")) if os.path.exists(ANSWERS) else {}
    C = collections.Counter()
    kind_keep = collections.Counter()
    kind_n = collections.Counter()
    sent_keep = 0
    sents = 0
    feats = collections.Counter()
    per = collections.defaultdict(lambda: collections.Counter())
    for it in items:
        a = answers.get(it["id"])
        sents += it["n_sentences"]
        if not a:
            C["unanswered"] += 1
            continue
        C["answered"] += 1
        kind_n[a["kind"]] += 1
        per[it["paper"]]["paragraphs"] += 1
        if a["keep"] == "yes":
            C["keep"] += 1
            kind_keep[a["kind"]] += 1
            sent_keep += it["n_sentences"]
            per[it["paper"]]["keep"] += 1
            for f in ("has_define_formula", "has_def_words", "ctx_trigger_initial",
                      "after_last_statement", "in_introduction"):
                if it[f]:
                    feats[f] += 1
        elif a["keep"] == "no":
            C["drop"] += 1
        else:
            C["abstain"] += 1
    out = {
        "papers": doc["papers"],
        "per_paper_counts": doc["per_paper"],
        "paragraphs": len(items), "sentences": sents,
        "answered": C["answered"], "unanswered": C["unanswered"],
        "keep": C["keep"], "drop": C["drop"], "abstain": C["abstain"],
        "keep_sentences": sent_keep,
        "kinds": dict(kind_n), "keep_by_kind": dict(kind_keep),
        "keep_features": dict(feats),
        "keep_per_paper": {p: dict(v) for p, v in per.items()},
    }
    json.dump(out, open(REPORT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps(out, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "report"
    {"build": build, "ask": ask, "report": report}[cmd]()
