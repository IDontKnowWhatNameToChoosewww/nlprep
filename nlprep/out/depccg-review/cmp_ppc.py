import collections
import csv
import json

SURVEY = "/home/roger/gted/nlprep/out/prose-survey"
ans = json.load(open("/tmp/ppc/answers.json", encoding="utf-8"))
human = {}
with open(SURVEY + "/prose_human_sample100.csv", encoding="utf-8") as fh:
    for r in csv.DictReader(fh):
        if r["kind"].strip():
            human[r["id"]] = r["kind"].strip()
conf = collections.Counter()
ok = n = 0
bad = []
for pid, lab in human.items():
    pred = ans.get(pid)
    if not pred:
        continue
    n += 1
    ok += pred == lab
    conf[(lab, pred)] += 1
    if pred != lab:
        bad.append((pid, lab, pred))
out = {"paragraphs": n, "accuracy": round(ok / n, 3),
       "confusion": {"%s->%s" % k: v for k, v in conf.most_common()},
       "disagreements": bad}
json.dump(out, open(SURVEY + "/paragraph_ctx_100.json", "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)
print("accuracy", ok, "/", n, "=", round(100.0 * ok / n, 1), "%")
print("confusion", dict(conf.most_common(10)))
