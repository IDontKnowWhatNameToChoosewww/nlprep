#!/usr/bin/env python3
"""Reject type phrases that are really the symbol's *owner*, not its type.

The first pass reported 65.7% of symbols with a type phrase anywhere; sampling
showed a large share of those are wrong, in three recurring shapes:

* the phrase ends in a relational noun ("the term in front of X", "the equality
  X", "the fiber X") -- X is what the noun is about, not an instance of it;
* the phrase ends in a preposition ("a rotation in X", "the center of X") -- the
  phrase is about some other object and X is its argument;
* the phrase is a verb phrase or a clause ("need to specify the metric") -- no
  type at all.

This script keeps the same four patterns but adds those three rejections, then
reports the coverage again so the loss is visible.
"""
import collections
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scan_symbols as S  # noqa: E402

# 关系名词：短语以它们收尾时，符号多半是被谈的对象，不是它的实例
RELATIONAL = {
    "term", "terms", "equality", "inequality", "fiber", "fibre", "fibers", "fibres",
    "image", "kernel", "cokernel", "domain", "codomain", "range", "source",
    "target", "graph", "value", "values", "case", "cases", "side", "sides",
    "end", "start", "part", "parts", "rest", "proof", "statement", "definition",
    "notation", "name", "choice", "version", "variant", "generalization",
    "analogue", "analog", "counterpart", "preimage", "inverse", "adjoint",
    "composition", "product", "sum", "limit", "colimit", "quotient", "extension",
    "restriction", "pullback", "pushout", "cone", "suspension", "loop",
    "component", "components", "coordinate", "coordinates", "entry", "entries",
    "row", "column", "factor", "multiple", "power", "exponent", "index",
    "number", "numbers", "need", "order", "sign", "signs",
}

# 句子里出现这些词，说明我们截到的是一句描述而不是名词短语
VERBISH = re.compile(
    r"\b(?:need|needs|needed|specify|denoted|denote|write|written|shown|show|"
    r"given|give|defined|define|obtained|obtain|used|use|call|called|"
    r"follows|follow|holds|hold|means|mean|is|are|was|were|be)\b", re.I)

PREP_TAIL = re.compile(
    r"\s+(?:of|on|over|at|in|with|for|to|by|from|under|and|or|between|"
    r"into|onto|via|as|than|about|around|after|before|during|through|"
    r"according|up|down|out|off)$")

# 短语里至少要有「冠词 + 名词」的样子：以字母结尾，含一个小写实词
WORDY = re.compile(r"[A-Za-z]")


def last_word(phrase):
    words = re.findall(r"[A-Za-z][A-Za-z\-]*", phrase)
    return words[-1].lower() if words else ""


def acceptable(phrase, kind):
    """Is this phrase worth keeping as the symbol's type?"""
    p = (phrase or "").strip()
    if kind == "notation":
        return True                      # 「denote by X」没有类型短语，本身就是引入
    if len(p) < 3 or not WORDY.search(p):
        return False
    if PREP_TAIL.search(p):              # 「a rotation in」/「the center of」
        return False
    if last_word(p) in RELATIONAL:       # 「the term in front」/「the equality」
        return False
    if VERBISH.search(p):                # 「need to specify the metric」
        return False
    if len(p.split()) > 6:               # 太长，多半不是类型短语
        return False
    return True


_original = S.typed_phrase          # 换掉之前先留住原函数，否则会自己调自己


def typed_phrase(text, fid):
    got = _original(text, fid)
    if not got:
        return None
    kind, phrase = got
    if not acceptable(phrase, kind):
        return None
    return kind, phrase


def main(argv=None):
    ap = __import__("argparse").ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--out", default="out/symbol-types")
    ap.add_argument("--examples", type=int, default=20)
    a = ap.parse_args(argv)
    os.makedirs(a.out, exist_ok=True)

    S.typed_phrase = typed_phrase          # scan() 走模块级名字，替换即可生效
    a_out = a.out
    # 复用 scan_symbols 的统计逻辑
    sys.argv = [sys.argv[0], a.root, "--out", a_out, "--examples", str(a.examples)]
    S.main([a.root, "--out", a_out, "--examples", str(a.examples)])
    return 0


if __name__ == "__main__":
    sys.exit(main())
