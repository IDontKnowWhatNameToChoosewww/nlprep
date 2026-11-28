"""Arm B: recover the pairing between a Lean file that carries no provenance and
our selection output, for one paper.

Clues used, in order:
  1. a printed number in the declaration's comment  ->  .aux \newlabel  ->  \label
  2. that \label is a unit id, or the base of /itemN units
"""
import json, os, re, sys

PID = "0708.2512"
LEAN = "/home/roger/gted/nlprep/out/pairing/lean/AutoLeanOutput.lean"
AUXDIR = "/tmp/aux_%s" % PID
RUN = "/tmp/sel100/%s" % PID

aux = [n for n in os.listdir(AUXDIR) if n.endswith(".aux")][0]
aux_txt = open(os.path.join(AUXDIR, aux), encoding="utf-8", errors="replace").read()
num2label = {}
for m in re.finditer(r"\\newlabel\{([^}]*)\}\{\{([^}]*)\}", aux_txt):
    num2label.setdefault(m.group(2), []).append(m.group(1))

S, props = {}, {}
for l in open(os.path.join(RUN, "sentences.jsonl"), encoding="utf-8"):
    s = json.loads(l)
    S.setdefault(s["unit"], []).append(s)
for l in open(os.path.join(RUN, "selection.jsonl"), encoding="utf-8"):
    p = json.loads(l)
    props[p["id"]] = p

src = open(LEAN, encoding="utf-8").read()
# 注释必须紧贴声明（中间只允许空白），否则辅助引理会沿用上一条命题的编号——
# 那是最危险的一种错配：它会给一条没有出处的声明安上别人的编号。
COMMENT = re.compile(r"/-\s*(Theorem|Proposition|Definition|Lemma|Corollary|Remark)"
                     r"\s+([A-Za-z0-9.]+)\s*-/")
decls = []
for m in re.finditer(r"^(?:theorem|lemma|def|abbrev|instance)\s+([A-Za-z0-9_']+)", src, re.M):
    head = src[:m.start()]
    tail = head[-400:]
    cmt = None
    for c in COMMENT.finditer(tail):
        between = tail[c.end():]
        if between.strip() == "":           # 紧贴：其后只有空白
            cmt = (c.group(1).lower(), c.group(2))
    decls.append({"name": m.group(1), "comment": cmt})

# 声明种类 -> 允许的标签前缀（一个编号常同时属于命题和公式）
KIND_PREFIX = {"theorem": ("thm",), "proposition": ("pr", "prop"),
               "definition": ("df", "dfn", "def"), "lemma": ("lem", "lm"),
               "corollary": ("cor",), "remark": ("rem", "rmk", "rm")}

print("Lean 里的声明 %d 个" % len(decls))
rows = []
for d in decls:
    num = d["comment"][1] if d["comment"] else None
    labels = num2label.get(num, []) if num else []
    # 一个印出来的编号常同时是命题和公式：按声明种类挑前缀
    allowed = KIND_PREFIX.get(d["comment"][0], ()) if d["comment"] else ()
    prefer = [l for l in labels if re.split(r"[.:]", l)[0].lower() in allowed]
    order = prefer + [l for l in labels if l not in prefer]
    unit, how, ambiguous = None, None, len(order) > 1
    for lab in order:
        if lab in props:
            unit, how = lab, "label" + ("+kind" if lab in prefer else "")
            break
        base = [u for u in props if u.startswith(lab + "/item")]
        if base:
            unit, how = base[0].split("/item")[0], "label+item"
            break
    if unit is None and labels:
        how = "label 有、选句里没有"
    if unit is None and not labels:
        how = "注释里没有编号" if num is None else "编号在 .aux 里找不到"
    rows.append(dict(name=d["name"], comment=d["comment"], printed=num,
                     labels=labels, unit=unit, how=how, ambiguous=ambiguous))
    print("  %-14s 注释=%-22s 编号=%-6s 标签=%-22s 配到=%-12s %s"
          % (d["name"], d["comment"], num, ",".join(labels)[:22] or "-",
             unit or "-", how))

paired = [r for r in rows if r["unit"]]
print("\n配对成功 %d / %d" % (len(paired), len(rows)))
out = {"paper": PID, "lean": os.path.basename(LEAN), "declarations": rows,
       "paired": len(paired), "total": len(rows)}
json.dump(out, open("/home/roger/gted/nlprep/out/pairing/pairing.json", "w"),
          ensure_ascii=False, indent=1)
print("-> nlprep/out/pairing/pairing.json")
