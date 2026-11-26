#!/usr/bin/env python3
"""Ask the extra S5 items (context/convention/leadin) with the right question."""
import argparse
import concurrent.futures as cf
import hashlib
import json
import os
import sys
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
GTED = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, os.path.join(GTED, "nlprep", "scripts"))
import pending_names as P  # noqa: E402

ROLE_PROMPT = """You label one sentence of a mathematical statement.
Options: premise, conclusion, continuation, definition, leadin, other, abstain.
Answer every id: {"answers":[{"id":"<id>","role":"<option>"}]}
items:"""
CTX_PROMPT = """For each sentence say whether it introduces notation, an object or a
definition that later statements rely on: yes / no / abstain.
Answer every id: {"answers":[{"id":"<id>","role":"yes|no|abstain"}]}
items:"""
CONV_PROMPT = """For each sentence say whether it states a convention or assumption
that stays in force (Throughout/Henceforth/From now on/Unless otherwise): yes / no / abstain.
Answer every id: {"answers":[{"id":"<id>","role":"yes|no|abstain"}]}
items:"""
BATCH = 12


def key(it):
    return hashlib.sha1((it["marker"] + "|" + it["paper"] + "|" + it["sid"] +
                         "|" + it["text"]).encode("utf-8")).hexdigest()[:16]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--items", default="s5_extra_items.json")
    ap.add_argument("--answers", default="s5_answers.json")
    ap.add_argument("--workers", type=int, default=8)
    ap.add_argument("--backend", default=None)
    ap.add_argument("--model", default=None)
    a = ap.parse_args(argv)
    doc = json.load(open(os.path.join(HERE, a.items), encoding="utf-8"))
    groups = {"role": [], "context": [], "convention": []}
    for mid, rows in doc["items"].items():
        kind = rows[0]["kind"]
        bucket = "context" if kind in ("context",) else \
            "convention" if kind in ("convention",) else "role"
        for it in rows:
            it["id"] = key(it)
            groups[bucket].append(it)
    path = os.path.join(HERE, a.answers)
    answers = {}
    if os.path.exists(path):
        answers = {x["id"]: x["role"]
                   for x in json.load(open(path, encoding="utf-8"))["answers"]}
    cfg = P.backend_config(a.backend)
    if a.model:
        cfg["model"] = a.model
    prompts = {"role": ROLE_PROMPT, "context": CTX_PROMPT,
               "convention": CONV_PROMPT}
    print("groups:", {k: len(v) for k, v in groups.items()}, flush=True)
    lock = threading.Lock()

    def save():
        tmp = path + ".tmp"
        json.dump({"answers": [{"id": k, "role": v}
                               for k, v in sorted(answers.items())]},
                  open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, path)

    def ask(bucket, block):
        text = prompts[bucket] + "\n" + "\n".join(
            json.dumps({"id": it["id"], "text": it["text"]}, ensure_ascii=False)
            for it in block)
        try:
            got = P._json_from(P.call_model(cfg, text, timeout=240)) or {}
        except Exception as exc:                        # noqa: BLE001
            return bucket, block, "error %r" % (exc,)
        out = {}
        for ans in got.get("answers") or []:
            role = str(ans.get("role") or "")
            if role in ("premise", "conclusion", "continuation", "definition",
                        "leadin", "other", "abstain", "yes", "no"):
                out[ans["id"]] = role
        return bucket, block, out

    tasks = []
    for bucket, rows in groups.items():
        for i in range(0, len(rows), BATCH):
            tasks.append((bucket, rows[i:i + BATCH]))
    done = 0
    with cf.ThreadPoolExecutor(max_workers=a.workers) as pool:
        futs = [pool.submit(ask, b, r) for b, r in tasks]
        for fut in cf.as_completed(futs):
            bucket, block, out = fut.result()
            if isinstance(out, str):
                print("  batch failed:", out, flush=True)
                continue
            with lock:
                answers.update(out)
                done += 1
                if done % 3 == 0 or done == len(tasks):
                    save()
                    print("  %d/%d, %d answers" % (done, len(tasks),
                                                   len(answers)), flush=True)
    with lock:
        save()
    print("answers ->", path, len(answers))


if __name__ == "__main__":
    sys.exit(main())
