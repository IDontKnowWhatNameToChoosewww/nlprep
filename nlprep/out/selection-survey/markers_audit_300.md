# 关键词表审计：certain 词在什么情况下不成立

每条“违反”都是产物能直接判定的反例（定义单元里的 Let、后面跟条目的 Then 等），不是模型意见。

| 词 | 类别 | certain | 匹配 | 违反 | 违反率 | 反例 |
|:--|:--|:--|--:|--:|--:|:--|
| `^let\b` | premise | certain | 10800 | 973 | 9.0% | s131 premise in a definition unit |
| `^assume\b` | premise | certain | 1208 | 27 | 2.2% | s422 premise in a definition unit |
| `^suppose\b` | premise | certain | 1708 | 58 | 3.4% | s16 premise in a definition unit |
| `^fix\b` | premise | certain | 601 | 17 | 2.8% | s423 premise in a definition unit |
| `^choose\b` | premise | certain | 181 | 5 | 2.8% | s65 premise in a definition unit |
| `^take\b` | premise | certain | 206 | 2 | 1.0% | s491 premise in a definition unit |
| `^then\b` | conclusion | certain | 7482 | 526 | 7.0% | s394 conclusion then the following (leadin shape) |
| `^hence\b` | conclusion | certain | 1814 | 31 | 1.7% | s455 conclusion in a definition unit |
| `^therefore\b` | conclusion | certain | 1399 | 21 | 1.5% | s558 conclusion then the following (leadin shape) |
| `^thus\b` | conclusion | certain | 2246 | 49 | 2.2% | s247 conclusion then the following (leadin shape) |
| `^consequently\b` | conclusion | certain | 249 | 3 | 1.2% | s199 conclusion then the following (leadin shape) |
| `^it follows\b` | conclusion | certain | 984 | 9 | 0.9% | s428 conclusion then the following (leadin shape) |
| `^we conclude\b` | conclusion | certain | 188 | 2 | 1.1% | s1057 conclusion then the following (leadin shape) |
| `^as a consequence\b` | conclusion | certain | 104 | 4 | 3.8% | s245 conclusion then the following (leadin shape) |
| `^moreover\b` | continuation | certain | 1299 | 25 | 1.9% | s321 continuation as first sentence |
| `^further\b` | continuation | certain | 147 | 1 | 0.7% | s1065 continuation as first sentence |
| `^furthermore\b` | continuation | certain | 407 | 9 | 2.2% | s1206 continuation as first sentence |
| `^in addition\b` | continuation | certain | 163 | 8 | 4.9% | s209 continuation as first sentence |
| `^in particular\b` | continuation | certain | 1341 | 46 | 3.4% | s453 continuation as first sentence |
| `^also\b` | continuation | certain | 365 | 3 | 0.8% | s1829 continuation as first sentence |
| `^more generally\b` | continuation | certain | 50 | 7 | 14.0% | s163 continuation as first sentence |
| `^similarly\b` | continuation | certain | 477 | 10 | 2.1% | s230 continuation as first sentence |
| `^then[:.]?$` | leadin | certain | 129 | 129 | 100.0% | s79 leadin without items next |
| `^then (one of )?the following\b.*:$` | leadin | certain | 92 | 92 | 100.0% | s394 leadin without items next |
| `\bwe say\b` | definition | certain | 515 | 70 | 13.6% | s465 definition word outside a definition unit |
| `\bis called\b` | definition | certain | 396 | 91 | 23.0% | s793 definition word outside a definition unit |
| `\bis said to be\b` | definition | certain | 84 | 12 | 14.3% | s86 definition word outside a definition unit |
| `^throughout\b` | convention | certain | 227 | 0 | 0.0% |  |
| `^henceforth\b` | convention | certain | 26 | 0 | 0.0% |  |
| `^from now on\b` | convention | certain | 73 | 0 | 0.0% |  |
| `^unless otherwise\b` | convention | certain | 6 | 0 | 0.0% |  |
| `^let\b` | context | certain | 4725 | 0 | 0.0% |  |
| `^we denote\b` | context | certain | 384 | 0 | 0.0% |  |
| `^we write\b` | context | certain | 151 | 0 | 0.0% |  |
| `^we define\b` | context | certain | 401 | 0 | 0.0% |  |
| `^fix\b` | context | certain | 261 | 0 | 0.0% |  |
| `\bwe say\b` | context | certain | 531 | 0 | 0.0% |  |
| `^for (any|each|all)\b` | premise | certain | 1654 | 150 | 9.1% | s424 premise in a definition unit |
| `^for every\b` | premise | certain | 317 | 10 | 3.2% | s411 premise in a definition unit |
| `^consider\b` | premise | certain | 725 | 20 | 2.8% | s60 premise in a definition unit |
| `^we have\b` | conclusion | certain | 868 | 53 | 6.1% | s677 conclusion then the following (leadin shape) |
| `^we (obtain|get)\b` | conclusion | certain | 99 | 10 | 10.1% | s637 conclusion before items (leadin shape) |
| `^by (lemma|theorem|proposition|corollary)\b` | conclusion | certain | 1410 | 18 | 1.3% | s500 conclusion then the following (leadin shape) |
| `^there (is|are|exists?)\b` | conclusion | certain | 1055 | 117 | 11.1% | s202 conclusion then the following (leadin shape) |
| `^this (shows|proves|implies|gives)\b` | conclusion | certain | 739 | 12 | 1.6% | s933 conclusion before items (leadin shape) |
| `^note that\b` | continuation | certain | 1435 | 195 | 13.6% | s366 continuation as first sentence |
| `^on the other hand\b` | continuation | certain | 523 | 1 | 0.2% | s701 continuation as first sentence |
| `^in other words\b` | continuation | certain | 174 | 1 | 0.6% | s426 continuation as first sentence |
| `^as a result\b` | continuation | certain | 47 | 1 | 2.1% | s461 continuation as first sentence |
| `^let us (denote|write)\b` | context | certain | 55 | 0 | 0.0% |  |
| `^throughout (this|the) (paper|article|note)\b` | context | certain | 71 | 0 | 0.0% |  |
| `^in this (paper|article|note)\b` | context | certain | 278 | 0 | 0.0% |  |
| `^we (put|set)\b` | context | certain | 66 | 0 | 0.0% |  |
| `^the following\b` | leadin | candidate | 193 | 189 | 97.9% | s449 leadin without items next |
| `^if\b.*\bthen\b` | conclusion | candidate | 3299 | 188 | 5.7% | s193 conclusion then the following (leadin shape) |
| `^if\b(?!.*\bthen\b)` | premise | candidate | 967 | 116 | 12.0% | s375 premise in a definition unit |
| `^by\b` | conclusion | candidate | 4850 | 116 | 2.4% | s235 conclusion in a definition unit |
| `^since\b` | conclusion | candidate | 4164 | 58 | 1.4% | s470 conclusion then the following (leadin shape) |
| `^it is\b` | continuation | candidate | 903 | 173 | 19.2% | s348 continuation as first sentence |
| `^this is\b` | conclusion | candidate | 632 | 31 | 4.9% | s418 conclusion then the following (leadin shape) |
| `^as (above|before)\b` | continuation | candidate | 100 | 12 | 12.0% | s282 continuation as first sentence |
| `^recall that\b` | continuation | candidate | 317 | 78 | 24.6% | s293 continuation as first sentence |
| `^observe that\b` | continuation | candidate | 257 | 41 | 16.0% | s677 continuation as first sentence |
| `^we claim\b` | conclusion | candidate | 367 | 6 | 1.6% | s743 conclusion then the following (leadin shape) |
| `^we (show|prove)\b` | conclusion | candidate | 219 | 3 | 1.4% | s623 conclusion then the following (leadin shape) |
