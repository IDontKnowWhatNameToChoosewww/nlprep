#!/usr/bin/env python3
"""Ask the model for a kind on each sentence of the hundred human paragraphs."""
import concurrent.futures as cf
import json
import os
import sys
import threading

sys.path.insert(0, "/home/roger/gted/nlprep/scripts")
import pending_names as P

RUN = "/tmp/ps100"
ANS = os.path.join(RUN, "sentkind_answers.json")
KINDS = ["definition", "assertion", "setup", "argument", "navigation", "other"]
BATCH = 12
PROMPT = """Classify each sentence of a mathematical paper's running text by what it mainly does.
Options:
definition: defines a term, or introduces notation or an object used later
assertion: states a mathematical result or fact
setup: fixes a standing assumption or convention
argument: part of a proof, computation or derivation
navigation: describes the paper, history, motivation, literature or outline
other: none of the above
abstain: too fragmentary.
Answer every id as JSON: {"answers":[{"id":"<id>","kind":"<option>"}]}.
sentences:"""


def main():
    rows = [json.loads(l) for l in open(os.path.join(RUN, "sentences.jsonl"),
                                        encoding="utf-8") if l.strip()]
    answers = {}
    if os.path.exists(ANS):
        answers = json.load(open(ANS, encoding="utf-8"))
    todo = [r for r in rows if r["sid"] not in answers]
    cfg = P.backend_config(None)
    print("model", cfg["model"], "| open", len(todo), "of", len(rows), flush=True)
    lock = threading.Lock()

    def save():
        tmp = ANS + ".tmp"
        json.dump(answers, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, ANS)

    def ask(block):
        lines = [PROMPT]
        for r in block:
            lines.append(json.dumps({"id": r["sid"], "text": r["text"]},
                                    ensure_ascii=False))
        try:
            got = P._json_from(P.call_model(cfg, "\n".join(lines), timeout=240)) or {}
        except Exception as e:  # noqa
            return block, repr(e)
        out = {}
        ids = {r["sid"] for r in block}
        for a in got.get("answers") or []:
            i = str(a.get("id") or "")
            k = str(a.get("kind") or "").strip()
            if i in ids and k in KINDS:
                out[i] = k
        return block, out

    blocks = [todo[i:i + BATCH] for i in range(0, len(todo), BATCH)]
    done = 0
    with cf.ThreadPoolExecutor(max_workers=8) as pool:
        for fut in cf.as_completed([pool.submit(ask, b) for b in blocks]):
            block, out = fut.result()
            with lock:
                if isinstance(out, str):
                    print("batch failed", out)
                else:
                    answers.update(out)
                done += 1
                if done % 4 == 0 or done == len(blocks):
                    save()
                    print("%d/%d answers" % (done, len(blocks)), flush=True)
    save()
    print("answers", len(answers))


if __name__ == "__main__":
    main()
