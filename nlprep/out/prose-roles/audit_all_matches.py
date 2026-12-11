#!/usr/bin/env python3
"""Ask each sentence which declarations state it -- all of them, not the best one.

The earlier pass asked for one declaration per sentence, so every pairing it did
not pick was never compared.  This one asks for every match, which gives a
denominator: of the 335 declarations, how many does any sentence claim, and how
many sentences claim nothing.

    python3 audit_all_matches.py --run DIR --lean DECLDIR --tag all1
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

SYSTEM = """You are told which Lean declarations a paper's formalization contains, and
are given sentences from the paper's body text. For each sentence, list EVERY
declaration that the sentence states.

Rules:
1. "states" means the declaration asserts what the sentence asserts. A declaration
   that merely supplies a fact used here, or a related result, does not count.
2. List every declaration that fits, not the closest one. An empty list is a
   normal answer -- most sentences state nothing that any declaration states.
3. Use only names from the given list, spelled exactly. Never invent a name.
4. One entry per sentence, same ids, same order.

Answer as JSON: {"items": [{"sid": "...", "decls": ["...", "..."], "why": ""}]}"""


def load_gz_jsonl(path):
    with gzip.open(path, "rt", encoding="utf-8") as fh:
        return [json.loads(l) for l in fh if l.strip()]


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


def ask(cfg, user, timeout=900, attempts=3):
    url = cfg["base"].rstrip("/") + "/chat/completions"
    payload = {"model": cfg["model"], "temperature": 0, "max_tokens": 3000,
               "messages": [{"role": "system", "content": SYSTEM},
                            {"role": "user", "content": user}]}
    req = urllib.request.Request(
        url, data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json",
                 "Authorization": "Bearer " + cfg["key"]})
    out = None
    for i in range(attempts):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as r:
                out = json.loads(r.read().decode())
            break
        except Exception as exc:  # noqa: BLE001
            print("   失败 %s，重试 %d/%d" % (type(exc).__name__, i + 1, attempts),
                  flush=True)
    if out is None:
        return []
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
    ap.add_argument("--decls", required=True, help="lean-statements.json")
    ap.add_argument("--audit", required=True, help="first-pass output, for sentences")
    ap.add_argument("--out", default="/home/roger/gted/nlprep/out/prose-roles")
    ap.add_argument("--tag", required=True)
    ap.add_argument("--batch", type=int, default=10)
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args()

    decls = json.load(open(a.decls, encoding="utf-8"))
    names = [d["name"] for d in decls]
    nameset = set(names)
    print("声明 %d 条" % len(names))

    rows = [json.loads(l) for l in open(a.audit, encoding="utf-8") if l.strip()]
    # 宽扫：旧判定的 not-a-result 也照样问，否则第一级漏判会被固化
    cand = list(rows)
    if a.limit:
        cand = cand[:a.limit]
    print("候选句子 %d 条（全部含数学的正文句，不预设 verdict）" % len(cand))

    fmap = {f["id"]: f for f in json.load(gzip.open(
        os.path.join(a.run, "formulas.json.gz"), "rt", encoding="utf-8"))
        if f.get("id")}
    sents = {s["sid"]: s for s in load_gz_jsonl(
        os.path.join(a.run, "sentences.jsonl.gz"))}

    cfg = pending_names.backend_config()
    os.makedirs(a.out, exist_ok=True)
    path = os.path.join(a.out, "all-matches-%s.jsonl" % a.tag)
    done = set()
    if os.path.exists(path):
        done = {json.loads(l)["sid"] for l in open(path, encoding="utf-8")
                if l.strip()}
    todo = [r for r in cand if r["sid"] not in done]
    print("待问 %d 条，按每批 %d 条约 %d 次调用"
          % (len(todo), a.batch, (len(todo) + a.batch - 1) // a.batch))
    listing = "\n".join(names)
    with open(path, "a", encoding="utf-8") as sink:
        for i in range(0, len(todo), a.batch):
            part = todo[i:i + a.batch]
            body = "\n".join("%s | %s" % (r["sid"],
                                          expand(sents.get(r["sid"], {}).get("text"),
                                                 fmap))
                             for r in part)
            items = ask(cfg, "Declarations:\n%s\n\nSentences as '<sid> | text':\n%s"
                        % (listing, body))
            got = {str(it.get("sid")): it for it in items}
            n = 0
            for r in part:
                it = got.get(r["sid"]) or {}
                ds = [d for d in (it.get("decls") or []) if d in nameset]
                sink.write(json.dumps({"sid": r["sid"], "decls": ds,
                                       "why": it.get("why") or "",
                                       "text": sents.get(r["sid"], {}).get("text")},
                                      ensure_ascii=False) + "\n")
                n += len(ds)
            sink.flush()
            try:
                os.fsync(sink.fileno())
            except OSError:
                pass
            print("   批次 %d–%d：%d 条匹配" % (i + 1, i + len(part), n),
                  flush=True)
            time.sleep(1)

    out = [json.loads(l) for l in open(path, encoding="utf-8") if l.strip()]
    claimed = set()
    for r in out:
        claimed |= set(r["decls"])
    silent = [r["sid"] for r in out if not r["decls"]]
    print()
    print("=== 汇总")
    print("   语句 %d，其中配到声明的 %d，一条都没配上的 %d"
          % (len(out), len(out) - len(silent), len(silent)))
    print("   被接住的声明 %d / %d = %.0f%%"
          % (len(claimed), len(names), 100 * len(claimed) / len(names)))
    print("   总配对数 %d，平均每句 %.2f 条"
          % (sum(len(r["decls"]) for r in out),
             sum(len(r["decls"]) for r in out) / max(1, len(out))))
    c = collections.Counter(len(r["decls"]) for r in out)
    print("   每句匹配数分布 %s" % sorted(c.items()))

    old_v = {r["sid"]: r.get("verdict") for r in rows}
    missed = [r["sid"] for r in out
              if old_v.get(r["sid"]) == "not-a-result" and r["decls"]]
    print()
    print("=== 旧判定为 not-a-result、这次却配上声明的句子：%d 条"
          % len(missed))
    for r in out:
        if r["sid"] in missed:
            print("   %-6s -> %s" % (r["sid"], ", ".join(r["decls"])[:70]))
            print("          %s" % (r.get("text") or "")[:90])
    return 0


if __name__ == "__main__":
    sys.exit(main())
