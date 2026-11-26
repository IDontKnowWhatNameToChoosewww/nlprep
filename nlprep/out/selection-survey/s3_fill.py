import io
import json

GT = "/home/roger/gted/nlprep"
P = GT + "/data/selection_markers.json"
markers = json.load(open(P, encoding="utf-8"))
COND = {
    "premise": "句首；不在定义类命题里；句内无 if/then/unless/whenever",
    "conclusion": "句首；不在定义类命题里；后面不是紧跟条目",
    "continuation": "句首；不是单元第一句",
    "leadin": "后面紧跟条目；多词形式以冒号结尾",
    "definition": "只在定义类命题里",
    "convention": "正文句、句首",
    "context": "正文句、在命题之前、同节或上级节",
}
filled = 0
for m in markers:
    if not m.get("condition"):
        m["condition"] = COND.get(m["kind"], "")
        filled += 1
    if m.get("s4") is None:
        m["s4"] = "pending"
json.dump(markers, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(P, "a", encoding="utf-8").write("\n")
print("conditions filled:", filled, "| total:", len(markers))
