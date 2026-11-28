"""Autoformalize the picked propositions with the project's own model client and
check each statement with Lean against the existing Mathlib build.

Records provenance (paper / unit / sids) for every Lean declaration -- the point
of the exercise: at generation time the source is free, and without it a Lean
repository cannot be paired with the paper at all.
"""
import argparse
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
NLPREP = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(NLPREP, "scripts"))
import pending_names as P  # noqa: E402

LEAN = "/home/roger/.elan/toolchains/leanprover--lean4---v4.30.0-rc2/bin/lean"
PKG = "/home/roger/LeanTransAndReas/.lake/packages"
CAND = os.path.join(HERE, "candidates.json")
LEANDIR = os.path.join(HERE, "lean")
RESULTS = os.path.join(HERE, "results.json")
RESULTS2 = os.path.join(HERE, "results_context.json")

SYSTEM = """You formalize one mathematical statement into Lean 4 with Mathlib.
Rules:
- Output one theorem with `:= by sorry`. No proof attempt.
- Use only Mathlib names you are sure exist; if a needed notion is not in
  Mathlib, introduce it as a `def` or as a hypothesis instead of inventing a name.
- Keep the statement faithful: same hypotheses, same conclusion, same quantifiers.
- Prefer `∀`/`∃`/`→` over anything fancy; no notation you were not shown.
Return JSON only: {"lean": "<code>", "faithful": true|false,
  "missing": ["notion you could not express"], "note": "<one sentence>"}"""


def lean_path():
    parts = [os.path.join(PKG, "mathlib", ".lake/build/lib/lean")]
    for name in sorted(os.listdir(PKG)):
        lib = os.path.join(PKG, name, ".lake/build/lib/lean")
        if os.path.isdir(lib) and lib not in parts:
            parts.append(lib)
    return ":".join(parts)


def check(source, name):
    os.makedirs(LEANDIR, exist_ok=True)
    path = os.path.join(LEANDIR, name + ".lean")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write("import Mathlib\n\n" + source + "\n")
    env = dict(os.environ, LEAN_PATH=lean_path())
    r = subprocess.run([LEAN, path], capture_output=True, text=True, env=env,
                       cwd=LEANDIR, timeout=1800)
    err = (r.stderr or "") + (r.stdout or "")
    return {"ok": r.returncode == 0 and "error" not in err, "rc": r.returncode,
            "output": err.strip()[:600], "file": path}


def context_of(item):
    """Prose around the statement plus what selection judged to be its context."""
    run = os.path.join("/tmp/sel100", item["paper"])
    S, order = {}, {}
    path = os.path.join(run, "sentences.jsonl")
    if not os.path.exists(path):
        return []
    for i, line in enumerate(open(path, encoding="utf-8")):
        if not line.strip():
            continue
        rec = json.loads(line)
        S[rec["sid"]] = rec
        order[rec["sid"]] = i
    sel = {}
    sp = os.path.join(run, "selection.jsonl")
    if os.path.exists(sp):
        for line in open(sp, encoding="utf-8"):
            if line.strip():
                r = json.loads(line)
                sel[r["id"]] = r
    out = []
    prop = sel.get(item["unit"])
    if prop:
        out.append("section: %s" % (prop.get("section") or ""))
        for c in prop.get("context_candidates") or []:
            rec = S.get(c["sid"])
            if rec:
                out.append("context (%s): %s" % (c.get("why"), rec["text"]))
    first = order.get(item["sids"][0])
    if first is not None:
        before = [sid for sid, i in order.items() if i == first - 1]
        for sid in before:
            out.append("previous sentence: %s" % S[sid]["text"])
    return out


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=6)
    ap.add_argument("--skip", type=int, default=0)
    ap.add_argument("--with-context", action="store_true")
    ap.add_argument("--backend", default="")
    a = ap.parse_args(argv)
    items = json.load(open(CAND, encoding="utf-8"))[a.skip:a.skip + a.limit]
    cfg = P.backend_config(a.backend)
    print("backend %s model %s | %d statements" % (cfg["backend"], cfg["model"],
                                                   len(items)), flush=True)
    out = []
    for it in items:
        prompt = [SYSTEM, "", "paper: %s  statement: %s" % (it["paper"], it["unit"]),
                  "natural language:", it["text"], "", "formulas:"]
        for f in it["formulas"]:
            prompt.append("  %s = %s   (%s)" % (f["id"], f["latex"], f["role"]))
        if a.with_context:
            ctx = context_of(it)
            if ctx:
                prompt.append("")
                prompt.append("surrounding material from the paper:")
                prompt.extend("  " + line for line in ctx)
        prompt.append("")
        prompt.append("Write the Lean statement for MATHn by naming each formula with a "
                      "`def`/variable and using it in the theorem.")
        try:
            reply = P.call_model(cfg, "\n".join(prompt), timeout=300)
        except Exception as exc:  # noqa: BLE001
            print("  %s %s: call failed %r" % (it["paper"], it["unit"], exc)[:160])
            out.append(dict(it, error="call failed: %r" % (exc,)))
            continue
        got = P._json_from(reply) or {}
        code = (got.get("lean") or "").strip()
        name = "stmt_" + re.sub(r"[^A-Za-z0-9]+", "_", it["paper"] + "_" + it["unit"])[:60]
        rec = dict(it, lean=code, faithful=got.get("faithful"),
                   missing=got.get("missing"), note=got.get("note"), name=name)
        if not code:
            rec["check"] = {"ok": False, "output": "no code returned"}
        else:
            rec["check"] = check(code, name)
        print("  %-12s %-16s faithful=%s check=%s"
              % (it["paper"], it["unit"], got.get("faithful"),
                 "PASS" if rec["check"]["ok"] else "FAIL"), flush=True)
        if not rec["check"]["ok"]:
            print("     " + rec["check"]["output"].replace("\n", "\n     ")[:400], flush=True)
        out.append(rec)
        target = RESULTS2 if a.with_context else RESULTS
        json.dump(out, open(target, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    ok = sum(1 for r in out if r.get("check", {}).get("ok"))
    print("\n%d / %d 通过 Lean 检查 -> %s"
          % (ok, len(out), RESULTS2 if a.with_context else RESULTS))


if __name__ == "__main__":
    sys.exit(main())
