import json, re, collections, sys, random
sys.path.insert(0, "/tmp")
from survey_keep import purpose
random.seed(3)
D = json.load(open("/tmp/survey_keep_raw.json", encoding="utf-8"))
KEEP = {"assertion", "definition", "setup", "notation", "open"}
M = r"(?:math\d+)"            # a formula placeholder (lower-cased text)
NP = r"(?:(?:a|an|the|some|any|every|each|all|two|no)\s+)?(?:[\w\-']+\s+){0,6}?"   # loose noun phrase
PATTERNS = [
# ---- H: hypotheses / introducing objects
("H1", "Let X be (a/an) N.", "变量引入：X 属于类型 N", r"^let\s+%s(\s*(,|and)\s*%s)*\s+be\s+(a|an|the|any)?\b" % (M, M)),
("H2", "Let X ∈ Y / Let X ⊂ Y / Let X ≥ c.", "变量引入：范围写在公式里", r"^let\s+%s\s*(\.|,|and\b|be fixed)" % M),
("H3", "Let N X be …  (Let a group G …)", "名词在前、公式作同位语", r"^let\s+(a|an|the)\s+[\w\-\s]{1,40}?\s+%s\b" % M),
("H4", "Suppose (that) …  / Assume (that) …", "假设", r"^(suppose|assume)\b"),
("H5", "Fix X.  / Fix a/an N X.", "固定一个对象", r"^(we\s+)?fix\b"),
("H6", "Given X, …", "带参数的前提", r"^given\b"),
("H7", "Under the assumptions of [ref] / In the setting of [ref] / With notation as above", "引用前文设定", r"^(under|in the (setting|situation|notation)|with (the )?(notation|assumptions)|as in|keep the notation|retain the notation)\b"),
("H8", "… and let X be …  (second Let in a sentence)", "同句内连续引入", r"\band let\s+%s" % M),
("H9", "…, and set/put X := …", "在假设里顺带定义", r"\b(and|,)\s+(set|put|write)\s+%s" % M),
# ---- C: conclusions
("C1", "Then P.", "结论", r"^then\b"),
("C2", "If P, then Q.", "条件句", r"^if\b.*\bthen\b"),
("C3", "If P, Q.  (no then)", "条件句（省略 then）", r"^if\b(?!.*\bthen\b)"),
("C4", "Q if P.  / Q whenever P.", "条件后置", r"\b(if|whenever|provided that|as long as)\b(?!.*\bthen\b)" ),
("C5", "X is N / X is ADJ.", "系表断言", r"^(the|a|an|every|each|any)?\s*(?:[\w\-]+\s+){0,6}?%s\s+(is|are)\b" % M),
("C6", "X has/admits/satisfies P.", "动词断言", r"%s\s+(has|have|admits?|satisf(y|ies)|contains?|induces?|extends?|factors|acts|preserves?|commutes)\b" % M),
("C7", "We have X.  / One has X.", "公式断言", r"^(then\s*,?\s*)?(we|one) (have|has|get|obtain)\s+%s" % M),
("C8", "X.  (bare formula sentence)", "整句就是公式", r"^%s\s*[.:]?$" % M),
("C9", "In particular, …  / Moreover, … / Furthermore, …", "附加结论", r"^(in particular|moreover|furthermore|additionally|also)\b"),
("C10", "Consequently / Hence / Therefore / Thus …", "推论连接", r"^(consequently|hence|therefore|thus|so)\b"),
("C11", "P implies Q.", "蕴含", r"\bimplies\b"),
# ---- Q: quantifiers
("Q1", "For every/each/all/any X, P.", "全称量词（句首）", r"^for\s+(every|each|all|any)\b"),
("Q2", "… for every/each/all/any X.", "全称量词（句尾或句中）", r"\S.*\bfor\s+(every|each|all|any)\b"),
("Q3", "For X ∈ Y / For X ≥ c, P.", "公式给出范围", r"^for\s+%s\s*," % M),
("Q4", "There exists/is (a/an) X such that P.", "存在", r"\bthere\s+(exists?|is|are)\b.*\bsuch that\b"),
("Q5", "There exists/is (a/an) X …  (no such that)", "存在（无 such that）", r"\bthere\s+(exists?|is|are)\b(?!.*\bsuch that\b)"),
("Q6", "… a unique X …  / … exactly one …", "唯一性", r"\b(unique(ly)?|exactly one|a unique)\b"),
("Q7", "For sufficiently large/small X, …", "渐近 / 充分大", r"\b(sufficiently (large|small)|large enough|small enough)\b"),
("Q8", "There is a constant C (depending on …) such that …", "常数估计", r"\bthere (is|exists) (a|an|some)?\s*(positive |absolute |universal )?constants?\b"),
("Q9", "at most / at least / finitely many / infinitely many", "计数量词", r"\b(at most|at least|finitely many|infinitely many|only finitely)\b"),
("Q10", "for some X", "存在量词（后置）", r"\bfor some\b"),
("Q11", "No X …  / There is no X …", "否定存在", r"^(no\b|there (is|are|exists) no\b)"),
# ---- E: equivalence / structure
("E1", "The following are equivalent: (i) … (ii) …", "等价条件清单", r"\bthe following (are|is) equivalent\b"),
("E2", "The following hold / conditions …: (a) … (b) …", "并列结论清单", r"\bthe following (hold|holds|statements hold|conditions|properties|are true|assertions)\b"),
("E3", "P if and only if Q.  / P iff Q.", "充要条件", r"\b(if and only if|iff)\b"),
("E4", "P is equivalent to Q.", "等价（动词）", r"\bis equivalent to\b"),
("E5", "(i) …  (a) …  1. …   (item)", "条目", r"^\(?([ivx]+|[a-h]|\d+)[\).]\s"),
("E6", "…, where X is …", "后置定义", r",\s*where\b"),
("E7", "…, respectively.", "分别对应", r"\brespectively\b"),
("E8", "… with equality if and only if …", "等号成立条件", r"\bwith equality\b"),
("E9", "Moreover/In addition, if …, then …", "加强结论", r"^(moreover|furthermore|in addition)\s*,?\s*if\b"),
# ---- D: definitions
("D1", "We say (that) X is ADJ if P.", "定义形容词", r"\bwe say( that)?\b.*\b(if|when|provided)\b"),
("D2", "X is called (a/an) N if P.  / X is said to be ADJ if P.", "被动式定义", r"\b(is|are) (called|said to be|termed)\b"),
("D3", "We call X (a/an) N (if P).", "主动式定义", r"\bwe call\b"),
("D4", "A/An N is (a/an) M such that/with P.", "属加种差", r"^(a|an)\s+(?:[\w\-]+\s+){1,6}?(is|are)\s+(a|an)\b"),
("D5", "Define X := … / Let X := … / We define X to be …", "公式定义", r"^(we\s+)?(define|let|set|put)\b.*(:=|\bto be\b|\bas\b)"),
("D6", "X is defined as / to be …", "被动定义", r"\b(is|are) defined (as|to be|by)\b"),
("D7", "The N of X is …  (The degree of f is …)", "属性定义", r"^the\s+[\w\-]+\s+of\s+%s\s+is\b" % M),
("D8", "… if it satisfies the following …:", "条件列表式定义", r"\b(satisf(y|ies)|is|are) (the following|one of the following)\b"),
# ---- N: notation / convention
("N1", "We denote by X the N.  / Denote by X …", "记号（by 在前）", r"^(we\s+)?denote\s+by\b"),
("N2", "We denote N by X.  / We write X for N.", "记号（对象在前）", r"\b(denote|denotes|write)\b.*\b(by|for)\s+%s" % M),
("N3", "Let X denote N.", "Let … denote", r"^let\s+%s\s+denote\b" % M),
("N4", "X stands for / denotes N.", "说明式记号", r"%s\s+(denotes|stands for|will denote|is the notation)" % M),
("N5", "Throughout (this paper/section), …", "全局约定", r"^throughout\b"),
("N6", "Henceforth / From now on, …", "向后生效的约定", r"^(henceforth|from now on|hereafter)\b"),
("N7", "Unless otherwise stated/specified, …", "默认约定", r"\bunless (otherwise )?(stated|specified|indicated|mentioned)\b"),
("N8", "For simplicity / For brevity, we write …", "简记", r"^for (simplicity|brevity|convenience|ease of notation)\b"),
("N9", "By N we mean M.", "释义", r"\bby\b.*\bwe mean\b"),
# ---- R: references and attribution
("R1", "By [ref], …  / By Theorem [ref], …", "依据前文结果", r"^(by|from|using|applying)\s+(\w+\s+)?ref\d+"),
("R2", "… (see [cite]) / due to [cite]", "引述出处", r"\b(see|cf\.?|due to|following)\b.*ref\d+"),
("R3", "As in [ref], … / Similarly to [ref], …", "比照前文", r"^(as in|similarly to|analogously to|as before)\b"),
# ---- O: open statements
("O1", "Is it true that …?  / Does … ?", "问句", r"\?\s*$"),
("O2", "We conjecture that …", "猜想表述", r"\b(we conjecture|it is conjectured|conjecturally)\b"),
]
comp = [(c, n, k, re.compile(p)) for c, n, k, p in PATTERNS]
def ctx_kind(t):
    if re.match(r"(let|denote|write|we (write|denote|let)|define|we define|fix|we fix)\b", t): return True
    if re.search(r"\b(we say|we call|is called|are called|is said to be|is defined (as|to be))\b", t): return True
    if re.match(r"(throughout|henceforth|from now on|unless otherwise|hereafter)\b", t): return True
    return False
hits = collections.defaultdict(lambda: {"kept": 0, "ctx": 0, "papers": set(), "ex": []})
n_kept = n_ctx = 0
for pid, v in D.items():
    for s in v["sentences"]:
        pu = purpose(s["env"])
        if s["env"] == "taller": pu = "assertion"
        t = s["text"].lower().strip()
        if pu in KEEP: zone = "kept"; n_kept += 1
        elif pu == "prose" and ctx_kind(t): zone = "ctx"; n_ctx += 1
        else: continue
        for c, n, k, rx in comp:
            if rx.search(t):
                h = hits[c]; h[zone] += 1; h["papers"].add(pid)
                if len(s["shown"]) < 200 and not re.search(r"\\th\b|<TXT", s["shown"]):
                    h["ex"].append((pid, s["env"], s["shown"]))
out = []
for c, n, k, p in PATTERNS:
    h = hits[c]
    ex = h["ex"]; random.shuffle(ex)
    seen = set(); pick = []
    for e in ex:
        if e[0] in seen: continue
        seen.add(e[0]); pick.append(e)
        if len(pick) == 3: break
    out.append({"code": c, "name": n, "gloss": k, "kept": h["kept"], "ctx": h["ctx"], "papers": len(h["papers"]), "examples": pick})
json.dump({"n_kept": n_kept, "n_ctx": n_ctx, "patterns": out}, open("/tmp/pat_mine.json", "w"), ensure_ascii=False, indent=1)
print("kept sentences %d | context sentences %d" % (n_kept, n_ctx))
for o in out:
    print("%-4s %6d %6d %4d  %-52s" % (o["code"], o["kept"], o["ctx"], o["papers"], o["name"][:52]))
