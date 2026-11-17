# 探针

`run_all.py` 跑全部 11 组、81 条检查。每组都能单独跑，退出码非零表示有红。

它们不是单元测试，是**验收探针**：每条都写在对应缺陷修好之前，修之前必须是红的。
一个检查抓不到东西，比没有检查更糟——所以每条都带一个“改之前确实会红”的输入。

    python3 nlprep/tests/run_all.py

| 组 | 覆盖 |
|:--|:--|
| `probe_a` | S1–S9 改动里读者报的 5 条（`\in[0,1)` 吞 `$$`、粘着的占位符、`\DeclareMathOperator`、`Im`/`Re`、REF 锚） |
| `probe_b1` | 语料不再被重下 / 重建（`download.py`、`make_index.py`、`check.py`） |
| `probe_b2` | `--reanchor` 不删无法核对的答案；`--check-answers` 是门 |
| `probe_b3` | 公式保真是门（大小写、控制符号、`allow`、重复 id、`side_conditions`） |
| `probe_b5` | 答案必须能核对才应用（无 paper、无 formula、`unsure`、重复） |
| `probe_b6` | `\tag`/`\hspace` 的参数不是数学；`\colon` 声明 |
| `probe_b8` | 论文自己的声明赢过旧答案；未知构造键可见 |
| `probe_b11` | 写文件失败不毁旧文件（`meta.json`、`works.jsonl`） |
| `probe_b12` | 11 个批次里读者报的 10 条（`--force`、失败记录、`\ldotp`、`\tag*`…） |
| `probe_tail_lex` | 未知控制符号、`\not`、`!`、区间条件计数 |
| `probe_tail_roles` | 定义句列表、重复 sid、分组键 |
