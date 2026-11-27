import json
import os

HERE = "/home/roger/gted/nlprep/out/selection-survey"
state = json.load(open(os.path.join(HERE, "markers_audit_600_state.json"),
                       encoding="utf-8"))
P = "/home/roger/gted/nlprep/data/selection_markers.json"
markers = json.load(open(P, encoding="utf-8"))
rows = ["# 关键词表审计：600 篇（只看适用匹配）", "",
        "一个匹配只有在 selection.py 本来会判该角色时才算“适用”：定义单元里的前提/结论词、"
        "首句的接续词、非定义单元里的定义词、后面没有条目的 leadin，都不算。"
        "适用范围内的矛盾才是真反例。", "",
        "| 词 | 类别 | certainty | 匹配 | 适用 | 违反 | 违反率 | 形态 |",
        "|:--|:--|:--|--:|--:|--:|--:|:--|"]
demote = {}
for m in markers:
    st = state["stats"].get(m["id"]) or {"matches": 0, "applicable": 0, "bad": 0,
                                         "why": {}}
    rate = st["bad"] / st["applicable"] if st["applicable"] else 0
    shape = ", ".join("%s×%d" % (k, v) for k, v in
                      sorted(st["why"].items(), key=lambda kv: -kv[1]))
    rows.append("| `%s` | %s | %s | %d | %d | %d | %.1f%% | %s |" % (
        m["regex"], m["kind"], m.get("certainty", "certain"), st["matches"],
        st["applicable"], st["bad"], 100.0 * rate, shape))
    if m.get("certainty", "certain") == "certain" and st["bad"]:
        demote[m["id"]] = "%d/%d applicable matches contradicted (%s)" % (
            st["bad"], st["applicable"], shape)
open(os.path.join(HERE, "markers_audit_600.md"), "w", encoding="utf-8").write(
    "\n".join(rows) + "\n")
print("audit report written; certain markers to demote:", len(demote))
for k, v in demote.items():
    print("  %-28s %s" % (k, v))
json.dump(demote, open(os.path.join(HERE, "markers_demote_600.json"), "w",
                       encoding="utf-8"), ensure_ascii=False, indent=1)
