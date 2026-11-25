# 机械判定 vs 确定无疑的标准集

标准集只含结构事实（`data/selection_gold.jsonl`，由 `gold_certain.py` 生成），任何不一致都是代码错。

| 类别 | 通过 / 检查 | 比率 |
|:--|--:|--:|
| convention | 31 / 31 | 100.0% |
| convention-asked | 76 / 76 | 100.0% |
| has_where | 293 / 293 | 100.0% |
| intro | 321 / 321 | 100.0% |
| item | 2133 / 2133 | 100.0% |
| item-asked | 28 / 28 | 100.0% |
| item-dropped | 528 / 528 | 100.0% |
| kind | 48 / 48 | 100.0% |
| kind-not-selected | 548 / 548 | 100.0% |
| ref | 684 / 684 | 100.0% |
| ref-unresolved | 81 / 81 | 100.0% |
| **合计** | **4771 / 4771** | **100.0%** |
