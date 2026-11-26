import io
import json

GT = "/home/roger/gted/nlprep"
P = GT + "/data/selection_markers.json"
state = json.load(open(GT + "/out/selection-survey/markers_audit_600_state.json",
                       encoding="utf-8"))
M = json.load(open(P, encoding="utf-8"))
demoted = promoted = 0
for m in M:
    st = state["stats"].get(m["id"]) or {}
    app, bad = st.get("applicable", 0), st.get("bad", 0)
    if app == 0:
        m["s4"] = "no_applicable"
    elif bad == 0:
        m["s4"] = "pass"
    else:
        m["s4"] = "fail %d/%d" % (bad, app)
        if m["certainty"] == "certain":
            m["certainty"] = "candidate"
            m["audit"] = "S4 %d/%d" % (bad, app)
            demoted += 1
# promote candidates that pass S4 and S5
for m in M:
    v = m.get("s5")
    if m["certainty"] == "candidate" and m.get("s4") == "pass" \
            and isinstance(v, (int, float)) and v >= 0.95:
        m["certainty"] = "certain"
        m["audit"] = "S4 pass; S5 %.0f%%" % (100 * v)
        promoted += 1
json.dump(M, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(P, "a", encoding="utf-8").write("\n")
certain = sum(1 for m in M if m["certainty"] == "certain")
print("s4 pass:", sum(1 for m in M if m["s4"] == "pass"),
      "| s4 no_applicable:", sum(1 for m in M if m["s4"] == "no_applicable"),
      "| s4 fail:", sum(1 for m in M if str(m["s4"]).startswith("fail")),
      "| demoted", demoted, "| promoted", promoted)
print("certain:", certain, "| candidate:", len(M) - certain)
