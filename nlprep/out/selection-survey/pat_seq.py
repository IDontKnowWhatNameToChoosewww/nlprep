import json, re, collections, sys, random
sys.path.insert(0, "/tmp")
from survey_keep import purpose
exec(open("/tmp/pat_mine.py", encoding="utf-8").read().split("comp = ")[0])
random.seed(5)
D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
ORDER = ["E5","E1","E2","D1","D2","D3","D4","D5","D6","N1","N2","N3","H1","H2","H4","H5","H6","H7","C2","C3","C1","Q1","Q3","Q4","Q5","C7","C9","C10","C5","C6"]
rx = {c: re.compile(p) for c, n, k, p in PATTERNS}
TAG = {"E5":"item","E1":"TFAE","E2":"following-hold","D1":"we-say","D2":"is-called","D3":"we-call","D4":"a-N-is","D5":"define:=","D6":"is-defined","N1":"denote-by","N2":"denote/write","N3":"let-denote",
       "H1":"Let-be","H2":"Let-formula","H4":"Suppose","H5":"Fix","H6":"Given","H7":"In-setting-of","C2":"If-then","C3":"If","C1":"Then","Q1":"For-all","Q3":"For-formula","Q4":"Exists-such-that","Q5":"Exists","C7":"We-have","C9":"Moreover","C10":"Hence","C5":"X-is","C6":"X-verb"}
def tag(t):
    for c in ORDER:
        if rx[c].search(t): return TAG[c]
    return "other"
seqs = collections.Counter(); ex = collections.defaultdict(list)
for pid, v in D.items():
    U = collections.OrderedDict()
    for s in v["sentences"]: U.setdefault(s["unit"].split("/item")[0], []).append(s)
    for base, ss in U.items():
        pu = purpose(ss[0]["env"]) if ss[0]["env"] != "taller" else "assertion"
        if pu not in ("assertion", "definition"): continue
        tags = []
        for s in ss:
            t = tag(s["text"].lower())
            if tags and tags[-1] == t == "item": continue
            tags.append(t)
        key = pu + ": " + " → ".join(tags[:4]) + (" → …" if len(tags) > 4 else "")
        seqs[key] += 1
        shown = " ‖ ".join(x["shown"] for x in ss[:4])
        if len(shown) < 300 and not re.search(r"\\th\b|<TXT", shown): ex[key].append((pid, ss[0]["env"], shown))
res = []
for k, n in seqs.most_common(40):
    e = ex[k]; random.shuffle(e)
    res.append((k, n, e[:2]))
json.dump(res, open("/tmp/pat_seq.json", "w"), ensure_ascii=False, indent=1)
for k, n, e in res[:32]:
    print("%5d  %s" % (n, k))
    for x in e[:1]: print("          %s (%s): %s" % (x[0], x[1], x[2][:200]))
