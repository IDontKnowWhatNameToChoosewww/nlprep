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
check("a single atom covering MATH1 is accepted", not probs and parsed, str(probs))

parsed, probs = run(TEXT2, {"atoms": [
    {"predicate": "exists",
     "arguments": [{"role": "subject", "text": "MATH1"}]},
    {"predicate": "holds",
     "arguments": [{"role": "subject", "text": "MATH2"}]}]})
check("two atoms covering both placeholders are accepted",
      not probs and parsed and len(parsed["atoms"]) == 2, str(probs))

_, probs = run(TEXT2, {"atoms": [
    {"predicate": "exists",
     "arguments": [{"role": "subject", "text": "MATH1"}]}]})
check("an uncovered placeholder is rejected",
      any("not covered" in p for p in probs), str(probs))

_, probs = run(TEXT, {"atoms": [
    {"predicate": "be a group",
     "arguments": [{"role": "subject", "text": "MATH1"}]},
    {"predicate": "Let",
     "arguments": [{"role": "subject", "text": "MATH1"}]}]})
check("overlapping atoms are rejected", any("overlap" in p for p in probs), str(probs))

_, probs = run(TEXT, {"atoms": [{"predicate": "nonexistent", "arguments": []}]})
check("a predicate absent from the sentence is rejected",
      any("not found" in p for p in probs), str(probs))

_, probs = run(TEXT, {"atoms": [
    {"predicate": "be a group",
     "arguments": [{"role": "topic", "text": "MATH1"}]}]})
check("an unknown role is rejected", any("role" in p for p in probs), str(probs))

parsed, probs = run("MATH1 .", {"atoms": []})
check("an empty atom list is accepted only without placeholders",
      bool(probs), str(probs))

if FAILED:
    print("RED:", FAILED)
    sys.exit(1)
print("probe_spans: all green")
