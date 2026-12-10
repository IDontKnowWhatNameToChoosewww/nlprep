#!/usr/bin/env python3
"""Retrieval before judgement: does ranking put the right declaration near the top?

LeanTrail reports recall@1 = 45.7% and recall@20 = 100%, so a judge that sees only
one candidate would fail half the time.  Before paying for a judge, check what this
corpus looks like: index the paper's declarations, query with each body sentence,
and report where the declaration the audit already chose lands in the ranking.

Not a gold standard -- the audit's choice is a model judgement -- but if the
chosen declaration does not come near the top, retrieval is the problem.

    python3 retrieval_probe.py --lean DIR --run DIR --audit audit.jsonl
"""
import argparse
import collections
import gzip
import json
import math
import os
import re
import sys

DECL = re.compile(
    r"(?:^|\n)\s*(?:(?:private|protected|noncomputable|scoped|local)\s+)*"
    r"(?:@\[[^\]]*\]\s+)?"
    r"(theorem|lemma|def|abbrev|structure|inductive|class|instance)\s+"
    r"([A-Za-z_][A-Za-z0-9_\.']*)")

STOP = set("""the a an of for with and or to in on by is are be as at from that this
these those such which where when if then its their we our it can not no all any
let us show prove holds hold also thus hence therefore since""".split())


def tokens(text):
    """小写、按非字母数字切、去停用词、拆 snake_case 与 camelCase。"""
    text = text or ""
    parts = re.findall(r"[A-Za-z][A-Za-z0-9']*", text)
    out = []
    for p in parts:
        for piece in re.split(r"[_']", p):
            piece = re.sub(r"(?<=[a-z])(?=[A-Z])", " ", piece)
            for w in piece.split():
                w = w.lower()
                if len(w) > 2 and w not in STOP:
                    out.append(w)
    return out


def load_decls(d):
    out = []
    for f in sorted(os.listdir(d)):
        if not f.endswith(".lean"):
            continue
        raw = open(os.path.join(d, f), encoding="utf-8").read()
        raw = re.sub(r"/-.*?-/", " ", raw, flags=re.S)
        raw = re.sub(r"--[^\n]*", "", raw)
        ms = list(DECL.finditer(raw))
        for i, m in enumerate(ms):
            body = raw[m.end():ms[i + 1].start() if i + 1 < len(ms) else len(raw)]
            head = body.split(":=")[0][:400]       # 类型签名部分
            out.append({"name": m.group(2), "kind": m.group(1),
                        "file": f, "text": m.group(2) + " " + head})
    return out


def expand(text, fmap):
    def sub(m):
        f = fmap.get(m.group(0))
        if not f:
            return m.group(0)
        return " " + str(f.get("expanded") or f.get("raw") or "") + " "
    return re.sub(r"\bMATH\d+\b", sub, text or "")


class BM25:
    def __init__(self, docs, k1=1.5, b=0.75):
        self.docs = [tokens(d) for d in docs]
        self.k1, self.b = k1, b
        self.N = len(self.docs)
        self.avg = sum(len(d) for d in self.docs) / max(1, self.N)
        self.tf = [collections.Counter(d) for d in self.docs]
        df = collections.Counter()
        for d in self.docs:
            for w in set(d):
                df[w] += 1
        self.idf = {w: math.log(1 + (self.N - n + 0.5) / (n + 0.5))
                    for w, n in df.items()}

    def scores(self, query):
        q = tokens(query)
        out = []
        for i, tf in enumerate(self.tf):
            s = 0.0
            dl = len(self.docs[i])
            for w in q:
                if w not in tf:
                    continue
                f = tf[w]
                s += self.idf.get(w, 0.0) * f * (self.k1 + 1) / (
                    f + self.k1 * (1 - self.b + self.b * dl / max(1, self.avg)))
            out.append(s)
        return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lean", required=True)
    ap.add_argument("--run", required=True)
    ap.add_argument("--audit", required=True)
    ap.add_argument("--topk", type=int, default=20)
    a = ap.parse_args()

    decls = load_decls(a.lean)
    names = {d["name"] for d in decls}
    print("声明 %d 个" % len(decls))

    forms = json.load(gzip.open(os.path.join(a.run, "formulas.json.gz"),
                                "rt", encoding="utf-8"))
    fmap = {f["id"]: f for f in forms if f.get("id")}

    rows = [json.loads(l) for l in open(a.audit, encoding="utf-8") if l.strip()]
    pairs = []
    for r in rows:
        if r.get("verdict") == "has-counterpart" and r.get("lean") in names:
            pairs.append((r["sid"], r["lean"], expand(r.get("text"), fmap)))
    print("可测的配对（审计已选）%d 条" % len(pairs))

    bm = BM25([d["text"] for d in decls])
    ranks = []
    for sid, want, query in pairs:
        sc = bm.scores(query)
        order = sorted(range(len(decls)), key=lambda i: -sc[i])
        pos = next((k + 1 for k, i in enumerate(order) if decls[i]["name"] == want),
                   None)
        ranks.append((sid, want, pos))
    got = [p for _, _, p in ranks]
    print()
    print("=== 审计已选声明在排名里的位置")
    for sid, want, pos in ranks:
        flag = "" if pos and pos <= a.topk else "   <-- 排到 %s 名之外" % a.topk
        print("   %-6s %-52s rank=%s%s" % (sid, want[:52], pos, flag))

    for k in (1, 3, 5, 10, 20):
        hit = sum(1 for p in got if p and p <= k)
        print("   recall@%-3d %d/%d = %.0f%%" % (k, hit, len(got),
                                                 100 * hit / max(1, len(got))))
    return 0


if __name__ == "__main__":
    sys.exit(main())
