#!/usr/bin/env python3
"""Pilot: four-way audit of a paper's body text against its Lean declarations.

For every prose sentence that carries mathematics, decide one of:
  not-a-result   motivation, overview, pointer, or notation already covered
  has-counterpart  one of the paper's Lean declarations states this
  needs-human    it states a mathematical result and no declaration states it
  unknown        cannot tell

The Lean side is a list of declaration names taken from the paper's own .lean
files; the model may only pick from that list and must not invent names.  When it
is torn between a counterpart and needs-human it is told to choose needs-human,
so the count below is an upper bound on what a human would actually confirm.

    python3 audit_body_vs_lean.py --run DIR --lean DIR --tag a1
"""
import argparse
import collections
import gzip
import json
import os
import re
import sys
import time
import urllib.request

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import pending_names  # noqa: E402

SYSTEM = """You audit whether a mathematics paper's body text was formalized in Lean.

You are given:
- a list of Lean declaration names that exist in this paper's formalization;
- numbered sentences from the paper's body text, with formulas already expanded.

For each sentence choose exactly one verdict:
- "not-a-result": it is not a mathematical result -- motivation, overview,
  comparison with other work, a pointer to elsewhere, or a notation setup whose
  content is already fixed by a definition.
- "has-counterpart": one of the listed Lean declarations states this. Give its
  name in "lean".
- "needs-human": it does state a mathematical result (something that could be
  cited) and no listed declaration appears to state it.
- "unknown": you cannot tell.

Rules:
1. Only use names from the list. Never invent a declaration name.
2. If you are torn between "has-counterpart" and "needs-human", choose
   "needs-human".
3. "why" must be one short clause, not a paragraph.
4. One entry per sentence, same ids, same order.

Answer as JSON: {"items": [{"sid": "...", "verdict": "...", "lean": "",
"why": ""}]}"""

DECL = re.compile(
    r"(?:^|\n)\s*(?:(?:private|protected|noncomputable|scoped|local)\s+)*"
    r"(?:@\[[^\]]*\]\s+)?"
    r"(theorem|lemma|def|abbrev|structure|inductive|class|instance)\s+"
    r"([A-Za-z_][A-Za-z0-9_\.']*)")


def load_jsonl_gz(path):
    with gzip.open(path, "rt", encoding="utf-8") as fh:
        return [json.loads(l) for l in fh if l.strip()]


def lean_names(d):
    out = []
    for f in sorted(os.listdir(d)):
        if not f.endswith(".lean"):
            continue
        t = open(os.path.join(d, f), encoding="utf-8").read()
        for m in DECL.finditer(t):
            out.append((m.group(1), m.group(2)))
    return out


def expand(text, fmap):
    def sub(m):
        f = fmap.get(m.group(0))
        if not f:
            return m.group(0)
        if m.group(0).startswith("REF"):
            tgt = f.get("ref_target") or f.get("label")
            return "[%s]" % (tgt or f.get("raw") or m.group(0))
        return "$%s$" % (f.get("expanded") or f.get("raw") or m.group(0))
    return re.sub(r"\b(?:MATH|REF)\d+\b", sub, text or "")


def ask(cfg, user, timeout=900):
    url = cfg["base"].rstrip("/") + "/chat/completions"
    payload = {"model": cfg["model"], "temperature": 0, "max_tokens": 16000,
               "messages": [{"role": "system", "content": SYSTEM},
                            {"role": "user", "content": user}]}
    req = urllib.request.Request(
        url, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json",
                 "Authorization": "Bearer " + cfg["key"]})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        out = json.loads(r.read().decode())
    text = (out.get("choices") or [{}])[0].get("message", {}).get("content", "")
    for cand in (text, (re.search(r"\{.*\}", text, re.S) or
                        type("x", (), {"group": lambda *_: ""})()).group(0)):
        try:
            return json.loads(cand).get("items") or []
        except Exception:  # noqa: BLE001
            continue
    return []


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--lean", required=True)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--out", default="/home/roger/gted/nlprep/out/prose-roles")
    ap.add_argument("--batch", type=int, default=15)
    ap.add_argument("--model", default="")
    a = ap.parse_args()

    sents = load_jsonl_gz(os.path.join(a.run, "sentences.jsonl.gz"))
    forms = json.load(gzip.open(os.path.join(a.run, "formulas.json.gz"),
                                "rt", encoding="utf-8"))
    fmap = {f["id"]: f for f in forms if f.get("id")}

    cand = []
    for s in sents:
        if (s.get("env") or "") != "prose":
            continue
        t = s.get("text") or ""
        if s.get("formulas") or re.search(r"\b(?:MATH|REF)\d+\b", t):
            cand.append(s)
    print("候选正文句（含数学）: %d" % len(cand))

    decls = lean_names(a.lean)
    print("Lean 声明: %d 个" % len(decls))
    naming = "\n".join("%s %s" % (k, n) for k, n in decls)

    cfg = pending_names.backend_config()
    if a.model:
        cfg["model"] = a.model

    os.makedirs(a.out, exist_ok=True)
    path = os.path.join(a.out, "audit-%s.jsonl" % a.tag)
    fh = open(path, "w", encoding="utf-8")
    got = {}
    for i in range(0, len(cand), a.batch):
        part = cand[i:i + a.batch]
        body = "\n".join("%s | %s" % (s["sid"], expand(s.get("text"), fmap))
                         for s in part)
        user = ("Lean declarations in this formalization:\n%s\n\n"
                "Sentences as '<sid> | text':\n%s" % (naming, body))
        items = ask(cfg, user)
        for it in items:
            got[str(it.get("sid"))] = it
        print("  批次 %d–%d：%d 条（累计 %d）"
              % (i + 1, i + len(part), len(items), len(got)), flush=True)
        time.sleep(1)

    for s in cand:
        it = got.get(s["sid"]) or {}
        fh.write(json.dumps({
            "sid": s["sid"], "unit": s.get("unit"),
            "verdict": (it.get("verdict") or "").strip().lower() or None,
            "lean": it.get("lean"), "why": it.get("why"),
            "text": s.get("text"),
        }, ensure_ascii=False) + "\n")
    fh.close()

    rows = [json.loads(l) for l in open(path, encoding="utf-8")]
    c = collections.Counter(r["verdict"] for r in rows)
    print()
    print("=== 判定分布（%d 条）" % len(rows))
    for k, v in c.most_common():
        print("   %-16s %d" % (k, v))
    nh = [r for r in rows if r["verdict"] == "needs-human"]
    print()
    print("=== needs-human %d 条，前 10" % len(nh))
    for r in nh[:10]:
        print("   %-6s %s" % (r["sid"], (r["text"] or "")[:100]))
        print("          why: %s" % (r["why"] or "")[:90])
    return 0


if __name__ == "__main__":
    sys.exit(main())
