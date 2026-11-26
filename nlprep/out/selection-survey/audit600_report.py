import json
import os

HERE = "/home/roger/gted/nlprep/out/selection-survey"
state = json.load(open(os.path.join(HERE, "markers_audit_600_state.json"),
                       encoding="utf-8"))
markers = json.load(open("/home/roger/gted/nlprep/data/selection_markers.json",
                         encoding="utf-8"))
by_id = {m["id"]: m for m in markers}
rows = ["# 关键词表审计：600 篇", "",
        "每条“违反”都是产物能直接判定的反例，不是模型意见。", "",
        "| 词 | 类别 | certainty | 匹配 | 违反 | 违反率 | 形态 |",
        "|:--|:--|:--|--:|--:|--:|:--|"]
for m in markers:
    st = state["stats"].get(m["id"]) or {"matches": 0, "bad": 0, "why": {}}
    rate = st["bad"] / st["matches"] if st["matches"] else 0
    shape = ", ".join("%s×%d" % (k, v) for k, v in
                      sorted(st["why"].items(), key=lambda kv: -kv[1]))
    rows.append("| `%s` | %s | %s | %d | %d | %.1f%% | %s |" % (
        m["regex"], m["kind"], m.get("certainty", "certain"),
        st["matches"], st["bad"], 100.0 * rate, shape))
open(os.path.join(HERE, "markers_audit_600.md"), "w", encoding="utf-8").write(
    "\n".join(rows) + "\n")
print("written markers_audit_600.md")
# a short console summary: certain markers with violations
for m in markers:
    st = state["stats"].get(m["id"]) or {"matches": 0, "bad": 0, "why": {}}
    if m.get("certainty", "certain") == "certain" and st["bad"]:
        print(" %-26s %-12s %d/%d (%.1f%%) %s" % (
            m["id"], m["kind"], st["bad"], st["matches"],
            100.0 * st["bad"] / max(1, st["matches"]),
            ", ".join(st["why"])))
