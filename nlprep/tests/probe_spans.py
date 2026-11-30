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
TEXT2 = "MATH1 exists and hence MATH2 holds."


def run(text, rec):
    return S.validate(text, rec)


parsed, probs = run(TEXT, {"atoms": [
    {"predicate": "be a group",
     "arguments": [{"role": "subject", "text": "MATH1"}]}]})
check("a locatable single atom is accepted", not probs and parsed, str(probs))

parsed, probs = run(TEXT2, {"atoms": [
    {"predicate": "exists",
     "arguments": [{"role": "subject", "text": "MATH1"}]},
    {"predicate": "holds",
     "arguments": [{"role": "subject", "text": "MATH2"}]}]})
check("two atoms are accepted", not probs and len(parsed["atoms"]) == 2, str(probs))

parsed, probs = run(TEXT2, {"atoms": [
    {"predicate": "exists",
     "arguments": [{"role": "subject", "text": "MATH1"}]}]})
check("an uncovered placeholder is a warning, not a rejection",
      not probs and any("not covered" in w for w in parsed["warnings"]),
      str(probs or parsed and parsed["warnings"]))

parsed, probs = run(TEXT, {"atoms": [
    {"predicate": "be a group",
     "arguments": [{"role": "subject", "text": "MATH1"}]},
    {"predicate": "Let",
     "arguments": [{"role": "subject", "text": "MATH1"}]}]})
check("overlap is a warning, not a rejection",
      not probs and any("overlap" in w for w in parsed["warnings"]),
      str(probs or parsed and parsed["warnings"]))

_, probs = run(TEXT, {"atoms": [{"predicate": "nonexistent", "arguments": []}]})
check("a predicate absent from the sentence is still rejected",
      any("not found" in p for p in probs), str(probs))

parsed, probs = run(TEXT, {"atoms": [
    {"predicate": "be a group",
     "arguments": [{"role": "topic", "text": "MATH1"}]}]})
check("an unknown role is downgraded to other with a warning",
      not probs and parsed["atoms"][0]["arguments"][0]["role"] == "other"
      and any("role" in w for w in parsed["warnings"]),
      str(probs or parsed and parsed["warnings"]))

parsed, probs = run(TEXT, {"atoms": []})
check("an empty atom list is accepted (formula or fragment)",
      not probs and parsed and parsed["atoms"] == [], str(probs))

if FAILED:
    print("RED:", FAILED)
    sys.exit(1)
print("probe_spans: all green")
