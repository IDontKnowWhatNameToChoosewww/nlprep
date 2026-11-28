"""Pick a few short, self-contained propositions from the 100-paper runs for an
autoformalization smoke test.  Read-only."""
import json, os, re, glob, collections

RUNS = "/tmp/sel100"
out = []
for path in glob.glob(RUNS + "/*/selection.jsonl"):
    paper = os.path.basename(os.path.dirname(path))
    doc = json.load(open(os.path.join(os.path.dirname(path), "formulas.json"), encoding="utf-8"))
    forms = doc["formulas"] if isinstance(doc, dict) else doc
    by = {f["id"]: f for f in forms}
    S = {}
    for l in open(os.path.join(os.path.dirname(path), "sentences.jsonl"), encoding="utf-8"):
        s = json.loads(l); S[s["sid"]] = s
    for l in open(path, encoding="utf-8"):
        p = json.loads(l)
        sids = [x["sid"] for x in p["sentences"] if x.get("role") != "item"]
        if not (1 <= len(sids) <= 2):
            continue
        if p.get("purpose") != "assertion":
            continue
        text = " ".join(S[s]["text"] for s in sids)
        if len(text) > 260 or len(text) < 40:
            continue
        if "then" in text.lower():
            continue          # 前提+结论，先挑更简单的
        favg = [by.get(f, {}) for s in sids for f in S[s]["formulas"]]
        if not favg:
            continue
        # 只挑公式简单、单行的，让这次的测试聚焦在"能不能形式化"上，
        # 而不是大公式的排版
        bad = False
        for f in favg:
            latex = f.get("expanded") or ""
            if re.search(r"\\begin\{|\\\\", latex) or len(latex) > 90:
                bad = True
                break
            if f.get("role") == "opaque":
                bad = True
                break
        if bad:
            continue
        out.append({"paper": paper, "unit": p["id"], "purpose": p["purpose"],
                    "sids": sids, "text": text,
                    "formulas": [{"id": f["id"], "latex": (f.get("expanded") or "")[:160],
                                  "role": f.get("role")} for f in favg]})
print("候选数:", len(out))
per = collections.Counter(o["paper"] for o in out)
print("按篇:", per.most_common(6))
# 每篇最多取 1，取 6 个不同论文的
seen = set(); pick = []
for o in sorted(out, key=lambda x: len(x["text"])):
    if o["paper"] in seen:
        continue
    seen.add(o["paper"]); pick.append(o)
    if len(pick) == 20:
        break
json.dump(pick, open("/home/roger/gted/nlprep/out/autoformalize/candidates.json", "w"),
          ensure_ascii=False, indent=1)
for o in pick[:6]:
    print("\n[%s %s] %s" % (o["paper"], o["unit"], o["sids"]))
    print("  ", o["text"])
    for f in o["formulas"]:
        print("     %s (%s): %s" % (f["id"], f["role"], f["latex"]))
