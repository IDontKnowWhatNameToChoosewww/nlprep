# 关键词表审计：600 篇（只看适用匹配）

一个匹配只有在 selection.py 本来会判该角色时才算“适用”：定义单元里的前提/结论词、首句的接续词、非定义单元里的定义词、后面没有条目的 leadin，都不算。适用范围内的矛盾才是真反例。

| 词 | 类别 | certainty | 匹配 | 适用 | 违反 | 违反率 | 形态 |
|:--|:--|:--|--:|--:|--:|--:|:--|
| `^let\b` | premise | certain | 20803 | 19073 | 0 | 0.0% |  |
| `^assume\b` | premise | certain | 2280 | 2232 | 0 | 0.0% |  |
| `^suppose\b` | premise | certain | 3281 | 3176 | 0 | 0.0% |  |
| `^fix\b` | premise | certain | 1122 | 1077 | 0 | 0.0% |  |
| `^choose\b` | premise | certain | 437 | 419 | 0 | 0.0% |  |
| `^take\b` | premise | certain | 430 | 419 | 0 | 0.0% |  |
| `^then\b` | conclusion | certain | 14561 | 14354 | 0 | 0.0% |  |
| `^hence\b` | conclusion | certain | 3620 | 3608 | 0 | 0.0% |  |
| `^therefore\b` | conclusion | certain | 2955 | 2947 | 0 | 0.0% |  |
| `^thus\b` | conclusion | certain | 4216 | 4189 | 0 | 0.0% |  |
| `^consequently\b` | conclusion | certain | 412 | 411 | 0 | 0.0% |  |
| `^it follows\b` | conclusion | certain | 1844 | 1841 | 0 | 0.0% |  |
| `^we conclude\b` | conclusion | certain | 317 | 317 | 0 | 0.0% |  |
| `^as a consequence\b` | conclusion | certain | 176 | 175 | 0 | 0.0% |  |
| `^moreover\b` | continuation | certain | 2853 | 2793 | 0 | 0.0% |  |
| `^further\b` | continuation | certain | 209 | 208 | 0 | 0.0% |  |
| `^furthermore\b` | continuation | certain | 882 | 866 | 0 | 0.0% |  |
| `^in addition\b` | continuation | certain | 269 | 256 | 0 | 0.0% |  |
| `^in particular\b` | continuation | certain | 2875 | 2784 | 0 | 0.0% |  |
| `^also\b` | continuation | certain | 619 | 613 | 0 | 0.0% |  |
| `^more generally\b` | continuation | certain | 92 | 78 | 0 | 0.0% |  |
| `^similarly\b` | continuation | certain | 864 | 846 | 0 | 0.0% |  |
| `^then[:.]?$` | leadin | certain | 242 | 0 | 0 | 0.0% |  |
| `^then (one of )?the following\b.*:$` | leadin | certain | 166 | 0 | 0 | 0.0% |  |
| `\bwe say\b` | definition | certain | 940 | 817 | 0 | 0.0% |  |
| `\bis called\b` | definition | certain | 650 | 486 | 0 | 0.0% |  |
| `\bis said to be\b` | definition | certain | 162 | 142 | 0 | 0.0% |  |
| `^throughout\b` | convention | certain | 387 | 387 | 0 | 0.0% |  |
| `^henceforth\b` | convention | certain | 36 | 36 | 0 | 0.0% |  |
| `^from now on\b` | convention | certain | 159 | 159 | 0 | 0.0% |  |
| `^unless otherwise\b` | convention | certain | 20 | 20 | 0 | 0.0% |  |
| `^let\b` | context | certain | 9601 | 9601 | 0 | 0.0% |  |
| `^we denote\b` | context | certain | 802 | 802 | 0 | 0.0% |  |
| `^we write\b` | context | certain | 360 | 360 | 0 | 0.0% |  |
| `^we define\b` | context | certain | 721 | 721 | 0 | 0.0% |  |
| `^fix\b` | context | certain | 570 | 570 | 0 | 0.0% |  |
| `\bwe say\b` | context | certain | 1070 | 1070 | 0 | 0.0% |  |
| `^for (any|each|all)\b` | premise | certain | 3149 | 2912 | 0 | 0.0% |  |
| `^for every\b` | premise | certain | 655 | 618 | 0 | 0.0% |  |
| `^consider\b` | premise | certain | 1524 | 1480 | 0 | 0.0% |  |
| `^we have\b` | conclusion | certain | 1698 | 1678 | 0 | 0.0% |  |
| `^we (obtain|get)\b` | conclusion | certain | 194 | 192 | 0 | 0.0% |  |
| `^by (lemma|theorem|proposition|corollary)\b` | conclusion | certain | 2594 | 2585 | 0 | 0.0% |  |
| `^there (is|are|exists?)\b` | conclusion | certain | 2140 | 2101 | 0 | 0.0% |  |
| `^this (shows|proves|implies|gives)\b` | conclusion | certain | 1579 | 1577 | 0 | 0.0% |  |
| `^note that\b` | continuation | candidate | 2686 | 2275 | 0 | 0.0% |  |
| `^on the other hand\b` | continuation | candidate | 1090 | 1084 | 0 | 0.0% |  |
| `^in other words\b` | continuation | candidate | 346 | 341 | 0 | 0.0% |  |
| `^as a result\b` | continuation | candidate | 74 | 72 | 0 | 0.0% |  |
| `^let us (denote|write)\b` | context | certain | 148 | 148 | 0 | 0.0% |  |
| `^throughout (this|the) (paper|article|note)\b` | context | certain | 132 | 132 | 0 | 0.0% |  |
| `^in this (paper|article|note)\b` | context | certain | 592 | 592 | 0 | 0.0% |  |
| `^we (put|set)\b` | context | certain | 190 | 190 | 0 | 0.0% |  |
| `^the following\b` | leadin | candidate | 361 | 0 | 0 | 0.0% |  |
| `^if\b.*\bthen\b` | conclusion | candidate | 6220 | 5980 | 0 | 0.0% |  |
| `^if\b(?!.*\bthen\b)` | premise | candidate | 1785 | 1604 | 0 | 0.0% |  |
| `^by\b` | conclusion | candidate | 9493 | 9417 | 0 | 0.0% |  |
| `^since\b` | conclusion | candidate | 8019 | 7992 | 0 | 0.0% |  |
| `^it is\b` | continuation | candidate | 1688 | 1365 | 0 | 0.0% |  |
| `^this is\b` | conclusion | candidate | 1285 | 1250 | 0 | 0.0% |  |
| `^as (above|before)\b` | continuation | candidate | 194 | 167 | 0 | 0.0% |  |
| `^recall that\b` | continuation | candidate | 663 | 481 | 0 | 0.0% |  |
| `^observe that\b` | continuation | candidate | 551 | 459 | 0 | 0.0% |  |
| `^we claim\b` | conclusion | candidate | 694 | 694 | 0 | 0.0% |  |
| `^we (show|prove)\b` | conclusion | candidate | 413 | 413 | 0 | 0.0% |  |
