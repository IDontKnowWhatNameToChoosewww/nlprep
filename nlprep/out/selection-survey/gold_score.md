# 机械判定 vs 确定无疑的标准集

标准集只含结构事实（`data/selection_gold.jsonl`，由 `gold_certain.py` 生成），任何不一致都是代码错。

| 类别 | 通过 / 检查 | 比率 |
|:--|--:|--:|
| convention | 49 / 49 | 100.0% |
| convention-asked | 58 / 58 | 100.0% |
| has_where | 337 / 337 | 100.0% |
| intro | 321 / 321 | 100.0% |
| item | 1237 / 1237 | 100.0% |
| item-asked | 20 / 20 | 100.0% |
| item-dropped | 207 / 207 | 100.0% |
| kind | 75 / 75 | 100.0% |
| kind-not-selected | 521 / 521 | 100.0% |
| ref | 797 / 797 | 100.0% |
| ref-unresolved | 98 / 98 | 100.0% |
| **合计** | **3720 / 3720** | **100.0%** |
