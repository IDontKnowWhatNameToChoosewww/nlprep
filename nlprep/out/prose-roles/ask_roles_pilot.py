#!/usr/bin/env python3
"""Pilot: ask a model to give every prose sentence in one section a role.

The point is not to settle which sentences are results -- there is no gold
standard -- but to see (a) whether a section-sized input can be handled at all,
(b) how stable the answers are across two runs, and (c) where they disagree with
the speech_act labels the splitter already assigned.

Formulas are sent expanded: the sentence stream carries MATH17 / REF31
placeholders that carry no meaning on their own.

    python3 ask_roles_pilot.py --run DIR --section "Outline of the proof" --tag r1
"""
import argparse
import gzip
import json
import os
import re
import sys

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import pending_names  # noqa: E402

ROLES = ("definition", "assumption", "claim", "proof-fragment", "narrative",
         "pointer", "unknown")

SYSTEM = """You label sentences from a mathematics paper. For each sentence you get,
choose exactly one role and, for the roles that carry mathematical content, write
out its condition and its conclusion.

Roles:
- definition: introduces notation or a concept ("Let X be ...", "We call ...").
- assumption: states a hypothesis or a convention the paper will rely on
  ("We assume ...", "Throughout, ...", "Suppose ...").
- claim: an assertion that stands on its own and could be cited later -- a lemma,
  proposition or estimate stated in running text.
- proof-fragment: part of an argument for something else ("Indeed, ...",
  "To see this, ...", "It follows that ...").
- narrative: motivation, overview, comparison with other work, or a pointer to
  where something is proved.
- pointer: only refers elsewhere ("see Section 3", "as in [12]").
- unknown: you cannot tell from the sentence.

Rules:
1. One sentence, one label. Never merge sentences and never split one.
2. Give every sentence an entry, in the order given, with its id unchanged.
3. For definition, assumption and claim: fill "condition" with what the sentence
   assumes or introduces (empty string if nothing), "conclusion" with what it
   asserts (empty string for definition), and "quote" with the exact words from
   the sentence that carry the assertion.
4. Formulas appear already expanded; read them as mathematics.
5. If a sentence mixes two roles, pick the role of its main assertion and say so
   in "note".

Answer as JSON: {"items": [{"sid": "...", "role": "...", "condition": "...",
"conclusion": "...", "quote": "...", "note": ""}]}"""


def load(path, gz=False):
    op = gzip.open if gz else open
    return [json.loads(l) for l in op(path, "rt", encoding="utf-8") if l.strip()]


def expand(text, fmap):
    def sub(m):
        f = fmap.get(m.group(0))
        if not f:
            return m.group(0)
        if m.group(0).startswith("REF"):
            tgt = f.get("ref_target") or f.get("label")
            return "$[%s]$" % (tgt or f.get("raw") or m.group(0))
        return "$%s$" % (f.get("expanded") or f.get("raw") or m.group(0))
    return re.sub(r"\b(?:MATH|REF)\d+\b", sub, text or "")


def ask(cfg, user, timeout=600):
    """一次调用，返回 items 列表；JSON 坏了就再要一次，只要 JSON。"""
    import urllib.request
    url = cfg["base"].rstrip("/") + "/chat/completions"
    for attempt in range(2):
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
        for cand in (text, (re.search(r"\{.*\}", text, re.S) or type("x", (), {"group": lambda *_: ""})()).group(0)):
            try:
                return (json.loads(cand).get("items") or [])
            except Exception:  # noqa: BLE001
                continue
        print("    JSON 解析失败，重试（%d/2），响应 %d 字符" % (attempt + 1, len(text)))
    return []


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--section", required=True)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--env", default="prose")
    ap.add_argument("--out", default="/home/roger/gted/nlprep/out/prose-roles")
    ap.add_argument("--model", default="")
    a = ap.parse_args()

    sents = load(os.path.join(a.run, "sentences.jsonl.gz"), gz=True)
    fp = os.path.join(a.run, "formulas.json.gz")   # 整个数组，不是 jsonl
    forms = []
    if os.path.exists(fp):
        forms = json.load(gzip.open(fp, "rt", encoding="utf-8"))
    fmap = {f["id"]: f for f in forms if f.get("id")}

    pick = [s for s in sents
            if (s.get("section") or "") == a.section
            and (s.get("env") or "") == a.env]
    print("节 %r：%d 句（env=%s）" % (a.section, len(pick), a.env))
    if not pick:
        return 1

    lines = []
    for s in pick:
        lines.append("%s | %s" % (s["sid"], expand(s.get("text"), fmap)))
    user = ("Section: %s\n\nSentences, one per line, as '<sid> | text':\n\n%s"
            % (a.section, "\n".join(lines)))

    cfg = pending_names.backend_config()
    if a.model:
        cfg["model"] = a.model
    items = []
    chunk = 20                       # 输出别一次要太多，截断会让 JSON 失效
    for i in range(0, len(pick), chunk):
        part = pick[i:i + chunk]
        body = "\n".join("%s | %s" % (s["sid"], expand(s.get("text"), fmap))
                         for s in part)
        user = ("Section: %s\n\nSentences, one per line, as "
                "'<sid> | text':\n\n%s" % (a.section, body))
        got = ask(cfg, user)
        items.extend(got)
        print("  批次 %d–%d：%d 条" % (i + 1, i + len(part), len(got)))
    by_sid = {str(it.get("sid")): it for it in items}

    os.makedirs(a.out, exist_ok=True)
    path = os.path.join(a.out, "roles-%s.jsonl" % a.tag)
    n_ok = 0
    with open(path, "w", encoding="utf-8") as fh:
        for s in pick:
            it = by_sid.get(s["sid"]) or {}
            role = (it.get("role") or "").strip().lower()
            if role in ROLES:
                n_ok += 1
            fh.write(json.dumps({
                "sid": s["sid"], "unit": s.get("unit"),
                "speech_act": s.get("speech_act"),
                "role": role or None,
                "condition": it.get("condition"),
                "conclusion": it.get("conclusion"),
                "quote": it.get("quote"),
                "note": it.get("note"),
                "text": s.get("text"),
            }, ensure_ascii=False) + "\n")
    print("模型 %s；返回 %d 条，对齐 %d/%d → %s"
          % (cfg["model"], len(items), n_ok, len(pick), path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
