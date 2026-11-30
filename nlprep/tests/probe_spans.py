#!/usr/bin/env python3
"""Probe the span prompter's validator (ask_spans.py) without any model call."""
import importlib.util
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "scripts", "ask_spans.py")
spec = importlib.util.spec_from_file_location("ask_spans", SCRIPT)
S = importlib.util.module_from_spec(spec)
spec.loader.exec_module(S)

FAILED = []


def check(label, ok, detail=""):
    print("%-58s %s" % (label, "green" if ok else "RED"))
    if not ok:
        FAILED.append(label)
        if detail:
            print("   ", detail)


TEXT = "Let MATH1 be a group and let f be a map."


def run(rec):
    return S.validate(TEXT, rec)


parsed, probs = run({"predicate": "be a group",
                     "arguments": [{"role": "subject", "text": "MATH1"}]})
check("a phrase answer is located and accepted", not probs and parsed, str(probs))
check("the predicate span is the substring",
      parsed and TEXT[parsed["predicate_span"][0]:parsed["predicate_span"][1]]
      == "be a group", str(parsed and parsed["predicate_span"]))

_, probs = run({"predicate": "be a group",
                "arguments": [{"role": "subject", "text": "be a"}]})
check("overlapping spans are rejected", any("overlap" in p for p in probs), str(probs))

_, probs = run({"predicate": "nonexistent phrase", "arguments": []})
check("a phrase absent from the sentence is rejected",
      any("not found" in p for p in probs), str(probs))

parsed, probs = run({"predicate": "be a group",
                     "arguments": [{"role": "subject", "text": "math1"}]})
check("a lowercase copy is still located", not probs and parsed, str(probs))

parsed, probs = run({"predicate": None, "arguments": []})
check("a bare formula sentence may have no predicate", not probs, str(probs))

_, probs = run({"predicate": "be a group",
                "arguments": [{"role": "topic", "text": "MATH1"}]})
check("an unknown role is rejected", any("role" in p for p in probs), str(probs))

if FAILED:
    print("RED:", FAILED)
    sys.exit(1)
print("probe_spans: all green")
