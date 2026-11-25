# 预填 vs 复核（AI）

复核文件 `by="AI"`：下面是**一致性**，不是人工准确率。

| 项 | 值 |
|:--|:--|
| 命题 | 150 |
| 角色一致（全部句子） | 204/348 = 58.6% |
| **机械判定的精确率** | **204/213 = 95.8%** |
| 覆盖（机械判定占全部） | 213/348 = 61.2% |
| 句子保留 | 347/348 |
| 上下文保留 | 185/329 = 56.2% |
| 约定保留 | 27/27 |
| 条目保留 | 82/82 |
| 引用目标一致 | 30/30 |

## 角色改动最多的几类

| 预填 → 复核 | 句数 |
|:--|--:|
| None → conclusion | 70 |
| None → definition | 25 |
| None → premise | 17 |
| None → continuation | 15 |
| premise → definition | 5 |
| None → leadin | 5 |
| leadin → conclusion | 3 |
| None → item | 1 |
| None → other | 1 |
| None → formula | 1 |
