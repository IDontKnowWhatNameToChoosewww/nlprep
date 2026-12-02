#!/usr/bin/env python3
"""Build the quantifier-scope judgement document (Word)."""
import json
import os

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.shared import Pt, Cm, RGBColor

SRC = r"\\wsl.localhost\Ubuntu\home\roger\gted\nlprep\out\scope-sheet\candidates.json"
OUT_DESKTOP = os.path.join(os.path.expanduser("~"), "Desktop", "量词作用域判别.docx")
OUT_REPO = r"\\wsl.localhost\Ubuntu\home\roger\gted\nlprep\out\scope-sheet\量词作用域判别.docx"

CASES = [
    dict(n=1, paper="2611.28952", sid="s271", env="proposition",
         prefix="∀ MATH838, ∀ MATH839, ∀ MATH843, ∃ MATH844",
         restrict="无（「where MATH841 denotes …」是记号说明，不是限制）",
         neg="无",
         risk="把最后那个 ∃ MATH844 提到 ∀ MATH843 之外——那样变成「存在一个 MATH844 对所有 MATH843 成立」，比原文强",
         conf="需上下文：若 MATH844 只依赖 838/839，则它在外层"),
    dict(n=2, paper="2611.28952", sid="s229", env="proposition",
         prefix="∀ MATH698, ∀ MATH699, ∃ MATH702",
         restrict="MATH699 是 tridiagonal matrix，且 with pair MATH700；MATH702 带 with MATH703",
         neg="无",
         risk="把 ∃ MATH702 当成全局存在。原文是「对每一组 (698, 699) 各自存在一组符号」",
         conf="高"),
    dict(n=3, paper="2611.28952", sid="s118", env="lemma",
         prefix="∀ MATH329, ∃! MATH330",
         restrict="MATH331 在 MATH332 之上（MATH332 是外层参数，隐含全称）",
         neg="无",
         risk="「exactly one」是 ∃!，不是 ∃；把 MATH332 漏掉外层全称",
         conf="高"),
    dict(n=4, paper="2611.29848", sid="s119", env="theorem",
         prefix="∀ (type), ∀ (vertex of MATH258), ∀ (12 个坐标)",
         restrict="type 取自 twenty types",
         neg="无",
         risk="把「all twelve coordinates」当成一个集合对象，实际是 12 个逐一的全称",
         conf="高"),
    dict(n=5, paper="2611.29848", sid="s167", env="theorem",
         prefix="∀ (type), ∀ (facet MATH388 of MATH389), ∃ (edge MATH390)",
         restrict="type 取自 ten full-dimensional types；edge 需使 Whitehead move 可行",
         neg="无",
         risk="漏掉 ∃（原文「at an edge … at which」是存在一条边）；或把 edge 放到 facet 之外",
         conf="高"),
    dict(n=6, paper="2611.29848", sid="s181", env="proposition",
         prefix="∀ (type), ∀ (facet)；第二分句 ¬∃ (facet)",
         restrict="type 取自 ten full-dimensional types",
         neg="后半「none leads to a lower-dimensional or infeasible type」是否定量化 ¬∃",
         risk="把 none 写成 ∀¬ 也对，但写成 ∃¬ 就错；「that edge」要回指 facet 所在的边",
         conf="中高"),
    dict(n=7, paper="2611.32796", sid="s311", env="theorem",
         prefix="∃ MATH715, ∀ MATH716, ∃ MATH717",
         restrict="inf-sup 关于范数 MATH714；MATH718 是 MATH717 的条件",
         neg="无",
         risk="把 ∃ MATH715 移到 ∀ MATH716 之后，变成「对每个 MATH716 各自存在 715」——常数不再统一",
         conf="高"),
    dict(n=8, paper="2611.32796", sid="s246", env="lemma",
         prefix="∀ (516, 517, 形状正则性, 多项式次数, REF152 里的常数), ∃ MATH515, ∀ MATH518, ∀ MATH519",
         restrict="MATH515「depending on」后面列的那些——它们在全称外层",
         neg="无",
         risk="把「depending on」的参数当成 ∃，或把 MATH515 提到这些参数之外（变成绝对存在）",
         conf="中高"),
    dict(n=9, paper="2611.32796", sid="s262", env="lemma",
         prefix="∃ MATH563, ∃ MATH564, ∀ MATH568",
         restrict="常数「independent of MATH565, MATH566, MATH567」——这条限制必须在树里出现",
         neg="无",
         risk="丢掉 independent of 这条限制；或把 565–567 当成 ∃",
         conf="高"),
    dict(n=10, paper="2611.32796", sid="s278", env="lemma",
         prefix="∃ MATH612, ∀ MATH616",
         restrict="MATH612「independent of MATH613, MATH614, MATH615」；「(in both cases)」说明 616 的适用范围",
         neg="无",
         risk="丢掉 independent of；把「in both cases」当成两个量词",
         conf="高"),
    dict(n=11, paper="2611.32796", sid="s218", env="lemma",
         prefix="∀ MATH432, ∀ MATH434（在内层 433 的展开里）, ∀ MATH435, ∀ MATH436",
         restrict="MATH432 须是 active mesh 上空间方向的分片多项式",
         neg="无",
         risk="把内层「for all MATH434」当成外层量词——它是对 MATH433 这个性质的展开，不是独立的全称",
         conf="需上下文：要看 MATH433 怎么定义"),
    dict(n=12, paper="2611.32796", sid="s235", env="lemma",
         prefix="∀ MATH468, ∀ MATH470",
         restrict="MATH469 随 468；MATH475 在 convention MATH476 on MATH477 之下",
         neg="无",
         risk="漏掉 convention——它不是量词，但属于必须继承的前提（依赖图里的边）",
         conf="中"),
    dict(n=13, paper="danmark", sid="s1150", env="definition",
         prefix="定义句，不产生存在断言；「Write X for some Y」= 「令 X 为任一 Y」",
         restrict="MATH2038 是光滑局部闭子簇，MATH2039 是不可约局部系统，都在 MATH2040 上",
         neg="无",
         risk="把 some 读成 ∃ 断言——那会给这条命题凭空加一条存在性结论。数学写作里这种 some 是「任取」",
         conf="中高"),
    dict(n=14, paper="danmark", sid="s409", env="definition",
         prefix="∀ MATH708（外层全称，藏在「A … is rigid if」里）, ∃ MATH711, ∃ MATH712",
         restrict="MATH708 是 MATH709 上的 MATH707-局部系统",
         neg="无",
         risk="丢掉外层 ∀（定义的主语是全称的）；或把 ∃ 提到定义之外",
         conf="高"),
    dict(n=15, paper="danmark", sid="s1143", env="definition",
         prefix="∀ MATH2024（定义的主语）, ∃ MATH2025, ∃ MATH2026, ∃ MATH2029",
         restrict="2025 光滑 Zariski-开稠密子概形；2026 光滑真族；2029 出现在 subquotient 条件里",
         neg="无",
         risk="把 ∃ 提到定义之外；漏掉最里层「for some MATH2029」",
         conf="高"),
]

ERRORS = [
    ("∀ / ∃ 互换", "Every continuous function on [0,1] is bounded.",
     "∀f, BddAbove (f '' Icc 0 1)", "∃f, BddAbove (f '' Icc 0 1)"),
    ("顺序颠倒", "For every ε>0 there is δ>0 such that …",
     "∀ε>0, ∃δ>0, …", "∃δ>0, ∀ε>0, …"),
    ("限制丢失", "for every ε > 0", "∀ ε : ℝ, ε > 0 → …",
     "∀ ε : ℝ, …（只写了类型，丢了「>0」）"),
    ("否定移位", "No compact set is open.", "¬∃s, IsCompact s ∧ IsOpen s",
     "∃s, IsCompact s ∧ ¬IsOpen s"),
    ("条件的辖域", "Every compact set is closed.",
     "∀s, IsCompact s → IsClosed s", "(∀s, IsCompact s) → IsClosed s"),
    ("隐含全称丢失", "A compact set is closed.", "∀s, IsCompact s → IsClosed s",
     "IsCompact s → IsClosed s（s 成了自由变量）"),
    ("定义句里的 some", "Write X for some smooth subscheme Y.",
     "定义：X := 任一个光滑子概形（不产生断言）",
     "∃Y, 光滑 Y ∧ X = Y（凭空多出一条存在性结论）"),
]


def set_cjk(run, name="宋体"):
    run.font.name = name
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn("w:rFonts"))
    if rfonts is None:
        rfonts = rpr.makeelement(qn("w:rFonts"), {})
        rpr.append(rfonts)
    rfonts.set(qn("w:eastAsia"), name)
    rfonts.set(qn("w:ascii"), name)
    rfonts.set(qn("w:hAnsi"), name)


def body(doc, text, size=10.5, bold=False, space_after=4):
    """One paragraph; **...** becomes a bold run, everything else plain."""
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.15
    for i, chunk in enumerate(text.split("**")):
        if not chunk:
            continue
        r = p.add_run(chunk)
        r.bold = bold or (i % 2 == 1)
        r.font.size = Pt(size)
        set_cjk(r)
    return p


def mono(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Cm(0.6)
    p.paragraph_format.space_after = Pt(4)
    r = p.add_run(text)
    r.font.size = Pt(9.5)
    r.font.name = "Consolas"
    r.font.color.rgb = RGBColor(0x33, 0x33, 0x33)
    return p


def main():
    cands = json.load(open(SRC, encoding="utf-8"))
    by_key = {(c["paper"], c["sid"]): c for c in cands}

    doc = Document()
    sec = doc.sections[0]
    sec.top_margin = Cm(2.0)
    sec.bottom_margin = Cm(2.0)
    sec.left_margin = Cm(2.2)
    sec.right_margin = Cm(2.2)

    t = doc.add_heading("量词作用域判别", level=0)
    for r in t.runs:
        set_cjk(r)
    sub = doc.add_paragraph()
    r = sub.add_run("15 例真实陈述，逐例写出量词前缀、限制、否定位置与常见误读　·　2026-12-02")
    r.font.size = Pt(9.5)
    r.font.color.rgb = RGBColor(0x60, 0x60, 0x60)
    set_cjk(r)

    doc.add_heading("一、这份文档在判什么", level=1)
    body(doc, "判的是数学陈述的**量词作用域**：一句话里有哪些量词（∀ 全称、∃ 存在、∃! 唯一存在），"
              "每个管住哪些对象、有没有范围限制、按什么顺序、否定和条件句落在谁的里面。"
              "判错的后果是断言本身变了，而形式化能否编译完全看不出来——∀ 和 ∃ 互换、量词顺序颠倒，"
              "写出来的 Lean 语句照样合法。")
    body(doc, "记法：按原文顺序写成一行前缀，每个量词后面跟它绑定的对象，限制条件写在括号里。例如")
    mono(doc, "For every ε > 0 there is δ > 0 such that for all x, |x−a| < δ → |f x − f a| < ε")
    mono(doc, "  →  ∀ ε (ε > 0),  ∃ δ (δ > 0),  ∀ x,  (|x−a| < δ → |f x − f a| < ε)")

    body(doc, "判定按六项走，缺一项就会漏掉一类错误：", bold=True)
    items = [
        "量词的种类——是 ∀、∃ 还是 ∃!（「exactly one」「unique」是 ∃!，不是 ∃）；",
        "每个量词绑定哪些对象——绑错或漏绑，对象会变成自由变量；",
        "限制条件——「ε > 0」「x ∈ S」「tridiagonal matrix」这类，丢了就等于放宽了命题；",
        "顺序——∀x∃y 与 ∃y∀x 完全不同，这是最常见、也最难自查的一类；",
        "否定的位置——「No X is P」是 ¬∃，不是 ∃¬；「not compact」若只是个形容词，留在原句里，不必提出 ¬；",
        "条件句的辖域——「Every compact set is closed」是 ∀s (IsCompact s → IsClosed s)，"
        "不是 (∀s, IsCompact s) → IsClosed s。",
    ]
    for i, s in enumerate(items, 1):
        p = doc.add_paragraph(style="List Number")
        p.paragraph_format.space_after = Pt(2)
        r = p.add_run(s)
        r.font.size = Pt(10)
        set_cjk(r)

    body(doc, "还有两条不属于量词、但同样起作用，判作用域时要一并记下："
              "一是**隐含的全称**——「A compact set is closed」没有写 every，但意思是每一个，写成定理时是参数；"
              "二是**定义句里的 some**——「Write X for some Y」是「令 X 为任一 Y」，不是存在断言。", bold=False)

    doc.add_heading("二、七类常见误读", level=1)
    tbl = doc.add_table(rows=1, cols=4)
    tbl.style = "Table Grid"
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = ["类型", "原文", "正确写法", "错误写法"]
    for i, h in enumerate(hdr):
        cell = tbl.rows[0].cells[i]
        cell.text = ""
        r = cell.paragraphs[0].add_run(h)
        r.bold = True
        r.font.size = Pt(9)
        set_cjk(r)
    for kind, src, good, bad in ERRORS:
        row = tbl.add_row().cells
        for cell, text in zip(row, (kind, src, good, bad)):
            cell.text = ""
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(1)
            r = p.add_run(text)
            r.font.size = Pt(8.5)
            set_cjk(r)
    widths = [Cm(2.4), Cm(4.6), Cm(4.6), Cm(4.6)]
    for row in tbl.rows:
        for cell, w in zip(row.cells, widths):
            cell.width = w

    doc.add_heading("三、15 例逐条判别", level=1)
    body(doc, "例句取自五篇论文的定理、引理、命题与定义（MATHn 是公式占位符，REFn 是引用占位符）。"
              "每例给出：原句、按原文顺序的量词前缀、限制条件、否定与条件的位置、最常见的误读、以及判定的把握。"
              "标「需上下文」的是凭这一句无法定死的，要看前后文或这条结论被引用时的用法。")

    for c in CASES:
        key = (c["paper"], c["sid"])
        text = by_key[key]["text"] if key in by_key else ""
        h = doc.add_heading("例 %d　%s　%s" % (c["n"], c["paper"], c["sid"]), level=2)
        for r in h.runs:
            set_cjk(r)
        p = doc.add_paragraph()
        p.paragraph_format.left_indent = Cm(0.3)
        p.paragraph_format.space_after = Pt(3)
        r = p.add_run(text)
        r.font.size = Pt(9.5)
        r.italic = True
        set_cjk(r)

        rows = [("量词前缀（按原文顺序）", c["prefix"]),
                ("限制条件", c["restrict"]),
                ("否定与条件", c["neg"]),
                ("常见误读", c["risk"]),
                ("把握", c["conf"])]
        t = doc.add_table(rows=0, cols=2)
        t.style = "Table Grid"
        for k, v in rows:
            cells = t.add_row().cells
            cells[0].text = ""
            rr = cells[0].paragraphs[0].add_run(k)
            rr.bold = True
            rr.font.size = Pt(9)
            set_cjk(rr)
            cells[0].width = Cm(3.6)
            cells[1].text = ""
            pr = cells[1].paragraphs[0]
            pr.paragraph_format.space_after = Pt(1)
            rr = pr.add_run(v)
            rr.font.size = Pt(9)
            set_cjk(rr)
            cells[1].width = Cm(12.6)
        doc.add_paragraph().paragraph_format.space_after = Pt(2)

    doc.add_heading("四、这批例子怎么用", level=1)
    body(doc, "第一，可以当人工核对的口径：拿到一条形式化，先按这六项写出原文的量词前缀，"
              "再从 Lean 陈述里机械读出它的前缀，两边逐项比。形式侧不用模型，定理参数算 ∀，"
              "∀、∃、¬ 的位置直接可见，所以分歧一定出在原文一侧或形式化本身，两种都值得人看。")
    body(doc, "第二，可以当测试集：把上面每条 Lean 语句的量词改坏——∀ 换 ∃、交换顺序、把限制删掉、"
              "把否定移进去——答案是已知的，然后看核对能不能报出来。这类测试不需要人工标注，"
              "每种改法单独出一个检出率。")
    body(doc, "第三，第 1、11、12 例的「需上下文」不是判不出来，而是要看这条结论在论文里怎么被引用；"
              "这三例适合用来检验「上下文自动选取」能不能挑到该看的那一段。")
    body(doc, "已知的局限：这 15 例是按「句子里出现两个以上量词词」机械筛出来的，不是随机样本；"
              "「把握」一列是我逐条判的，没有第二个人独立核过。要当标准答案用，先抽十例交叉核对。")

    doc.add_heading("附：来源", level=1)
    body(doc, "句子来自 leanarticle/ 里五篇论文的切分产物（sentences.jsonl），"
              "id 形如「arXiv 编号 + s + 句号」；danmark 是项目自带的示例论文。"
              "生成脚本与候选清单在 nlprep/out/scope-sheet/。", size=9)

    for path in (OUT_DESKTOP, OUT_REPO):
        try:
            doc.save(path)
            print("saved", path, os.path.getsize(path), "bytes")
        except Exception as exc:  # noqa: BLE001
            print("FAILED", path, repr(exc))


if __name__ == "__main__":
    main()
