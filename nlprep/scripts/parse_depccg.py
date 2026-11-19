#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Parse one run's sentences with DepCCG, in process.

Why in process (DEPCCG.md §5.3): the command line writes one 23 MB object for the
whole paper, keyed by line number, and a failed sentence comes back as a fake tree
(single ``FAILED`` leaf, ``log_prob: -Infinity``) that passes every "empty result"
check.  Calling the library keeps every sentence tied to its ``sid`` and lets the
adapter assert, per sentence, that the tree's leaves are exactly the input tokens.

Two subcommands:

    parse_depccg.py run --run OUT [--limit N] [--force-propositions]
    parse_depccg.py experiment --run OUT [--limit N]   # baseline vs forced S

``run`` writes ``OUT/parses.jsonl`` and ``OUT/parses.meta.json``; the artifact
contract (``sentences.txt``, ``sentences.jsonl``, ``formulas.json``) is untouched.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import statistics
import sys
import time
from types import SimpleNamespace
from typing import Dict, List, Optional, Tuple


def _depccg_import():
    """Import depccg, from the venv when the running python is not it."""
    try:
        import depccg  # noqa: F401
    except ImportError:
        venv = os.environ.get("DEPCCG_VENV", os.path.expanduser("~/venvs/depccg"))
        lib = os.path.join(venv, "lib")
        paths = []
        if os.path.isdir(lib):
            for sub in sorted(os.listdir(lib)):
                sp = os.path.join(lib, sub, "site-packages")
                if os.path.isdir(sp):
                    paths.append(sp)
        for p in reversed(paths):
            sys.path.insert(0, p)
    import depccg.parsing as parsing
    from depccg.annotator import annotate_XX
    from depccg.cat import Category
    from depccg.config import read_params
    from depccg.instance_models import load_model
    from depccg.lang import set_global_language_to
    return parsing, annotate_XX, Category, read_params, load_model, set_global_language_to


PLACEHOLDER = re.compile(r"(?:MATH|REF)\d+")
CLAUSE_TRIGGERS = {"that", "if", "where", "when", "whenever", "suppose", "assume",
                   "since", "because", "whether"}


class Parser:
    """DepCCG with a per-word category mask, so a formula can be forced to a clause."""

    def __init__(self, gpu: int = -1, processes: int = 12, max_step: int = 1000000,
                 max_length: int = 250):
        (parsing, annotate_XX, Category, read_params, load_model,
         set_lang) = _depccg_import()
        self.parsing, self.annotate_XX, self.Category = parsing, annotate_XX, Category
        set_lang("en")
        self.tagger, self.config = load_model(None, gpu)
        ns = SimpleNamespace(disable_category_dictionary=False,
                             disable_seen_rules=False)
        (self.binary_rules, self.unary_rules, self.category_dict,
         self.root_cats) = read_params(self.config.config, ns)
        self.processes = processes
        self.max_step = max_step
        self.max_length = max_length
        self.categories: Optional[List] = None

    def parse_many(self, batch: List[List[str]],
                   forces: Optional[Dict[str, List[str]]] = None):
        """Batch version: one predict_doc for the whole list, one parse run."""
        doc = self.annotate_XX([list(t) for t in batch], tokenize=False)
        score, cats_str = self.tagger.predict_doc([[x.word for x in s] for s in doc])
        if self.categories is None:
            self.categories = [self.Category.parse(c) for c in cats_str]
        if forces:
            by_name = {str(cat): cat for cat in self.categories}
            mask = {}
            for word, cats in forces.items():
                objs = [by_name[c] for c in cats if c in by_name]
                if objs:
                    mask[word] = objs
            if mask:
                doc, score = self.parsing.apply_category_filters(
                    doc, score, self.categories, mask)
        results = self.parsing.run(
            doc, score, self.categories, self.root_cats,
            self.binary_rules, self.unary_rules,
            max_step=self.max_step, max_length=self.max_length,
            processes=self.processes,
        )
        out = []
        for tokens, derivations in zip(batch, results):
            if not derivations:
                out.append((None, None, "no derivation"))
                continue
            scored = derivations[0]
            leaves = [str(w) for w in _words(scored.tree)]
            if leaves == ["FAILED"]:
                out.append((None, None, "FAILED"))
            elif leaves != list(tokens):
                out.append((None, float(scored.score),
                            "leaf mismatch %d/%d" % (len(leaves), len(tokens))))
            else:
                out.append((_to_dict(scored.tree), float(scored.score), leaves))
        return out

    def parse(self, tokens: List[str], force: Optional[Dict[str, List[str]]] = None):
        """One sentence -> (tree dict, log_prob, leaves) or (None, None, reason)."""
        doc = self.annotate_XX([list(tokens)], tokenize=False)
        score, cats_str = self.tagger.predict_doc([[t.word for t in s] for s in doc])
        if self.categories is None:
            self.categories = [self.Category.parse(c) for c in cats_str]
        if force:
            # the mask must name the *same* category objects the supertagger
            # returned, or apply_category_filters raises KeyError
            by_name = {str(cat): cat for cat in self.categories}
            mask = {}
            for word, cats in force.items():
                objs = [by_name[c] for c in cats if c in by_name]
                if objs:
                    mask[word] = objs
            if mask:
                doc, score = self.parsing.apply_category_filters(
                    doc, score, self.categories, mask)
        results = self.parsing.run(
            doc, score, self.categories, self.root_cats,
            self.binary_rules, self.unary_rules,
            max_step=self.max_step, max_length=self.max_length,
            processes=self.processes,
        )
        if not results or not results[0]:
            return None, None, "no derivation"
        scored = results[0][0]
        tree = scored.tree
        log_prob = float(scored.score)
        leaves = [str(w) for w in _words(tree)]
        if leaves == ["FAILED"]:
            return None, None, "FAILED"
        if leaves != list(tokens):
            return None, log_prob, "leaf mismatch %d/%d" % (len(leaves), len(tokens))
        return _to_dict(tree), log_prob, leaves


def _is_leaf(node) -> bool:
    return bool(getattr(node, "is_leaf", False)) or not getattr(node, "children", None)


def _words(node):
    if _is_leaf(node):
        yield getattr(node, "word", "")
        return
    for ch in node.children:
        yield from _words(ch)


def _to_dict(node) -> dict:
    if _is_leaf(node):
        cat = str(getattr(node, "cat", ""))
        return {"word": getattr(node, "word", ""), "cat": cat}
    kids = [_to_dict(ch) for ch in node.children]
    out = {"cat": str(getattr(node, "cat", "")), "children": kids}
    op = getattr(node, "op_string", None)
    if op:
        out["type"] = op
    return out


def _leaves_with_cat(tree: dict):
    if "word" in tree:
        yield tree["word"], tree["cat"]
        return
    for ch in tree.get("children") or []:
        yield from _leaves_with_cat(ch)


def read_run(out: str) -> List[dict]:
    rows = []
    with open(os.path.join(out, "sentences.jsonl"), encoding="utf-8") as fh:
        for line in fh:
            if line.strip():
                rows.append(json.loads(line))
    return rows


def read_roles(out: str) -> Dict[str, str]:
    path = os.path.join(out, "roles.json")
    if not os.path.exists(path):
        return {}
    try:
        doc = json.load(open(path, encoding="utf-8"))
    except ValueError:
        return {}
    roles = doc.get("roles") or {}
    out = {}
    for k, v in roles.items():
        if isinstance(v, dict):
            out[str(k)] = v.get("final") or v.get("role_now") or v.get("role") or ""
        else:
            out[str(k)] = str(v)
    return out


def placeholder_roles(tokens: List[str], roles: Dict[str, str]) -> Dict[str, str]:
    """placeholder word -> role, for the ones whose role we already know."""
    out = {}
    for tok in tokens:
        for m in PLACEHOLDER.finditer(tok):
            rid = m.group(0)
            if rid in roles:
                out[tok] = roles[rid]
    return out


def force_map(tokens: List[str], roles: Dict[str, str],
              cats: List[str]) -> Dict[str, List[str]]:
    """The category mask: proposition/constraint placeholders become clauses."""
    out = {}
    for tok in tokens:
        m = PLACEHOLDER.search(tok)
        if not m:
            continue
        role = roles.get(m.group(0), "")
        if role in ("proposition", "constraint"):
            out[tok] = list(cats)
    return out


def cmd_run(args) -> int:
    out = args.run
    rows = read_run(out)
    roles = read_roles(out)
    done = {}
    target = os.path.join(out, "parses.jsonl")
    if os.path.exists(target) and not args.force:
        for line in open(target, encoding="utf-8"):
            if line.strip():
                rec = json.loads(line)
                done[rec["sid"]] = rec
    pending, skipped, failures = [], [], []
    for row in rows:
        sid = row["sid"]
        if sid in done and not args.force:
            continue
        tokens = row.get("tokens") or []
        if not tokens:
            skipped.append({"sid": sid, "why": "no tokens"})
            continue
        if any((not t or t != t.strip() or " " in t) for t in tokens):
            failures.append({"sid": sid, "why": "bad token"})
            continue
        pending.append(row)
        if args.limit and len(pending) >= args.limit:
            break
    if not pending:
        print(json.dumps({"sentences": len(rows), "written": len(done),
                          "failures": 0, "skipped_no_tokens": len(skipped),
                          "seconds": 0.0}, ensure_ascii=False))
        return 0
    parser = Parser(gpu=args.gpu, processes=args.processes,
                    max_step=args.max_step, max_length=args.max_length)
    t0 = time.time()
    forces, forced_sentences = {}, 0
    if args.force_propositions:
        for row in pending:
            fm = force_map(row["tokens"], roles, args.force_cats.split(","))
            if fm:
                forces.update(fm)
                forced_sentences += 1
    results = parser.parse_many([r["tokens"] for r in pending], forces)
    with open(target + ".tmp", "w", encoding="utf-8") as fh:
        for rec in done.values():
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
        for row, (tree, log_prob, info) in zip(pending, results):
            if tree is None:
                failures.append({"sid": row["sid"],
                                 "why": info if isinstance(info, str) else "?"})
                continue
            rec = {"sid": row["sid"], "unit": row.get("unit"),
                   "env": row.get("env"), "part": row.get("part"),
                   "log_prob": log_prob, "tree": tree,
                   "forced": bool(forces and args.force_propositions)}
            fh.write(json.dumps(rec, ensure_ascii=False) + "\n")
    os.replace(target + ".tmp", target)
    written = len(done) + sum(1 for r in results if r[0] is not None)
    meta = {"sentences": len(rows), "written": written, "failures": len(failures),
            "skipped_no_tokens": len(skipped),
            "forced_sentences": forced_sentences,
            "seconds": round(time.time() - t0, 1),
            "processes": args.processes,
            "force_propositions": args.force_propositions,
            "force_cats": args.force_cats if args.force_propositions else None,
            "failed": failures[:50], "skipped": skipped[:20]}
    json.dump(meta, open(os.path.join(out, "parses.meta.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    print(json.dumps({k: meta[k] for k in ("sentences", "written", "failures",
                                           "skipped_no_tokens", "seconds")},
                     ensure_ascii=False))
    return 0


def cmd_experiment(args) -> int:
    """Baseline vs forced S[dcl], on the sentences where it can show a difference."""
    out = args.run
    rows = read_run(out)
    roles = read_roles(out)
    picked = []
    for row in rows:
        toks = row.get("tokens") or []
        for i, tok in enumerate(toks):
            m = PLACEHOLDER.search(tok)
            if not m or roles.get(m.group(0)) not in ("proposition", "constraint"):
                continue
            prev = toks[i - 1].lower() if i else ""
            if prev in CLAUSE_TRIGGERS or args.all_propositions:
                picked.append(row)
                break
        if args.limit and len(picked) >= args.limit:
            break
    parser = Parser(gpu=args.gpu, processes=args.processes,
                    max_step=args.max_step, max_length=args.max_length)
    report = {}
    for label, force_cats in (("baseline", None),
                              ("forced", args.force_cats.split(","))):
        t0 = time.time()
        clause_ok = np_root = 0
        probs, failed, mismatch = [], 0, 0
        for row in picked:
            toks = row["tokens"]
            force = None
            if force_cats:
                force = force_map(toks, roles, force_cats)
            tree, log_prob, info = parser.parse(toks, force)
            if tree is None:
                failed += 1
                if isinstance(info, str) and info.startswith("leaf mismatch"):
                    mismatch += 1
                continue
            probs.append(log_prob)
            if tree.get("cat") == "NP":
                np_root += 1
            leaves = list(_leaves_with_cat(tree))
            for j, (word, cat) in enumerate(leaves):
                if word.lower() in ("that", "if", "where", "when", "whenever",
                                    "whether", "suppose", "assume"):
                    if cat.startswith("S[em]") or cat.startswith("S[dcl]/S"):
                        clause_ok += 1
                    break
        report[label] = {
            "sentences": len(picked), "parsed": len(probs), "failed": failed,
            "leaf_mismatch": mismatch,
            "clause_trigger": clause_ok, "np_root": np_root,
            "log_prob_median": round(statistics.median(probs), 3) if probs else None,
            "seconds": round(time.time() - t0, 1),
        }
    print(json.dumps(report, ensure_ascii=False, indent=1))
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--run", required=True)
    ap.add_argument("--gpu", type=int, default=-1)
    ap.add_argument("--processes", type=int, default=12)
    ap.add_argument("--max-step", type=int, default=1000000)
    ap.add_argument("--max-length", type=int, default=250)
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--force", action="store_true", help="ignore existing parses")
    ap.add_argument("--force-propositions", action="store_true",
                    help="mask proposition placeholders to the clause categories")
    ap.add_argument("--force-cats", default="S[dcl],S[b],S[em]")
    ap.add_argument("--all-propositions", action="store_true")
    ap.add_argument("--experiment", action="store_true")
    a = ap.parse_args(argv)
    return cmd_experiment(a) if a.experiment else cmd_run(a)


if __name__ == "__main__":
    raise SystemExit(main())
