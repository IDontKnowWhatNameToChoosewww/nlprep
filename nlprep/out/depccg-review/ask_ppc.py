#!/usr/bin/env python3
"""Ask the model for one kind per prose paragraph, with title and neighbouring sentences."""
import concurrent.futures as cf
import json
import os
import sys
import threading

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import pending_names as P

RUN = "/tmp/ppc"
ANS = os.path.join(RUN, "answers.json")
KINDS = ["definition", "assertion", "setup", "argument", "navigation", "other"]
BATCH = 10
PROMPT = """Classify each paragraph of a mathematical paper's running text by what it mainly does.
Options:
definition: defines a term, or introduces notation or an object used later
assertion: states a mathematical result or fact
setup: fixes a standing assumption or convention
argument: part of a proof, computation or derivation
navigation: describes the paper, history, motivation, literature or outline
other: none of the above
abstain: too fragmentary.
The title and the sentences before/after are context only; classify the paragraph.
Answer every id as JSON: {"answers":[{"id":"<id>","kind":"<option>"}]}.
items:"""


def main():
    items = json.load(open(os.path.join(RUN, "paragraphs.json"),
                           encoding="utf-8"))["items"]
    answers = {}
    if os.path.exists(ANS):
        answers = json.load(open(ANS, encoding="utf-8"))
    todo = [it for it in items if it["id"] not in answers]
    cfg = P.backend_config(None)
    print("model", cfg["model"], "open", len(todo), flush=True)
    lock = threading.Lock()

    def save():
        tmp = ANS + ".tmp"
        json.dump(answers, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, ANS)

    def ask(block):
        lines = [PROMPT]
        for it in block:
            lines.append(json.dumps({
                "id": it["id"], "title": it["title"],
                "before": it["previous"], "text": it["text"],
                "after": it["next"]}, ensure_ascii=False))
        try:
            got = P._json_from(P.call_model(cfg, "\n".join(lines), timeout=240)) or {}
        except Exception as e:  # noqa
            return block, repr(e)
        out = {}
        ids = {it["id"] for it in block}
        for a in got.get("answers") or []:
            i = str(a.get("id") or "")
            k = str(a.get("kind") or "").strip()
            if i in ids and k in KINDS:
                out[i] = k
        return block, out

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    with cf.ThreadPoolExecutor(max_workers=8) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in blocks]):
            block, out = fut.result()
            with lock:
                if isinstance(out, str):
                    print("failed", out)
                else:
                    answers.update(out)
                save()
    print("answers", len(answers), "/", len(items))


if __name__ == "__main__":
    main()
