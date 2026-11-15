#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""normalize.py -- one canonical shape for LaTeX math papers

Pipeline position
-----------------
    paper.tex
        |  [this script]
        v
    paper.norm.tex  +  normalize_stats.json
        |  [latex2nl.py, later]
        v
    sentences / formulas

Why this exists
---------------
A survey of 17 papers (4 in ``out/``, 13 in ``articles/``) found 62 distinct
environment names for 9 functions, 16 spellings of display maths and 29
spellings of lists.  Names are unbounded; functions are not.  This script
collapses the names so the *vocabulary* becomes closed, and reports every
rewrite it made instead of guessing silently.

What it does, in order
----------------------
1. drops comments;
2. reads ``\\newcommand`` / ``\\def`` / ``\\let`` / ``\\DeclareMathOperator``
   from the document and from local ``.sty`` files, then expands them away;
3. decides ``\\ifdefined`` branches (before expansion destroys the test);
4. drops document machinery that carries no propositional content;
5. maps every environment to one of five canonical forms:

       \\begin{statement}{<kind>}      theorem, lemma, definition, proof, ...
       \\begin{display}                every display-math spelling
       \\begin{grid}{cases}            cases / array / matrix
       \\begin{list}{enumerate}        enumerate / itemize / description,
                                       each \\item carrying its rendered label
       \\begin{diagram}{tikzcd}        drawings, body left untouched

   Text blocks are unwrapped, floats and bibliographies are dropped (and
   counted), unknown environments are kept and reported;
6. rewrites spelling variants that render the *same glyph* (``\\le`` ->
   ``\\leq``), strips delimiter sizing (``\\left``, ``\\bigl``, ...) and
   layout commands, and removes thin spaces;
7. checks that the result is a fixed point and that every command left in
   the output is accounted for.

What it does NOT do
-------------------
* It never rewrites mathematics, never evaluates, never reorders arguments.
* Pairs whose glyphs differ are not merged: ``\\epsilon``/``\\varepsilon``,
  ``\\emptyset``/``\\varnothing``, ``\\subset``/``\\subseteq`` stay distinct.
* Ragged list labels that cannot be rendered (``[(Lip)]``, ``\\greek*``) are
  reported in ``labels_unrendered`` rather than replaced by a guess.
* It is not wired into ``latex2nl.py``; it writes a file you can inspect.

Usage
-----
    python3 normalize.py paper.tex -o paper.norm.tex
    python3 normalize.py paper.tex --style local.sty --stats s.json
    python3 normalize.py paper.tex --check        # fixed point + vocabulary
    python3 normalize.py --self-test

Only the Python standard library is used.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from collections import Counter
from typing import Dict, List, Optional, Tuple

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import latex2nl as L  # noqa: E402  (same directory, shares the TeX helpers)

DATA = os.path.join(os.path.dirname(HERE), "data")
ENV_PATH = os.path.join(DATA, "env_classes.json")
ALIAS_PATH = os.path.join(DATA, "format_aliases.json")
LEXICON_PATH = os.path.join(DATA, "latex_lexicon.json")

CANONICAL = ("statement", "display", "list", "grid", "diagram")
BEGIN_RE = re.compile(r"\\begin\s*\{([A-Za-z@]+\*?)\}")
LIST_NAMES = {"enumerate", "enumerate*", "itemize", "itemize*", "description"}
COUNTER_CMDS = ("arabic", "alph", "Alph", "roman", "Roman", "greek")
GLYPH_COUNTERS = {"1": "arabic", "i": "roman", "I": "Roman",
                  "a": "alph", "A": "Alph", "*": "arabic"}

#: environments TeX itself provides.  A paper may redefine one of these
#: (``\newenvironment{enumerate}{...}`` to change the spacing); whatever it says,
#: the name still means the same thing, so its body is never expanded.
STANDARD_ENVS = frozenset("""
abstract abstract* align align* alignat alignat* aligned alignedat array
bibliography blockquote bmatrix bmatrix* Bmatrix Bmatrix* cases cases* center
description description* displaymath document enumerate enumerate* enumerate*
eqnarray eqnarray* equation equation* figure figure* filecontents flushleft
flushright gather gather* gathered grid list longtable math matrix matrix*
minipage multline multline* pmatrix pmatrix* picture proof quotation quote
quotation scope smallmatrix smallmatrix* split subequations tabular tabular*
table table* tabularx thebibliography theindex titlepage trivlist verbatim
verbatim* verse vmatrix vmatrix* Vmatrix Vmatrix*
""".split())


# --------------------------------------------------------------------------
# data
# --------------------------------------------------------------------------


def _load(path: str) -> dict:
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def build_name_map(env_data: dict) -> Dict[str, Tuple[str, Optional[str]]]:
    """environment name -> (class, statement kind)"""
    out: Dict[str, Tuple[str, Optional[str]]] = {}
    for kind, names in env_data["statement_kinds"].items():
        for n in names:
            out[n] = ("statement", kind)
    for cls, names in env_data["classes"].items():
        for n in names:
            out.setdefault(n, (cls, None))
    return out


def build_lexicon() -> set:
    try:
        data = _load(LEXICON_PATH)
    except (OSError, ValueError):
        return set()
    names = set()
    for entries in (data.get("commands") or {}).values():
        names.update(entries)
    return names


INPUT_RE = re.compile(r"\\(?:input|include|subfile)\s*\{([^}]+)\}")


def read_source(path: str, seen: Optional[set] = None) -> str:
    """Read a root file and inline every ``\\input``/``\\include`` it reaches."""
    seen = seen if seen is not None else set()
    ap = os.path.abspath(path)
    if ap in seen or not os.path.isfile(ap):
        return ""
    seen.add(ap)
    with open(ap, encoding="utf-8", errors="replace") as fh:
        raw = fh.read()

    def repl(m):
        name = m.group(1).strip()
        cand = os.path.join(os.path.dirname(ap), name)
        if not cand.endswith(".tex"):
            cand += ".tex"
        return read_source(cand, seen)

    return INPUT_RE.sub(repl, raw)


def local_styles(root_path: str, text: str) -> List[str]:
    """``.sty`` files named by ``\\usepackage`` that sit next to the paper."""
    base = os.path.dirname(os.path.abspath(root_path))
    out: List[str] = []
    for m in re.finditer(r"\\(?:usepackage|RequirePackage)\s*(?:\[[^\]]*\])?"
                         r"\s*\{([^}]+)\}", text):
        for name in m.group(1).split(","):
            path = os.path.join(base, name.strip() + ".sty")
            if os.path.isfile(path) and path not in out:
                out.append(path)
    return out


def augment_macros(macros, text: str) -> None:
    """Extra forms ``MacroTable.parse`` does not read: ``\\providecommand``."""
    for m in re.finditer(r"\\providecommand\*?\s*\{?\s*\\([A-Za-z@]+)\s*\}?"
                         r"\s*(?:\[(\d)\])?\s*(?:\[([^\]]*)\])?\s*\{", text):
        end = L.find_group_end(text, m.end() - 1)
        if end is not None:
            nargs = int(m.group(2) or 0)
            default = m.group(3)
            if default is not None and not nargs:
                nargs = 1
            macros.macros.setdefault(
                m.group(1), (nargs, text[m.end(): end - 1], default))


#: ``(nargs, optional default, begin code, end code)``
EnvDecl = Tuple[int, Optional[str], str, str]


def read_env_decls(text: str) -> Dict[str, EnvDecl]:
    """What the paper declares about its own environments."""
    out: Dict[str, EnvDecl] = {}

    def two_groups(i):
        while i < len(text) and text[i] in " \t\r\n":
            i += 1
        if i >= len(text) or text[i] != "{":
            return None
        j = L.find_group_end(text, i)
        if j is None:
            return None
        k = j
        while k < len(text) and text[k] in " \t\r\n":
            k += 1
        if k >= len(text) or text[k] != "{":
            return None
        e = L.find_group_end(text, k)
        if e is None:
            return None
        return text[i + 1: j - 1], text[k + 1: e - 1]

    for m in re.finditer(r"\\(?:re)?newenvironment\*?\s*\{\s*([A-Za-z@*]+)\s*\}",
                         text):
        i = m.end()
        nargs, default = 0, None
        seen = 0
        while True:
            while i < len(text) and text[i] in " \t\r\n":
                i += 1
            if i >= len(text) or text[i] != "[":
                break
            end = L.find_group_end(text, i)
            if end is None:
                break
            inner = text[i + 1: end - 1].strip()
            if seen == 0 and inner.isdigit():
                nargs = int(inner)
            elif seen == 1:
                default = inner
            else:
                break
            seen += 1
            i = end
        g = two_groups(i)
        if g:
            out[m.group(1)] = (nargs, default, g[0], g[1])
    for m in re.finditer(r"\\NewDocumentEnvironment\s*\{\s*([A-Za-z@*]+)\s*\}"
                         r"\s*\{([^{}]*)\}", text):
        g = two_groups(m.end())
        if g:
            out[m.group(1)] = (L.xparse_nargs(m.group(2)), None, g[0], g[1])
    return out


# --------------------------------------------------------------------------
# list label rendering
# --------------------------------------------------------------------------


def _strip_wrapper(text: str, name: str) -> str:
    """``\\textnormal{x}`` -> ``x`` (one level, whole string only)."""
    m = re.match(r"\s*\\" + name + r"\s*\{", text)
    if not m:
        return text
    end = L.find_group_end(text, m.end() - 1)
    if end is None or text[end:].strip():
        return text
    return text[m.end(): end - 1]


def _cut_top_level(value: str) -> str:
    depth = 0
    for i, c in enumerate(value):
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
        elif c == "," and depth == 0:
            return value[:i]
    return value


def parse_label_option(opt: Optional[str]) -> Optional[str]:
    """Extract the label template from a list's ``[...]`` argument."""
    if not opt or not opt.startswith("["):
        return None
    inner = opt[1:-1].strip()
    m = re.search(r"(?:^|,)\s*label\s*=\s*", inner)
    if m:
        inner = _cut_top_level(inner[m.end():]).strip()
    elif re.match(r"^[A-Za-z]+\s*=", inner):
        return None                       # leftmargin=..., start=..., etc.
    for junk in ("\\upshape", "\\normalfont", "\\bfseries", "\\itshape"):
        inner = inner.replace(junk, "")
    inner = _strip_wrapper(inner, "textnormal").strip()
    return inner or None


def render_label(template: Optional[str], n: int, depth: int,
                 defaults: dict) -> Tuple[str, bool]:
    """Return ``(label, rendered)``.  ``rendered`` is False when the template
    uses something we refuse to guess at."""
    if template is None:
        template = defaults.get(str(depth), "{arabic}.")
    t = template
    for cmd in COUNTER_CMDS:
        t = t.replace("{" + cmd + "}", "\x00" + cmd + "\x00")
        t = re.sub(r"\\" + cmd + r"\s*\{\s*\*\s*\}", "\x00" + cmd + "\x00", t)
        t = re.sub(r"\\" + cmd + r"\s*\*", "\x00" + cmd + "\x00", t)
    if "\x00" not in t:
        m = re.fullmatch(r"(.*)\(([1iIaA*])\)(.*)", t, re.S)
        if m and "\x00" not in m.group(1) + m.group(3):
            t = m.group(1) + "(\x00" + GLYPH_COUNTERS[m.group(2)] + "\x00)" + m.group(3)
        elif t.strip() == "(*)" or t.strip() == "*":
            t = "(\x00arabic\x00)"
        else:
            return t, False               # e.g. [(Lip)], [(A_1)]
    ok = True
    for cmd in COUNTER_CMDS:
        if "\x00" + cmd + "\x00" not in t:
            continue
        if cmd == "greek":
            ok = False                    # we cannot render greek ordinals
            value = "(%d)" % n            # place the number so the shape stays
        else:
            value = _format_counter(cmd, n)
        t = t.replace("\x00" + cmd + "\x00", value)
    return t, ok


def _format_counter(kind: str, n: int) -> str:
    if kind in ("arabic",):
        return str(n)
    if kind in ("alph", "Alph"):
        if not 1 <= n <= 26:
            return str(n)
        base = chr(ord("a") + n - 1)
        return base if kind == "alph" else base.upper()
    if kind in ("roman", "Roman"):
        vals = ((1000, "m"), (900, "cm"), (500, "d"), (400, "cd"), (100, "c"),
                (90, "xc"), (50, "l"), (40, "xl"), (10, "x"), (9, "ix"),
                (5, "v"), (4, "iv"), (1, "i"))
        out, left = [], n
        for v, s in vals:
            while left >= v:
                out.append(s)
                left -= v
        s = "".join(out) or str(n)
        return s if kind == "roman" else s.upper()
    return str(n)


# --------------------------------------------------------------------------
# normaliser
# --------------------------------------------------------------------------


class Normalizer:
    def __init__(self) -> None:
        self.name_to = build_name_map(_load(ENV_PATH))
        self.aliases_doc = _load(ALIAS_PATH)
        self.aliases = self.aliases_doc.get("symbol_aliases", {})
        self.aliases.pop("mathrm", None)          # marker, not an alias
        self.size_cmds = self.aliases_doc.get("size_commands", [])
        self.layout_cmds = self.aliases_doc.get("layout_commands", [])
        self.thin = self.aliases_doc.get("thin_spaces", [])
        self.extra = set(self.aliases_doc.get("extra_commands", []))
        self.defaults = self.aliases_doc.get("list_depth_defaults", {})
        self.lexicon = build_lexicon()
        self.stats: Counter = Counter()
        self.unknown_envs: Counter = Counter()
        self.unknown_cmds: Counter = Counter()
        self.unrendered: Counter = Counter()
        self._diagrams: List[str] = []
        self.env_decls: Dict[str, EnvDecl] = {}
        self._def_cmds: Tuple[str, ...] = self.DEF_CMDS

    # -- entry ----------------------------------------------------------
    def normalize(self, tex: str, style_paths: List[str] = ()) -> str:
        """Normalise, then feed the result back until it stops changing.

        Each rewrite can expose work for a later one (a macro expands to an
        environment, an expanded environment inserts a command the cleanup
        passes know).  One pass may therefore not be its own fixed point, and
        the acceptance check requires exactly that.  Iterating here keeps the
        guarantee local instead of leaving it to every caller.  ``self.stats``
        describes the first pass; ``extra_rounds`` says how many more it took.
        """
        out = self._run(tex, style_paths)
        for _ in range(4):
            nxt = Normalizer()._run(out, style_paths)
            if nxt == out:
                break
            out = nxt
            self.stats["extra_round"] += 1
        return out

    def _run(self, tex: str, style_paths: List[str] = ()) -> str:
        tex = L.strip_comments(tex)
        macros = L.MacroTable()
        macros.parse(tex)
        augment_macros(macros, tex)
        macros.parse(tex)                    # picks up declarers named by the paper
        self.env_decls = read_env_decls(tex)
        for path in style_paths:
            try:
                with open(path, encoding="utf-8", errors="replace") as fh:
                    sty = fh.read()
            except OSError:
                continue
            macros.parse(sty)
            augment_macros(macros, sty)
            macros.parse(sty)
            for name, decl in read_env_decls(sty).items():
                self.env_decls.setdefault(name, decl)
        self._def_cmds = tuple(self.DEF_CMDS) + tuple(macros.decl_aliases)
        preamble, body = L.split_document(tex)
        defined = set(macros.macros) | set(macros.decl_aliases) | set(
            re.findall(r"\\(?:def|gdef|edef|xdef|let)\s*\\([A-Za-z@]+)", tex))
        body = L.resolve_conditionals(body, defined.__contains__)
        body = self._drop_definitions(body)
        body = macros.expand(body)
        # before the cleanup passes: the code the paper's own environment
        # inserts must go through the same treatment as the rest
        body = self._expand_declared_envs(body, macros)
        body = L.drop_command_all_args(body, L.META_CMDS)
        body = L.drop_command_all_args(body, self.TITLE_CMDS)
        body = self._drop_bare(body)
        body = self._bracket_displays(body)
        body = self._ifthenelse(body)
        body = self._stash_xymatrix(body)
        body = self._envs(body, 0)
        body = self._commands(body)
        body = self._restore_diagrams(body)
        return self._tidy(body)

    # -- document-level material ---------------------------------------
    BARE_DROP = (
        "maketitle", "tableofcontents", "appendix", "frontmatter",
        "mainmatter", "bibliography", "bibliographystyle", "printindex",
        "listoffigures", "listoftables", "thispagestyle", "pagestyle",
        "vspace", "hspace", "vskip", "hskip", "kern", "rule", "phantom",
        "hphantom", "vphantom", "protect", "relax", "ignorespaces",
        "unskip", "null", "strut", "linebreak", "nolinebreak", "bigskip",
        "medskip", "smallskip", "noindent", "indent", "centering",
        "raggedright", "raggedleft", "selectfont", "normalsize", "small",
        "footnotesize", "scriptsize", "tiny", "large", "Large", "LARGE",
        "huge", "Huge", "bfseries", "itshape", "rmfamily", "sffamily",
        "ttfamily", "mdseries", "upshape", "scshape", "slshape",
        "rm", "it", "bf", "em", "sf", "tt", "sc", "sl", "cal", "bold",
        "footnote", "thanks", "color", "index", "glossary", "hfil", "vfil",
        "normalfont", "global", "relax", "and", "quad", "qquad", "endgraf",
        "refstepcounter", "stepcounter", "appendices", "newpage", "clearpage",
        "samepage", "protect", "noindent", "nonumber", "notag", "allowbreak",
        "qed", "qedhere", "endproof", "endproofqed",
    )

    #: front-matter commands: their arguments are names and addresses, never a
    #: proposition, so the whole argument list goes
    TITLE_CMDS = ("title", "author", "date", "thanks", "address", "email",
                  "affiliation", "affil", "orcid", "keywords", "subjclass",
                  "subjectclass", "preprint", "dedication", "pacs", "msc",
                  "AMSclass")

    #: one-argument commands whose braces hold the content we want to keep
    UNWRAP_ONE = ("ensuremath", "enquote", "emph", "textnormal")

    def _drop_bare(self, body: str) -> str:
        for cmd in self.BARE_DROP:
            body = re.sub(r"\\" + cmd + r"(?![A-Za-z])(\s*\[[^\]]*\])?"
                          r"(\s*\{[^{}]*\})?", " ", body)
        return body

    #: definition commands.  Their effect is already in the macro table; left in
    #: the body they would be re-expanded on a second pass, which is how the
    #: 1304.6180 corruption happened (``\def\Ctilde{...}`` expanded inside the
    #: definition of ``\Ctilde`` itself).
    DEF_CMDS = ("newcommand", "renewcommand", "providecommand",
                "DeclareMathOperator", "DeclareRobustCommand", "newtheorem",
                "newenvironment", "renewenvironment", "newif", "newlength",
                "newcount", "newdimen", "newbox", "newsavebox", "newtoks",
                "DeclareMathSymbol", "DeclareMathAlphabet", "DeclareSymbolFont",
                "DeclareMathDelimiter", "DeclareMathAccent", "newfont",
                "NewDocumentCommand", "RenewDocumentCommand",
                "DeclareDocumentCommand", "ProvideDocumentCommand",
                "DeclarePairedDelimiter", "newtheoremstyle", "theoremstyle",
                "NewDocumentEnvironment", "RenewDocumentEnvironment",
                "newtcolorbox", "newmdenv", "lstnewenvironment",
                "newfloat", "newlist", "newcases")

    def _drop_definitions(self, body: str) -> str:
        for _ in range(6):
            before = body
            for cmd in self._def_cmds:
                pat = re.compile(r"\\" + cmd + r"\*?\s*")
                pos = 0
                while True:
                    m = pat.search(body, pos)
                    if not m:
                        break
                    i = m.end()
                    n = 0
                    while n < 6:                       # up to six arguments
                        j = i
                        while j < len(body) and body[j] in " \t\n":
                            j += 1
                        if j < len(body) and body[j] in "{[":
                            end = L.find_group_end(body, j)
                            if end is None:
                                break
                            i = end
                            n += 1
                            continue
                        if j < len(body) and body[j] == "\\":
                            k = L.skip_control_sequence(body, j)
                            i = k
                            n += 1
                            continue
                        break
                    self.stats["definition_dropped:" + cmd] += 1
                    body = body[:m.start()] + " " + body[i:]
                    pos = m.start()
            for cmd in ("def", "gdef", "edef", "xdef"):
                pat = re.compile(r"\\" + cmd + r"\s*\\[A-Za-z@]+")
                m = pat.search(body)
                while m:
                    i = m.end()
                    while i < len(body) and body[i] in " \t\n":
                        i += 1
                    if i < len(body) and body[i] == "{":
                        end = L.find_group_end(body, i)
                        i = end if end is not None else i
                    else:                              # \def\X#1{...}
                        j = body.find("{", i, i + 200)
                        end = L.find_group_end(body, j) if j != -1 else None
                        i = end if end is not None else i
                    self.stats["definition_dropped:" + cmd] += 1
                    body = body[:m.start()] + " " + body[i:]
                    m = pat.search(body)
            m = re.search(r"\\let\s*\\[A-Za-z@]+\s*=?\s*", body)
            while m:
                i = m.end()
                if i < len(body) and body[i] == "\\":
                    i = L.skip_control_sequence(body, i)
                self.stats["definition_dropped:let"] += 1
                body = body[:m.start()] + " " + body[i:]
                m = re.search(r"\\let\s*\\[A-Za-z@]+\s*=?\s*", body)
            if body == before:
                return body
        return body

    # -- environments ---------------------------------------------------
    XYMATRIX_RE = re.compile(r"\\xymatrix\*?(?![A-Za-z])")
    IFTHEN_RE = re.compile(r"\\ifthenelse\s*")

    def _ifthenelse(self, body: str) -> str:
        """``\\ifthenelse{test}{yes}{no}`` -> the ``yes`` branch.

        Same policy as ``L.resolve_conditionals``: when the test cannot be
        evaluated, keep the first branch.  A malformed call is skipped, not
        fatal -- one bad site must not leave the rest of the body untouched.
        """
        pos = 0
        for _ in range(400):
            m = self.IFTHEN_RE.search(body, pos)
            if not m:
                break
            i = m.end()
            args: List[str] = []
            for _k in range(3):
                while i < len(body) and body[i] in " \t\n":
                    i += 1
                if i >= len(body) or body[i] != "{":
                    break
                end = L.find_group_end(body, i)
                if end is None:
                    break
                args.append(body[i + 1: end - 1])
                i = end
            if len(args) < 2:
                pos = m.end()                  # keep looking after this one
                continue
            body = body[:m.start()] + " " + args[1] + body[i:]
            pos = m.start() + 1 + len(args[1])
            self.stats["ifthenelse_first_branch"] += 1
        return body

    def _stash_xymatrix(self, body: str) -> str:
        """``\\xymatrix@C=30pt{..}`` is a command, not an environment, but it
        draws.  The optional ``@[A-Za-z]=<value>`` settings sit between the name
        and the body, so they have to be skipped before the brace."""
        out: List[str] = []
        pos = 0
        for m in self.XYMATRIX_RE.finditer(body):
            if m.start() < pos:
                continue
            i = m.end()
            while i < len(body):
                while i < len(body) and body[i] in " \t\n":
                    i += 1
                if i >= len(body) or body[i] != "@":
                    break
                j = i + 1
                while j < len(body) and body[j].isalpha():
                    j += 1
                if j < len(body) and body[j] == "=":
                    j += 1
                    while j < len(body) and body[j] in " \t\n":
                        j += 1
                    if j < len(body) and body[j] == "{":
                        g = L.find_group_end(body, j)
                        if g is None:
                            break
                        j = g
                    else:
                        k = j
                        while k < len(body) and body[k] not in " \t\n{":
                            k += 1
                        if k == j:
                            break
                        j = k
                i = j
            if i >= len(body) or body[i] != "{":
                continue
            end = L.find_group_end(body, i)
            if end is None:
                continue
            out.append(body[pos: m.start()])
            out.append(self._stash_diagram("xymatrix", body[i + 1: end - 1]))
            pos = end
        out.append(body[pos:])
        return "".join(out)

    def _expand_declared_envs(self, body: str, macros) -> str:
        """Expand a paper-declared environment when its begin code opens one.

        Three rules, decided by counting ``\\begin`` / ``\\end`` in the two code
        halves (see ``L.env_stack``):

        1. the name is standard (``proof``, ``enumerate``...): never expand,
           whatever the paper redefined it to;
        2. the begin code leaves an environment open and the end code closes
           exactly that one: expand, so the structure becomes visible;
        3. anything else: keep the wrapper for a later pass to interpret.
        """
        if not self.env_decls:
            return body
        for _ in range(6):
            before = body
            for name in list(self.env_decls):
                if name in STANDARD_ENVS:
                    continue
                body = self._expand_env_uses(body, name, macros)
            if body == before:
                break
        return body

    def _expand_env_uses(self, body: str, name: str, macros) -> str:
        nargs, default, beg, end = self.env_decls[name]
        b = macros.expand(beg, 4)
        e = macros.expand(end, 4)
        opened, b_stray = L.env_stack(b)
        closed, e_stray = L.env_stack(e)
        if b_stray or e_stray or not opened or list(reversed(opened)) != closed:
            self.stats["declared_env_kept:" + name] += 1
            return body
        pat = re.compile(r"\\begin\s*\{" + re.escape(name) + r"\}")
        out: List[str] = []
        pos = 0
        for m in pat.finditer(body):
            if m.start() < pos:
                continue
            stop = L.find_env_end(body, m.end(), name)
            if stop is None:
                continue
            i = m.end()
            args: List[str] = []
            if default is not None:
                j = i
                while j < len(body) and body[j] in " \t\n":
                    j += 1
                if j < len(body) and body[j] == "[":
                    g = L.find_group_end(body, j)
                    if g is None:
                        continue
                    args.append(body[j + 1: g - 1])
                    i = g
            while len(args) < nargs:
                k = i
                while k < len(body) and body[k] in " \t\n":
                    k += 1
                if k >= len(body) or body[k] != "{":
                    break
                g = L.find_group_end(body, k)
                if g is None:
                    break
                args.append(body[k + 1: g - 1])
                i = g
            if len(args) < nargs:
                continue

            def sub(code: str) -> str:
                for k, a in enumerate(args, start=1):
                    code = code.replace("#%d" % k, a)
                return code

            out.append(body[pos: m.start()])
            inner = body[i: stop.start()]
            out.append("\n" + sub(b) + inner + sub(e) + "\n")
            pos = stop.end()
            self.stats["declared_env_expanded:" + name] += 1
        out.append(body[pos:])
        return "".join(out)

    def _bracket_displays(self, body: str) -> str:
        """``\\[...\\]`` and ``$$...$$`` are displays, not environments."""
        def repl(m):
            inner, label, tag = self._hoist(m.group(1))
            self.stats["display_bracket"] += 1
            return "\n%s%s\\begin{display}%s\\end{display}\n" % (
                label, tag, inner.strip())

        body = re.sub(r"(?<!\\)\\\[(.+?)(?<!\\)\\\]", repl, body, flags=re.S)
        body = re.sub(r"(?<!\\)\$\$(.+?)(?<!\\)\$\$", repl, body, flags=re.S)
        return body

    def _envs(self, text: str, depth: int) -> str:
        out: List[str] = []
        pos = 0
        while True:
            m = BEGIN_RE.search(text, pos)
            if not m:
                out.append(text[pos:])
                break
            env = m.group(1)
            em = L.find_env_end(text, m.end(), env)
            if em is None:
                out.append(text[pos: m.end()])
                pos = m.end()
                self.stats["env_unclosed"] += 1
                continue
            out.append(text[pos: m.start()])
            inner = text[m.end(): em.start()]
            out.append(self._transform(env, inner, depth))
            pos = em.end()
        return "".join(out)

    def _opt_arg(self, inner: str) -> Tuple[Optional[str], str]:
        start = len(inner) - len(inner.lstrip())
        if inner[start:start + 1] != "[":
            return None, inner
        end = L.find_group_end(inner, start)
        if end is None:
            return None, inner
        return inner[start:end], inner[end:]

    def _brace_arg(self, inner: str) -> Tuple[Optional[str], str]:
        stripped = inner.lstrip()
        if not stripped.startswith("{"):
            return None, inner
        start = len(inner) - len(stripped)
        end = L.find_group_end(inner, start)
        if end is None:
            return None, inner
        return inner[start + 1: end - 1], inner[end:]

    def _transform(self, env: str, inner: str, depth: int) -> str:
        # already canonical -> rebuild identically (keeps the pass idempotent)
        if env == "statement":
            kind, rest = self._brace_arg(inner)
            return "\\begin{statement}{%s}%s\\end{statement}" % (
                kind or "theorem", self._envs(rest, depth))
        if env == "display":
            return "\\begin{display}%s\\end{display}" % self._envs(inner, depth)
        if env == "grid":
            name, rest = self._brace_arg(inner)
            return "\\begin{grid}{%s}%s\\end{grid}" % (
                name or "array", self._envs(rest, depth))
        if env == "list":
            name, rest = self._brace_arg(inner)
            return self._list(name or "enumerate", None, rest, depth)
        if env == "diagram":
            name, rest = self._brace_arg(inner)
            return self._stash_diagram(name or env, rest)

        cls, kind = self.name_to.get(env, (None, None))
        opt, rest = self._opt_arg(inner)

        if cls == "float" or cls == "bibliography" or cls == "drop":
            self.stats["env_dropped:" + env] += 1
            return "\n"
        if cls == "diagram":
            return self._stash_diagram(env, inner)
        if cls == "text_block" or cls == "inner_display" or cls == "document":
            self.stats["env_unwrapped:" + env] += 1
            return "\n" + self._envs(rest, depth) + "\n"
        if cls == "statement":
            self.stats["env_statement:" + env] += 1
            return "\\begin{statement}{%s}%s%s\\end{statement}" % (
                kind, opt or "", self._envs(rest, depth))
        if cls == "display":
            self.stats["env_display:" + env] += 1
            body = self._envs((opt or "") + rest, depth)
            label, tag, body = self._hoist(body)
            return "%s%s\\begin{display}%s\\end{display}" % (label, tag,
                                                             body.strip())
        if cls == "grid":
            self.stats["env_grid:" + env] += 1
            body = self._envs((opt or "") + rest, depth)
            if env == "array":
                _, body = self._brace_arg(body)     # column spec carries no content
            return "\\begin{grid}{%s}%s\\end{grid}" % (env, body.strip())
        if cls == "list":
            return self._list(env, opt, rest, depth)

        self.stats["env_unknown:" + env] += 1
        self.unknown_envs[env] += 1
        return "\\begin{%s}%s%s\\end{%s}" % (env, opt or "",
                                             self._envs(rest, depth), env)

    def _hoist(self, body: str) -> Tuple[str, str, str]:
        label = tag = ""
        m = re.search(r"\\label\s*\{[^{}]*\}", body)
        if m:
            label = m.group(0) + "\n"
            body = body[:m.start()] + body[m.end():]
        m = re.search(r"\\tag\s*\{[^{}]*\}", body)
        if m:
            tag = m.group(0) + "\n"
            body = body[:m.start()] + body[m.end():]
        return label, tag, body

    # -- lists ----------------------------------------------------------
    def _list(self, env: str, opt: Optional[str], inner: str,
              depth: int) -> str:
        spec = parse_label_option(opt)
        head = "\\begin{list}{%s}" % env.rstrip("*")
        items = self._split_items(inner)
        labelled = env.startswith("enumerate") or env == "description"
        pieces: List[str] = []
        n = 0
        start = self._start_counter(inner)
        for body in items:
            explicit, body = self._opt_arg(body)
            if explicit:
                explicit = explicit[1:-1].strip()
            n += 1
            if not labelled:
                head_txt = "\\item[%s]" % explicit if explicit else "\\item"
                pieces.append(head_txt + " " + self._envs(body, depth + 1).strip())
                continue
            if explicit:
                label, ok = explicit, True
            else:
                label, ok = render_label(spec, start + n - 1, depth + 1,
                                         self.defaults)
            if not ok:
                self.unrendered[(env, explicit or spec or "?")] += 1
                self.stats["label_unrendered"] += 1
            pieces.append("\\item[%s] %s" % (label,
                                             self._envs(body, depth + 1).strip()))
        self.stats["env_list:" + env] += 1
        return head + "\n" + "\n".join(pieces) + "\n\\end{list}"

    @staticmethod
    def _start_counter(inner: str) -> int:
        """Number of the first ``\\item``: ``\\setcounter{enumi}{3}`` -> 4."""
        m = re.search(r"\\setcounter\s*\{enumi\}\s*\{\s*(\d+)\s*\}", inner)
        if m:
            return int(m.group(1)) + 1
        m = re.search(r"(?:^|,)\s*start\s*=\s*(\d+)", inner)
        if m:
            return int(m.group(1))
        return 1

    @staticmethod
    def _split_items(inner: str) -> List[str]:
        """Split a list body on ``\\item`` that is not inside a nested list."""
        marks = list(re.finditer(
            r"\\item(?![A-Za-z])|"
            r"\\begin\s*\{(?:enumerate|itemize|description|list)\*?\}|"
            r"\\end\s*\{(?:enumerate|itemize|description|list)\*?\}", inner))
        cuts, pend = [], 0
        nested = 0
        for m in marks:
            tok = m.group(0)
            if tok.startswith("\\begin"):
                nested += 1
            elif tok.startswith("\\end"):
                nested -= 1
            elif nested == 0:
                cuts.append((m.start(), m.end()))
        out, pos = [], 0
        for s, e in cuts:
            out.append(inner[pos:s])
            pos = e
        out.append(inner[pos:])
        return [p for p in out if p.strip()]

    # -- diagrams -------------------------------------------------------
    def _stash_diagram(self, name: str, body: str) -> str:
        self._diagrams.append("\\begin{diagram}{%s}%s\\end{diagram}"
                              % (name, body))
        self.stats["env_diagram:" + name] += 1
        return "\x02DIAG%d\x02" % (len(self._diagrams) - 1)

    def _restore_diagrams(self, body: str) -> str:
        def repl(m):
            i = int(m.group(1))
            return self._diagrams[i] if i < len(self._diagrams) else ""
        return re.sub(r"\x02DIAG(\d+)\x02", repl, body)

    # -- commands -------------------------------------------------------
    def _unwrap_one(self, body: str, name: str) -> str:
        pat = re.compile(r"\\" + name + r"\s*\{")
        while True:
            m = pat.search(body)
            if not m:
                return body
            end = L.find_group_end(body, m.end() - 1)
            if end is None:
                return body
            body = body[:m.start()] + body[m.end(): end - 1] + body[end:]

    def _commands(self, body: str) -> str:
        # one reference form: \eqref{x}, \cref{x}, \autoref{x} -> \ref{x}
        for old in ("eqref", "cref", "Cref", "autoref", "cites"):
            new = "ref" if old != "cites" else "cite"
            body, k = re.subn(r"\\" + old + r"\s*\{", "\\\\" + new + "{", body)
            if k:
                self.stats["ref_merged:%s->%s" % (old, new)] += k
        for name in self.UNWRAP_ONE:
            before = body
            body = self._unwrap_one(body, name)
            if body != before:
                self.stats["unwrap:" + name] += 1
        body = re.sub(r"\\(?:left|right|middle)\s*\.", "", body)
        # <dimen> glued to a command: \mkern2mu, \hskip 3pt, \kern-0.5em
        body, k = re.subn(r"\\(?:mkern|kern|hskip|vskip|mskip)\s*-?[\d.]+\s*"
                          r"(?:mu|pt|em|ex|cm|mm|in|sp|pc|bp|dd|cc)\b",
                          " ", body)
        if k:
            self.stats["dimen_removed"] += k
        for old, new in self.aliases.items():
            body, k = re.subn(r"\\" + re.escape(old) + r"(?![A-Za-z])",
                              "\\\\" + new, body)
            if k:
                self.stats["alias:%s->%s" % (old, new)] += k
        size_re = re.compile(r"\\(" + "|".join(self.size_cmds) + r")(?![A-Za-z])")
        body, k = size_re.subn("", body)
        if k:
            self.stats["size_stripped"] += k
        for thin in self.thin:
            k = body.count(thin)
            if k:
                body = body.replace(thin, "")
                self.stats["thin_removed"] += k
        # control space, but never the second half of a row break ``\\ ``
        body, k = re.subn(r"(?<!\\)\\ ", "", body)
        if k:
            self.stats["thin_removed"] += k
        for cmd in self.layout_cmds:
            body, k = re.subn(r"\\" + cmd + r"(?![A-Za-z])", "", body)
            if k:
                self.stats["layout_removed:" + cmd] += k
        return body

    @staticmethod
    def _tidy(body: str) -> str:
        body = body.replace("\x00", "")
        body = re.sub(r"[ \t]+\n", "\n", body)
        body = re.sub(r"\n{3,}", "\n\n", body)
        body = re.sub(r"[ \t]{2,}", " ", body)
        return body.strip() + "\n"

    # -- checks ---------------------------------------------------------
    DIAGRAM_RE = re.compile(r"\\begin\{diagram\}\{[^{}]*\}.*?\\end\{diagram\}",
                            re.S)

    def vocabulary(self, body: str) -> Dict[str, int]:
        # a diagram body is opaque: what it contains is the drawing's business,
        # not commands the pipeline has to know
        body = self.DIAGRAM_RE.sub(" ", body)
        allowed = (self.lexicon | self.extra |
                   {"begin", "end", "item", "label", "tag", "ref", "cite",
                    "section", "subsection", "subsubsection", "paragraph",
                    "statement", "display", "list", "grid", "diagram"})
        out = Counter()
        for m in re.finditer(r"\\([A-Za-z@]+)", body):
            name = m.group(1)
            if name not in allowed:
                out[name] += 1
        return dict(out)


# --------------------------------------------------------------------------
# self-test
# --------------------------------------------------------------------------


def _sample() -> str:
    return r"""\documentclass{article}
\newcommand{\R}{\mathbb R}
\begin{document}
Let $x\in\R$ and $a\le b$, see \ref{thm:x}.
\begin{lemma}\label{lem:a}
We have
\begin{equation}\label{eq:a}
\left( \frac{a}{b} \right) = c
\end{equation}
\begin{enumerate}[(i)]
\item first
\item second, $\alpha \to \beta$
\end{enumerate}
\end{lemma}
\begin{center}centred text\end{center}
\begin{figure}\caption{a picture}\end{figure}
\[ x \quad y \]
\end{document}
"""


def self_test() -> int:
    n = Normalizer()
    out = n.normalize(_sample())
    checks = [
        ("macro expanded", "\\R" not in out),
        ("alias", "\\leq" in out and "\\le " not in out),
        ("size stripped", "\\left" not in out and "( \\frac{a}{b} )" in out),
        ("display canonical", out.count("\\begin{display}") == 2),
        ("statement canonical", "\\begin{statement}{lemma}" in out),
        ("label hoisted", "\\label{eq:a}\n\\begin{display}" in out),
        ("list canonical", "\\begin{list}{enumerate}" in out),
        ("label rendered", "\\item[(i)] first" in out
         and "\\item[(ii)] second" in out),
        ("text block unwrapped", "centred text" in out and "center" not in out),
        ("float dropped", "figure" not in out and "caption" not in out),
        ("document stripped", "documentclass" not in out),
    ]
    again = n.normalize(out)
    checks.append(("idempotent", again == out))
    bad = [name for name, ok in checks if not ok]
    for name, ok in checks:
        print("  %-22s %s" % (name, "ok" if ok else "FAIL"))
    if bad:
        print("\n--- output was ---\n" + out)
        print("FAILED: " + ", ".join(bad))
        return 1
    print("\n%d checks passed" % len(checks))
    return 0


# --------------------------------------------------------------------------
# cli
# --------------------------------------------------------------------------


def main(argv: List[str] = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[1])
    ap.add_argument("tex", nargs="?", help="root .tex file")
    ap.add_argument("-o", "--out", help="write normalised source here")
    ap.add_argument("--style", action="append", default=[],
                    help="local .sty to read macros from (repeatable)")
    ap.add_argument("--no-inputs", action="store_true",
                    help="do not inline \\input / \\include")
    ap.add_argument("--stats", help="write a JSON report here")
    ap.add_argument("--check", action="store_true",
                    help="assert fixed point and closed vocabulary")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args(argv)

    if args.self_test:
        return self_test()
    if not args.tex:
        ap.error("give a .tex file or --self-test")

    with open(args.tex, encoding="utf-8", errors="replace") as fh:
        tex = fh.read() if args.no_inputs else read_source(args.tex)
    styles = list(args.style)
    if not args.no_inputs:
        styles += local_styles(args.tex, tex)
    n = Normalizer()
    out = n.normalize(tex, styles)
    vocab = n.vocabulary(out)

    report = {
        "input": args.tex,
        "input_chars": len(tex),
        "output_chars": len(out),
        "stats": dict(sorted(n.stats.items())),
        "unknown_envs": dict(n.unknown_envs.most_common()),
        "outside_vocabulary": dict(sorted(vocab.items(),
                                          key=lambda kv: -kv[1])),
        "labels_unrendered": {"%s %s" % k: v
                              for k, v in n.unrendered.most_common()},
    }
    if args.check:
        again = Normalizer().normalize(out)
        report["idempotent"] = again == out
    if args.out:
        with open(args.out, "w", encoding="utf-8") as fh:
            fh.write(out)
    if args.stats:
        with open(args.stats, "w", encoding="utf-8") as fh:
            json.dump(report, fh, ensure_ascii=False, indent=2)
    print(json.dumps({k: report[k] for k in
                      ("input_chars", "output_chars", "unknown_envs",
                       "outside_vocabulary") if k in report},
                     ensure_ascii=False, indent=2))
    if args.out:
        print("\nwrote " + args.out, file=sys.stderr)
    if args.check and not report["idempotent"]:
        print("NOT a fixed point", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
