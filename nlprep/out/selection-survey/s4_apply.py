#!/usr/bin/env python3
"""Apply the audit result to every marker's s4 field and demote violations."""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
P = os.path.join(GTED, "nlprep", "data", "selection_markers.json")
state = json.load(open(os.path.join(HERE, "markers_audit_600_state.json"),
                       encoding="utf-8"))
markers = json.load(open(P, encoding="utf-8"))
demoted = []
for m in markers:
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
            demoted.append(m["id"])
json.dump(markers, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(P, "a", encoding="utf-8").write("\n")
print("s4 pass:", sum(1 for m in markers if m["s4"] == "pass"),
      "| fail:", sum(1 for m in markers if str(m["s4"]).startswith("fail")),
      "| no_applicable:", sum(1 for m in markers if m["s4"] == "no_applicable"),
      "| demoted:", len(demoted))
print("demoted:", demoted)
print("certain:", sum(1 for m in markers if m["certainty"] == "certain"),
      "| candidate:", sum(1 for m in markers if m["certainty"] == "candidate"))
