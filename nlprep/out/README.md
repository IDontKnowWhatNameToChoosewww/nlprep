> 这四篇是 **2026-11-17 的快照**，用来对照当时的数字；当前管线的实测报告在
> `ledger-baseline.md`、`split-audit-baseline.md`、`corpus-audit/report.md`。

# 已处理的四篇论文

每篇论文一个文件夹，里面的文件可以整个删掉、用下面的命令重建。数字取自当前产物。

| 文件夹 | 源文件 | 句子 | 词元 | 公式（行内 / 行间 / 引用） | 待确认 | 并置构造（总 / 待判） | 公式角色（已判 / 待判） |
|:--|:--|--:|--:|:--|--:|:--|:--|
| [`Norin_Antipodal-2/`](Norin_Antipodal-2/) | `../../Norin_Antipodal-2.tex` | 206 | 3046 | 229 / 40 / 44 | 4 | 20 / 0 | 35 / 0 |
| [`arXiv-2610.02325v1/`](arXiv-2610.02325v1/) | `../../arXiv-2610.02325v1.tar.tex` | 653 | 10011 | 968 / 375 / 245 | 12 | 221 / 0 | 18 / 0 |
| [`arXiv-2412.10879v2/`](arXiv-2412.10879v2/) | `../../arXiv-2412.10879v2.tex` | 843 | 14694 | 1397 / 305 / 385 | 13 | 131 / 0 | 38 / 0 |
| [`quasimap/`](quasimap/) | `../../quasimap.tex` | 1314 | 20991 | 2411 / 266 / 310 | 8 | 173 / 0 | 93 / 0 |

四篇按难度递增：第一篇干净；第二篇有 `\textup` 算子和大量直立体名字；第三篇另有 `algtop.sty` 里的宏和定理环境；第四篇最长，用 `\ifdefined` 开关整块内容，还有 15 张 `tikzcd` 交换图。

**五类局部判断已经全部判完**：并置读法 545 个构造（含 `xy`、`Cf`、`ra` 这种"整个公式就是一串字母"的）、公式角色 184 条、文本槽短语 25 个、句子边界 1 处，没有 `open`，也没有 `pending`。

**逐句复核表不在这些文件夹里**，而是写在 `~/gted/<论文>.md`，和各自的 `.tex` 并排。

## 复现

从 `nlprep/` 下运行。每篇都用自己文件夹里的答案文件：并置读法按构造签名存（`x · y`），公式角色按公式编号存（`MATH65`），两者都不是论文唯一的，不能混用。

```bash
P=arXiv-2412.10879v2          # 换成 Norin_Antipodal-2 / arXiv-2610.02325v1 / quasimap
python3 scripts/latex2nl.py "../$P.tex" -o "out/$P/"
python3 scripts/lexicon.py "out/$P/formulas.json" --judgements "out/$P/judgements.json"
python3 scripts/roles.py "out/$P/formulas.json" "out/$P/sentences.jsonl" \
        --judgements "out/$P/judgements.json"
python3 scripts/review_tokens.py "out/$P/sentences.jsonl" -o "../$P.md"
```

源文件名不总是 `<文件夹>.tex`：`arXiv-2610.02325v1` 是 `arXiv-2610.02325v1.tar.tex`，`arXiv-2412.10879v2` 需要同目录的 `algtop.sty`。`out/arXiv-2412.10879v2/sentence_answers.json` 记着唯一一处句界判定，重建时加 `--merge-sentence-answers` 才会生效。

## 每个文件夹里有什么

| 文件 | 内容 |
|:--|:--|
| `sentences.txt` | 一句一行，按论文顺序 |
| `sentences.tok.txt` | 同一批句子，已分词，直接喂 DepCCG |
| `sentences.jsonl` | 每句的元数据与分词结果 |
| `formulas.json` | 公式表：角色、上下文、文本槽、行间公式的标点 |
| `unresolved.log` | 脚本没把握、留给人看的东西 |
| `paper_lexicon.json` | 本篇的两层词表结果（符号、算子名、并置读法） |
| `roles.json` | 公式角色的第二意见（`source` 记谁判的） |
| `judgements.json` | 本篇的并置读法答案，重跑时用 `--judgements` 传入 |
| `sentence_answers.json` | 句子边界的答案；没有待判句界时不存在 |
| `role_todo.json` / `sentence_todo.json` / `slot_todo.json` | 各自的待判清单；判完就删掉 |

`~/gted/<论文>.md` 是逐句复核表：统计 + 分词分类 + 全部句子的「原句 + 分词」，按节分组。

## 剩下的 37 条待确认不是判断问题

判一次解决不了，要补能力或者改判据：

| 类型 | 合计 | 缺什么 |
|:--|--:|:--|
| `cases` 分段 | 16 | `cases` 节点：每个分支要拆成「条件 + 取值」 |
| 大括号 / 集合构造式 | 8 | 真正的集合构造式 2 条要「变量 + 定义域 + 条件」节点；其余 6 条只是 `\left[…\right]` 分组 |
| 标点被改写 | 7 | 不是缺陷，是断句规则推翻了作者标点的留痕 |
| 句界未定 | 5 | 行间公式后接行内公式，规则按设计不判 |
| `\intertext` | 1 | 行间公式之间夹的正文没有抽出来 |
