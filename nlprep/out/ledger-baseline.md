# 账本基线（22 篇）

重跑：`python3 nlprep/scripts/run_corpus.py --step 280 --limit 22 --out out/baseline-runs`、danmark 单跑、再 `python3 nlprep/scripts/ledger_baseline.py 'out/baseline-runs/*' --verify -o out/ledger-baseline.md`。

由 `scripts/ledger_baseline.py` 生成；每行是一个 kind，`papers` 是出现的篇数，`total` 是次数之和。

| kind | gate | papers | total | 最多的篇 |
|:--|:--|--:|--:|:--|
| `check:C13` | soft | 22 | 1443 | 1901.04848 185, 1512.07573 172, danmark 149 |
| `unresolved:line` | soft | 19 | 671 | 1512.07573 139, 1802.02089 99, 2111.12660 98 |
| `drop:empty_sentence` | soft | 20 | 265 | 1901.04848 38, 1512.07573 31, 1708.05648 30 |
| `display:orphan` | soft | 20 | 179 | 1512.07573 29, danmark 25, 1808.01468 21 |
| `check:C7` | soft | 3 | 57 | 1808.01468 33, 1512.07573 22, 1607.08880 2 |
| `drop:float` | soft | 6 | 43 | 2006.04872 22, 1912.05938 9, 2402.19174 7 |
| `check:C4` | soft | 9 | 25 | 1901.04848 6, 0708.2512 4, 1708.05648 4 |
| `check:C5` | soft | 4 | 16 | 1901.04848 10, 2301.01196 3, danmark 2 |
| `drop:footnote` | soft | 6 | 6 | 1802.02089 1, 1901.04848 1, 2105.02998 1 |
| `human:source_error` | soft | 3 | 3 | 1512.07573 1, 2011.07716 1, 2206.12386 1 |

## 汇总

| 项 | 值 |
|:--|--:|
| 篇数 | 22 |
| kind 数 | 10 |
| hard 合计 | 0 |
| 有 hard 的篇数 | 0 |
