# 分词检查表 — `quasimap`

由 `review_tokens.py` 从 `../out/quasimap/sentences.jsonl` 生成，请勿手改；改分词器后重新生成。

## 概览

| 项 | 值 |
|:--|:--|
| 句子 | 1314 |
| 词元 | 20991 |
| 类型（distinct） | 4344 |
| 平均每句词元 | 16.0 |
| 最长句 | s227，70 词元 |
| 往返检查（词元拼回 = 去空白原句） | 1314/1314 通过 |
| `sentences.tok.txt` 与 jsonl 逐行一致 | 是 |
| 句末标点 | . 1271 句、; 13 句、, 9 句、where 3 句、: 2 句、obtain 2 句、and 2 句、if 1 句、prove 1 句、fiber 1 句、MATH527 1 句、i.e. 1 句、morphism 1 句、no 1 句、relating 1 句、invariant 1 句、MATH2379 1 句、by 1 句、MATH2668 1 句 |
| 公式角色复核 | 93 条中已判 93，改变 59 |

### 词元分类

| 类别 | 个数 | 说明 |
|:--|--:|:--|
| `word` | 15255 | 普通词 |
| `punct` | 2444 | 单独标点 |
| `number` | 136 | 数字 |
| `placeholder` | 2656 | 公式占位符 |
| `affix` | 228 | 占位符+后缀 |
| `possessive` | 0 | 所有格 `'s` |
| `hyphenated` | 210 | 连字符复合词 |
| `abbreviation` | 60 | 缩写 |
| `glued` | 2 | 未归类粘连 |

单独标点分布：`.` 1271、`,` 788、`(` 135、`)` 135、`"` 64、`;` 25、`'` 12、`/` 5、`:` 5、`-` 2、`{` 1、`}` 1

## 复核清单

把结论写在最后一列；发现问题就在「结论」里写该词元或句号。

| # | 检查项 | 期望 | 实际 | 结论 |
|--:|:--|:--|:--|:--|
| 1 | 每句都有结尾标点 | 1314 句 | . 1271；; 13；, 9；where 3；: 2；obtain 2；and 2；if 1；prove 1；fiber 1；MATH527 1；i.e. 1；morphism 1；no 1；relating 1；invariant 1；MATH2379 1；by 1；MATH2668 1 |  |
| 2 | 占位符+后缀不被拆开 | 228 个整词 | 228 |  |
| 3 | 所有格分成 `词` + `'s` | 0 处 | 0 |  |
| 4 | 连字符复合词整体保留 | — | 210 |  |
| 5 | 没有标点粘在字母上 | 0 | 2 |  |
| 6 | 句中小数点只出现在公式里 | — | 0 句中句中出现 `.` |

> 第 1 项有例外：`s53`、`s54`、`s55`、`s83`、`s85`、`s86`、`s180`、`s186`、`s267`、`s308`、`s315`、`s316`、`s423`、`s440`、`s488`、`s489`、`s490`、`s492`、`s493`、`s494`、`s541`、`s542`、`s551`、`s561`、`s597`、`s598`、`s613`、`s614`、`s615`、`s659`、`s718`、`s814`、`s901`、`s1039`、`s1115`、`s1181`、`s1208`、`s1209`、`s1210`、`s1283`、`s1309` 结尾不是句读符。

两句以 `:` 结尾的是引出下文的句子，属正常（`s82`、`s979`）。

### 建议先看这几句

都是分词器做了判断的地方，看一遍就能确认规则对不对。

| 句子 | 看什么 |
|:--|:--|
| `s1` | `MATH1-stable` |
| `s3` | `MATH2-function` |
| `s4` | `MATH3-functions` |
| `s9` | `MATH8-marked` |
| `s399` | 行间公式后的标点被丢弃（以后文大小写为准） |
| `s876` | 分段公式所在句 |
| `s941` | 分段公式所在句 |
| `s976` | 分段公式所在句 |
| `s1105` | 行间公式后的标点被丢弃（以后文大小写为准） |
| `s1267` | 分段公式所在句 |

## 需要注意的句子形态

- `Let MATH10 .` 这类：行间公式紧跟在 `Let` 后面，被并回同一句。原句本来就是这样断的，属预期。
- `Consequently , MATH166 .`：同上，公式自身就是那句话的宾语。
- `Norine 's`：所有格按 CCGbank 的习惯拆成两个词元。

### 带后缀的占位符

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `MATH1-stable` | s1 |  |
| `MATH2-function` | s3 |  |
| `MATH3-functions` | s4 |  |
| `MATH8-marked` | s9 |  |
| `MATH12-stable` | s14 |  |
| `MATH21-stable` | s23 |  |
| `MATH22-model` | s23 |  |
| `MATH23-stable` | s25 |  |
| `MATH28-function` | s30 |  |
| `MATH31-dimensional` | s32 |  |
| `MATH39-function` | s51 |  |
| `MATH41-function` | s52 |  |
| `MATH48-stable` | s56 |  |
| `MATH50-semistable` | s56 |  |
| `MATH55-algebra` | s58 |  |
| `MATH62-unstable` | s60 |  |
| `MATH69-equivariant` | s63 |  |
| `MATH126-stable` | s85 |  |
| `MATH129-line` | s87 |  |
| `MATH136-stable` | s89 |  |
| `MATH149-points` | s96 |  |
| `MATH180-function` | s110 |  |
| `MATH181-functions` | s111 |  |
| `MATH186-classes` | s116 |  |
| `MATH188-classes` | s117 |  |
| `MATH189-classes` | s119 |  |
| `MATH191-classes` | s120 |  |
| `MATH194-localization` | s121 |  |
| `MATH202-action` | s127 |  |
| `MATH204-coefficients` | s132 |  |
| `MATH211-function` | s138 |  |
| `MATH227-action` | s146 |  |
| `MATH231-representation` | s147 |  |
| `MATH234-fixed` | s149 |  |
| `MATH251-adic` | s155 |  |
| `MATH289-tuples` | s170 |  |
| `MATH313-stable` | s186 |  |
| `MATH324-function` | s192 |  |
| `MATH333-action` | s197 |  |
| `MATH341-bundle` | s202 |  |
| `MATH342-bundle` | s203 |  |
| `MATH344-bundle` | s205 |  |
| `MATH345-action` | s205 |  |
| `MATH346-bundle` | s206 |  |
| `MATH351-action` | s208 |  |
| `MATH353-stable` | s209 |  |
| `MATH355-stable` | s209 |  |
| `MATH357-action` | s210 |  |
| `MATH358-stable` | s211 |  |
| `MATH362-stable` | s213 |  |
| `MATH368-stability` | s213 |  |
| `MATH372-function` | s217 |  |
| `MATH373-stable` | s218 |  |
| `MATH377-stable` | s219 |  |
| `MATH386-bundle` | s223 |  |
| `MATH412-marked` | s253 |  |
| `MATH415-marked` | s258 |  |
| `MATH424-marked` | s265 |  |
| `MATH465-marked` | s285 |  |
| `MATH466-semistable` | s285 |  |
| `MATH469-family` | s287 |  |
| `MATH483-rational` | s294 |  |
| `MATH571-markings` | s342 |  |
| `MATH574-markings` | s344 |  |
| `MATH576-th` | s346 |  |
| `MATH579-th` | s347 |  |
| `MATH593-family` | s351 |  |
| `MATH601-point` | s353 |  |
| `MATH605-section` | s353 |  |
| `MATH684-th` | s388 |  |
| `MATH686-th` | s388 |  |
| `MATH764-th` | s420 |  |
| `MATH792-th` | s432 |  |
| `MATH843-th` | s455 |  |
| `MATH876-dimensional` | s472 |  |
| `MATH878-bundle` | s473 |  |
| `MATH888-family` | s477 |  |
| `MATH889-semistable` | s477 |  |
| `MATH923-point` | s488 |  |
| `MATH937-morphism` | s494 |  |
| `MATH945-algebra` | s496 |  |
| `MATH948-morphisms` | s497 |  |
| `MATH950-morphism` | s497 |  |
| `MATH960-morphisms` | s499 |  |
| `MATH978-singularity` | s506 |  |
| `MATH1032-morphisms` | s524 |  |
| `MATH1034-morphisms` | s524 |  |
| `MATH1039-isomorphism` | s525 |  |
| `MATH1044-isomorphism` | s529 |  |
| `MATH1054-singularity` | s531 |  |
| `MATH1082-marked` | s540 |  |
| `MATH1091-pointed` | s546 |  |
| `MATH1092-semistable` | s546 |  |
| `MATH1097-point` | s547 |  |
| `MATH1103-semistable` | s548 |  |
| `MATH1105-morphism` | s548 |  |
| `MATH1107-morphism` | s548 |  |
| `MATH1111-morphism` | s549 |  |
| `MATH1123-family` | s557 |  |
| `MATH1124-semistable` | s557 |  |
| `MATH1125-stable` | s557 |  |
| `MATH1126-stable` | s557 |  |
| `MATH1127-stable` | s558 |  |
| `MATH1131-marked` | s559 |  |
| `MATH1132-stable` | s559 |  |
| `MATH1168-markings` | s581 |  |
| `MATH1178-th` | s584 |  |
| `MATH1196-stable` | s598 |  |
| `MATH1197-stable` | s599 |  |
| `MATH1198-stable` | s600 |  |
| `MATH1207-marked` | s605 |  |
| `MATH1208-semistable` | s605 |  |
| `MATH1231-stable` | s615 |  |
| `MATH1234-stable` | s616 |  |
| `MATH1241-marked` | s619 |  |
| `MATH1242-stable` | s619 |  |
| `MATH1247-algebra` | s626 |  |
| `MATH1269-stable` | s643 |  |
| `MATH1280-dimensional` | s647 |  |
| `MATH1284-stable` | s649 |  |
| `MATH1307-stable` | s663 |  |
| `MATH1314-stable` | s668 |  |
| `MATH1358-stable` | s688 |  |
| `MATH1400-algebra` | s713 |  |
| `MATH1428-bundle` | s729 |  |
| `MATH1482-stable` | s757 |  |
| `MATH1484-stable` | s758 |  |
| `MATH1486-semistable` | s759 |  |
| `MATH1495-stable` | s761 |  |
| `MATH1505-semistable` | s766 |  |
| `MATH1509-stable` | s767 |  |
| `MATH1528-point` | s776 |  |
| `MATH1540-singularity` | s781 |  |
| `MATH1552-stable` | s789 |  |
| `MATH1554-stable` | s790 |  |
| `MATH1591-th` | s801 |  |
| `MATH1648-stable` | s822 |  |
| `MATH1656-singularity` | s824 |  |
| `MATH1671-semistable` | s834 |  |
| `MATH1673-morphisms` | s834 |  |
| `MATH1679-stable` | s836 |  |
| `MATH1681-stable` | s838 |  |
| `MATH1682-stable` | s839 |  |
| `MATH1691-stable` | s846 |  |
| `MATH1693-stable` | s847 |  |
| `MATH1711-stable` | s864 |  |
| `MATH1771-stable` | s891 |  |
| `MATH1798-stable` | s902 |  |
| `MATH1816-stable` | s918 |  |
| `MATH1819-stable` | s920 |  |
| `MATH1823-stable` | s922 |  |
| `MATH1824-stable` | s923 |  |
| `MATH1825-stable` | s923 |  |
| `MATH1838-stable` | s931 |  |
| `MATH1879-semistable` | s951 |  |
| `MATH1882-semistable` | s952 |  |
| `MATH1885-stable` | s952 |  |
| `MATH1891-semistable` | s953 |  |
| `MATH1895-stable` | s954 |  |
| `MATH1899-stable` | s957 |  |
| `MATH1910-semistable` | s962 |  |
| `MATH1948-action` | s979 |  |
| `MATH1959-action` | s987 |  |
| `MATH1971-action` | s993 |  |
| `MATH1976-function` | s996 |  |
| `MATH1980-function` | s998 |  |
| `MATH2011-function` | s1014 |  |
| `MATH2037-fixed` | s1026 |  |
| `MATH2044-th` | s1030 |  |
| `MATH2066-tuple` | s1044 |  |
| `MATH2078-parameter` | s1050 |  |
| `MATH2083-tuple` | s1052 |  |
| `MATH2102-action` | s1066 |  |
| `MATH2104-fixed` | s1067 |  |
| `MATH2118-th` | s1072 |  |
| `MATH2157-th` | s1086 |  |
| `MATH2161-th` | s1086 |  |
| `MATH2170-point` | s1094 |  |
| `MATH2176-th` | s1095 |  |
| `MATH2191-action` | s1100 |  |
| `MATH2196-action` | s1102 |  |
| `MATH2198-action` | s1102 |  |
| `MATH2199-action` | s1103 |  |
| `MATH2202-action` | s1104 |  |
| `MATH2222-action` | s1115 |  |
| `MATH2224-action` | s1116 |  |
| `MATH2246-point` | s1127 |  |
| `MATH2249-point` | s1127 |  |
| `MATH2251-th` | s1127 |  |
| `MATH2255-th` | s1128 |  |
| `MATH2260-point` | s1131 |  |
| `MATH2274-th` | s1136 |  |
| `MATH2300-points` | s1148 |  |
| `MATH2302-points` | s1148 |  |
| `MATH2304-th` | s1148 |  |
| `MATH2311-class` | s1151 |  |
| `MATH2314-class` | s1151 |  |
| `MATH2315-th` | s1151 |  |
| `MATH2319-classes` | s1152 |  |
| `MATH2365-th` | s1174 |  |
| `MATH2390-actions` | s1184 |  |
| `MATH2397-equivariant` | s1186 |  |
| `MATH2399-equivariant` | s1186 |  |
| `MATH2402-actions` | s1188 |  |
| `MATH2403-actions` | s1188 |  |
| `MATH2406-equivariant` | s1189 |  |
| `MATH2410-invariant` | s1192 |  |
| `MATH2412-equivariant` | s1192 |  |
| `MATH2415-equivariant` | s1194 |  |
| `MATH2427-equivariant` | s1203 |  |
| `MATH2429-equivariant` | s1203 |  |
| `MATH2440-stabilization` | s1211 |  |
| `MATH2442-action` | s1212 |  |
| `MATH2445-equivariant` | s1213 |  |
| `MATH2464-class` | s1224 |  |
| `MATH2473-th` | s1230 |  |
| `MATH2504-tuples` | s1246 |  |
| `MATH2509-tuples` | s1246 |  |
| `MATH2519-th` | s1248 |  |
| `MATH2525-class` | s1249 |  |
| `MATH2527-th` | s1249 |  |
| `MATH2529-class` | s1249 |  |
| `MATH2542-tuples` | s1256 |  |
| `MATH2555-tuples` | s1261 |  |
| `MATH2570-tuples` | s1265 |  |
| `MATH2577-tuples` | s1266 |  |
| `MATH2609-th` | s1281 |  |
| `MATH2617-theory` | s1284 |  |

### 连字符复合词

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `wall-crossing` | s1 |  |
| `Ciocan-Fontanine` | s1 |  |
| `genus-zero` | s3 |  |
| `left-most` | s3 |  |
| `Gromov-Witten` | s4 |  |
| `fixed-point` | s6 |  |
| `one-to-one` | s6 |  |
| `wall-crossing` | s6 |  |
| `Gromov-Witten` | s9 |  |
| `degree-MATH` | s9 |  |
| `Deligne-Mumford` | s10 |  |
| `Gromov-Witten` | s11 |  |
| `Gromov-Witten` | s13 |  |
| `Deligne-Mumford` | s15 |  |
| `type-MATH` | s15 |  |
| `wall-and-chamber` | s17 |  |
| `Gromov-Witten` | s20 |  |
| `wall-crossing` | s24 |  |
| `genus-MATH` | s26 |  |
| `genus-MATH` | s26 |  |
| `left-most` | s29 |  |
| `genus-MATH` | s31 |  |
| `genus-MATH` | s32 |  |
| `Gromov-Witten` | s32 |  |
| `Calabi-Yau` | s32 |  |
| `Landau-Ginzburg` | s33 |  |
| `Calabi-Yau` | s33 |  |
| `Fan-Jarvis-Ruan-Witten` | s34 |  |
| `Gromov-Witten` | s34 |  |
| `wall-crossing` | s40 |  |
| `non-orbifold` | s40 |  |
| `genus-MATH` | s44 |  |
| `genus-MATH` | s46 |  |
| `wall-crossing` | s46 |  |
| `wall-crossing` | s47 |  |
| `K-theoretic` | s48 |  |
| `Gromov-Witten` | s48 |  |
| `K-theoretic` | s49 |  |
| `wall-crossing` | s49 |  |
| `wall-crossing` | s50 |  |
| `left-most` | s51 |  |
| `Gromov-Witten` | s52 |  |
| `Deligne-Mumford` | s62 |  |
| `short-hand` | s82 |  |
| `genus-MATH` | s89 |  |
| `Deligne-Mumford` | s90 |  |
| `wall-crossing` | s94 |  |
| `wall-crossing` | s98 |  |
| `Chen-Ruan` | s99 |  |
| `Chen-Ruan` | s103 |  |
| `non-negative` | s103 |  |
| `fixed-point` | s127 |  |
| `fixed-point` | s127 |  |
| `Deligne-Mumford` | s130 |  |
| `wall-crossing` | s138 |  |
| `fixed-point` | s149 |  |
| `degree-MATH` | s166 |  |
| `length-MATH` | s166 |  |
| `non-orbifold` | s171 |  |
| `wall-crossing` | s175 |  |
| `wall-crossing` | s176 |  |
| `Gromov-Witten` | s196 |  |
| `fixed-point` | s197 |  |
| `wall-crossing` | s197 |  |
| `degree-MATH` | s198 |  |
| `length-MATH` | s198 |  |
| `degree-MATH` | s199 |  |
| `length-MATH` | s199 |  |
| `degree-MATH` | s200 |  |
| `length-MATH` | s200 |  |
| `Deligne-Mumford` | s203 |  |
| `degree-MATH` | s206 |  |
| `degree-MATH` | s211 |  |
| `degree-MATH` | s213 |  |
| `length-MATH` | s214 |  |
| `fixed-point` | s215 |  |
| `wall-crossing` | s215 |  |
| `wall-crossing` | s217 |  |
| `length-MATH` | s218 |  |
| `length-MATH` | s219 |  |
| `length-MATH` | s220 |  |
| `length-MATH` | s220 |  |
| `degree-MATH` | s221 |  |
| `degree-MATH` | s225 |  |
| `length-MATH` | s227 |  |
| `degree-MATH` | s231 |  |
| `fixed-point` | s234 |  |
| `wall-crossing` | s236 |  |
| `Shing-Tung` | s241 |  |
| `Huai-Liang` | s245 |  |
| `Tsung-Ju` | s249 |  |
| `non-negative` | s251 |  |
| `self-node` | s262 |  |
| `wall-crossing` | s263 |  |
| `degree-MATH` | s264 |  |
| `degree-MATH` | s267 |  |
| `degree-MATH` | s271 |  |
| `degree-MATH` | s275 |  |
| `genus-MATH` | s285 |  |
| `upper-semicontinuous` | s300 |  |
| `lower-semicontinuous` | s300 |  |
| `set-theoretic` | s305 |  |
| `degree-MATH` | s311 |  |
| `codimension-MATH` | s369 |  |
| `codimension-MATH` | s377 |  |
| `codimension-MATH` | s383 |  |
| `codimension-MATH` | s384 |  |
| `degree-MATH` | s408 |  |
| `codimension-MATH` | s423 |  |
| `degree-MATH` | s472 |  |
| `degree-MATH` | s474 |  |
| `genus-MATH` | s477 |  |
| `degree-MATH` | s477 |  |
| `genus-MATH` | s481 |  |
| `genus-MATH` | s481 |  |
| `balanced-node` | s484 |  |
| `degree-MATH` | s485 |  |
| `degree-MATH` | s503 |  |
| `degree-MATH` | s504 |  |
| `degree-MATH` | s512 |  |
| `degree-MATH` | s530 |  |
| `degree-MATH` | s530 |  |
| `genus-MATH` | s540 |  |
| `genus-MATH` | s546 |  |
| `finite-type` | s550 |  |
| `length-MATH` | s558 |  |
| `genus-MATH` | s559 |  |
| `Deligne-Mumford` | s561 |  |
| `Deligne-Mumford` | s562 |  |
| `Gromov-Witten` | s591 |  |
| `genus-MATH` | s605 |  |
| `finite-type` | s606 |  |
| `degree-MATH` | s611 |  |
| `length-MATH` | s614 |  |
| `genus-MATH` | s619 |  |
| `degree-MATH` | s627 |  |
| `length-MATH` | s636 |  |
| `length-MATH` | s637 |  |
| `degree-MATH` | s638 |  |
| `length-MATH` | s638 |  |
| `degree-MATH` | s644 |  |
| `Deligne-Mumford` | s654 |  |
| `trivialized-gerbe-marking` | s655 |  |
| `degree-MATH` | s659 |  |
| `degree-MATH` | s662 |  |
| `degree-MATH` | s696 |  |
| `Deligne-Mumford` | s701 |  |
| `finite-type` | s701 |  |
| `finite-type` | s702 |  |
| `Deligne-Mumford` | s704 |  |
| `degree-MATH` | s756 |  |
| `length-MATH` | s761 |  |
| `length-MATH` | s762 |  |
| `degree-MATH` | s772 |  |
| `master-space` | s780 |  |
| `length-MATH` | s788 |  |
| `length-MATH` | s791 |  |
| `length-MATH` | s792 |  |
| `length-MATH` | s797 |  |
| `length-MATH` | s816 |  |
| `degree-MATH` | s822 |  |
| `degree-MATH` | s823 |  |
| `degree-MATH` | s835 |  |
| `length-MATH` | s840 |  |
| `degree-MATH` | s840 |  |
| `length-MATH` | s854 |  |
| `degree-MATH` | s865 |  |
| `length-MATH` | s873 |  |
| `degree-MATH` | s876 |  |
| `degree-MATH` | s883 |  |
| `length-MATH` | s891 |  |
| `length-MATH` | s892 |  |
| `length-MATH` | s899 |  |
| `length-MATH` | s904 |  |
| `degree-MATH` | s907 |  |
| `non-orbifold` | s922 |  |
| `degree-MATH` | s944 |  |
| `degree-MATH` | s947 |  |
| `length-MATH` | s975 |  |
| `fixed-point` | s981 |  |
| `fixed-point` | s982 |  |
| `fixed-point` | s982 |  |
| `fixed-point` | s983 |  |
| `fixed-point` | s984 |  |
| `wall-crossing` | s988 |  |
| `fixed-point` | s995 |  |
| `so-called` | s995 |  |
| `wall-crossing` | s995 |  |
| `fixed-point` | s1007 |  |
| `non-orbifold` | s1017 |  |
| `fixed-point` | s1020 |  |
| `fixed-point` | s1027 |  |
| `degree-MATH` | s1039 |  |
| `fixed-point` | s1044 |  |
| `fixed-point` | s1048 |  |
| `degree-MATH` | s1070 |  |
| `fixed-domain` | s1089 |  |
| `splitting-node` | s1177 |  |
| `so-called` | s1205 |  |
| `wall-crossing` | s1205 |  |
| `fixed-point` | s1207 |  |
| `length-MATH` | s1220 |  |
| `non-equivariant` | s1226 |  |
| `non-negative` | s1246 |  |
| `re-labeled` | s1263 |  |
| `re-labeled` | s1263 |  |
| `degree-MATH` | s1270 |  |
| `constant-in-MATH` | s1271 |  |
| `Deligne-Mumford` | s1279 |  |
| `non-equivariant` | s1286 |  |

### 缩写

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `resp.` | s19 |  |
| `resp.` | s19 |  |
| `i.e.` | s20 |  |
| `c.f.` | s23 |  |
| `c.f.` | s26 |  |
| `e.g.` | s67 |  |
| `c.f.` | s95 |  |
| `c.f.` | s96 |  |
| `i.e.` | s124 |  |
| `c.f.` | s159 |  |
| `c.f.` | s196 |  |
| `e.g.` | s237 |  |
| `e.g.` | s237 |  |
| `resp.` | s261 |  |
| `resp.` | s261 |  |
| `i.e.` | s261 |  |
| `c.f.` | s271 |  |
| `i.e.` | s423 |  |
| `c.f.` | s509 |  |
| `c.f.` | s513 |  |
| `c.f.` | s523 |  |
| `i.e.` | s534 |  |
| `c.f.` | s554 |  |
| `c.f.` | s565 |  |
| `c.f.` | s580 |  |
| `i.e.` | s636 |  |
| `c.f.` | s652 |  |
| `c.f.` | s705 |  |
| `resp.` | s715 |  |
| `resp.` | s715 |  |
| `c.f.` | s723 |  |
| `c.f.` | s810 |  |
| `i.e.` | s872 |  |
| `i.e.` | s879 |  |
| `i.e.` | s887 |  |
| `i.e.` | s920 |  |
| `i.e.` | s946 |  |
| `e.g.` | s991 |  |
| `c.f.` | s1004 |  |
| `c.f.` | s1040 |  |
| `c.f.` | s1054 |  |
| `i.e.` | s1075 |  |
| `i.e.` | s1080 |  |
| `c.f.` | s1082 |  |
| `c.f.` | s1108 |  |
| `i.e.` | s1131 |  |
| `i.e.` | s1131 |  |
| `c.f.` | s1152 |  |
| `c.f.` | s1156 |  |
| `c.f.` | s1174 |  |
| `c.f.` | s1177 |  |
| `c.f.` | s1177 |  |
| `c.f.` | s1220 |  |
| `c.f.` | s1221 |  |
| `c.f.` | s1236 |  |
| `c.f.` | s1236 |  |
| `c.f.` | s1247 |  |
| `c.f.` | s1248 |  |
| `i.e.` | s1263 |  |
| `c.f.` | s1292 |  |

### 未归类粘连（应为空）

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `c.` | s153 |  |
| `f.` | s153 |  |

## 公式角色复核

来自 `out/roles.json`（`roles.py`）：93 条公式、68 句，已判 93 条，改变 59 条，待判 0 条。判定依据见最后一列，都写在 `judgements_roles.json` 里。

| 公式 | 句子 | 先验 | 判定 | 引言词 | 内容 | 依据 |  |
|:--|:--|:--|:--|:--|:--|:--|:--|
| `MATH10` | s12 | None | constraint | let | `{\mathcal M}_{g,n}(X,d)\subset \overline{\mathcal M}_{g,` |  | **changed** |
| `MATH16` | s19 | None | constraint | we write | `\epsilon = 0^+` |  | **changed** |
| `MATH17` | s19 | None | constraint | write resp | `\epsilon = \infty` |  | **changed** |
| `MATH146` | s95 | None | constraint | let | `I_{\mu} X = \coprod_r I_{\mu_r} X` |  | **changed** |
| `MATH207` | s136 | None | constraint | let | `f(z)=\sum_{n}a_nz^n` |  | **changed** |
| `MATH244` | s152 | None | constraint | let | `\Lambda := \{\sum_{\beta \geq 0}a_{\beta}q^\beta \mid a_` |  | **changed** |
| `MATH249` | s154 | None | constraint | we define | `I(q,z) = 1 + \sum_{\beta > 0} (-z \mathbf r^2 ) q^{\beta` |  | **changed** |
| `MATH260` | s160 | None | constraint | we define | `\mu_{\beta}(z) \in A^*( I_{\mu}X)[z]` |  | **changed** |
| `MATH265` | s161 | None | constraint | let | `\epsilon_0 =1/d_0` |  | **changed** |
| `MATH266` | s162 | None | constraint | let | `\epsilon_-<\epsilon_+` |  | **changed** |
| `MATH299` | s177 | None | constraint | let | `\mathbf t(z)\in H^*_{\mathrm{CR}}(X, \mathbb Q)[\![z]\!]` |  | **changed** |
| `MATH300` | s177 | None | constraint | we define | `F^{\epsilon}_{g}(\mathbf t(z)) = \sum_{n=0}^\infty\sum_{` |  | **changed** |
| `MATH302` | s179 | None | constraint | define | `\mu^{\geq \epsilon}(q,z) = \sum_{\epsilon\leq 1/\deg(\be` |  | **changed** |
| `MATH309` | s183 | None | constraint | let | `\epsilon_-<\epsilon_0 = \frac{1}{d_0} < \epsilon_+` |  | **changed** |
| `MATH407` | s250 | None | constraint | let | `\epsilon_0=1/d_0` |  | **changed** |
| `MATH438` | s274 | None | constraint | set | `m=\lfloor d/d_0\rfloor, \quad \mathfrak U_m= \mathfrak M` |  | **changed** |
| `MATH441` | s276 | None | constraint | let | `\mathfrak Z_i\subset \mathfrak U_m` |  | **changed** |
| `MATH451` | s279 | None | constraint | and let | `\mathfrak E_{m-1}\subset \mathfrak U_{m-1}` |  | **changed** |
| `MATH462` | s284 | None | constraint | we set | `\widetilde{\mathfrak M}_{g,n,d} = \mathfrak U_{0}` |  | **changed** |
| `MATH480` | s293 | None | constraint | let | `\xi = (\pi: C\to \operatorname{Spec} K, \mathbf x ,e)` |  | **changed** |
| `MATH491` | s296 | None | constraint | set | `k = \min\{i \mid <TXT1>\}` |  | **changed** |
| `MATH510` | s311 | None | constraint | we write | `C = C^\prime \cup E_1 \cup \cdots \cup E_\ell` |  | **changed** |
| `MATH515` | s312 | None | constraint | suppose | `E_i\cap C^\prime = \{p_i\}` |  | **changed** |
| `MATH516` | s312 | None | constraint | and set | `\Theta_i = T_{p_i}E_i \otimes T_{p_i}C_0` |  | **changed** |
| `MATH517` | s312 | None | constraint | set for | `i=1 ,\ldots, \ell` |  | **changed** |
| `MATH536` | s321 | None | constraint | we define | `V_{\mathcal I}\subset F_C` |  | **changed** |
| `MATH538` | s321 | None | constraint | for each | `i=1 ,\ldots, \ell-1` |  | **changed** |
| `MATH539` | s321 | None | proposition | we have | `\{j\mid \xi <TXT1>\mathfrak H_{j,i}\subset \mathfrak U_{` |  | **changed** |
| `MATH612` | s357 | None | constraint | let | `\mathfrak V\subset \mathfrak Z^{\mathrm{nor}}_{k}` |  | **changed** |
| `MATH745` | s412 | None | constraint | for some | `\xi^\prime \in \widetilde {\mathfrak M}_{g,n+k,d-kd_0}` |  | **changed** |
| `MATH784` | s428 | None | constraint | let | `D_i\subset \widetilde {\mathbb P }(L_1,\ldots,L_k)` |  | **changed** |
| `MATH870` | s467 | None | constraint | let | `H_1 ,\ldots, H_k\subset \widetilde{\mathrm{gl}}_{k}^*\ma` |  | **changed** |
| `MATH993` | s512 | None | constraint | let | `\mathcal E_{1},\ldots,\mathcal E_{\ell }\subset \mathcal` |  | **changed** |
| `MATH1021` | s519 | None | constraint | assume that | `a_1=\cdots=a_k,\quad k\leq \ell` |  | **changed** |
| `MATH1026` | s522 | None | proposition | so that | `a_i\geq 0` |  | **changed** |
| `MATH1042` | s528 | None | constraint | let | `\mathbb M_{h_i} = h_i^*(\mathcal O_{\mathfrak M_{g,n,d}^` |  | **changed** |
| `MATH1079` | s539 | None | constraint | let | `d = \deg(\beta)` |  | **changed** |
| `MATH1085` | s541 | None | constraint | let | `\mathfrak{Qmap}^{\mathrm{ss}}_{g,n}(X,\beta)\subset \mat` |  | **changed** |
| `MATH1213` | s608 | None | constraint | we write | `(\pi:\mathcal C\to S, \mathbf x ,e,u,N,v_1,v_2) \in M \m` |  | **changed** |
| `MATH1214` | s608 | None | constraint | write where | `(\pi:\mathcal C\to S, \mathbf x ,e,u)\in \mathfrak {Qmap` |  | **changed** |
| `MATH1215` | s608 | None | constraint | where and | `(\pi:\mathcal C\to S, \mathbf x ,e,N,v_1,v_2) \in M\wide` |  | **changed** |
| `MATH1271` | s644 | None | constraint | let | `E\subset C` |  | **changed** |
| `MATH1274` | s644 | None | constraint | marking if | `g=0,n=1` |  | **changed** |
| `MATH1293` | s657 | None | constraint | we write | `C = C^\prime\cup E_1\cup\cdots\cup E_k` |  | **changed** |
| `MATH1296` | s658 | None | constraint | let | `y_i = C^\prime\cap E_i` |  | **changed** |
| `MATH1297` | s658 | None | constraint | let | `i=1 ,\ldots, k` |  | **changed** |
| `MATH1369` | s696 | None | constraint | we write | `C = C_g \cup E_1 \cup\cdots\cup E_{k+\ell}` |  | **changed** |
| `MATH1374` | s697 | None | constraint | let | `y_i = C_g\cap E_i` |  | **changed** |
| `MATH1375` | s697 | None | constraint | let for | `i=1 ,\ldots, k+\ell` |  | **changed** |
| `MATH1441` | s739 | None | constraint | let | `E\subset \mathcal C` |  | **changed** |
| `MATH1478` | s756 | None | constraint | assume that | `(g,n,d)\neq (0,1,d_0)` |  | **changed** |
| `MATH1489` | s760 | None | constraint | set | `\delta = \operatorname{ord}(v_{1-})- \operatorname{ord}(` |  | **changed** |
| `MATH1526` | s775 | None | constraint | set | `\mathbf x^{\prime\prime} = \tau(\widetilde{\mathbf x})` |  | **changed** |
| `MATH1585` | s800 | None | constraint | we write | `B = \coprod_{i=1}^{s}B_i` |  | **changed** |
| `MATH1742` | s875 | None | constraint | we write | `\delta = \operatorname{ord}(v_{1-})- \operatorname{ord} ` |  | **changed** |
| `MATH1743` | s875 | None | constraint | write and | `|\vec a| = \sum_{j=1}^k a_j` |  | **changed** |
| `MATH1857` | s940 | None | constraint | write | `\delta = \operatorname{ord}(v_{1+}) - \operatorname{ord}` |  | **changed** |
| `MATH1865` | s946 | None | constraint | let | `\mathcal C^*_g\subset \mathcal C^*` |  | **changed** |
| `MATH1934` | s971 | None | constraint | write | `\delta = \operatorname{ord}(v_{1+}) - \operatorname{ord}` |  | **changed** |
| `MATH1935` | s971 | None | constraint | write and | `|\vec{a}^\prime| = \sum_{j=1}^\ell a_{j}^\prime` |  | **changed** |
| `MATH1941` | s975 | None | constraint | let | `b_i=0` |  | **changed** |
| `MATH1979` | s997 | None | constraint | let | `QG^*_{0,1}(X,\beta) \subset QG_{0,1}(X,\beta)` |  | **changed** |
| `MATH2168` | s1093 | None | constraint | define | `Y^\prime = V_1^* {\times_Y} \cdots \times_Y V_k^*` |  | **changed** |
| `MATH2169` | s1093 | None | constraint | and set | `\mathcal E_i^{\prime} = \mathcal E_i \times_Y Y^{\prime}` |  | **changed** |
| `MATH2299` | s1146 | None | constraint | set | `v_1 = v_1/v_2` |  | **changed** |
| `MATH2306` | s1150 | None | constraint | let | `[Y]^{\mathrm{vir}}\in A_*(Y)` |  | **changed** |
| `MATH2329` | s1157 | None | constraint | let | `M^* \mathfrak E^*_{k-1}\subset M\widetilde{\mathfrak M}_` |  | **changed** |
| `MATH2341` | s1162 | None | constraint | we write | `\mathbb E_1 = \big(R\pi_{1*}u_1^*\mathbb T_{[W/G]})^{\ve` |  | **changed** |
| `MATH2368` | s1176 | None | constraint | write | `\mathbb E_2 = (R\pi_{2*}u_2^*\mathbb T_{[W/G]})^{\vee}` |  | **changed** |
| `MATH2593` | s1272 | None | constraint | let | `\epsilon_- < \epsilon_0 = \frac{1}{d_0} <\epsilon_+` |  | **changed** |
| `MATH2594` | s1272 | None | constraint | and let | `\mu^{\epsilon_0}(q,z) = \sum_{\deg(\beta)=1/\epsilon_0} ` |  | **changed** |
| `MATH495` | s297 | None | ? | of in | `i=1 ,\ldots, \ell` |  |  |
| `MATH537` | s321 | None | ? | requiring that | `\xi\in V_{\mathcal I}` |  |  |
| `MATH707` | s394 | None | ? | normalization of | `i = k+1,\ldots, m` |  |  |
| `MATH742` | s411 | None | ? | image in | `\mathfrak Z_{(k)}\subset \mathfrak U_k` |  |  |
| `MATH746` | s412 | None | ? | some and | `(E_i,y_i)\in \mathfrak M_{0,1,d_0}^{\mathrm{wt,ss}}` |  |  |
| `MATH747` | s412 | None | ? | some and | `i=1 ,\ldots, k` |  |  |
| `MATH786` | s428 | None | ? | of for | `i=0,\ldots,k-2` |  |  |
| `MATH793` | s432 | None | ? | projective bundle | `i=0 ,\ldots, k-2` |  |  |
| `MATH976` | s505 | None | ? | the node | `p_i\in \mathcal C` |  |  |
| `MATH1028` | s522 | None | ? | all and | `a_i=0` |  |  |
| `MATH1052` | s530 | None | ? | rational tails | `k\geq 0` |  |  |
| `MATH1056` | s531 | None | ? | singularity of | `i = 1 ,\ldots, k` |  |  |
| `MATH1257` | s628 | None | ? | of for | `i=1,\ldots,\ell` |  |  |
| `MATH1273` | s644 | None | ? | tail and | `y\in E` |  |  |
| `MATH1350` | s683 | None | ? | same for | `i=1 ,\ldots, k` |  |  |
| `MATH1516` | s770 | None | ? | to by | `\eta^\prime=(\pi^\prime:\mathcal C^ \prime \to \operator` |  |  |
| `MATH1944` | s975 | None | ? | point and | `b_i=\infty` |  |  |
| `MATH2010` | s1013 | None | ? | chow class | `\mathcal I_{\beta}(z) = \frac{1}{e_{\mathbb C^*}\big(\bi` |  |  |
| `MATH2276` | s1136 | None | ? | of for | `i=1 ,\ldots, k` |  |  |
| `MATH2277` | s1136 | None | ? | and obtain | `\mathcal O_S \cong T_{p_1}\mathcal E^{\prime\prime}_1 \c` |  |  |
| `MATH2330` | s1157 | None | ? | open substack | `\{v_1\neq 0, v_2\neq 0\}` |  |  |
| `MATH2331` | s1157 | None | ? | closed substack | `\mathfrak E^*_{k-1}\subset \widetilde{\mathfrak M}_{g,n,` |  |  |

## 逐句清单

每句给出原句和分词结果。⚠ 后面的标记来自这句所含公式的 `flags`，说明那句话在哪一步做了自动判断。

### 1. (front matter)

6 句，136 词元。

**s1** · `abstract#1` · assertion · 33 词元 ⚠ hyphen_affix  

> In this paper, we prove a wall-crossing formula for MATH1-stable quasimaps to GIT quotients conjectured by Ciocan-Fontanine and Kim, for all targets in all genera, including the orbifold case.

```
In this paper , we prove a wall-crossing formula for MATH1-stable quasimaps to GIT quotients conjectured by Ciocan-Fontanine and Kim , for all targets in all genera , including the orbifold case .
```

**s2** · `abstract#1` · assertion · 19 词元  

> We prove that stability conditions in adjacent chambers give equivalent invariants, provided that both chambers are stable.

```
We prove that stability conditions in adjacent chambers give equivalent invariants , provided that both chambers are stable .
```

**s3** · `abstract#1` · assertion · 27 词元 ⚠ hyphen_affix  

> In the case of genus-zero quasimaps with one marked point, we compute the invariants in the left-most stable chamber in terms of the small MATH2-function.

```
In the case of genus-zero quasimaps with one marked point , we compute the invariants in the left-most stable chamber in terms of the small MATH2-function .
```

**s4** · `abstract#1` · assertion · 18 词元 ⚠ hyphen_affix  

> Using this we prove that the quasimap MATH3-functions are on the Lagrangian cone of the Gromov-Witten theory.

```
Using this we prove that the quasimap MATH3-functions are on the Lagrangian cone of the Gromov-Witten theory .
```

**s5** · `abstract#1` · assertion · 24 词元  

> The proofs are based on virtual localization on a master space, obtained via some universal construction on the moduli of weighted curves.

```
The proofs are based on virtual localization on a master space , obtained via some universal construction on the moduli of weighted curves .
```

**s6** · `abstract#1` · assertion · 15 词元  

> The fixed-point loci are in one-to-one correspondence with the terms in the wall-crossing formula.

```
The fixed-point loci are in one-to-one correspondence with the terms in the wall-crossing formula .
```

### 2. Introduction

2 句，29 词元。

**s7** · `prose#2` · assertion · 19 词元  

> In this section we briefly review the theory of quasimaps to GIT quotients and state the main theorems.

```
In this section we briefly review the theory of quasimaps to GIT quotients and state the main theorems .
```

**s8** · `prose#2` · assertion · 10 词元  

> We refer the reader to REF1 for more details.

```
We refer the reader to REF1 for more details .
```

### 3. Introduction > Overview

13 句，281 词元。

**s9** · `prose#3` · assertion · 31 词元 ⚠ hyphen_affix  

> For a smooth projective variety MATH4, the Gromov-Witten theory studies the moduli space MATH5 of degree-MATH6 stable maps into MATH7 from an MATH8-marked nodal curve of genus MATH9.

```
For a smooth projective variety MATH4 , the Gromov-Witten theory studies the moduli space MATH5 of degree-MATH 6 stable maps into MATH7 from an MATH8-marked nodal curve of genus MATH9 .
```

**s10** · `prose#3` · assertion · 15 词元  

> This moduli space is a proper Deligne-Mumford stack and carries a virtual fundamental class.

```
This moduli space is a proper Deligne-Mumford stack and carries a virtual fundamental class .
```

**s11** · `prose#3` · assertion · 16 词元  

> The Gromov-Witten invariants are defined by integrating certain cohomology classes against this virtual fundamental class.

```
The Gromov-Witten invariants are defined by integrating certain cohomology classes against this virtual fundamental class .
```

**s12** · `prose#3` · definition · 12 词元  

> Let MATH10 be the substack where the domain curve is smooth.

```
Let MATH10 be the substack where the domain curve is smooth .
```

**s13** · `prose#3` · assertion · 25 词元  

> In some cases, there are other natural compactifications of MATH11 that produce other invariants, which are closely related to the Gromov-Witten invariants.

```
In some cases , there are other natural compactifications of MATH11 that produce other invariants , which are closely related to the Gromov-Witten invariants .
```

**s14** · `prose#4` · assertion · 31 词元 ⚠ hyphen_affix  

> For a large class of GIT quotients of affine varieties, the theory of MATH12-stable quasimaps to them were developed in REF2, unifying and generalizing many previous constructions REF3.

```
For a large class of GIT quotients of affine varieties , the theory of MATH12-stable quasimaps to them were developed in REF2 , unifying and generalizing many previous constructions REF3 .
```

**s15** · `prose#4` · assertion · 22 词元  

> Examples of those targets include smooth complete intersections in toric Deligne-Mumford stacks, type-MATH13 flag varieties and Nakajima quiver varieties.

```
Examples of those targets include smooth complete intersections in toric Deligne-Mumford stacks , type-MATH 13 flag varieties and Nakajima quiver varieties .
```

**s16** · `prose#4` · assertion · 9 词元  

> The theory depends on a stability parameter MATH14.

```
The theory depends on a stability parameter MATH14 .
```

**s17** · `prose#4` · assertion · 24 词元  

> The space of stability conditions has a wall-and-chamber structure, with only finitely many walls once the degree of the quasimap is fixed.

```
The space of stability conditions has a wall-and-chamber structure , with only finitely many walls once the degree of the quasimap is fixed .
```

**s18** · `prose#4` · assertion · 31 词元  

> Roughly speaking, as MATH15 gets larger, the domain curve is allowed to "bubble out" more rational components and the quasimap is closer to being a map.

```
Roughly speaking , as MATH15 gets larger , the domain curve is allowed to " bubble out " more rational components and the quasimap is closer to being a map .
```

**s19** · `prose#4` · definition · 20 词元  

> We write MATH16 (resp. MATH17) for the chamber where MATH18 is sufficiently small (resp. large).

```
We write MATH16 ( resp. MATH17 ) for the chamber where MATH18 is sufficiently small ( resp. large ) .
```

**s20** · `prose#4` · assertion · 31 词元  

> For MATH19, one obtains the Gromov-Witten theory (i.e. stable maps); for MATH20, one obtains the theory of stable quotients in the case of Grassmannians REF4.

```
For MATH19 , one obtains the Gromov-Witten theory ( i.e. stable maps ) ; for MATH20 , one obtains the theory of stable quotients in the case of Grassmannians REF4 .
```

**s21** · `prose#4` · assertion · 14 词元  

> The goal of this paper is to compare the invariants from different chambers.

```
The goal of this paper is to compare the invariants from different chambers .
```

### 4. Introduction > Overview > Motivations and applications

18 句，359 词元。

**s22** · `prose#5` · assertion · 12 词元  

> A main motivation for the quasimap theory is the Mirror Conjecture.

```
A main motivation for the quasimap theory is the Mirror Conjecture .
```

**s23** · `prose#5` · assertion · 31 词元 ⚠ hyphen_affix  

> At least for the quintic threefold, the generating function of MATH21-stable quasimap invariants is precisely the holomorphic limit of the MATH22-model partition function in REF5 (c.f. REF6).

```
At least for the quintic threefold , the generating function of MATH21-stable quasimap invariants is precisely the holomorphic limit of the MATH22-model partition function in REF5 ( c.f. REF6 ) .
```

**s24** · `prose#5` · assertion · 22 词元  

> Using quasimap wall-crossing, the holomorphic anomaly equations for the formal quintic and some other examples have been proven in REF7.

```
Using quasimap wall-crossing , the holomorphic anomaly equations for the formal quintic and some other examples have been proven in REF7 .
```

**s25** · `prose#6` · assertion · 24 词元 ⚠ hyphen_affix  

> A second motivation is that the MATH23-stable quasimap invariants can be easier to compute in some cases, due to simpler domain curves.

```
A second motivation is that the MATH23-stable quasimap invariants can be easier to compute in some cases , due to simpler domain curves .
```

**s26** · `prose#6` · assertion · 24 词元  

> It has been used to prove the genus-MATH24 and genus-MATH25 mirror theorems for the quintic threefold REF8 (c.f. REF9).

```
It has been used to prove the genus-MATH 24 and genus-MATH 25 mirror theorems for the quintic threefold REF8 ( c.f. REF9 ) .
```

**s27** · `prose#6` · assertion · 11 词元  

> The situation is especially nice when the genus is MATH26.

```
The situation is especially nice when the genus is MATH26 .
```

**s28** · `prose#6` · assertion · 12 词元  

> In that case we consider the invariants with one marked point.

```
In that case we consider the invariants with one marked point .
```

**s29** · `prose#6` · assertion · 23 词元  

> For MATH27 in the left-most stable chamber, the domain curves are irreducible, and thus the moduli spaces are much simpler.

```
For MATH27 in the left-most stable chamber , the domain curves are irreducible , and thus the moduli spaces are much simpler .
```

**s30** · `prose#6` · assertion · 12 词元 ⚠ hyphen_affix  

> Those invariants can be easily computed in terms of the MATH28-function.

```
Those invariants can be easily computed in terms of the MATH28-function .
```

**s31** · `prose#6` · assertion · 19 词元  

> We hope this will be helpful for computing the genus-MATH29 invariants when the standard localization technique fails.

```
We hope this will be helpful for computing the genus-MATH 29 invariants when the standard localization technique fails .
```

**s32** · `prose#6` · assertion · 35 词元 ⚠ hyphen_affix  

> In the ongoing project REF10, we compute all the genus-MATH30 Gromov-Witten invariants for some MATH31-dimensional Calabi-Yau complete intersections in weighted projective spaces, to which the Quantum Lefschetz Theorem does not apply.

```
In the ongoing project REF10 , we compute all the genus-MATH 30 Gromov-Witten invariants for some MATH31-dimensional Calabi-Yau complete intersections in weighted projective spaces , to which the Quantum Lefschetz Theorem does not apply .
```

**s33** · `prose#7` · assertion · 15 词元  

> A third motivation is the Landau-Ginzburg/Calabi-Yau (LG/CY) correspondence.

```
A third motivation is the Landau-Ginzburg / Calabi-Yau ( LG / CY ) correspondence .
```

**s34** · `prose#7` · assertion · 41 词元  

> For the quintic threefold, the LG side (Fan-Jarvis-Ruan-Witten (FJRW) theory) and the CY side (Gromov-Witten theory) can be realized as two phases of the same Gauged Linear Sigma Model (GLSM) REF11.

```
For the quintic threefold , the LG side ( Fan-Jarvis-Ruan-Witten ( FJRW ) theory ) and the CY side ( Gromov-Witten theory ) can be realized as two phases of the same Gauged Linear Sigma Model ( GLSM ) REF11 .
```

**s35** · `prose#7` · assertion · 19 词元  

> The theory of quasimaps naturally interpolates between the two phases, where the FJRW theory corresponds to MATH32.

```
The theory of quasimaps naturally interpolates between the two phases , where the FJRW theory corresponds to MATH32 .
```

**s36** · `prose#7` · assertion · 14 词元  

> It is expected that the two phases are more closely related near MATH33.

```
It is expected that the two phases are more closely related near MATH33 .
```

**s37** · `prose#7` · assertion · 13 词元  

> This has been worked out in genus MATH34 and genus MATH35 REF12.

```
This has been worked out in genus MATH34 and genus MATH35 REF12 .
```

**s38** · `prose#8` · assertion · 15 词元  

> Finally, quasimap invariants naturally appear in the GLSM for more general targets REF13.

```
Finally , quasimap invariants naturally appear in the GLSM for more general targets REF13 .
```

**s39** · `prose#8` · assertion · 17 词元  

> Using quasimaps instead of stable maps gives more flexibility in the compactification of the moduli spaces.

```
Using quasimaps instead of stable maps gives more flexibility in the compactification of the moduli spaces .
```

### 5. Introduction > Overview > Relation to others' work

10 句，174 词元。

**s40** · `prose#9` · assertion · 15 词元  

> An explicit wall-crossing formula in all genera was conjectured in REF14 for non-orbifold targets.

```
An explicit wall-crossing formula in all genera was conjectured in REF14 for non-orbifold targets .
```

**s41** · `prose#9` · assertion · 9 词元  

> It has been proven in the following cases.

```
It has been proven in the following cases .
```

**s42** · `prose#10/item` · assertion · 13 词元  

> It has been proven for targets with a good torus action REF15.

```
It has been proven for targets with a good torus action REF15 .
```

**s43** · `prose#10/item` · assertion · 10 词元  

> This also includes the twisted theories for those targets.

```
This also includes the twisted theories for those targets .
```

**s44** · `prose#10/item` · assertion · 23 词元  

> In particular, it includes the genus-MATH36 theory of the vanishing locus of a section of a convex equivariant vector bundle.

```
In particular , it includes the genus-MATH 36 theory of the vanishing locus of a section of a convex equivariant vector bundle .
```

**s45** · `prose#11/item` · assertion · 15 词元  

> It has been proven in all genera for complete intersections in projective spaces REF16.

```
It has been proven in all genera for complete intersections in projective spaces REF16 .
```

**s46** · `prose#12/item` · assertion · 41 词元  

> During the preparation of this paper, the author learned that Jun Wang independently proved REF17 the genus-MATH37 wall-crossing formula for hypersurfaces in toric stacks for which convexity can fail, and used that to prove a mirror theorem.

```
During the preparation of this paper , the author learned that Jun Wang independently proved REF17 the genus-MATH 37 wall-crossing formula for hypersurfaces in toric stacks for which convexity can fail , and used that to prove a mirror theorem .
```

**s47** · `prose#13` · assertion · 20 词元  

> Motivated by the LG/CY correspondence, there are also similar wall-crossing results on the LG side REF18.

```
Motivated by the LG / CY correspondence , there are also similar wall-crossing results on the LG side REF18 .
```

**s48** · `prose#13` · assertion · 15 词元  

> The method in this paper also works in the setting of K-theoretic Gromov-Witten invariants.

```
The method in this paper also works in the setting of K-theoretic Gromov-Witten invariants .
```

**s49** · `prose#13` · assertion · 13 词元  

> We will prove the K-theoretic wall-crossing formula and its corollaries in REF19.

```
We will prove the K-theoretic wall-crossing formula and its corollaries in REF19 .
```

### 6. Introduction > Overview > Summary of the results

3 句，84 词元。

**s50** · `prose#14` · assertion · 20 词元  

> In this paper we prove the wall-crossing formula for all targets and in all genera (Theorem REF20).

```
In this paper we prove the wall-crossing formula for all targets and in all genera ( Theorem REF20 ) .
```

**s51** · `prose#14` · assertion · 32 词元 ⚠ hyphen_affix  

> In genus MATH38, we will also compute in terms of the MATH39-function the invariants with one marked point, for MATH40 in the left-most stable chamber (Theorem REF21).

```
In genus MATH38 , we will also compute in terms of the MATH39-function the invariants with one marked point , for MATH40 in the left-most stable chamber ( Theorem REF21 ) .
```

**s52** · `prose#14` · assertion · 32 词元 ⚠ hyphen_affix  

> Combining those, we prove that the quasimap MATH41-function lies on the Lagrangian cone of the Gromov-Witten theory (Theorem REF22), recovering and generalizing the classical mirror theorem REF23.

```
Combining those , we prove that the quasimap MATH41-function lies on the Lagrangian cone of the Gromov-Witten theory ( Theorem REF22 ) , recovering and generalizing the classical mirror theorem REF23 .
```

### 7. Introduction > The target space

14 句，223 词元。

**s53** · `prose#15` · assertion · 9 词元  

> Consider a "stacky" GIT quotient MATH42 where

```
Consider a " stacky " GIT quotient MATH42 where
```

**s54** · `prose#16/item` · assertion · 13 词元  

> MATH43 is an affine variety with at worst local complete intersection singularities,

```
MATH43 is an affine variety with at worst local complete intersection singularities ,
```

**s55** · `prose#17/item` · assertion · 14 词元  

> MATH44 is a reductive group acting on MATH45 (from the right),

```
MATH44 is a reductive group acting on MATH45 ( from the right ) ,
```

**s56** · `prose#18/item` · assertion · 24 词元 ⚠ hyphen_affix  

> MATH46 is character of MATH47 such that the MATH48-stable locus MATH49 is smooth, nonempty, and coincides with the MATH50-semistable locus MATH51.

```
MATH46 is character of MATH47 such that the MATH48-stable locus MATH49 is smooth , nonempty , and coincides with the MATH50-semistable locus MATH51 .
```

**s57** · `prose#19` · assertion · 13 词元  

> Replacing MATH52 by a multiple of itself does not change the quotient.

```
Replacing MATH52 by a multiple of itself does not change the quotient .
```

**s58** · `prose#20` · assertion · 23 词元 ⚠ hyphen_affix  

> Hence, without loss of generality we further assume that the ring MATH53 of invariants is generated by MATH54 as an MATH55-algebra.

```
Hence , without loss of generality we further assume that the ring MATH53 of invariants is generated by MATH54 as an MATH55-algebra .
```

**s59** · `prose#20` · assertion · 14 词元  

> Using a basis for MATH56 of size MATH57 we form the map MATH58.

```
Using a basis for MATH56 of size MATH57 we form the map MATH58 .
```

**s60** · `prose#20` · assertion · 19 词元 ⚠ hyphen_affix  

> The preimage of the origin in MATH59 is precisely MATH60, where MATH61 is the the MATH62-unstable locus.

```
The preimage of the origin in MATH59 is precisely MATH60 , where MATH61 is the the MATH62-unstable locus .
```

**s61** · `prose#20` · assertion · 28 词元  

> Taking the stable locus, REF24 induces a closed embedding MATH63, where MATH64 is the coarse moduli of MATH65, and MATH66 is the affine quotient.

```
Taking the stable locus , REF24 induces a closed embedding MATH63 , where MATH64 is the coarse moduli of MATH65 , and MATH66 is the affine quotient .
```

**s62** · `prose#20` · assertion · 11 词元  

> Thus MATH67 is a smooth proper Deligne-Mumford stack over MATH68.

```
Thus MATH67 is a smooth proper Deligne-Mumford stack over MATH68 .
```

**s63** · `prose#21` · assertion · 9 词元 ⚠ hyphen_affix  

> The MATH69-equivariant line bundle MATH70 descents to MATH71.

```
The MATH69-equivariant line bundle MATH70 descents to MATH71 .
```

**s64** · `prose#21` · assertion · 14 词元  

> The restriction of MATH72 to MATH73 is equal to the pullback of MATH74.

```
The restriction of MATH72 to MATH73 is equal to the pullback of MATH74 .
```

**s65** · `prose#21` · assertion · 19 词元  

> In particular, for any closed point MATH75, the stabilizer MATH76 of MATH77 acts trivially on MATH78.

```
In particular , for any closed point MATH75 , the stabilizer MATH76 of MATH77 acts trivially on MATH78 .
```

**s66** · `prose#21` · assertion · 13 词元  

> We refer to MATH79 as the polarization on MATH80 or on MATH81.

```
We refer to MATH79 as the polarization on MATH80 or on MATH81 .
```

### 8. Introduction > Twisted curves with trivialized gerbe markings

4 句，94 词元。

**s67** · `prose#22` · assertion · 27 词元  

> Throughout this paper, a curve without further specification will be a twisted curve with balanced nodes and trivialized gerbe markings (see e.g. REF25).

```
Throughout this paper , a curve without further specification will be a twisted curve with balanced nodes and trivialized gerbe markings ( see e.g. REF25 ) .
```

**s68** · `prose#22` · assertion · 40 词元  

> Thus a marking on a family of curves MATH82 is a closed substack MATH83 contained in the relative smooth locus, together with a section MATH84 of MATH85, such that MATH86 is a gerbe banded by some MATH87.

```
Thus a marking on a family of curves MATH82 is a closed substack MATH83 contained in the relative smooth locus , together with a section MATH84 of MATH85 , such that MATH86 is a gerbe banded by some MATH87 .
```

**s69** · `prose#22` · assertion · 18 词元  

> Note that this is slightly different from the convention in REF27, where the section is absent.

```
Note that this is slightly different from the convention in REF27 , where the section is absent .
```

**s70** · `prose#22` · assertion · 9 词元  

> See Section REF26 and REF28 for the comparison.

```
See Section REF26 and REF28 for the comparison .
```

### 9. Introduction > The moduli of $\epsilon$-stable quasimaps

24 句，439 词元。

**s71** · `prose#23` · assertion · 42 词元 ⚠ list_syntax  

> A quasimap MATH88 to MATH89 consists of a curve MATH90 with MATH91 marked points (or markings for short), together with a representable morphism MATH92 such that MATH93 is finite and disjoint from all the nodes and marked points.

```
A quasimap MATH88 to MATH89 consists of a curve MATH90 with MATH91 marked points ( or markings for short ) , together with a representable morphism MATH92 such that MATH93 is finite and disjoint from all the nodes and marked points .
```

**s72** · `prose#23` · assertion · 21 词元  

> Rigorously speaking, the notion of quasimaps depends not only on MATH94 but also on the stack MATH95, etc.

```
Rigorously speaking , the notion of quasimaps depends not only on MATH94 but also on the stack MATH95 , etc .
```

**s73** · `prose#23` · assertion · 12 词元  

> But we will just say quasimaps to MATH96, following REF29.

```
But we will just say quasimaps to MATH96 , following REF29 .
```

**s74** · `prose#23` · assertion · 11 词元  

> A point MATH97 is called a base point if MATH98.

```
A point MATH97 is called a base point if MATH98 .
```

**s75** · `prose#23` · assertion · 25 词元  

> The length of a base point MATH99, denoted by MATH100, is defined to be the length at MATH101 of the subscheme MATH102.

```
The length of a base point MATH99 , denoted by MATH100 , is defined to be the length at MATH101 of the subscheme MATH102 .
```

**s76** · `prose#24` · assertion · 20 词元 ⚠ constraint_from_trigger  

> The curve class of a quasimap MATH103 is the group homomorphism MATH104 defined by MATH105, for any MATH106.

```
The curve class of a quasimap MATH103 is the group homomorphism MATH104 defined by MATH105 , for any MATH106 .
```

**s77** · `prose#24` · assertion · 20 词元  

> A group homomorphism MATH107 is called an effective curve class if it is the curve class of some MATH108.

```
A group homomorphism MATH107 is called an effective curve class if it is the curve class of some MATH108 .
```

**s78** · `prose#24` · assertion · 11 词元 ⚠ list_syntax  

> The set of effective curve classes is denoted by MATH109.

```
The set of effective curve classes is denoted by MATH109 .
```

**s79** · `prose#24` · assertion · 17 词元  

> The degree of MATH110, or the degree of MATH111, is defined to be MATH112.

```
The degree of MATH110 , or the degree of MATH111 , is defined to be MATH112 .
```

**s80** · `prose#24` · assertion · 18 词元  

> We have suppressed MATH113 from the notation MATH114, since MATH115 will be fixed throughout this paper.

```
We have suppressed MATH113 from the notation MATH114 , since MATH115 will be fixed throughout this paper .
```

**s81** · `prose#24` · assertion · 29 词元  

> Note that MATH116 is indeed an integer since we have assumed that MATH117 has no monodromy at orbifold markings, by raising MATH118 to a multiple of itself.

```
Note that MATH116 is indeed an integer since we have assumed that MATH117 has no monodromy at orbifold markings , by raising MATH118 to a multiple of itself .
```

**s82** · `prose#25` · assertion · 15 词元  

> We adopt the following short-hand notation, which will be convenient in complicated formulas:

```
We adopt the following short-hand notation , which will be convenient in complicated formulas :
```

**s83** · `prose#26/item` · assertion · 4 词元  

> MATH119 means MATH120,

```
MATH119 means MATH120 ,
```

**s84** · `prose#27/item` · assertion · 6 词元  

> MATH121 means MATH122 and MATH123.

```
MATH121 means MATH122 and MATH123 .
```

**s85** · `prose#28` · assertion · 10 词元 ⚠ hyphen_affix、list_syntax  

> For MATH124, a quasimap MATH125 is called MATH126-stable if

```
For MATH124 , a quasimap MATH125 is called MATH126-stable if
```

**s86** · `prose#29/item` · assertion · 10 词元  

> for each base point MATH127, we have MATH128,

```
for each base point MATH127 , we have MATH128 ,
```

**s87** · `prose#30/item` · assertion · 31 词元 ⚠ binder_operator、hyphen_affix  

> the MATH129-line bundle MATH130 is positive, in the sense that it has a positive degree on each irreducible component of MATH131, where MATH132 is the log dualizing sheaf.

```
the MATH129-line bundle MATH130 is positive , in the sense that it has a positive degree on each irreducible component of MATH131 , where MATH132 is the log dualizing sheaf .
```

**s88** · `prose#31` · assertion · 13 词元  

> It is straightforward to define families of quasimaps over any scheme MATH133.

```
It is straightforward to define families of quasimaps over any scheme MATH133 .
```

**s89** · `prose#31` · definition · 22 词元 ⚠ hyphen_affix  

> We denote by MATH134 the moduli of genus-MATH135 MATH136-stable quasimaps to MATH137 of curve class MATH138 with MATH139 marked points.

```
We denote by MATH134 the moduli of genus-MATH 135 MATH136-stable quasimaps to MATH137 of curve class MATH138 with MATH139 marked points .
```

**s90** · `prose#31` · assertion · 25 词元  

> It is a Deligne-Mumford stack, proper over MATH140, with a perfect obstruction theoryREF30, which induces a virtual fundamental class MATH141.

```
It is a Deligne-Mumford stack , proper over MATH140 , with a perfect obstruction theoryREF 30 , which induces a virtual fundamental class MATH141 .
```

**s91** · `prose#31` · assertion · 20 词元  

> Throughout this paper, whenever the moduli space is empty, the virtual fundamental class is understood as MATH142.

```
Throughout this paper , whenever the moduli space is empty , the virtual fundamental class is understood as MATH142 .
```

**s92** · `prose#32` · assertion · 15 词元 ⚠ relation_chain  

> The space MATH143 of stability conditions is divided into chambers by the walls MATH144.

```
The space MATH143 of stability conditions is divided into chambers by the walls MATH144 .
```

**s93** · `prose#32` · assertion · 19 词元  

> When MATH145 varies within a chamber, the moduli space and its virtual fundamental class do not change.

```
When MATH145 varies within a chamber , the moduli space and its virtual fundamental class do not change .
```

**s94** · `prose#32` · assertion · 23 词元  

> When a wall is crossed, the change of the invariants will be given by a wall-crossing formula (Theorem REF31).

```
When a wall is crossed , the change of the invariants will be given by a wall-crossing formula ( Theorem REF31 ) .
```

### 10. Introduction > The state space and quasimap invariants

12 句，225 词元。

**s95** · `prose#33` · definition · 14 词元  

> Let MATH146 be the cyclotomic inertia stack of MATH147 (c.f. REF32).

```
Let MATH146 be the cyclotomic inertia stack of MATH147 ( c.f. REF32 ) .
```

**s96** · `prose#33` · assertion · 44 词元 ⚠ hyphen_affix、list_syntax  

> Recall that for any scheme MATH148, the groupoid of MATH149-points of MATH150 consists of triples MATH151, where MATH152 is a gerbe banded by MATH153, MATH154 is a representable morphism and MATH155 is a section of MATH156 (c.f. REF33).

```
Recall that for any scheme MATH148 , the groupoid of MATH149-points of MATH150 consists of triples MATH151 , where MATH152 is a gerbe banded by MATH153 , MATH154 is a representable morphism and MATH155 is a section of MATH156 ( c.f. REF33 ) .
```

**s97** · `prose#33` · assertion · 17 词元  

> Thus the restriction of the universal map to the markings gives rise to evaluation maps MATH157.

```
Thus the restriction of the universal map to the markings gives rise to evaluation maps MATH157 .
```

**s98** · `prose#33` · assertion · 25 词元  

> Although we will prove the wall-crossing formula in the Chow group, it is often convenient to consider the cohomology when forming generating series.

```
Although we will prove the wall-crossing formula in the Chow group , it is often convenient to consider the cohomology when forming generating series .
```

**s99** · `prose#33` · definition · 13 词元 ⚠ list_syntax  

> We define the state space to be the Chen-Ruan cohomology group MATH158.

```
We define the state space to be the Chen-Ruan cohomology group MATH158 .
```

**s100** · `prose#33` · definition · 16 词元  

> Let MATH159 be the locally constant function on MATH160 that takes value MATH161 on MATH162.

```
Let MATH159 be the locally constant function on MATH160 that takes value MATH161 on MATH162 .
```

**s101** · `prose#33` · definition · 14 词元  

> Let MATH163 be the canonical involution on MATH164 defined by inverting the banding.

```
Let MATH163 be the canonical involution on MATH164 defined by inverting the banding .
```

**s102** · `prose#33` · assertion · 13 词元 ⚠ binder_operator  

> In this paper we use the pairing on MATH165 defined by MATH166.

```
In this paper we use the pairing on MATH165 defined by MATH166 .
```

**s103** · `prose#33` · assertion · 28 词元 ⚠ binder_operator、list_syntax  

> For any Chen-Ruan cohomology classes MATH167 and non-negative integers MATH168, we define the quasimap invariants with descendants MATH169, where MATH170 is the forgetful morphism MATH171.

```
For any Chen-Ruan cohomology classes MATH167 and non-negative integers MATH168 , we define the quasimap invariants with descendants MATH169 , where MATH170 is the forgetful morphism MATH171 .
```

**s104** · `prose#33` · assertion · 12 词元  

> When MATH172 is a point, we get a rational number.

```
When MATH172 is a point , we get a rational number .
```

**s105** · `prose#34` · assertion · 17 词元  

> For simplicity of the notation, from now on we assume that MATH173 is a point.

```
For simplicity of the notation , from now on we assume that MATH173 is a point .
```

**s106** · `prose#34` · assertion · 12 词元  

> The theorems hold true in general and the proofs are verbatim.

```
The theorems hold true in general and the proofs are verbatim .
```

### 11. Introduction > Comparison with the state space in

9 句，139 词元。

**s107** · `prose#35` · assertion · 22 词元  

> In REF34, the state space was defined as MATH174, where MATH175 is the rigidified cyclotomic inertia stack of MATH176.

```
In REF34 , the state space was defined as MATH174 , where MATH175 is the rigidified cyclotomic inertia stack of MATH176 .
```

**s108** · `prose#35` · assertion · 21 词元  

> We need to specify an isomorphism between MATH177 and MATH178 in order to compare our results to those in REF35.

```
We need to specify an isomorphism between MATH177 and MATH178 in order to compare our results to those in REF35 .
```

**s109** · `prose#35` · definition · 7 词元  

> Let MATH179 be the natural projection.

```
Let MATH179 be the natural projection .
```

**s110** · `prose#35` · assertion · 13 词元 ⚠ hyphen_affix  

> Then the pushforward of our MATH180-function is the one defined in REF36.

```
Then the pushforward of our MATH180-function is the one defined in REF36 .
```

**s111** · `prose#35` · assertion · 14 词元 ⚠ hyphen_affix  

> In other words, when comparing the MATH181-functions we identify MATH182 with MATH183.

```
In other words , when comparing the MATH181-functions we identify MATH182 with MATH183 .
```

**s112** · `prose#35` · assertion · 19 词元  

> The advantage of this identification is that the correlators REF37 will be the same as those in REF42.

```
The advantage of this identification is that the correlators REF37 will be the same as those in REF42 .
```

**s113** · `prose#35` · assertion · 11 词元  

> The pairing in REF43 also corresponds to the pairing REF38.

```
The pairing in REF43 also corresponds to the pairing REF38 .
```

**s114** · `prose#35` · assertion · 18 词元  

> Thus, Theorem REF39 and Theorem REF40 do not change when interpreted using the definitions in REF44.

```
Thus , Theorem REF39 and Theorem REF40 do not change when interpreted using the definitions in REF44 .
```

**s115** · `prose#35` · assertion · 14 词元  

> While for Theorem REF41, one needs to replace the MATH184 by MATH185.

```
While for Theorem REF41 , one needs to replace the MATH184 by MATH185 .
```

### 12. Introduction > The $\psi$-classes at orbifold markings

5 句，88 词元。

**s116** · `prose#36` · assertion · 15 词元 ⚠ hyphen_affix  

> We will often use the orbifold MATH186-classes, which we will denote by MATH187.

```
We will often use the orbifold MATH186-classes , which we will denote by MATH187 .
```

**s117** · `prose#36` · assertion · 19 词元 ⚠ hyphen_affix  

> The orbifold MATH188-classes are the first Chern classes of the orbifold relative cotangent bundle along the orbifold markings.

```
The orbifold MATH188-classes are the first Chern classes of the orbifold relative cotangent bundle along the orbifold markings .
```

**s118** · `prose#36` · assertion · 24 词元  

> This makes sense because the markings have canonical sections, using which we can pullback those relative cotangent bundles to the moduli space.

```
This makes sense because the markings have canonical sections , using which we can pullback those relative cotangent bundles to the moduli space .
```

**s119** · `prose#36` · definition · 12 词元 ⚠ hyphen_affix  

> We denote the MATH189-classes of the associated coarse curves by MATH190.

```
We denote the MATH189-classes of the associated coarse curves by MATH190 .
```

**s120** · `prose#36` · assertion · 18 词元 ⚠ hyphen_affix  

> The two MATH191-classes are related by MATH192, if the marking is a gerbe banded by MATH193.

```
The two MATH191-classes are related by MATH192 , if the marking is a gerbe banded by MATH193 .
```

### 13. Introduction > Virtual localization

7 句，105 词元。

**s121** · `prose#37` · assertion · 11 词元 ⚠ hyphen_affix  

> A key tool is the MATH194-localization of virtual cycles REF45.

```
A key tool is the MATH194-localization of virtual cycles REF45 .
```

**s122** · `prose#37` · assertion · 21 词元  

> We will use the version in REF46, which only requires that the virtual normal bundle has a global resolution.

```
We will use the version in REF46 , which only requires that the virtual normal bundle has a global resolution .
```

**s123** · `prose#37` · assertion · 6 词元  

> This can be easily verified.

```
This can be easily verified .
```

**s124** · `prose#38` · assertion · 16 词元  

> We will use MATH195 to denote the equivariant parameter, i.e. the generator of MATH196.

```
We will use MATH195 to denote the equivariant parameter , i.e. the generator of MATH196 .
```

**s125** · `prose#38` · definition · 9 词元  

> We denote by MATH197 the equivariant Euler class.

```
We denote by MATH197 the equivariant Euler class .
```

**s126** · `prose#38` · assertion · 18 词元  

> We make the convention that MATH198, where MATH199 is the standard representation of MATH200 on MATH201.

```
We make the convention that MATH198 , where MATH199 is the standard representation of MATH200 on MATH201 .
```

**s127** · `prose#39` · assertion · 24 词元 ⚠ hyphen_affix  

> When we have a MATH202-action on some space, a fixed-point component means a union of several connected components of the fixed-point locus.

```
When we have a MATH202-action on some space , a fixed-point component means a union of several connected components of the fixed-point locus .
```

### 14. Introduction > More conventions and notation

10 句，119 词元。

**s128** · `prose#40` · assertion · 10 词元  

> We make more conventions before stating the main theorems.

```
We make more conventions before stating the main theorems .
```

**s129** · `prose#41` · assertion · 9 词元  

> We work over MATH203 through out the paper.

```
We work over MATH203 through out the paper .
```

**s130** · `prose#41` · assertion · 17 词元  

> Hence all Deligne-Mumford stacks are tame and cyclotomic inertia stacks are the same as inertia stacks.

```
Hence all Deligne-Mumford stacks are tame and cyclotomic inertia stacks are the same as inertia stacks .
```

**s131** · `prose#41` · assertion · 8 词元  

> All schemes/stacks are locally noetherian.

```
All schemes / stacks are locally noetherian .
```

**s132** · `prose#41` · assertion · 13 词元 ⚠ hyphen_affix  

> Chow groups and (co)homology groups are always with MATH204-coefficients.

```
Chow groups and ( co ) homology groups are always with MATH204-coefficients .
```

**s133** · `prose#41` · assertion · 14 词元  

> A curve is always a twisted curve with balanced nodes unless otherwise specified.

```
A curve is always a twisted curve with balanced nodes unless otherwise specified .
```

**s134** · `prose#41` · assertion · 18 词元  

> We will omit the usual "MATH205" from our notation, which means "twisted".

```
We will omit the usual " MATH205 " from our notation , which means " twisted " .
```

**s135** · `prose#42` · assertion · 12 词元  

> We will use various truncation operations on formal series in MATH206.

```
We will use various truncation operations on formal series in MATH206 .
```

**s136** · `prose#42` · definition · 8 词元 ⚠ binder_operator  

> Let MATH207 be a formal Laurent series.

```
Let MATH207 be a formal Laurent series .
```

**s137** · `prose#42` · assertion · 10 词元 ⚠ binder_operator  

> Then MATH208, MATH209, and MATH210, etc.

```
Then MATH208 , MATH209 , and MATH210 , etc .
```

### 15. Introduction > The $I$-function

23 句，390 词元。

**s138** · `prose#43` · assertion · 23 词元 ⚠ hyphen_affix  

> To state the wall-crossing theorem, we need to introduce the MATH211-function, which is defined via localization on the graph space.

```
To state the wall-crossing theorem , we need to introduce the MATH211-function , which is defined via localization on the graph space .
```

**s139** · `prose#43` · assertion · 12 词元  

> We only need a special case of the definition in REF47.

```
We only need a special case of the definition in REF47 .
```

**s140** · `prose#43` · assertion · 15 词元 ⚠ relation_chain  

> Given an effective curve class MATH212, choose MATH213 and MATH214 such that MATH215.

```
Given an effective curve class MATH212 , choose MATH213 and MATH214 such that MATH215 .
```

**s141** · `prose#43` · assertion · 18 词元  

> We view MATH216 as the GIT quotient MATH217 polarized by the character of MATH218 given by MATH219.

```
We view MATH216 as the GIT quotient MATH217 polarized by the character of MATH218 given by MATH219 .
```

**s142** · `prose#43` · definition · 8 词元 ⚠ list_syntax  

> Define the graph space to be MATH220.

```
Define the graph space to be MATH220 .
```

**s143** · `prose#43` · assertion · 36 词元  

> Thus it parametrizes quasimaps to MATH221 such that the quasimap to MATH222 is an actual map, and the domain curve has a unique rational tail, whose coarse moduli is mapped isomorphically onto MATH223.

```
Thus it parametrizes quasimaps to MATH221 such that the quasimap to MATH222 is an actual map , and the domain curve has a unique rational tail , whose coarse moduli is mapped isomorphically onto MATH223 .
```

**s144** · `prose#43` · assertion · 12 词元  

> Thus it is independent of the choice of MATH224 and MATH225.

```
Thus it is independent of the choice of MATH224 and MATH225 .
```

**s145** · `prose#43` · definition · 8 词元  

> We denote the unique marking by MATH226.

```
We denote the unique marking by MATH226 .
```

**s146** · `prose#43` · assertion · 9 词元 ⚠ hyphen_affix、relation_chain  

> Consider the MATH227-action on MATH228 given by MATH229.

```
Consider the MATH227-action on MATH228 given by MATH229 .
```

**s147** · `prose#43` · assertion · 13 词元 ⚠ hyphen_affix  

> Thus the tangent space at MATH230 is isomorphic to the standard MATH231-representation.

```
Thus the tangent space at MATH230 is isomorphic to the standard MATH231-representation .
```

**s148** · `prose#43` · assertion · 7 词元  

> This induces an action on MATH232.

```
This induces an action on MATH232 .
```

**s149** · `prose#43` · assertion · 42 词元 ⚠ hyphen_affix  

> There is a distinguished fixed-point component MATH233 consisting of MATH234-fixed quasimaps such that the marking MATH235 is mapped to MATH236, while the entire class MATH237 lies over MATH238, which means that MATH239 is a base point of length MATH240.

```
There is a distinguished fixed-point component MATH233 consisting of MATH234-fixed quasimaps such that the marking MATH235 is mapped to MATH236 , while the entire class MATH237 lies over MATH238 , which means that MATH239 is a base point of length MATH240 .
```

**s150** · `prose#43` · assertion · 17 词元  

> By REF48, MATH241 has a virtual fundamental class MATH242 and a virtual normal bundle MATH243.

```
By REF48 , MATH241 has a virtual fundamental class MATH242 and a virtual normal bundle MATH243 .
```

**s151** · `prose#44` · assertion · 7 词元  

> We now introduce some generating series.

```
We now introduce some generating series .
```

**s152** · `prose#44` · definition · 7 词元 ⚠ binder_operator、relation_chain  

> Let MATH244 be the Novikov ring.

```
Let MATH244 be the Novikov ring .
```

**s153** · `prose#44` · definition · 21 词元  

> Let MATH245 be the evaluation map at MATH246 composed with the involution MATH247 on MATH248 (c.f.REF49).

```
Let MATH245 be the evaluation map at MATH246 composed with the involution MATH247 on MATH248 ( c. f. REF49 ) .
```

**s154** · `definition#45` · definition · 4 词元 ⚠ binder_operator  

> We define MATH249.

```
We define MATH249 .
```

**s155** · `remark#46` · assertion · 12 词元 ⚠ hyphen_affix  

> The "MATH250" means the completion in the MATH251-adic topology.

```
The " MATH250 " means the completion in the MATH251-adic topology .
```

**s156** · `remark#46` · assertion · 31 词元  

> Thus the coefficient of each MATH252 is an element in MATH253, carrying the information of quasimaps from a parameterized (orbifold) MATH254 to MATH255 of curve class MATH256.

```
Thus the coefficient of each MATH252 is an element in MATH253 , carrying the information of quasimaps from a parameterized ( orbifold ) MATH254 to MATH255 of curve class MATH256 .
```

**s157** · `remark#46` · assertion · 20 词元  

> The factor MATH257 is introduced to cancel the equivariant Euler class of the deformation space of the unique marking.

```
The factor MATH257 is introduced to cancel the equivariant Euler class of the deformation space of the unique marking .
```

**s158** · `remark#46` · assertion · 7 词元  

> Recall the MATH258 from Section REF50.

```
Recall the MATH258 from Section REF50 .
```

**s159** · `remark#46` · assertion · 36 词元  

> One copy of MATH259 is introduced in the formula above because our markings are trivialized gerbes (c.f. Section REF51), the other is introduced because there is already such a factor in REF52.

```
One copy of MATH259 is introduced in the formula above because our markings are trivialized gerbes ( c.f. Section REF51 ) , the other is introduced because there is already such a factor in REF52 .
```

**s160** · `prose#47` · definition · 25 词元  

> We define MATH260 to be the coefficient of MATH261 in MATH262, where MATH263 means the truncation by taking only nonnegative powers of MATH264.

```
We define MATH260 to be the coefficient of MATH261 in MATH262 , where MATH263 means the truncation by taking only nonnegative powers of MATH264 .
```

### 16. Introduction > The higher-genus wall-crossing formula

22 句，387 词元。

**s161** · `prose#48` · definition · 6 词元  

> Let MATH265 be a wall.

```
Let MATH265 be a wall .
```

**s162** · `prose#48` · definition · 14 词元  

> Let MATH266 be stability conditions in the two adjacent chambers separated by MATH267.

```
Let MATH266 be stability conditions in the two adjacent chambers separated by MATH267 .
```

**s163** · `prose#48` · assertion · 23 词元  

> Fix the curve class MATH268 of degree MATH269, the genus MATH270 and the number of markings MATH271, such that MATH272.

```
Fix the curve class MATH268 of degree MATH269 , the genus MATH270 and the number of markings MATH271 , such that MATH272 .
```

**s164** · `prose#48` · assertion · 14 词元  

> We would like to compare the two virtual fundamental classes MATH273 and MATH274.

```
We would like to compare the two virtual fundamental classes MATH273 and MATH274 .
```

**s165** · `prose#48` · assertion · 12 词元 ⚠ list_syntax  

> In general we do not have a natural contraction map MATH275.

```
In general we do not have a natural contraction map MATH275 .
```

**s166** · `prose#48` · assertion · 46 词元 ⚠ diagram  

> Instead we have MATH276, where the MATH277's are defined by composing the quasimap with REF53 and forgetting the orbifold structure of the domain curves, and MATH278 is defined by contracting all the degree-MATH279 rational tails to length-MATH280 base points.

```
Instead we have MATH276 , where the MATH277 ' s are defined by composing the quasimap with REF53 and forgetting the orbifold structure of the domain curves , and MATH278 is defined by contracting all the degree-MATH 279 rational tails to length-MATH 280 base points .
```

**s167** · `prose#48` · assertion · 7 词元  

> See REF54 for the precise definition.

```
See REF54 for the precise definition .
```

**s168** · `prose#48` · assertion · 15 词元  

> We will pushforward the two virtual fundamental classes to MATH281 and compare them there.

```
We will pushforward the two virtual fundamental classes to MATH281 and compare them there .
```

**s169** · `prose#49` · definition · 19 词元 ⚠ list_syntax  

> Let MATH282 be the map that replaces the last MATH283 markings by base points of length MATH284 REF55.

```
Let MATH282 be the map that replaces the last MATH283 markings by base points of length MATH284 REF55 .
```

**s170** · `thm:Chow-version` · assertion · 31 词元 ⚠ binder_operator、hyphen_affix  

> Assuming that MATH285, we have MATH286 in MATH287, where MATH288 runs through all the MATH289-tuples of effective curve classes MATH290 such that MATH291 and MATH292 for all MATH293.

```
Assuming that MATH285 , we have MATH286 in MATH287 , where MATH288 runs through all the MATH289-tuples of effective curve classes MATH290 such that MATH291 and MATH292 for all MATH293 .
```

**s171** · `prose#51` · assertion · 6 词元  

> The non-orbifold case is REF56.

```
The non-orbifold case is REF56 .
```

**s172** · `remark#52` · assertion · 17 词元 ⚠ binder_operator  

> First, the equation remains true after capping both sides with any MATH294, for MATH295.

```
First , the equation remains true after capping both sides with any MATH294 , for MATH295 .
```

**s173** · `remark#52` · assertion · 35 词元  

> This is because all the maps involved in the theorem commute with the evaluation maps at the first MATH296 markings, and induce isomorphisms of the relative cotangent spaces at the first MATH297 markings.

```
This is because all the maps involved in the theorem commute with the evaluation maps at the first MATH296 markings , and induce isomorphisms of the relative cotangent spaces at the first MATH297 markings .
```

**s174** · `remark#52` · assertion · 9 词元  

> Hence the claim follows from the projection formula.

```
Hence the claim follows from the projection formula .
```

**s175** · `remark#52` · assertion · 29 词元  

> Second, one can take the cycle map from the Chow groups to the homology groups and get a (co)homological version of the wall-crossing formula.

```
Second , one can take the cycle map from the Chow groups to the homology groups and get a ( co ) homological version of the wall-crossing formula .
```

**s176** · `prose#53` · assertion · 27 词元  

> We now derived a numerical version of the wall-crossing formula by pushing forward the relation REF57 to a point (assuming MATH298 is a point).

```
We now derived a numerical version of the wall-crossing formula by pushing forward the relation REF57 to a point ( assuming MATH298 is a point ) .
```

**s177** · `prose#54` · definition · 18 词元 ⚠ binder_operator  

> Let MATH299 be generic and we define MATH300, where the unstable terms are interpreted as zero.

```
Let MATH299 be generic and we define MATH300 , where the unstable terms are interpreted as zero .
```

**s178** · `prose#54` · assertion · 12 词元  

> These are viewed as formal functions near the origin of MATH301.

```
These are viewed as formal functions near the origin of MATH301 .
```

**s179** · `prose#54` · definition · 3 词元 ⚠ binder_operator  

> Define MATH302.

```
Define MATH302 .
```

**s180** · `prose#54` · assertion · 17 词元  

> By repeatedly applying Theorem REF58 to cross the all the walls contained in MATH303, we obtain

```
By repeatedly applying Theorem REF58 to cross the all the walls contained in MATH303 , we obtain
```

**s181** · `cor:higher-genus-numerical` · assertion · 10 词元 ⚠ constraint_from_trigger  

> For MATH304 and any MATH305, we have MATH306.

```
For MATH304 and any MATH305 , we have MATH306 .
```

**s182** · `cor:higher-genus-numerical` · assertion · 17 词元 ⚠ constraint_from_trigger  

> For MATH307, the same equation holds true modulo the constant and linear terms in MATH308.

```
For MATH307 , the same equation holds true modulo the constant and linear terms in MATH308 .
```

### 17. Introduction > The genus-$0$ wall-crossing formula

14 句，155 词元。

**s183** · `prose#56` · definition · 6 词元 ⚠ relation_chain  

> Let MATH309 be as before.

```
Let MATH309 be as before .
```

**s184** · `prose#56` · assertion · 8 词元 ⚠ relation_chain  

> We consider the case MATH310 and MATH311.

```
We consider the case MATH310 and MATH311 .
```

**s185** · `prose#56` · assertion · 13 词元  

> In this case MATH312 is empty and Theorem REF59 does not apply.

```
In this case MATH312 is empty and Theorem REF59 does not apply .
```

**s186** · `prose#56` · assertion · 14 词元 ⚠ hyphen_affix  

> Instead, the MATH313-stable quasimap invariants can be computed directly and we will prove

```
Instead , the MATH313-stable quasimap invariants can be computed directly and we will prove
```

**s187** · `thm:genus-0-special-case` · assertion · 7 词元  

> For MATH314, we have MATH315.

```
For MATH314 , we have MATH315 .
```

**s188** · `prose#58` · assertion · 9 词元  

> We now combine Theorem REF60 and Theorem REF61.

```
We now combine Theorem REF60 and Theorem REF61 .
```

**s189** · `prose#58` · assertion · 6 词元 ⚠ binder_operator  

> First define MATH316 by MATH317.

```
First define MATH316 by MATH317 .
```

**s190** · `prose#58` · assertion · 5 词元  

> Thus MATH318 for MATH319.

```
Thus MATH318 for MATH319 .
```

**s191** · `prose#58` · definition · 18 词元  

> Let MATH320 be a basis for MATH321 and MATH322 be its dual basis under the pairing REF62.

```
Let MATH320 be a basis for MATH321 and MATH322 be its dual basis under the pairing REF62 .
```

**s192** · `prose#58` · assertion · 20 词元 ⚠ binder_operator、hyphen_affix  

> For generic MATH323, we define the big MATH324-function MATH325, where the unstable terms are interpreted as zero.

```
For generic MATH323 , we define the big MATH324-function MATH325 , where the unstable terms are interpreted as zero .
```

**s193** · `prose#58` · assertion · 11 词元 ⚠ binder_operator  

> More generally, for generic MATH326, we define MATH327.

```
More generally , for generic MATH326 , we define MATH327 .
```

**s194** · `prose#58` · assertion · 9 词元  

> We will prove the following in Section REF63.

```
We will prove the following in Section REF63 .
```

**s195** · `thm:big-J-general` · assertion · 6 词元  

> For any MATH328, MATH329.

```
For any MATH328 , MATH329 .
```

**s196** · `prose#60` · assertion · 23 词元 ⚠ list_syntax、relation_chain  

> Setting MATH330, we see that MATH331 is on the Lagrangian cone of the Gromov-Witten theory of MATH332 (c.f. REF64).

```
Setting MATH330 , we see that MATH331 is on the Lagrangian cone of the Gromov-Witten theory of MATH332 ( c.f. REF64 ) .
```

### 18. Introduction > Idea of the proof

42 句，912 词元。

**s197** · `prose#61` · assertion · 34 词元 ⚠ hyphen_affix  

> The main idea is to construct a "master space" with a MATH333-action such that the fixed-point components are closely related to the moduli spaces that appear in the wall-crossing formula REF65.

```
The main idea is to construct a " master space " with a MATH333-action such that the fixed-point components are closely related to the moduli spaces that appear in the wall-crossing formula REF65 .
```

**s198** · `prose#62` · assertion · 31 词元  

> Geometrically, when a wall MATH334 is crossed from the right to the left, degree-MATH335 rational tails (Definition REF66) are replaced by length-MATH336 base points.

```
Geometrically , when a wall MATH334 is crossed from the right to the left , degree-MATH 335 rational tails ( Definition REF66 ) are replaced by length-MATH 336 base points .
```

**s199** · `prose#62` · assertion · 17 词元  

> We consider quasimaps that may have both degree-MATH337 rational tails and length-MATH338 base points.

```
We consider quasimaps that may have both degree-MATH 337 rational tails and length-MATH 338 base points .
```

**s200** · `prose#62` · assertion · 17 词元  

> A degree-MATH339 rational tail containing a length-MATH340 base point may have infinitely many automorphisms.

```
A degree-MATH 339 rational tail containing a length-MATH 340 base point may have infinitely many automorphisms .
```

**s201** · `prose#62` · assertion · 8 词元  

> Hence those quasimaps form an Artin stack.

```
Hence those quasimaps form an Artin stack .
```

**s202** · `prose#62` · assertion · 32 词元 ⚠ hyphen_affix  

> Motivated by the work of Thaddeus REF67, we will form a MATH341-bundle over that Artin stack such that the automorphism groups of the rational tails act nontrivially on the fibers.

```
Motivated by the work of Thaddeus REF67 , we will form a MATH341-bundle over that Artin stack such that the automorphism groups of the rational tails act nontrivially on the fibers .
```

**s203** · `prose#62` · assertion · 24 词元 ⚠ hyphen_affix  

> Then we hope that some open substack of that MATH342-bundle will be a proper Deligne-Mumford stack, which will be our master space.

```
Then we hope that some open substack of that MATH342-bundle will be a proper Deligne-Mumford stack , which will be our master space .
```

**s204** · `prose#62` · assertion · 34 词元  

> Since when the curve has more than one rational tails, the automorphism group may be larger than MATH343, some virtual blowups have to be introduced at the beginning of this construction.

```
Since when the curve has more than one rational tails , the automorphism group may be larger than MATH343 , some virtual blowups have to be introduced at the beginning of this construction .
```

**s205** · `prose#63` · definition · 17 词元 ⚠ hyphen_affix  

> Let us ignore the virtual blowups for the moment and describe the MATH344-bundle and the MATH345-action.

```
Let us ignore the virtual blowups for the moment and describe the MATH344-bundle and the MATH345-action .
```

**s206** · `prose#63` · assertion · 37 词元 ⚠ hyphen_affix  

> Roughly speaking, the MATH346-bundle is constructed by adding the choice of a MATH347 to the moduli problem, where MATH348 are the infinitesimal smoothings of the nodes that lie on the degree-MATH349 rational tails.

```
Roughly speaking , the MATH346-bundle is constructed by adding the choice of a MATH347 to the moduli problem , where MATH348 are the infinitesimal smoothings of the nodes that lie on the degree-MATH 349 rational tails .
```

**s207** · `prose#63` · assertion · 12 词元  

> We will call this MATH350 the calibration (Section REF68).

```
We will call this MATH350 the calibration ( Section REF68 ) .
```

**s208** · `prose#63` · assertion · 12 词元 ⚠ hyphen_affix  

> The MATH351-action on the master space is defined by scaling MATH352.

```
The MATH351-action on the master space is defined by scaling MATH352 .
```

**s209** · `prose#63` · assertion · 21 词元 ⚠ hyphen_affix  

> We then take an open substack by requiring that the quasimap is MATH353-stable when MATH354, and MATH355-stable when MATH356.

```
We then take an open substack by requiring that the quasimap is MATH353-stable when MATH354 , and MATH355-stable when MATH356 .
```

**s210** · `prose#64` · assertion · 23 词元 ⚠ hyphen_affix  

> We describe some typical orbits and their closures, in order to illustrate how the MATH357-action relates rational tails to base points.

```
We describe some typical orbits and their closures , in order to illustrate how the MATH357-action relates rational tails to base points .
```

**s211** · `prose#64` · assertion · 15 词元 ⚠ hyphen_affix  

> First consider an MATH358-stable quasimap with only one degree-MATH359 rational tail and MATH360.

```
First consider an MATH358-stable quasimap with only one degree-MATH 359 rational tail and MATH360 .
```

**s212** · `prose#64` · assertion · 15 词元  

> This is not a fixed point and we study the closure of its orbit.

```
This is not a fixed point and we study the closure of its orbit .
```

**s213** · `prose#64` · assertion · 41 词元 ⚠ constraint_from_trigger、hyphen_affix  

> As MATH361, we have the MATH362-stable quasimap with MATH363; as MATH364, we are forced to "reparametrize" the degree-MATH365 rational tail to keep MATH366 away from MATH367, since we have imposed MATH368-stability when MATH369.

```
As MATH361 , we have the MATH362-stable quasimap with MATH363 ; as MATH364 , we are forced to " reparametrize " the degree-MATH 365 rational tail to keep MATH366 away from MATH367 , since we have imposed MATH368-stability when MATH369 .
```

**s214** · `prose#64` · assertion · 13 词元  

> This will create a length-MATH370 base point on that rational tail.

```
This will create a length-MATH 370 base point on that rational tail .
```

**s215** · `prose#64` · assertion · 20 词元  

> Thus the limit lands in a fixed-point component that will contribute to the correction terms in the wall-crossing formula.

```
Thus the limit lands in a fixed-point component that will contribute to the correction terms in the wall-crossing formula .
```

**s216** · `prose#64` · assertion · 20 词元  

> Note that MATH371 acts nontrivially on that rational tail, fixing the unique node and the unique base point.

```
Note that MATH371 acts nontrivially on that rational tail , fixing the unique node and the unique base point .
```

**s217** · `prose#64` · assertion · 20 词元 ⚠ hyphen_affix  

> That is how the small MATH372-function, defined via localization on graph spaces, comes into the wall-crossing formula.

```
That is how the small MATH372-function , defined via localization on graph spaces , comes into the wall-crossing formula .
```

**s218** · `prose#64` · assertion · 15 词元 ⚠ hyphen_affix  

> Then consider an MATH373-stable quasimap with only one length-MATH374 base point and MATH375.

```
Then consider an MATH373-stable quasimap with only one length-MATH 374 base point and MATH375 .
```

**s219** · `prose#64` · assertion · 39 词元 ⚠ constraint_from_trigger、hyphen_affix  

> As MATH376, we get an MATH377-stable quasimap with MATH378; as MATH379, we are forced to "bubble" a rational tail from the length-MATH380 base point in order to keep MATH381 away from MATH382.

```
As MATH376 , we get an MATH377-stable quasimap with MATH378 ; as MATH379 , we are forced to " bubble " a rational tail from the length-MATH 380 base point in order to keep MATH381 away from MATH382 .
```

**s220** · `prose#64` · assertion · 17 词元  

> Again this will produce a length-MATH383 rational tail which contains a length-MATH384 base point.

```
Again this will produce a length-MATH 383 rational tail which contains a length-MATH 384 base point .
```

**s221** · `prose#65` · assertion · 16 词元  

> The picture is more complicated when we have more than one degree-MATH385 rational tails.

```
The picture is more complicated when we have more than one degree-MATH 385 rational tails .
```

**s222** · `prose#65` · assertion · 21 词元  

> In this case we need to decide which one to "reparametrize", and to create base points on.

```
In this case we need to decide which one to " reparametrize " , and to create base points on .
```

**s223** · `prose#65` · assertion · 18 词元 ⚠ hyphen_affix  

> This issue is resolved by blowing up the Artin stack of weighted curves before introducing the MATH386-bundle.

```
This issue is resolved by blowing up the Artin stack of weighted curves before introducing the MATH386-bundle .
```

**s224** · `prose#65` · assertion · 28 词元  

> For the properness of the master space, we need to carefully choose the stability condition to guarantee the desired existence and uniqueness of the orbit limits.

```
For the properness of the master space , we need to carefully choose the stability condition to guarantee the desired existence and uniqueness of the orbit limits .
```

**s225** · `prose#65` · assertion · 12 词元  

> Say we have two degree-MATH387 rational tails MATH388 and MATH389.

```
Say we have two degree-MATH 387 rational tails MATH388 and MATH389 .
```

**s226** · `prose#65` · assertion · 10 词元  

> Then the blowup amounts to introducing the datum MATH390.

```
Then the blowup amounts to introducing the datum MATH390 .
```

**s227** · `prose#65` · assertion · 70 词元  

> The stability condition is chosen so that when MATH391, we are forced to "reparametrize" MATH392 but not MATH393 (thus in the limit as MATH394, we have a length-MATH395 base point on MATH396 but not on MATH397); when MATH398, we "reparametrize" MATH399 but not MATH400; otherwise, we "reparametrize" MATH401 and MATH402 simultaneously at equal speed.

```
The stability condition is chosen so that when MATH391 , we are forced to " reparametrize " MATH392 but not MATH393 ( thus in the limit as MATH394 , we have a length-MATH 395 base point on MATH396 but not on MATH397 ) ; when MATH398 , we " reparametrize " MATH399 but not MATH400 ; otherwise , we " reparametrize " MATH401 and MATH402 simultaneously at equal speed .
```

**s228** · `prose#65` · assertion · 16 词元  

> Note that in the last case, MATH403 is an isomorphism between MATH404 and MATH405.

```
Note that in the last case , MATH403 is an isomorphism between MATH404 and MATH405 .
```

**s229** · `prose#65` · assertion · 8 词元  

> Thus "equal speed" makes sense.

```
Thus " equal speed " makes sense .
```

**s230** · `prose#65` · assertion · 14 词元  

> Therefore we call this additional datum coming from blowups the "entanglement".

```
Therefore we call this additional datum coming from blowups the " entanglement " .
```

**s231** · `prose#66` · assertion · 14 词元  

> The construction becomes more involved when there are more degree-MATH406 rational tails.

```
The construction becomes more involved when there are more degree-MATH 406 rational tails .
```

**s232** · `prose#66` · assertion · 15 词元  

> Section REF69 is devoted to the study of this construction and its geometric properties.

```
Section REF69 is devoted to the study of this construction and its geometric properties .
```

**s233** · `prose#66` · assertion · 22 词元  

> After carefully choosing the stability condition in Section REF70, we prove the properness of the master space in Section REF71.

```
After carefully choosing the stability condition in Section REF70 , we prove the properness of the master space in Section REF71 .
```

**s234** · `prose#66` · assertion · 18 词元  

> Thus the standard virtual localization technique gives us relations among the fixed-point components (Section REF72).

```
Thus the standard virtual localization technique gives us relations among the fixed-point components ( Section REF72 ) .
```

**s235** · `prose#66` · assertion · 23 词元  

> This is almost the desired formula, except that the blowups have changed the boundary divisors in the moduli of weighted curves.

```
This is almost the desired formula , except that the blowups have changed the boundary divisors in the moduli of weighted curves .
```

**s236** · `prose#66` · assertion · 17 词元  

> Finally in Section REF73 we deal with the boundary divisors and prove the desired wall-crossing formula.

```
Finally in Section REF73 we deal with the boundary divisors and prove the desired wall-crossing formula .
```

**s237** · `prose#66` · assertion · 39 词元  

> Note that the "raw" formula from the master space technique involves taking the residue of a product of several terms (e.g. REF74), instead of the product of several residues (e.g. REF75).

```
Note that the " raw " formula from the master space technique involves taking the residue of a product of several terms ( e.g. REF74 ) , instead of the product of several residues ( e.g. REF75 ) .
```

**s238** · `prose#66` · assertion · 17 词元  

> The contribution from the boundary divisors allows us to transform the formula into the desired shape.

```
The contribution from the boundary divisors allows us to transform the formula into the desired shape .
```

### 19. Introduction > Acknowledgment

11 句，89 词元。

**s239** · `prose#67` · assertion · 19 词元  

> This project was initiated when I was a graduate student at Stanford University under the supervision of Prof.

```
This project was initiated when I was a graduate student at Stanford University under the supervision of Prof .
```

**s240** · `prose#67` · assertion · 18 词元  

> Jun Li and is finished when I am a postdoc at CMSA under the supervision of Prof.

```
Jun Li and is finished when I am a postdoc at CMSA under the supervision of Prof .
```

**s241** · `prose#67` · assertion · 3 词元  

> Shing-Tung Yau.

```
Shing-Tung Yau .
```

**s242** · `prose#67` · assertion · 10 词元  

> I am sincerely grateful for their support and guidance.

```
I am sincerely grateful for their support and guidance .
```

**s243** · `prose#68` · assertion · 8 词元  

> I would also like to thank Prof.

```
I would also like to thank Prof .
```

**s244** · `prose#68` · assertion · 5 词元  

> Ravi Vakil, Prof.

```
Ravi Vakil , Prof .
```

**s245** · `prose#68` · assertion · 5 词元  

> Huai-Liang Chang, Dr.

```
Huai-Liang Chang , Dr .
```

**s246** · `prose#68` · assertion · 5 词元  

> Ming Zhang, Dr.

```
Ming Zhang , Dr .
```

**s247** · `prose#68` · assertion · 5 词元  

> Zijun Zhou, Dr.

```
Zijun Zhou , Dr .
```

**s248** · `prose#68` · assertion · 5 词元  

> Dingxin Zhang, Dr.

```
Dingxin Zhang , Dr .
```

**s249** · `prose#68` · assertion · 6 词元  

> Tsung-Ju Lee for helpful discussions.

```
Tsung-Ju Lee for helpful discussions .
```

### 20. Curves with entangled tails and calibrated tails > Weighted twisted curves

20 句，323 词元。

**s250** · `prose#70` · definition · 6 词元  

> Let MATH407 be a wall.

```
Let MATH407 be a wall .
```

**s251** · `prose#70` · assertion · 9 词元 ⚠ list_syntax  

> We fix non-negative integers MATH408 such that MATH409.

```
We fix non-negative integers MATH408 such that MATH409 .
```

**s252** · `prose#70` · assertion · 10 词元 ⚠ relation_chain  

> When MATH410, in addition we require that MATH411.

```
When MATH410 , in addition we require that MATH411 .
```

**s253** · `prose#70` · assertion · 13 词元 ⚠ hyphen_affix  

> We consider MATH412-marked weighted twisted curves of genus MATH413 and degree MATH414.

```
We consider MATH412-marked weighted twisted curves of genus MATH413 and degree MATH414 .
```

**s254** · `prose#70` · assertion · 23 词元  

> Here "weighted" means that to each irreducible component is assigned a nonnegative integer referred to as the "degree".

```
Here " weighted " means that to each irreducible component is assigned a nonnegative integer referred to as the " degree " .
```

**s255** · `prose#70` · assertion · 29 词元  

> For a family of curves, the assignment is required to be continuous in the sense that locally it is given by the degree of a line bundle.

```
For a family of curves , the assignment is required to be continuous in the sense that locally it is given by the degree of a line bundle .
```

**s256** · `prose#70` · assertion · 7 词元  

> See REF76 for the precise definition.

```
See REF76 for the precise definition .
```

**s257** · `prose#70` · assertion · 11 词元  

> Later, the degrees will become the degrees of quasimaps.

```
Later , the degrees will become the degrees of quasimaps .
```

**s258** · `prose#71` · definition · 16 词元 ⚠ hyphen_affix、list_syntax  

> We denote an MATH415-marked weighted twisted curve by MATH416, or by MATH417 for short.

```
We denote an MATH415-marked weighted twisted curve by MATH416 , or by MATH417 for short .
```

**s259** · `prose#71` · assertion · 8 词元  

> The degrees are suppressed from the notation.

```
The degrees are suppressed from the notation .
```

**s260** · `prose#71` · assertion · 14 词元  

> From now on, all curves are weighted twisted curves unless otherwise specified.

```
From now on , all curves are weighted twisted curves unless otherwise specified .
```

**s261** · `def:tail-and-bridge` · assertion · 36 词元  

> A rational tail (resp. bridge) of MATH418 is a smooth rational irreducible component of MATH419 whose normalization has one (resp. two) special points, i.e. the preiamge of nodes or markings.

```
A rational tail ( resp. bridge ) of MATH418 is a smooth rational irreducible component of MATH419 whose normalization has one ( resp. two ) special points , i.e. the preiamge of nodes or markings .
```

**s262** · `prose#73` · assertion · 23 词元  

> Thus a rational subcurve with one self-node and no markings is a rational bridge, while a rational tail is always smooth.

```
Thus a rational subcurve with one self-node and no markings is a rational bridge , while a rational tail is always smooth .
```

**s263** · `prose#74` · assertion · 31 词元  

> When studying the wall-crossing phenomenon across the wall MATH420, we do not want to consider rational bridges of degree zero and rational tails of degree strictly smaller than MATH421.

```
When studying the wall-crossing phenomenon across the wall MATH420 , we do not want to consider rational bridges of degree zero and rational tails of degree strictly smaller than MATH421 .
```

**s264** · `prose#74` · assertion · 9 词元  

> The degree-MATH422 rational tails will be crucial.

```
The degree-MATH 422 rational tails will be crucial .
```

**s265** · `prose#75` · definition · 18 词元 ⚠ hyphen_affix  

> Let MATH423 be the moduli stack of MATH424-marked weighted twisted curves of genus MATH425 and degree MATH426.

```
Let MATH423 be the moduli stack of MATH424-marked weighted twisted curves of genus MATH425 and degree MATH426 .
```

**s266** · `prose#75` · assertion · 28 词元  

> Here "MATH427" means "weighted", and we suppress the adjective "twisted" from the notation, since we always consider twisted curves.

```
Here " MATH427 " means " weighted " , and we suppress the adjective " twisted " from the notation , since we always consider twisted curves .
```

**s267** · `definition#76/item1` · assertion · 9 词元  

> the curve has no degree-MATH428 rational bridge,

```
the curve has no degree-MATH 428 rational bridge ,
```

**s268** · `definition#76/item2` · assertion · 13 词元  

> the curve has no rational tail of degree strictly less that MATH429.

```
the curve has no rational tail of degree strictly less that MATH429 .
```

**s269** · `prose#77` · assertion · 10 词元  

> This is a smooth Artin stack of dimension MATH430.

```
This is a smooth Artin stack of dimension MATH430 .
```

### 21. Curves with entangled tails and calibrated tails > The entangled tails

33 句，497 词元。

**s270** · `prose#78` · assertion · 15 词元  

> From MATH431 we will construct another Artin stack MATH432 via a sequence of blowups.

```
From MATH431 we will construct another Artin stack MATH432 via a sequence of blowups .
```

**s271** · `prose#78` · assertion · 45 词元  

> We will see that for a generic point MATH433 in the fiber over MATH434, the identity component of MATH435 consists of those automorphisms of MATH436 that act on the degree-MATH437 rational tails in a certain compatible way (c.f. Lemma REF77).

```
We will see that for a generic point MATH433 in the fiber over MATH434 , the identity component of MATH435 consists of those automorphisms of MATH436 that act on the degree-MATH 437 rational tails in a certain compatible way ( c.f. Lemma REF77 ) .
```

**s272** · `prose#78` · assertion · 9 词元  

> This explains the terminology "entangled tails".

```
This explains the terminology " entangled tails " .
```

**s273** · `prose#79` · assertion · 8 词元  

> We now describe the sequence of blowups.

```
We now describe the sequence of blowups .
```

**s274** · `prose#79` · definition · 3 词元 ⚠ relation_chain  

> Set MATH438.

```
Set MATH438 .
```

**s275** · `prose#79` · assertion · 14 词元  

> Thus MATH439 is the maximum of the number of degree-MATH440 rational tails.

```
Thus MATH439 is the maximum of the number of degree-MATH 440 rational tails .
```

**s276** · `prose#79` · definition · 19 词元  

> Let MATH441 be the reduced closed substack parametrizing curves with at least MATH442 rational tails of degree MATH443.

```
Let MATH441 be the reduced closed substack parametrizing curves with at least MATH442 rational tails of degree MATH443 .
```

**s277** · `prose#79` · assertion · 21 词元  

> Thus MATH444 is a simple normal crossing divisor and MATH445 is its stratum of codimension MATH446 (in MATH447).

```
Thus MATH444 is a simple normal crossing divisor and MATH445 is its stratum of codimension MATH446 ( in MATH447 ) .
```

**s278** · `prose#79` · assertion · 11 词元  

> Note that MATH448 is smooth, being the deepest stratum.

```
Note that MATH448 is smooth , being the deepest stratum .
```

**s279** · `prose#79` · definition · 15 词元  

> Let MATH449 be the blowup along MATH450 and let MATH451 be the exceptional divisor.

```
Let MATH449 be the blowup along MATH450 and let MATH451 be the exceptional divisor .
```

**s280** · `prose#79` · assertion · 25 词元 ⚠ constraint_from_trigger  

> Inductively for MATH452, let MATH453 be the proper transform of MATH454 and let MATH455 be the blowup along MATH456 with exceptional divisor MATH457.

```
Inductively for MATH452 , let MATH453 be the proper transform of MATH454 and let MATH455 be the blowup along MATH456 with exceptional divisor MATH457 .
```

**s281** · `prose#79` · assertion · 14 词元  

> Note that MATH458 is the deepest stratum of the proper transform of MATH459.

```
Note that MATH458 is the deepest stratum of the proper transform of MATH459 .
```

**s282** · `prose#79` · assertion · 5 词元  

> Hence it is smooth.

```
Hence it is smooth .
```

**s283** · `prose#79` · assertion · 10 词元  

> Also note that MATH460 since MATH461 is a divisor.

```
Also note that MATH460 since MATH461 is a divisor .
```

**s284** · `prose#79` · definition · 4 词元  

> We set MATH462.

```
We set MATH462 .
```

**s285** · `definition#80` · definition · 19 词元 ⚠ hyphen_affix  

> We call MATH463 the moduli stack of genus-MATH464 MATH465-marked MATH466-semistable curves of degree MATH467 with entangled tails.

```
We call MATH463 the moduli stack of genus-MATH 464 MATH465-marked MATH466-semistable curves of degree MATH467 with entangled tails .
```

**s286** · `prose#81` · definition · 6 词元  

> Let MATH468 be any scheme.

```
Let MATH468 be any scheme .
```

**s287** · `prose#81` · assertion · 17 词元 ⚠ hyphen_affix  

> By definition, an MATH469-family of semistable curves with entangled tails is simply a morphism MATH470.

```
By definition , an MATH469-family of semistable curves with entangled tails is simply a morphism MATH470 .
```

**s288** · `prose#81` · assertion · 26 词元 ⚠ list_syntax  

> For convenience, we denote it by MATH471 where MATH472 is the family of (weighted twisted) marked curves associated with the composition MATH473.

```
For convenience , we denote it by MATH471 where MATH472 is the family of ( weighted twisted ) marked curves associated with the composition MATH473 .
```

**s289** · `prose#81` · assertion · 20 词元  

> In other words, given MATH474, MATH475 is a choice of a lifting MATH476 the classifying morphism MATH477.

```
In other words , given MATH474 , MATH475 is a choice of a lifting MATH476 the classifying morphism MATH477 .
```

**s290** · `prose#81` · assertion · 21 词元  

> Heuristically, when MATH478 is given, we will refer to this choice of MATH479 as the "entanglement".

```
Heuristically , when MATH478 is given , we will refer to this choice of MATH479 as the " entanglement " .
```

**s291** · `prose#81` · assertion · 13 词元  

> See Section REF78 for a description of the set of such choices.

```
See Section REF78 for a description of the set of such choices .
```

**s292** · `prose#82` · assertion · 18 词元  

> The following definition of entangled tails is the key to the stability condition for master moduli space.

```
The following definition of entangled tails is the key to the stability condition for master moduli space .
```

**s293** · `prose#82` · definition · 9 词元  

> Let MATH480 be a geometric point of MATH481.

```
Let MATH480 be a geometric point of MATH481 .
```

**s294** · `prose#82` · definition · 10 词元 ⚠ hyphen_affix、list_syntax  

> Let MATH482 be the degree MATH483-rational tails in MATH484.

```
Let MATH482 be the degree MATH483-rational tails in MATH484 .
```

**s295** · `prose#82` · assertion · 30 词元 ⚠ list_syntax  

> Locally near the image of MATH485, the analytic branches of MATH486 are MATH487, where MATH488 is the locus where MATH489 remains a rational tail, MATH490 REF79.

```
Locally near the image of MATH485 , the analytic branches of MATH486 are MATH487 , where MATH488 is the locus where MATH489 remains a rational tail , MATH490 REF79 .
```

**s296** · `prose#82` · definition · 3 词元 ⚠ relation_chain  

> Set MATH491.

```
Set MATH491 .
```

**s297** · `prose#82` · definition · 13 词元  

> Let MATH492 be the proper transform of MATH493 in MATH494, MATH495.

```
Let MATH492 be the proper transform of MATH493 in MATH494 , MATH495 .
```

**s298** · `prose#82` · assertion · 24 词元 ⚠ list_syntax  

> There exists a unique subset MATH496 of size MATH497 such that the image of MATH498 in MATH499 lies in the intersection of MATH500.

```
There exists a unique subset MATH496 of size MATH497 such that the image of MATH498 in MATH499 lies in the intersection of MATH500 .
```

**s299** · `def:entangled-tails` · assertion · 14 词元 ⚠ list_syntax  

> In the situation above, we call MATH501 the entangled tails of MATH502.

```
In the situation above , we call MATH501 the entangled tails of MATH502 .
```

**s300** · `remark#84` · assertion · 24 词元  

> The size of the collection entangled tails, as a function on the closed points of MATH503, is neither upper-semicontinuous nor lower-semicontinuous.

```
The size of the collection entangled tails , as a function on the closed points of MATH503 , is neither upper-semicontinuous nor lower-semicontinuous .
```

**s301** · `remark#84` · assertion · 8 词元  

> The level sets are locally closed substacks.

```
The level sets are locally closed substacks .
```

**s302** · `remark#84` · assertion · 4 词元  

> See Lemma REF80.

```
See Lemma REF80 .
```

### 22. Curves with entangled tails and calibrated tails > A set-theoretic description of entanglements

37 句，416 词元。

**s303** · `prose#85` · assertion · 11 词元  

> It is hard to find a moduli interpretation for MATH504.

```
It is hard to find a moduli interpretation for MATH504 .
```

**s304** · `prose#85` · assertion · 20 词元  

> However, it is much easier to describe its closed points, which is the goal of this subsection.

```
However , it is much easier to describe its closed points , which is the goal of this subsection .
```

**s305** · `prose#85` · assertion · 20 词元  

> Although this set-theoretic description is helpful for picturing the results, this paper is logically independent of this subsection.

```
Although this set-theoretic description is helpful for picturing the results , this paper is logically independent of this subsection .
```

**s306** · `prose#85` · assertion · 17 词元  

> Hence we will work out an explicit an example and state the general results without proofs.

```
Hence we will work out an explicit an example and state the general results without proofs .
```

**s307** · `prose#85` · assertion · 11 词元  

> They can be justified by the remainder of this section.

```
They can be justified by the remainder of this section .
```

**s308** · `prose#86` · assertion · 5 词元  

> Fix MATH505, the fiber

```
Fix MATH505 , the fiber
```

**s309** · `prose#87` · assertion · 21 词元  

> MATH506 of MATH507 over MATH508 is a projective scheme, since the map is the composition of sequence of blowups.

```
MATH506 of MATH507 over MATH508 is a projective scheme , since the map is the composition of sequence of blowups .
```

**s310** · `prose#87` · assertion · 6 词元  

> We will describe MATH509 explicitly.

```
We will describe MATH509 explicitly .
```

**s311** · `prose#88` · definition · 20 词元 ⚠ list_syntax  

> We write MATH510, where MATH511 are the degree-MATH512 rational tails and MATH513 is the closure of MATH514.

```
We write MATH510 , where MATH511 are the degree-MATH 512 rational tails and MATH513 is the closure of MATH514 .
```

**s312** · `prose#88` · assumption · 9 词元 ⚠ constraint_from_trigger  

> Suppose MATH515 and set MATH516, for MATH517.

```
Suppose MATH515 and set MATH516 , for MATH517 .
```

**s313** · `prose#88` · assertion · 12 词元  

> Here we are using the tangent space on the orbifold curve.

```
Here we are using the tangent space on the orbifold curve .
```

**s314** · `prose#88` · assertion · 25 词元  

> In other words, MATH518 is the fiber at MATH519 of the normal bundle MATH520, where MATH521 is as in the previous section.

```
In other words , MATH518 is the fiber at MATH519 of the normal bundle MATH520 , where MATH521 is as in the previous section .
```

**s315** · `prose#89` · assertion · 25 词元 ⚠ constraint_from_trigger、relation_chain  

> The fiber MATH522 is decomposed into locally closed strata MATH523, indexed by nested subsets MATH524, where MATH525, such that for MATH526,

```
The fiber MATH522 is decomposed into locally closed strata MATH523 , indexed by nested subsets MATH524 , where MATH525 , such that for MATH526 ,
```

**s316** · `prose#90/item` · assertion · 1 词元  

> MATH527

```
MATH527
```

**s317** · `prose#91/item` · assertion · 4 词元  

> MATH528 unless MATH529.

```
MATH528 unless MATH529 .
```

**s318** · `prose#92` · assertion · 10 词元  

> The idea is similar to that of Definition REF81.

```
The idea is similar to that of Definition REF81 .
```

**s319** · `prose#92` · assertion · 16 词元  

> The set MATH530 determines which local component of MATH531 a point MATH532 is mapped into.

```
The set MATH530 determines which local component of MATH531 a point MATH532 is mapped into .
```

**s320** · `prose#92` · definition · 11 词元  

> Let MATH533 be the proper transform of MATH534 in MATH535.

```
Let MATH533 be the proper transform of MATH534 in MATH535 .
```

**s321** · `prose#92` · definition · 19 词元 ⚠ constraint_from_trigger、relation_chain  

> We define MATH536 by requiring that MATH537 if and only if for each MATH538, we have MATH539.

```
We define MATH536 by requiring that MATH537 if and only if for each MATH538 , we have MATH539 .
```

**s322** · `prose#93` · assertion · 26 词元 ⚠ binder_operator  

> We have a canonical identification MATH540, where MATH541 means the complement of the union of all the coordinate hyperplanes in the projective space MATH542.

```
We have a canonical identification MATH540 , where MATH541 means the complement of the union of all the coordinate hyperplanes in the projective space MATH542 .
```

**s323** · `prose#93` · assertion · 17 词元 ⚠ relation_chain  

> The set of entangled tails is MATH543 where MATH544 is the smallest index such that MATH545.

```
The set of entangled tails is MATH543 where MATH544 is the smallest index such that MATH545 .
```

**s324** · `example#94/item1` · assertion · 2 词元 ⚠ relation_chain  

> MATH546.

```
MATH546 .
```

**s325** · `example#94/item1` · assertion · 9 词元  

> Since MATH547, we have MATH548 and MATH549.

```
Since MATH547 , we have MATH548 and MATH549 .
```

**s326** · `example#94/item1` · assertion · 4 词元  

> Thus indeed MATH550.

```
Thus indeed MATH550 .
```

**s327** · `example#94/item2` · assertion · 5 词元  

> MATH551 is an isomorphism.

```
MATH551 is an isomorphism .
```

**s328** · `example#94/item2` · assertion · 8 词元  

> This explains why we must have MATH552.

```
This explains why we must have MATH552 .
```

**s329** · `example#94/item3` · assertion · 7 词元  

> MATH553 is the blowup along MATH554.

```
MATH553 is the blowup along MATH554 .
```

**s330** · `example#94/item3` · assertion · 9 词元 ⚠ relation_chain  

> Since as divisors MATH555, we have MATH556.

```
Since as divisors MATH555 , we have MATH556 .
```

**s331** · `example#94/item3` · assertion · 9 词元  

> Since MATH557, we have MATH558 and MATH559.

```
Since MATH557 , we have MATH558 and MATH559 .
```

**s332** · `example#94/item3` · assertion · 4 词元  

> Thus indeed MATH560.

```
Thus indeed MATH560 .
```

**s333** · `example#94/item4` · assertion · 5 词元  

> MATH561 is an isomorphism.

```
MATH561 is an isomorphism .
```

**s334** · `example#94/item4` · assertion · 5 词元  

> This explains why MATH562.

```
This explains why MATH562 .
```

**s335** · `example#94/item5` · assertion · 12 词元  

> MATH563 is the blowup along MATH564, which is a divisor.

```
MATH563 is the blowup along MATH564 , which is a divisor .
```

**s336** · `example#94/item5` · assertion · 6 词元  

> Hence it is an isomorphism.

```
Hence it is an isomorphism .
```

**s337** · `example#94/item5` · assertion · 6 词元 ⚠ relation_chain  

> Nevertheless, we write MATH565.

```
Nevertheless , we write MATH565 .
```

**s338** · `example#94/item6` · assertion · 7 词元  

> Hence we obtain an isomorphism MATH566.

```
Hence we obtain an isomorphism MATH566 .
```

**s339** · `example#94/item6` · assertion · 12 词元  

> And there is only one entangled tail, namely, MATH567.

```
And there is only one entangled tail , namely , MATH567 .
```

### 23. Curves with entangled tails and calibrated tails > The structure of the blowup cernters $\mathfrak Z_{(k)}$

46 句，777 词元。

**s340** · `prose#95` · assertion · 5 词元  

> Consider MATH568 and MATH569.

```
Consider MATH568 and MATH569 .
```

**s341** · `prose#95` · assertion · 19 词元  

> Note that the curves parameterized by the latter are all (irreducible) rational tails of degree MATH570.

```
Note that the curves parameterized by the latter are all ( irreducible ) rational tails of degree MATH570 .
```

**s342** · `prose#95` · assertion · 20 词元 ⚠ hyphen_affix  

> We would like to glue those tails to the curves parameterized by the former at the their last MATH571-markings.

```
We would like to glue those tails to the curves parameterized by the former at the their last MATH571-markings .
```

**s343** · `prose#95` · assertion · 23 词元  

> Since our markings are trivialized gerbes, we can glue two markings as along as their automorphism groups have the same size.

```
Since our markings are trivialized gerbes , we can glue two markings as along as their automorphism groups have the same size .
```

**s344** · `prose#95` · definition · 25 词元 ⚠ hyphen_affix  

> We write MATH572 for MATH573, where the fiber product is formed by matching the sizes of the automorphism groups at the last MATH574-markings.

```
We write MATH572 for MATH573 , where the fiber product is formed by matching the sizes of the automorphism groups at the last MATH574-markings .
```

**s345** · `prose#95` · assertion · 16 词元  

> We use the same notation in other similar situations where we need to glue markings.

```
We use the same notation in other similar situations where we need to glue markings .
```

**s346** · `prose#95` · definition · 12 词元 ⚠ hyphen_affix  

> Let MATH575 be the projection to the MATH576-th copy of MATH577.

```
Let MATH575 be the projection to the MATH576-th copy of MATH577 .
```

**s347** · `prose#95` · assertion · 19 词元 ⚠ hyphen_affix  

> Thus the value of MATH578 is the order of the automorphism group at the MATH579-th marking of MATH580.

```
Thus the value of MATH578 is the order of the automorphism group at the MATH579-th marking of MATH580 .
```

**s348** · `prose#95` · assertion · 24 词元  

> Gluing the MATH581 rational tails from MATH582 to the last MATH583 markings of the universal curve over MATH584 defines a gluing morphism MATH585.

```
Gluing the MATH581 rational tails from MATH582 to the last MATH583 markings of the universal curve over MATH584 defines a gluing morphism MATH585 .
```

**s349** · `prose#95` · assertion · 20 词元  

> Since MATH586 is smooth, this morphism factors through the normalization of MATH587, which we denote by MATH588.

```
Since MATH586 is smooth , this morphism factors through the normalization of MATH587 , which we denote by MATH588 .
```

**s350** · `lemma#96` · assertion · 17 词元 ⚠ binder_operator  

> The induced morphism MATH589 is étale (but not representable in general) of degree MATH590.

```
The induced morphism MATH589 is étale ( but not representable in general ) of degree MATH590 .
```

**s351** · `proof#97` · assertion · 24 词元 ⚠ hyphen_affix  

> For any scheme MATH591, an object MATH592 corresponds to an MATH593-family of curves with at least MATH594 rational tails of degree MATH595.

```
For any scheme MATH591 , an object MATH592 corresponds to an MATH593-family of curves with at least MATH594 rational tails of degree MATH595 .
```

**s352** · `proof#97` · assertion · 21 词元  

> A lifting of MATH596 to MATH597 corresponds to a choice of a set of MATH598 rational tails of degree MATH599.

```
A lifting of MATH596 to MATH597 corresponds to a choice of a set of MATH598 rational tails of degree MATH599 .
```

**s353** · `proof#97` · assertion · 38 词元 ⚠ hyphen_affix、list_syntax  

> A further lifting of MATH600 to an MATH601-point of MATH602 corresponds to a choice of labeling of those MATH603 tails by MATH604, together with a choice of an MATH605-section of the orbifold nodes on those tails.

```
A further lifting of MATH600 to an MATH601-point of MATH602 corresponds to a choice of labeling of those MATH603 tails by MATH604 , together with a choice of an MATH605-section of the orbifold nodes on those tails .
```

**s354** · `lem:structure-Z_k` · assertion · 16 词元 ⚠ constraint_from_trigger、diagram、relation_chain  

> For each MATH606, there is a unique MATH607 we have a fibered diagram MATH608.

```
For each MATH606 , there is a unique MATH607 we have a fibered diagram MATH608 .
```

**s355** · `lem:structure-Z_k` · assertion · 8 词元 ⚠ binder_operator  

> Thus MATH609 is étale of degree MATH610.

```
Thus MATH609 is étale of degree MATH610 .
```

**s356** · `lem:structure-Z_k` · assertion · 12 词元  

> Moreover, MATH611 is the unique morphism making the diagram commute.

```
Moreover , MATH611 is the unique morphism making the diagram commute .
```

**s357** · `proof#99` · definition · 19 词元  

> Let MATH612 be the dense open substack where there are at most MATH613 rational tails of degree MATH614.

```
Let MATH612 be the dense open substack where there are at most MATH613 rational tails of degree MATH614 .
```

**s358** · `proof#99` · assertion · 7 词元  

> Then MATH615 is also dense open.

```
Then MATH615 is also dense open .
```

**s359** · `proof#99` · assertion · 10 词元  

> Over MATH616 and MATH617 the vertical arrows are identities.

```
Over MATH616 and MATH617 the vertical arrows are identities .
```

**s360** · `proof#99` · assertion · 17 词元  

> Since MATH618 is representable and separated, the uniqueness is obvious and we can work locally.

```
Since MATH618 is representable and separated , the uniqueness is obvious and we can work locally .
```

**s361** · `proof#99` · assertion · 6 词元  

> We first introduce some notation.

```
We first introduce some notation .
```

**s362** · `proof#99` · assertion · 27 词元  

> We use MATH619, MATH620 and MATH621 to denote the stacks introduced in the construction of MATH622, in parallel with MATH623, MATH624 and MATH625.

```
We use MATH619 , MATH620 and MATH621 to denote the stacks introduced in the construction of MATH622 , in parallel with MATH623 , MATH624 and MATH625 .
```

**s363** · `proof#99` · assertion · 14 词元 ⚠ constraint_from_trigger、relation_chain  

> For MATH626, let MATH627 be the proper transform of MATH628 in MATH629.

```
For MATH626 , let MATH627 be the proper transform of MATH628 in MATH629 .
```

**s364** · `proof#99` · definition · 8 词元  

> Let MATH630 be the normalization of MATH631.

```
Let MATH630 be the normalization of MATH631 .
```

**s365** · `proof#99` · assertion · 5 词元 ⚠ relation_chain  

> Thus MATH632 and MATH633.

```
Thus MATH632 and MATH633 .
```

**s366** · `proof#99` · assertion · 18 词元 ⚠ constraint_from_trigger、diagram  

> For MATH634, we will successively form the fibered diagrams MATH635, by constructing the dotted arrow.

```
For MATH634 , we will successively form the fibered diagrams MATH635 , by constructing the dotted arrow .
```

**s367** · `proof#99` · assertion · 19 词元  

> To do this, we will describe the two vertical arrows as blowups and compare their blowup centers.

```
To do this , we will describe the two vertical arrows as blowups and compare their blowup centers .
```

**s368** · `proof#99` · assertion · 16 词元  

> Consider the divisor MATH636 where the curve has at least MATH637 tails of degree MATH638.

```
Consider the divisor MATH636 where the curve has at least MATH637 tails of degree MATH638 .
```

**s369** · `proof#99` · assertion · 28 词元  

> We claim that the vertical arrows on the right hand side of REF82 is the blowup along the codimension-MATH639 stratum of the proper transform of MATH640.

```
We claim that the vertical arrows on the right hand side of REF82 is the blowup along the codimension-MATH 639 stratum of the proper transform of MATH640 .
```

**s370** · `proof#99` · assertion · 10 词元  

> Here the codimension refers to the codimension in MATH641.

```
Here the codimension refers to the codimension in MATH641 .
```

**s371** · `proof#99` · assertion · 27 词元  

> Indeed, locally let MATH642 be the branches of MATH643, and MATH644 be the proper transform of MATH645 in MATH646, as in Section REF83.

```
Indeed , locally let MATH642 be the branches of MATH643 , and MATH644 be the proper transform of MATH645 in MATH646 , as in Section REF83 .
```

**s372** · `proof#99` · assertion · 21 词元  

> By relabeling those branches and working further locally on MATH647, we may assume that MATH648 is equal to MATH649.

```
By relabeling those branches and working further locally on MATH647 , we may assume that MATH648 is equal to MATH649 .
```

**s373** · `proof#99` · assertion · 7 词元  

> Thus MATH650 is equal to MATH651.

```
Thus MATH650 is equal to MATH651 .
```

**s374** · `proof#99` · assertion · 7 词元 ⚠ constraint_from_trigger  

> Consider the blowup MATH652 for MATH653.

```
Consider the blowup MATH652 for MATH653 .
```

**s375** · `proof#99` · assertion · 14 词元  

> The blowup center MATH654 is the disjoint union of MATH655 for all MATH656.

```
The blowup center MATH654 is the disjoint union of MATH655 for all MATH656 .
```

**s376** · `proof#99` · assertion · 28 词元 ⚠ list_syntax  

> Since any MATH657 of MATH658 do not intersect, each connected component of MATH659 is either disjoint from MATH660 or equal to MATH661, for some MATH662.

```
Since any MATH657 of MATH658 do not intersect , each connected component of MATH659 is either disjoint from MATH660 or equal to MATH661 , for some MATH662 .
```

**s377** · `proof#99` · assertion · 28 词元  

> Thus, inductively it is easy to see that locally MATH663 and MATH664 is the blowup along the codimension-MATH665 stratum of the normal crossing divisor MATH666.

```
Thus , inductively it is easy to see that locally MATH663 and MATH664 is the blowup along the codimension-MATH 665 stratum of the normal crossing divisor MATH666 .
```

**s378** · `proof#99` · assertion · 5 词元  

> This proves the claim.

```
This proves the claim .
```

**s379** · `proof#99` · assertion · 16 词元  

> We then compare it to the vertical arrow on the left hand side of REF84.

```
We then compare it to the vertical arrow on the left hand side of REF84 .
```

**s380** · `proof#99` · definition · 12 词元  

> Let MATH667 be the projection from MATH668 onto its first factor.

```
Let MATH667 be the projection from MATH668 onto its first factor .
```

**s381** · `proof#99` · assertion · 23 词元  

> Working locally as before, MATH669 is an étale cover of MATH670, and the preimage of MATH671 is equal to MATH672.

```
Working locally as before , MATH669 is an étale cover of MATH670 , and the preimage of MATH671 is equal to MATH672 .
```

**s382** · `proof#99` · assertion · 4 词元  

> Hence, MATH673.

```
Hence , MATH673 .
```

**s383** · `proof#99` · assertion · 30 词元  

> Since MATH674 is smooth, the vertical arrow on the left hand side of MATH675 is the blowup along the codimension-MATH676 stratum of the proper transform of MATH677.

```
Since MATH674 is smooth , the vertical arrow on the left hand side of MATH675 is the blowup along the codimension-MATH 676 stratum of the proper transform of MATH677 .
```

**s384** · `proof#99` · assertion · 26 词元  

> Since taking proper transforms, taking the codimension-MATH678 stratum and blowing up all commute with étale morphisms, we obtain the fibered diagram REF85.

```
Since taking proper transforms , taking the codimension-MATH 678 stratum and blowing up all commute with étale morphisms , we obtain the fibered diagram REF85 .
```

**s385** · `proof#99` · assertion · 6 词元  

> Thus the proof is complete.

```
Thus the proof is complete .
```

### 24. Curves with entangled tails and calibrated tails > Structure of the exceptional divisors $\mathfrak E_{k-1}$, entangled
 tails revisited

31 句，523 词元。

**s386** · `prose#100` · assertion · 9 词元  

> Recall the gluing morphism in Lemma REF86 MATH679.

```
Recall the gluing morphism in Lemma REF86 MATH679 .
```

**s387** · `prose#100` · assertion · 11 词元  

> We will study everything by pulling them back along MATH680.

```
We will study everything by pulling them back along MATH680 .
```

**s388** · `prose#100` · assertion · 46 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH681, let MATH682 be the line bundles on MATH683 formed by the tensor product of two tangent lines to the curves, one at the MATH684-th marking of MATH685, and the other at the unique marking of the MATH686-th copy of MATH687.

```
For MATH681 , let MATH682 be the line bundles on MATH683 formed by the tensor product of two tangent lines to the curves , one at the MATH684-th marking of MATH685 , and the other at the unique marking of the MATH686-th copy of MATH687 .
```

**s389** · `prose#101` · assertion · 19 词元 ⚠ constraint_from_trigger  

> By abuse of notation, we will use MATH688 to denote the pullback of MATH689, for MATH690.

```
By abuse of notation , we will use MATH688 to denote the pullback of MATH689 , for MATH690 .
```

**s390** · `prose#101` · assertion · 7 词元 ⚠ constraint_from_trigger  

> For MATH691, we set MATH692.

```
For MATH691 , we set MATH692 .
```

**s391** · `lem:structure-E_k-1` · assertion · 24 词元 ⚠ big_delimiter、binder_operator  

> When pulled back along MATH693, the normal bundle of MATH694 in MATH695 is canonically isomorphic to (the pullback of) MATH696.

```
When pulled back along MATH693 , the normal bundle of MATH694 in MATH695 is canonically isomorphic to ( the pullback of ) MATH696 .
```

**s392** · `lem:structure-E_k-1` · assertion · 12 词元 ⚠ binder_operator  

> In particular, MATH697 is isomorphic to the projective bundle MATH698.

```
In particular , MATH697 is isomorphic to the projective bundle MATH698 .
```

**s393** · `proof#103` · assertion · 17 词元  

> When pulled back along MATH699, the normal bundle of the local immersion MATH700 is MATH701.

```
When pulled back along MATH699 , the normal bundle of the local immersion MATH700 is MATH701 .
```

**s394** · `proof#103` · definition · 21 词元  

> Let MATH702 be the proper transform of MATH703 in MATH704, and MATH705 be the normalization of MATH706, MATH707.

```
Let MATH702 be the proper transform of MATH703 in MATH704 , and MATH705 be the normalization of MATH706 , MATH707 .
```

**s395** · `proof#103` · assertion · 31 词元  

> Working locally as in the proof of Lemma REF87, if a local branch of MATH708 intersects a connected component of MATH709 nontrivially, then it contains that connected component.

```
Working locally as in the proof of Lemma REF87 , if a local branch of MATH708 intersects a connected component of MATH709 nontrivially , then it contains that connected component .
```

**s396** · `proof#103` · assertion · 27 词元 ⚠ list_syntax、relation_chain  

> Since MATH710 are the exceptional divisors of the sequence of blowups MATH711 and MATH712, we get the desired isomorphism of vector bundles locally on MATH713.

```
Since MATH710 are the exceptional divisors of the sequence of blowups MATH711 and MATH712 , we get the desired isomorphism of vector bundles locally on MATH713 .
```

**s397** · `proof#103` · assertion · 13 词元  

> Since the isomorphism is canonical, it glues to a global isomorphism.

```
Since the isomorphism is canonical , it glues to a global isomorphism .
```

**s398** · `prose#104` · definition · 11 词元  

> Let MATH714 be the proper transform of MATH715 in MATH716.

```
Let MATH714 be the proper transform of MATH715 in MATH716 .
```

**s399** · `lem:Z1-in-E` · assertion · 23 词元 ⚠ binder_operator、mark_dropped  

> The divisor MATH717 is a normal crossing divisor, and MATH718 is the union of coordinate hyperplanes of the projective bundle REF88.

```
The divisor MATH717 is a normal crossing divisor , and MATH718 is the union of coordinate hyperplanes of the projective bundle REF88 .
```

**s400** · `proof#106` · assertion · 9 词元  

> We continue the local study in Lemma REF89.

```
We continue the local study in Lemma REF89 .
```

**s401** · `proof#106` · assertion · 7 词元  

> Using the notation there, MATH719.

```
Using the notation there , MATH719 .
```

**s402** · `proof#106` · assertion · 23 词元 ⚠ list_syntax  

> The MATH720 are disjoint from the exceptional divisor over MATH721, and MATH722 intersects the exceptional divisor transversely along MATH723, MATH724.

```
The MATH720 are disjoint from the exceptional divisor over MATH721 , and MATH722 intersects the exceptional divisor transversely along MATH723 , MATH724 .
```

**s403** · `proof#106` · assertion · 17 词元  

> From the local computation it is easy to see that MATH725 is a normal crossing divisor.

```
From the local computation it is easy to see that MATH725 is a normal crossing divisor .
```

**s404** · `prose#107` · definition · 10 词元  

> Let MATH726 be the complement of MATH727 in MATH728.

```
Let MATH726 be the complement of MATH727 in MATH728 .
```

**s405** · `cor:E-star-in-M-tilde` · assertion · 9 词元  

> The morphism MATH729 is an isomorphism near MATH730.

```
The morphism MATH729 is an isomorphism near MATH730 .
```

**s406** · `proof#109` · assertion · 11 词元  

> This follows from Lemma REF90 and the construction of MATH731.

```
This follows from Lemma REF90 and the construction of MATH731 .
```

**s407** · `prose#110` · assertion · 11 词元  

> Thus we can view MATH732 as a substack of MATH733.

```
Thus we can view MATH732 as a substack of MATH733 .
```

**s408** · `prose#110` · definition · 19 词元  

> Let MATH734 be the dense open substack of MATH735 where the curve has no degree-MATH736 rational tail.

```
Let MATH734 be the dense open substack of MATH735 where the curve has no degree-MATH 736 rational tail .
```

**s409** · `prose#110` · assertion · 9 词元 ⚠ list_syntax  

> Then MATH737 is the disjoint union of MATH738.

```
Then MATH737 is the disjoint union of MATH738 .
```

**s410** · `prose#110` · assertion · 20 词元  

> Indeed, this is a partition according to the size of the entangled tails, by the following Lemma.

```
Indeed , this is a partition according to the size of the entangled tails , by the following Lemma .
```

**s411** · `lem:entangled-tails-from-gluing` · definition · 17 词元  

> Let MATH739 be a closed point of MATH740 and let MATH741 be its image in MATH742.

```
Let MATH739 be a closed point of MATH740 and let MATH741 be its image in MATH742 .
```

**s412** · `lem:entangled-tails-from-gluing` · assumption · 16 词元 ⚠ list_syntax  

> Suppose that MATH743 is isomorphic to MATH744, for some MATH745 and MATH746, MATH747.

```
Suppose that MATH743 is isomorphic to MATH744 , for some MATH745 and MATH746 , MATH747 .
```

**s413** · `lem:entangled-tails-from-gluing` · assertion · 19 词元 ⚠ list_syntax  

> Then, viewing MATH748 as a closed point of MATH749, its entangled tails are precisely the MATH750.

```
Then , viewing MATH748 as a closed point of MATH749 , its entangled tails are precisely the MATH750 .
```

**s414** · `proof#112` · assertion · 14 词元  

> This follows immediately from the proof of Lemma REF91 and the discussion above.

```
This follows immediately from the proof of Lemma REF91 and the discussion above .
```

**s415** · `prose#113` · assertion · 13 词元  

> The following lemma is an elementary fact about blowups and projective bundles.

```
The following lemma is an elementary fact about blowups and projective bundles .
```

**s416** · `lem:normal-E_k-1` · assertion · 28 词元 ⚠ binder_operator、relation_chain  

> When pulled back to MATH751, we have canonical isomorphisms MATH752, and the normal bundle of MATH753 in MATH754 is (the pullback of) MATH755.

```
When pulled back to MATH751 , we have canonical isomorphisms MATH752 , and the normal bundle of MATH753 in MATH754 is ( the pullback of ) MATH755 .
```

### 25. Curves with entangled tails and calibrated tails > Digression on inflated projective bundles

16 句，232 词元。

**s417** · `prose#115` · assertion · 23 词元  

> To study the proper transform of MATH756 in MATH757, we digress on an elementary construction which we call inflated projective bundles.

```
To study the proper transform of MATH756 in MATH757 , we digress on an elementary construction which we call inflated projective bundles .
```

**s418** · `prose#115` · definition · 14 词元 ⚠ list_syntax  

> Let MATH758 be any algebraic stack and MATH759 be line bundles on MATH760.

```
Let MATH758 be any algebraic stack and MATH759 be line bundles on MATH760 .
```

**s419** · `prose#115` · assertion · 8 词元  

> We first form the projective bundle MATH761.

```
We first form the projective bundle MATH761 .
```

**s420** · `prose#115` · assertion · 16 词元 ⚠ hyphen_affix  

> Consider the coordinate hyperplanes MATH762, where the MATH763 appears in the MATH764-th place only.

```
Consider the coordinate hyperplanes MATH762 , where the MATH763 appears in the MATH764-th place only .
```

**s421** · `prose#115` · assertion · 15 词元  

> The construction of the inflated projective bundle is analogous to the construction of MATH765.

```
The construction of the inflated projective bundle is analogous to the construction of MATH765 .
```

**s422** · `prose#115` · assertion · 12 词元 ⚠ binder_operator  

> The normal crossing divisor MATH766 here plays the role of MATH767.

```
The normal crossing divisor MATH766 here plays the role of MATH767 .
```

**s423** · `prose#116` · assertion · 19 词元 ⚠ constraint_from_trigger  

> More specifically, for MATH768, let MATH769 be the union of the codimension-MATH770 coordinate subspaces, i.e.

```
More specifically , for MATH768 , let MATH769 be the union of the codimension-MATH 770 coordinate subspaces , i.e.
```

**s424** · `prose#116` · assertion · 14 词元 ⚠ binder_operator、list_syntax  

> MATH771, where MATH772 runs through all subsets of MATH773 of size MATH774.

```
MATH771 , where MATH772 runs through all subsets of MATH773 of size MATH774 .
```

**s425** · `prose#116` · assertion · 4 词元  

> First set MATH775.

```
First set MATH775 .
```

**s426** · `prose#116` · assertion · 25 词元 ⚠ constraint_from_trigger  

> Inductively for MATH776, let MATH777 be the proper transform of MATH778 and MATH779 be the blowup along MATH780, with exceptional divisor MATH781.

```
Inductively for MATH776 , let MATH777 be the proper transform of MATH778 and MATH779 be the blowup along MATH780 , with exceptional divisor MATH781 .
```

**s427** · `def:inflated-projective-bundle` · definition · 14 词元 ⚠ list_syntax  

> We call MATH782 the inflated projective bundle associated to the line bundles MATH783.

```
We call MATH782 the inflated projective bundle associated to the line bundles MATH783 .
```

**s428** · `prose#118` · definition · 12 词元 ⚠ constraint_from_trigger  

> Let MATH784 be the proper transform of MATH785, for MATH786.

```
Let MATH784 be the proper transform of MATH785 , for MATH786 .
```

**s429** · `prose#118` · assertion · 7 词元  

> They are also the total transforms.

```
They are also the total transforms .
```

**s430** · `prose#118` · assertion · 15 词元  

> Since line bundles are locally trivial, these constructions commute with arbitrary base change.

```
Since line bundles are locally trivial , these constructions commute with arbitrary base change .
```

**s431** · `prose#118` · assertion · 19 词元 ⚠ list_syntax  

> Hence MATH787 is smooth over MATH788 of relative dimension MATH789, and MATH790 are relative effective Cartier divisors.

```
Hence MATH787 is smooth over MATH788 of relative dimension MATH789 , and MATH790 are relative effective Cartier divisors .
```

**s432** · `def:tautological-divisor-inflated-projective-bundle` · definition · 15 词元 ⚠ hyphen_affix  

> We call MATH791 the MATH792-th tautological divisor of the inflated projective bundle, MATH793.

```
We call MATH791 the MATH792-th tautological divisor of the inflated projective bundle , MATH793 .
```

### 26. Curves with entangled tails and calibrated tails > The boundary divisors $\mathfrak D_{k-1}$ of $\widetilde {\mathfrak
 M}_{g,n,d}$ and their intersection theory

39 句，589 词元。

**s433** · `prose#120` · assertion · 14 词元  

> We now come back to the moduli MATH794 of curves with entangled tails.

```
We now come back to the moduli MATH794 of curves with entangled tails .
```

**s434** · `prose#120` · assertion · 18 词元  

> Recall that MATH795 is the locus where there are exactly MATH796 entangled tails (Lemma REF92).

```
Recall that MATH795 is the locus where there are exactly MATH796 entangled tails ( Lemma REF92 ) .
```

**s435** · `prose#120` · assertion · 10 词元  

> This is locally closed smooth substack of codimension MATH797.

```
This is locally closed smooth substack of codimension MATH797 .
```

**s436** · `def:D_k-1` · assertion · 16 词元 ⚠ constraint_from_trigger  

> For MATH798, the boundary divisors MATH799 is defined to be the closure of MATH800.

```
For MATH798 , the boundary divisors MATH799 is defined to be the closure of MATH800 .
```

**s437** · `prose#122` · assertion · 12 词元  

> In other words, MATH801 is the proper transform of MATH802.

```
In other words , MATH801 is the proper transform of MATH802 .
```

**s438** · `prose#123` · assertion · 18 词元  

> In particular, MATH803 is a smooth divisor in MATH804, and we have natural maps MATH805.

```
In particular , MATH803 is a smooth divisor in MATH804 , and we have natural maps MATH805 .
```

**s439** · `prose#123` · definition · 10 词元  

> Let MATH806 be the pullback of MATH807 along REF93.

```
Let MATH806 be the pullback of MATH807 along REF93 .
```

**s440** · `prose#123` · assertion · 6 词元  

> Thus we have a natural morphism

```
Thus we have a natural morphism
```

**s441** · `prose#124` · assertion · 2 词元  

> MATH808.

```
MATH808 .
```

**s442** · `lem:str-D` · assertion · 26 词元 ⚠ big_delimiter、constraint_from_trigger  

> For MATH809, MATH810 is the inverse image of MATH811 under MATH812, and the morphism REF94 realizes MATH813 as the inflated projective bundle MATH814.

```
For MATH809 , MATH810 is the inverse image of MATH811 under MATH812 , and the morphism REF94 realizes MATH813 as the inflated projective bundle MATH814 .
```

**s443** · `proof#126` · assertion · 14 词元 ⚠ constraint_from_trigger  

> For MATH815, let MATH816 be the proper transform of MATH817 in MATH818.

```
For MATH815 , let MATH816 be the proper transform of MATH817 in MATH818 .
```

**s444** · `proof#126` · assertion · 27 词元 ⚠ relation_chain  

> Recall that MATH819 is the blowup along MATH820, where MATH821 is the deepest stratum of the proper transform MATH822 of the normal crossing divisor MATH823.

```
Recall that MATH819 is the blowup along MATH820 , where MATH821 is the deepest stratum of the proper transform MATH822 of the normal crossing divisor MATH823 .
```

**s445** · `proof#126` · assertion · 10 词元 ⚠ constraint_from_trigger  

> The proof is by analyzing MATH824 inductively for MATH825.

```
The proof is by analyzing MATH824 inductively for MATH825 .
```

**s446** · `proof#126` · assertion · 4 词元  

> First set MATH826.

```
First set MATH826 .
```

**s447** · `proof#126` · assertion · 5 词元  

> Thus we have MATH827.

```
Thus we have MATH827 .
```

**s448** · `proof#126` · assertion · 11 词元  

> By Lemma REF95, MATH828 is a normal crossing divisor.

```
By Lemma REF95 , MATH828 is a normal crossing divisor .
```

**s449** · `proof#126` · assertion · 31 词元  

> Thus some local computation shows that MATH829 is equal to the preimage of MATH830, and the map MATH831 is isomorphic to the blowup along the deepest stratum of MATH832.

```
Thus some local computation shows that MATH829 is equal to the preimage of MATH830 , and the map MATH831 is isomorphic to the blowup along the deepest stratum of MATH832 .
```

**s450** · `proof#126` · assertion · 10 词元  

> Moreover, MATH833 is again a normal crossing divisor.

```
Moreover , MATH833 is again a normal crossing divisor .
```

**s451** · `proof#126` · assertion · 10 词元  

> Thus we can continue this argument for all MATH834.

```
Thus we can continue this argument for all MATH834 .
```

**s452** · `proof#126` · assertion · 12 词元  

> In particular, MATH835 is equal to the preimage of MATH836.

```
In particular , MATH835 is equal to the preimage of MATH836 .
```

**s453** · `proof#126` · assertion · 24 词元  

> The second statement of the Lemma follows from comparing the process above and the definition of inflated projective bundles, using Lemma REF96.

```
The second statement of the Lemma follows from comparing the process above and the definition of inflated projective bundles , using Lemma REF96 .
```

**s454** · `prose#127` · assertion · 17 词元  

> Fix MATH837 in the remainder of this subsection and let MATH838 be the composition of MATH839.

```
Fix MATH837 in the remainder of this subsection and let MATH838 be the composition of MATH839 .
```

**s455** · `lem:divisors1/item1` · assertion · 26 词元 ⚠ hyphen_affix、relation_chain  

> For MATH840, the pullback MATH841 of MATH842 as a divisor is equal to the MATH843-th tautological divisor MATH844 of the inflated projective bundle REF97.

```
For MATH840 , the pullback MATH841 of MATH842 as a divisor is equal to the MATH843-th tautological divisor MATH844 of the inflated projective bundle REF97 .
```

**s456** · `lem:divisors1/item2` · assertion · 35 词元 ⚠ constraint_from_trigger  

> For MATH845, the pullback MATH846 of MATH847 as a divisor is equal to MATH848, where MATH849 is the composition of the projections MATH850, and MATH851 is the boundary divisor of MATH852.

```
For MATH845 , the pullback MATH846 of MATH847 as a divisor is equal to MATH848 , where MATH849 is the composition of the projections MATH850 , and MATH851 is the boundary divisor of MATH852 .
```

**s457** · `proof#129` · assertion · 16 词元  

> Both statements are clear when we locally write MATH853 as a strict normal crossing divisor.

```
Both statements are clear when we locally write MATH853 as a strict normal crossing divisor .
```

**s458** · `proof#129` · assertion · 28 词元  

> Or more specifically, (1) follows immediately from the proof for Lemma REF98 and (2) follows immediately from the proof for Lemma REF99.

```
Or more specifically , ( 1 ) follows immediately from the proof for Lemma REF98 and ( 2 ) follows immediately from the proof for Lemma REF99 .
```

**s459** · `prose#130` · assertion · 17 词元  

> By abuse of notation, the pullback of MATH854 to MATH855 is still denoted by MATH856.

```
By abuse of notation , the pullback of MATH854 to MATH855 is still denoted by MATH856 .
```

**s460** · `prose#130` · assertion · 11 词元  

> We cannot pull back MATH857 to itself as a divisor.

```
We cannot pull back MATH857 to itself as a divisor .
```

**s461** · `prose#130` · assertion · 7 词元  

> Instead, we have the following.

```
Instead , we have the following .
```

**s462** · `lem:divisors2` · assertion · 29 词元 ⚠ big_delimiter、list_syntax  

> Along the map MATH858, the line bundle MATH859 pulls back to MATH860, where the divisors MATH861 are the tautological divisors of the inflated projective bundle REF100.

```
Along the map MATH858 , the line bundle MATH859 pulls back to MATH860 , where the divisors MATH861 are the tautological divisors of the inflated projective bundle REF100 .
```

**s463** · `proof#132` · assertion · 4 词元  

> We compute MATH862.

```
We compute MATH862 .
```

**s464** · `proof#132` · assertion · 13 词元  

> By Lemma REF101, MATH863 is isomorphic to the pullback of MATH864.

```
By Lemma REF101 , MATH863 is isomorphic to the pullback of MATH864 .
```

**s465** · `proof#132` · assertion · 9 词元  

> Note that the map MATH865 factors through MATH866.

```
Note that the map MATH865 factors through MATH866 .
```

**s466** · `proof#132` · assertion · 20 词元  

> Hence MATH867 is canonically isomorphic to the pullback of MATH868, the relative MATH869 of the projective bundle REF102.

```
Hence MATH867 is canonically isomorphic to the pullback of MATH868 , the relative MATH869 of the projective bundle REF102 .
```

**s467** · `proof#132` · definition · 11 词元  

> Let MATH870 be the coordinate hyperplanes of the projective bundle.

```
Let MATH870 be the coordinate hyperplanes of the projective bundle .
```

**s468** · `proof#132` · assertion · 11 词元 ⚠ binder_operator  

> It is an elementary fact about projective bundles that MATH871.

```
It is an elementary fact about projective bundles that MATH871 .
```

**s469** · `proof#132` · assertion · 25 词元  

> From the construction of the inflated projective bundle it is easy to see that the pullback of MATH872 to MATH873 is equal to MATH874.

```
From the construction of the inflated projective bundle it is easy to see that the pullback of MATH872 to MATH873 is equal to MATH874 .
```

**s470** · `proof#132` · assertion · 5 词元 ⚠ binder_operator  

> Hence we obtain MATH875.

```
Hence we obtain MATH875 .
```

**s471** · `proof#132` · assertion · 15 词元  

> Combining this with Lemma REF103(1), we get the desired formula.

```
Combining this with Lemma REF103 ( 1 ) , we get the desired formula .
```

### 27. Curves with entangled tails and calibrated tails > The calibration bundle

24 句，429 词元。

**s472** · `prose#133` · assertion · 28 词元 ⚠ hyphen_affix  

> To each semistable weighted curve, we will canonically associate a MATH876-dimensional vector space, on which the automorphism group of the degree-MATH877 rational tails acts.

```
To each semistable weighted curve , we will canonically associate a MATH876-dimensional vector space , on which the automorphism group of the degree-MATH 877 rational tails acts .
```

**s473** · `prose#133` · assertion · 14 词元 ⚠ hyphen_affix  

> We will also add infinity to it, forming a MATH878-bundle over MATH879.

```
We will also add infinity to it , forming a MATH878-bundle over MATH879 .
```

**s474** · `prose#134` · assertion · 19 词元  

> Recall that MATH880 is the reduced substack where the curve has at least one degree-MATH881 rational tail.

```
Recall that MATH880 is the reduced substack where the curve has at least one degree-MATH 881 rational tail .
```

**s475** · `prose#134` · assertion · 14 词元 ⚠ relation_chain  

> Also recall that we have assumed that MATH882, and MATH883 when MATH884.

```
Also recall that we have assumed that MATH882 , and MATH883 when MATH884 .
```

**s476** · `def:calibration-bundle` · assertion · 33 词元  

> When MATH885, the universal calibration bundle is defined to be the line bundle MATH886; when MATH887, the universal calibration bundle is the relative cotangent bundle at the unique marking.

```
When MATH885 , the universal calibration bundle is defined to be the line bundle MATH886 ; when MATH887 , the universal calibration bundle is the relative cotangent bundle at the unique marking .
```

**s477** · `def:calibration-bundle` · assertion · 30 词元 ⚠ hyphen_affix  

> For an MATH888-family of MATH889-semistable, genus-MATH890, degree-MATH891 weighted curves, its calibration bundle is the pullback of universal calibration bundle along the classifying morphism MATH892.

```
For an MATH888-family of MATH889-semistable , genus-MATH 890 , degree-MATH 891 weighted curves , its calibration bundle is the pullback of universal calibration bundle along the classifying morphism MATH892 .
```

**s478** · `prose#136` · assertion · 24 词元  

> In particular, the calibration bundle of MATH893 is the pullback of the universal calibration bundle of MATH894 via the forgetful morphism MATH895.

```
In particular , the calibration bundle of MATH893 is the pullback of the universal calibration bundle of MATH894 via the forgetful morphism MATH895 .
```

**s479** · `prose#137` · assertion · 8 词元  

> We now focus on the case MATH896.

```
We now focus on the case MATH896 .
```

**s480** · `prose#137` · assertion · 13 词元 ⚠ list_syntax  

> Locally let MATH897 be the branches of the normal crossing divisor MATH898.

```
Locally let MATH897 be the branches of the normal crossing divisor MATH898 .
```

**s481** · `prose#137` · assertion · 27 词元  

> Over MATH899, the universal curve decomposes as a union MATH900 of genus-MATH901 curves MATH902 and genus-MATH903 curves MATH904 intersecting along the node MATH905.

```
Over MATH899 , the universal curve decomposes as a union MATH900 of genus-MATH 901 curves MATH902 and genus-MATH 903 curves MATH904 intersecting along the node MATH905 .
```

**s482** · `prose#137` · assertion · 8 词元  

> Then MATH906 is naturally isomorphic to MATH907.

```
Then MATH906 is naturally isomorphic to MATH907 .
```

**s483** · `prose#137` · assertion · 17 词元  

> A priori, this is line bundle on MATH908, which is a gerbe over MATH909.

```
A priori , this is line bundle on MATH908 , which is a gerbe over MATH909 .
```

**s484** · `prose#137` · assertion · 10 词元  

> The balanced-node condition implies that it descends to MATH910.

```
The balanced-node condition implies that it descends to MATH910 .
```

**s485** · `prose#138` · assertion · 42 词元 ⚠ list_syntax  

> In particular, for a single curve MATH911 with degree-MATH912 rational tails MATH913, its calibration bundle is naturally isomorphic to MATH914, where MATH915 is the one dimensional vector space of infinitesimal smoothings of the unique node on MATH916.

```
In particular , for a single curve MATH911 with degree-MATH 912 rational tails MATH913 , its calibration bundle is naturally isomorphic to MATH914 , where MATH915 is the one dimensional vector space of infinitesimal smoothings of the unique node on MATH916 .
```

**s486** · `prose#139` · definition · 25 词元  

> We denote the calibration bundle by MATH917 with a suitable subscript, referring to the "MATH918aster space" to be introduced later.

```
We denote the calibration bundle by MATH917 with a suitable subscript , referring to the " MATH918 aster space " to be introduced later .
```

**s487** · `def:moduli-with-calibrated-tails` · assertion · 27 词元  

> The moduli of (MATH919-)semistable curves with calibrated tails is defined to be MATH920, where MATH921 is the calibration bundle of MATH922.

```
The moduli of ( MATH919 - ) semistable curves with calibrated tails is defined to be MATH920 , where MATH921 is the calibration bundle of MATH922 .
```

**s488** · `prose#141` · assertion · 9 词元 ⚠ hyphen_affix、list_syntax  

> Hence an MATH923-point of MATH924 consists of MATH925 where

```
Hence an MATH923-point of MATH924 consists of MATH925 where
```

**s489** · `prose#142/item` · assertion · 2 词元  

> MATH926;

```
MATH926 ;
```

**s490** · `prose#143/item` · assertion · 8 词元  

> MATH927 is a line bundle on MATH928;

```
MATH927 is a line bundle on MATH928 ;
```

**s491** · `prose#144/item` · assertion · 21 词元  

> MATH929, MATH930 have no common zero, where MATH931 is the calibration bundle for the family of curves MATH932.

```
MATH929 , MATH930 have no common zero , where MATH931 is the calibration bundle for the family of curves MATH932 .
```

**s492** · `prose#145` · assertion · 16 词元 ⚠ list_syntax  

> For two families MATH933, an arrow between them consists of a triple MATH934, where

```
For two families MATH933 , an arrow between them consists of a triple MATH934 , where
```

**s493** · `prose#146/item` · assertion · 7 词元  

> MATH935 is a morphism of schemes;

```
MATH935 is a morphism of schemes ;
```

**s494** · `prose#147/item` · assertion · 7 词元 ⚠ hyphen_affix、list_syntax  

> MATH936 is a MATH937-morphism in MATH938;

```
MATH936 is a MATH937-morphism in MATH938 ;
```

**s495** · `prose#148/item` · assertion · 20 词元  

> MATH939 is an isomorphism of line bundles, such that the morphisms MATH940 and MATH941 send MATH942 to MATH943.

```
MATH939 is an isomorphism of line bundles , such that the morphisms MATH940 and MATH941 send MATH942 to MATH943 .
```

### 28. Curves with entangled tails and calibrated tails > Limits of entanglements

7 句，150 词元。

**s496** · `prose#149` · assertion · 20 词元 ⚠ hyphen_affix  

> In this subsection let MATH944 be a complete discrete valuation MATH945-algebra with residue field MATH946 and fraction field MATH947.

```
In this subsection let MATH944 be a complete discrete valuation MATH945-algebra with residue field MATH946 and fraction field MATH947 .
```

**s497** · `prose#150` · assertion · 11 词元 ⚠ diagram、hyphen_affix  

> Consider a diagram of MATH948-morphisms MATH949 and a MATH950-morphism MATH951.

```
Consider a diagram of MATH948-morphisms MATH949 and a MATH950-morphism MATH951 .
```

**s498** · `prose#150` · assertion · 42 词元 ⚠ diagram  

> Concretely, MATH952 corresponds to a family of weighted curves MATH953, MATH954 corresponds to a family of weighted curves MATH955, and MATH956 corresponds to a fibered diagram MATH957 which is compatible with the degree assignment on the weighted curves.

```
Concretely , MATH952 corresponds to a family of weighted curves MATH953 , MATH954 corresponds to a family of weighted curves MATH955 , and MATH956 corresponds to a fibered diagram MATH957 which is compatible with the degree assignment on the weighted curves .
```

**s499** · `prose#150` · assertion · 24 词元 ⚠ hyphen_affix  

> Since MATH958 is projective, by the valuative criterion for properness there is a morphism MATH959 and MATH960-morphisms MATH961, such that MATH962.

```
Since MATH958 is projective , by the valuative criterion for properness there is a morphism MATH959 and MATH960-morphisms MATH961 , such that MATH962 .
```

**s500** · `prose#150` · assertion · 16 词元 ⚠ list_syntax  

> Moreover the triple MATH963 is unique up to obvious isomorphisms that satisfy obvious commutativity relations.

```
Moreover the triple MATH963 is unique up to obvious isomorphisms that satisfy obvious commutativity relations .
```

**s501** · `prose#151` · assertion · 24 词元  

> Thus, given MATH964 and MATH965, the unique MATH966 determines an unique "limiting entanglement" for the special fiber of MATH967.

```
Thus , given MATH964 and MATH965 , the unique MATH966 determines an unique " limiting entanglement " for the special fiber of MATH967 .
```

**s502** · `prose#151` · assertion · 13 词元  

> We now describe this limiting entanglement in terms of MATH968 and MATH969.

```
We now describe this limiting entanglement in terms of MATH968 and MATH969 .
```

### 29. Curves with entangled tails and calibrated tails > Limits of entanglements > Case 1

9 句，141 词元。

**s503** · `prose#152` · assumption · 12 词元  

> Assume that there are no degree-MATH970 rational tails in MATH971.

```
Assume that there are no degree-MATH 970 rational tails in MATH971 .
```

**s504** · `prose#152` · definition · 15 词元 ⚠ list_syntax  

> Let MATH972 be the degree-MATH973 rational tails in the special fiber of MATH974.

```
Let MATH972 be the degree-MATH 973 rational tails in the special fiber of MATH974 .
```

**s505** · `prose#152` · assumption · 16 词元  

> Suppose that MATH975 intersects the other components of the special fiber at the node MATH976.

```
Suppose that MATH975 intersects the other components of the special fiber at the node MATH976 .
```

**s506** · `prose#152` · assumption · 8 词元 ⚠ hyphen_affix  

> Suppose that MATH977 has MATH978-singularity at MATH979.

```
Suppose that MATH977 has MATH978-singularity at MATH979 .
```

**s507** · `lem:limit-of-entanglement-case1` · assertion · 15 词元 ⚠ list_syntax、relation_chain  

> If MATH980 are the greatest among MATH981, then the tails MATH982 are entangled.

```
If MATH980 are the greatest among MATH981 , then the tails MATH982 are entangled .
```

**s508** · `proof#154` · assertion · 20 词元  

> As in the proof of Lemma REF104, near the image of MATH983 we can write MATH984 as MATH985.

```
As in the proof of Lemma REF104 , near the image of MATH983 we can write MATH984 as MATH985 .
```

**s509** · `proof#154` · assertion · 22 词元 ⚠ binder_operator  

> The map MATH986 sends the closed point to MATH987 and the contact order with MATH988 is MATH989 (c.f. REF105).

```
The map MATH986 sends the closed point to MATH987 and the contact order with MATH988 is MATH989 ( c.f. REF105 ) .
```

**s510** · `proof#154` · assertion · 24 词元  

> After each blow up, the contact order of the unique lift of MATH990 and the proper transform of MATH991 drops by MATH992.

```
After each blow up , the contact order of the unique lift of MATH990 and the proper transform of MATH991 drops by MATH992 .
```

**s511** · `proof#154` · assertion · 9 词元  

> Thus the Lemma follows immediately from Definition REF106.

```
Thus the Lemma follows immediately from Definition REF106 .
```

### 30. Curves with entangled tails and calibrated tails > Limits of entanglements > Case 2

12 句，235 词元。

**s512** · `prose#155` · definition · 21 词元  

> Let MATH993 be the degree-MATH994 rational tails whose restriction to MATH995 are all the entangled tails defined by MATH996.

```
Let MATH993 be the degree-MATH 994 rational tails whose restriction to MATH995 are all the entangled tails defined by MATH996 .
```

**s513** · `prose#155` · assertion · 16 词元  

> Thus MATH997 factors through MATH998 (c.f. Lemma REF107) and MATH999 factors through MATH1000.

```
Thus MATH997 factors through MATH998 ( c.f. Lemma REF107 ) and MATH999 factors through MATH1000 .
```

**s514** · `prose#155` · assertion · 29 词元 ⚠ list_syntax  

> Since MATH1001 is complete, possibly after totally ramified finite base change, MATH1002 lifts to MATH1003, so that the rational tails coming from MATH1004 are MATH1005.

```
Since MATH1001 is complete , possibly after totally ramified finite base change , MATH1002 lifts to MATH1003 , so that the rational tails coming from MATH1004 are MATH1005 .
```

**s515** · `prose#156` · assertion · 24 词元  

> By Lemma REF108 and the universal property of projective bundles, MATH1006 corresponds to a line bundle MATH1007 on MATH1008 and sections MATH1009.

```
By Lemma REF108 and the universal property of projective bundles , MATH1006 corresponds to a line bundle MATH1007 on MATH1008 and sections MATH1009 .
```

**s516** · `prose#156` · assertion · 19 词元 ⚠ list_syntax  

> Pick any trivialization for MATH1010 over MATH1011, we get nontrivial rational sections MATH1012 of MATH1013 over MATH1014.

```
Pick any trivialization for MATH1010 over MATH1011 , we get nontrivial rational sections MATH1012 of MATH1013 over MATH1014 .
```

**s517** · `prose#156` · assertion · 25 词元 ⚠ constraint_from_trigger  

> For MATH1015, let MATH1016 be vanishing order of MATH1017 at the close point, and let MATH1018 be the special fiber of MATH1019.

```
For MATH1015 , let MATH1016 be vanishing order of MATH1017 at the close point , and let MATH1018 be the special fiber of MATH1019 .
```

**s518** · `prose#156` · assertion · 15 词元  

> The following lemma is clearly independent of the choice of the trivialization for MATH1020.

```
The following lemma is clearly independent of the choice of the trivialization for MATH1020 .
```

**s519** · `lem:limit-of-entanglement-case2` · assumption · 14 词元 ⚠ list_syntax、relation_chain  

> Assume that MATH1021 are the greatest among MATH1022, then MATH1023 are entangled.

```
Assume that MATH1021 are the greatest among MATH1022 , then MATH1023 are entangled .
```

**s520** · `lem:limit-of-entanglement-case2` · assertion · 16 词元 ⚠ list_syntax  

> In particular, the entangled tails in the special fiber form a subset of MATH1024.

```
In particular , the entangled tails in the special fiber form a subset of MATH1024 .
```

**s521** · `proof#158` · assertion · 10 词元  

> The proof is similar to that of Lemma REF109.

```
The proof is similar to that of Lemma REF109 .
```

**s522** · `proof#158` · definition · 20 词元  

> We choose the trivialization of MATH1025 so that MATH1026 for all MATH1027 and MATH1028 for at least one MATH1029.

```
We choose the trivialization of MATH1025 so that MATH1026 for all MATH1027 and MATH1028 for at least one MATH1029 .
```

**s523** · `proof#158` · assertion · 26 词元 ⚠ list_syntax  

> Then the integers MATH1030 are the contact orders to the coordinate hyperplanes of the projective bundle MATH1031 (c.f. Lemma REF110, Lemma REF111).

```
Then the integers MATH1030 are the contact orders to the coordinate hyperplanes of the projective bundle MATH1031 ( c.f. Lemma REF110 , Lemma REF111 ) .
```

### 31. Curves with entangled tails and calibrated tails > Limits of calibrations

14 句，233 词元。

**s524** · `prose#159` · assumption · 12 词元 ⚠ diagram、hyphen_affix  

> Suppose we have a diagram of MATH1032-morphisms MATH1033 and MATH1034-morphisms MATH1035.

```
Suppose we have a diagram of MATH1032-morphisms MATH1033 and MATH1034-morphisms MATH1035 .
```

**s525** · `prose#159` · assertion · 28 词元 ⚠ hyphen_affix  

> Concretely, this corresponds to two family of weighted curves MATH1036 and MATH1037 over MATH1038, and a MATH1039-isomorphism MATH1040 that is compatible with the degree assignment.

```
Concretely , this corresponds to two family of weighted curves MATH1036 and MATH1037 over MATH1038 , and a MATH1039-isomorphism MATH1040 that is compatible with the degree assignment .
```

**s526** · `prose#159` · assumption · 20 词元  

> We assume that the set of irreducible components of the geometric fiber of MATH1041 do not have nontrivial monodromy.

```
We assume that the set of irreducible components of the geometric fiber of MATH1041 do not have nontrivial monodromy .
```

**s527** · `prose#159` · assertion · 10 词元  

> This can be achieved by a finite base change.

```
This can be achieved by a finite base change .
```

**s528** · `prose#159` · definition · 11 词元  

> Let MATH1042 be the calibration bundle of the family MATH1043.

```
Let MATH1042 be the calibration bundle of the family MATH1043 .
```

**s529** · `prose#159` · assertion · 7 词元 ⚠ hyphen_affix  

> The MATH1044-isomorphism of curves induces MATH1045.

```
The MATH1044-isomorphism of curves induces MATH1045 .
```

**s530** · `lem:limit-calib-1` · assumption · 26 词元 ⚠ list_syntax  

> Suppose that in the special fiber, MATH1046 has no degree-MATH1047 rational tails and MATH1048 has MATH1049 degree-MATH1050 rational tails MATH1051, MATH1052.

```
Suppose that in the special fiber , MATH1046 has no degree-MATH 1047 rational tails and MATH1048 has MATH1049 degree-MATH 1050 rational tails MATH1051 , MATH1052 .
```

**s531** · `lem:limit-calib-1` · assumption · 31 词元 ⚠ binder_operator、hyphen_affix  

> Suppose that the node on MATH1053 is a MATH1054-singularity of MATH1055, MATH1056, then REF112 extends to an isomorphism MATH1057, where MATH1058 is the closed point of MATH1059.

```
Suppose that the node on MATH1053 is a MATH1054-singularity of MATH1055 , MATH1056 , then REF112 extends to an isomorphism MATH1057 , where MATH1058 is the closed point of MATH1059 .
```

**s532** · `proof#161` · assertion · 17 词元  

> Locally near MATH1060, let MATH1061 be the reduced locus where MATH1062 remains a rational tail.

```
Locally near MATH1060 , let MATH1061 be the reduced locus where MATH1062 remains a rational tail .
```

**s533** · `proof#161` · assertion · 20 词元 ⚠ binder_operator  

> Thus locally MATH1063 as Cartier divisors, and MATH1064 is the contact order of MATH1065 to MATH1066 at MATH1067.

```
Thus locally MATH1063 as Cartier divisors , and MATH1064 is the contact order of MATH1065 to MATH1066 at MATH1067 .
```

**s534** · `proof#161` · definition · 20 词元  

> Let MATH1068 be the tautological rational section of MATH1069, i.e. the section with a pole precisely along MATH1070.

```
Let MATH1068 be the tautological rational section of MATH1069 , i.e. the section with a pole precisely along MATH1070 .
```

**s535** · `proof#161` · assertion · 18 词元 ⚠ binder_operator  

> Then MATH1071 is regular and nonvanishing and MATH1072 has a pole to the order MATH1073 at MATH1074.

```
Then MATH1071 is regular and nonvanishing and MATH1072 has a pole to the order MATH1073 at MATH1074 .
```

**s536** · `proof#161` · assertion · 8 词元  

> The isomorphism REF113 takes MATH1075 to MATH1076.

```
The isomorphism REF113 takes MATH1075 to MATH1076 .
```

**s537** · `proof#161` · assertion · 5 词元  

> Thus the Lemma follows.

```
Thus the Lemma follows .
```

### 32. Quasimap invariants with entangled tails > The moduli and its virtual fundamental class

37 句，553 词元。

**s538** · `prose#163` · assertion · 9 词元  

> We fix MATH1077 and a curve class MATH1078.

```
We fix MATH1077 and a curve class MATH1078 .
```

**s539** · `prose#163` · definition · 3 词元 ⚠ constraint_from_trigger  

> Let MATH1079.

```
Let MATH1079 .
```

**s540** · `prose#163` · definition · 18 词元 ⚠ hyphen_affix  

> Let MATH1080 be the stack of genus-MATH1081, MATH1082-marked quasimaps to MATH1083 with curve class MATH1084.

```
Let MATH1080 be the stack of genus-MATH 1081 , MATH1082-marked quasimaps to MATH1083 with curve class MATH1084 .
```

**s541** · `prose#163` · definition · 11 词元  

> Let MATH1085 be the open substack where the quasimap has no

```
Let MATH1085 be the open substack where the quasimap has no
```

**s542** · `prose#164/item` · assertion · 12 词元  

> rational tail of degree MATH1086 or rational bridge of degree MATH1087,

```
rational tail of degree MATH1086 or rational bridge of degree MATH1087 ,
```

**s543** · `prose#165/item` · assertion · 6 词元  

> base point of length MATH1088.

```
base point of length MATH1088 .
```

**s544** · `prose#166` · assertion · 36 词元  

> For a family of quasimaps, the degree assignment induced by the degree of the quasimaps on each irreducible component is continuous, in the sense that it is the degree of a line bundle.

```
For a family of quasimaps , the degree assignment induced by the degree of the quasimaps on each irreducible component is continuous , in the sense that it is the degree of a line bundle .
```

**s545** · `prose#166` · assertion · 17 词元  

> Taking the underlying curves weighted by the degree of the quasimaps defines a forgetful morphism MATH1089.

```
Taking the underlying curves weighted by the degree of the quasimaps defines a forgetful morphism MATH1089 .
```

**s546** · `def:semistable-quasimaps-entangled-tails` · definition · 25 词元 ⚠ hyphen_affix、list_syntax  

> We define the stack of genus-MATH1090, MATH1091-pointed, MATH1092-semistable quasimaps with entangled tails to MATH1093 with curve class MATH1094 to be MATH1095.

```
We define the stack of genus-MATH 1090 , MATH1091-pointed , MATH1092-semistable quasimaps with entangled tails to MATH1093 with curve class MATH1094 to be MATH1095 .
```

**s547** · `prose#168` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> For any scheme MATH1096, we denote an MATH1097-point of MATH1098 by MATH1099, where MATH1100 and MATH1101.

```
For any scheme MATH1096 , we denote an MATH1097-point of MATH1098 by MATH1099 , where MATH1100 and MATH1101 .
```

**s548** · `prose#168` · assertion · 33 词元 ⚠ hyphen_affix、list_syntax  

> By definition, an arrow MATH1102 between two families of MATH1103-semistable quasimaps with entangled tails consists of a morphisms MATH1104, a MATH1105-morphism MATH1106, and a MATH1107-morphism from MATH1108 to MATH1109.

```
By definition , an arrow MATH1102 between two families of MATH1103-semistable quasimaps with entangled tails consists of a morphisms MATH1104 , a MATH1105-morphism MATH1106 , and a MATH1107-morphism from MATH1108 to MATH1109 .
```

**s549** · `prose#168` · assertion · 26 词元 ⚠ hyphen_affix  

> Note that since the composition of forgetful morphisms MATH1110 is representable, the MATH1111-morphism MATH1112 is completely determined by the isomorphism MATH1113 of underlying curves.

```
Note that since the composition of forgetful morphisms MATH1110 is representable , the MATH1111-morphism MATH1112 is completely determined by the isomorphism MATH1113 of underlying curves .
```

**s550** · `lem:artin-stack` · assertion · 16 词元  

> The stack MATH1114 is an Artin stack of finite type, with finite-type separated diagonal.

```
The stack MATH1114 is an Artin stack of finite type , with finite-type separated diagonal .
```

**s551** · `proof#170/item1` · assertion · 8 词元  

> the last MATH1115 markings are nonorbifold markings;

```
the last MATH1115 markings are nonorbifold markings ;
```

**s552** · `proof#170/item2` · assertion · 18 词元  

> after forgetting the last MATH1116 markings (without stabilization), the resulting quasimap lies in MATH1117.

```
after forgetting the last MATH1116 markings ( without stabilization ) , the resulting quasimap lies in MATH1117 .
```

**s553** · `proof#170/item3` · assertion · 11 词元  

> Then forgetting the last MATH1118 markings defines a surjection MATH1119.

```
Then forgetting the last MATH1118 markings defines a surjection MATH1119 .
```

**s554** · `proof#170/item3` · assertion · 13 词元  

> By REF114 (c.f. REF115), MATH1120 is of finite type.

```
By REF114 ( c.f. REF115 ) , MATH1120 is of finite type .
```

**s555** · `proof#170/item3` · assertion · 15 词元  

> Hence MATH1121 is of finite type and thus MATH1122 is also of finite type.

```
Hence MATH1121 is of finite type and thus MATH1122 is also of finite type .
```

**s556** · `proof#170/item3` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s557** · `definition#171` · assertion · 19 词元 ⚠ hyphen_affix  

> An MATH1123-family of MATH1124-semistable quasimaps with entangled tails is MATH1125-stable if the underlying family of quasimaps is MATH1126-stable.

```
An MATH1123-family of MATH1124-semistable quasimaps with entangled tails is MATH1125-stable if the underlying family of quasimaps is MATH1126-stable .
```

**s558** · `definition#171` · assertion · 16 词元 ⚠ hyphen_affix  

> In other words, it is MATH1127-stable if there is no length-MATH1128 base point.

```
In other words , it is MATH1127-stable if there is no length-MATH 1128 base point .
```

**s559** · `prose#172` · definition · 23 词元 ⚠ hyphen_affix  

> We denote by MATH1129 the moduli of genus-MATH1130, MATH1131-marked MATH1132-stable quasimaps to MATH1133 with entangled tails of curve class MATH1134.

```
We denote by MATH1129 the moduli of genus-MATH 1130 , MATH1131-marked MATH1132-stable quasimaps to MATH1133 with entangled tails of curve class MATH1134 .
```

**s560** · `prose#172` · assertion · 12 词元  

> As in Definition REF116, we have a natural isomorphism MATH1135.

```
As in Definition REF116 , we have a natural isomorphism MATH1135 .
```

**s561** · `prose#172` · assertion · 10 词元  

> Since MATH1136 is a proper Deligne-Mumford stack, we obtain

```
Since MATH1136 is a proper Deligne-Mumford stack , we obtain
```

**s562** · `lemma#173` · assertion · 9 词元  

> The stack MATH1137 is a proper Deligne-Mumford stack.

```
The stack MATH1137 is a proper Deligne-Mumford stack .
```

**s563** · `prose#174` · assertion · 20 词元  

> Recall from REF117 that MATH1138 has a relative perfect obstruction theory relative to the moduli MATH1139 of twisted curves.

```
Recall from REF117 that MATH1138 has a relative perfect obstruction theory relative to the moduli MATH1139 of twisted curves .
```

**s564** · `prose#174` · assertion · 24 词元  

> Since the morphism MATH1140 forgetting the degree assignment is étale, the construction also produces a relative perfect obstruction theory relative to MATH1141.

```
Since the morphism MATH1140 forgetting the degree assignment is étale , the construction also produces a relative perfect obstruction theory relative to MATH1141 .
```

**s565** · `prose#174` · assertion · 16 词元  

> The induced virtual fundamental classes are the same, by REF118(c.f. REF119).

```
The induced virtual fundamental classes are the same , by REF118 ( c.f. REF119 ) .
```

**s566** · `prose#174` · assertion · 6 词元  

> We briefly recall the construction.

```
We briefly recall the construction .
```

**s567** · `prose#174` · definition · 13 词元  

> Let MATH1142 be the universal curve and MATH1143 be the universal quasimap.

```
Let MATH1142 be the universal curve and MATH1143 be the universal quasimap .
```

**s568** · `prose#174` · assertion · 17 词元  

> Then we have a relative perfect obstruction theory MATH1144, inducing the virtual fundamental class MATH1145.

```
Then we have a relative perfect obstruction theory MATH1144 , inducing the virtual fundamental class MATH1145 .
```

**s569** · `prose#175` · assertion · 15 词元  

> Similarly, let MATH1146 be the universal curve and MATH1147 be the universal quasimap.

```
Similarly , let MATH1146 be the universal curve and MATH1147 be the universal quasimap .
```

**s570** · `prose#175` · assertion · 9 词元  

> We have a relative perfect obstruction theory MATH1148.

```
We have a relative perfect obstruction theory MATH1148 .
```

**s571** · `prose#175` · assertion · 14 词元 ⚠ list_syntax  

> Indeed, MATH1149 is the pullback of MATH1150 via the forgetful morphism MATH1151.

```
Indeed , MATH1149 is the pullback of MATH1150 via the forgetful morphism MATH1151 .
```

**s572** · `prose#175` · assertion · 8 词元  

> This defines the virtual fundamental class MATH1152.

```
This defines the virtual fundamental class MATH1152 .
```

**s573** · `lem:vir-cycle-comp-entangled-tails` · assertion · 15 词元 ⚠ list_syntax  

> Under the forgetful morphism MATH1153, the pushforward of MATH1154 is equal to MATH1155.

```
Under the forgetful morphism MATH1153 , the pushforward of MATH1154 is equal to MATH1155 .
```

**s574** · `proof#177` · assertion · 6 词元  

> This follows immediately from REF120.

```
This follows immediately from REF120 .
```

### 33. Quasimap invariants with entangled tails > Splitting off entangled tails

22 句，377 词元。

**s575** · `prose#178` · assertion · 30 词元 ⚠ constraint_from_trigger  

> Recall that for MATH1156, the boundary divisors MATH1157 is the closure of the locally closed reduced substack where there are exactly MATH1158 entangled tails (Definition REF121).

```
Recall that for MATH1156 , the boundary divisors MATH1157 is the closure of the locally closed reduced substack where there are exactly MATH1158 entangled tails ( Definition REF121 ) .
```

**s576** · `prose#178` · assertion · 17 词元  

> We now study the Gysin pullback of the virtual fundamental class to the preimage of MATH1159.

```
We now study the Gysin pullback of the virtual fundamental class to the preimage of MATH1159 .
```

**s577** · `prose#178` · assertion · 12 词元  

> More specifically, recall that MATH1160 is the gluing morphism REF122.

```
More specifically , recall that MATH1160 is the gluing morphism REF122 .
```

**s578** · `prose#178` · definition · 9 词元 ⚠ diagram  

> Define MATH1161 by the following fibered diagram MATH1162.

```
Define MATH1161 by the following fibered diagram MATH1162 .
```

**s579** · `prose#178` · definition · 4 词元 ⚠ list_syntax  

> We define MATH1163.

```
We define MATH1163 .
```

**s580** · `prose#178` · assertion · 16 词元  

> The map MATH1164 factors as the composition of morphisms (c.f. Lemma REF123) MATH1165.

```
The map MATH1164 factors as the composition of morphisms ( c.f. Lemma REF123 ) MATH1165 .
```

**s581** · `prose#178` · assertion · 20 词元 ⚠ hyphen_affix  

> Recall that MATH1166 means the fiber product over MATH1167 matching the orders of automorphism groups at the last MATH1168-markings.

```
Recall that MATH1166 means the fiber product over MATH1167 matching the orders of automorphism groups at the last MATH1168-markings .
```

**s582** · `prose#178` · assertion · 27 词元 ⚠ constraint_from_trigger、diagram  

> We have the obvious fibered diagram MATH1169, where MATH1170 runs through all the decomposition of effective curve classes MATH1171 such that MATH1172 for each MATH1173.

```
We have the obvious fibered diagram MATH1169 , where MATH1170 runs through all the decomposition of effective curve classes MATH1171 such that MATH1172 for each MATH1173 .
```

**s583** · `prose#179` · assertion · 15 词元 ⚠ diagram  

> Taking fiber products along the arrows in REF124 gives us the fibered diagram MATH1174.

```
Taking fiber products along the arrows in REF124 gives us the fibered diagram MATH1174 .
```

**s584** · `prose#179` · assertion · 49 词元 ⚠ hyphen_affix  

> By Lemma REF125, the map MATH1175 above is the inflated projective bundle MATH1176, where MATH1177 is line bundle formed by the tensor product of the relative tangent space at the MATH1178-th marking of MATH1179, and the relative tangent space at the unique marking of MATH1180.

```
By Lemma REF125 , the map MATH1175 above is the inflated projective bundle MATH1176 , where MATH1177 is line bundle formed by the tensor product of the relative tangent space at the MATH1178-th marking of MATH1179 , and the relative tangent space at the unique marking of MATH1180 .
```

**s585** · `prose#179` · assertion · 6 词元  

> In particular MATH1181 is flat.

```
In particular MATH1181 is flat .
```

**s586** · `lem:int-with-D-k-1` · assertion · 9 词元 ⚠ binder_operator  

> MATH1182, where MATH1183 is the diagonal morphism.

```
MATH1182 , where MATH1183 is the diagonal morphism .
```

**s587** · `proof#181` · assertion · 15 词元  

> We have introduced the relative perfect obstruction theory on MATH1184, relative to MATH1185.

```
We have introduced the relative perfect obstruction theory on MATH1184 , relative to MATH1185 .
```

**s588** · `proof#181` · definition · 6 词元  

> We denote it by MATH1186.

```
We denote it by MATH1186 .
```

**s589** · `proof#181` · assertion · 12 词元  

> Consider the pullback of MATH1187 along the sequence of maps REF126.

```
Consider the pullback of MATH1187 along the sequence of maps REF126 .
```

**s590** · `proof#181` · assertion · 14 词元  

> The pullback of MATH1188 to each space defines a relative perfect obstruction theory.

```
The pullback of MATH1188 to each space defines a relative perfect obstruction theory .
```

**s591** · `proof#181` · assertion · 36 词元 ⚠ binder_operator、list_syntax  

> By a standard argument, as in the proof of the splitting node axiom in Gromov-Witten theory, MATH1189 is equal to the virtual cycle defined by the pullback of MATH1190, relative to MATH1191.

```
By a standard argument , as in the proof of the splitting node axiom in Gromov-Witten theory , MATH1189 is equal to the virtual cycle defined by the pullback of MATH1190 , relative to MATH1191 .
```

**s592** · `proof#181` · assertion · 10 词元  

> The proof is parallel to the proof of REF127 .

```
The proof is parallel to the proof of REF127 .
```

**s593** · `proof#181` · assertion · 7 词元  

> See also REF128, and REF129.

```
See also REF128 , and REF129 .
```

**s594** · `proof#181` · assertion · 40 词元  

> Since the map MATH1192 is flat, the discussion above shows that the right hand side of REF130 is the virtual cycle defined by the pullback of MATH1193, as a relative perfect obstruction theory relative to MATH1194 REF132.

```
Since the map MATH1192 is flat , the discussion above shows that the right hand side of REF130 is the virtual cycle defined by the pullback of MATH1193 , as a relative perfect obstruction theory relative to MATH1194 REF132 .
```

**s595** · `proof#181` · assertion · 17 词元  

> Similarly, the left hand side of REF131 is also defined by the pullback of MATH1195.

```
Similarly , the left hand side of REF131 is also defined by the pullback of MATH1195 .
```

**s596** · `proof#181` · assertion · 6 词元  

> Hence they must be equal.

```
Hence they must be equal .
```

### 34. The master space and its virtual fundamental class

4 句，30 词元。

**s597** · `prose#182` · assertion · 7 词元  

> We now define a master space relating

```
We now define a master space relating
```

**s598** · `prose#183/item` · assertion · 6 词元 ⚠ hyphen_affix  

> MATH1196-stable quasimaps with entangled tails;

```
MATH1196-stable quasimaps with entangled tails ;
```

**s599** · `prose#184/item` · assertion · 3 词元 ⚠ hyphen_affix  

> MATH1197-stable quasimaps.

```
MATH1197-stable quasimaps .
```

**s600** · `prose#185` · assertion · 14 词元 ⚠ hyphen_affix  

> The objects parameterized by it will be called MATH1198-stable quasimaps with calibrated tails.

```
The objects parameterized by it will be called MATH1198-stable quasimaps with calibrated tails .
```

### 35. The master space and its virtual fundamental class > The definition of the master space

104 句，1465 词元。

**s601** · `prose#186` · assertion · 5 词元  

> Fix MATH1199 as before.

```
Fix MATH1199 as before .
```

**s602** · `prose#186` · assertion · 13 词元 ⚠ relation_chain  

> Note that we have assumed that MATH1200, and MATH1201 when MATH1202.

```
Note that we have assumed that MATH1200 , and MATH1201 when MATH1202 .
```

**s603** · `prose#187` · definition · 13 词元  

> Let MATH1203 be the calibration bundle of MATH1204 (Definition REF133).

```
Let MATH1203 be the calibration bundle of MATH1204 ( Definition REF133 ) .
```

**s604** · `prose#187` · assertion · 13 词元  

> Recall from Definition REF134 the moduli MATH1205 of curves with calibrated tails.

```
Recall from Definition REF134 the moduli MATH1205 of curves with calibrated tails .
```

**s605** · `def:ss-quasimap-with-calibrated-tails` · assertion · 24 词元 ⚠ hyphen_affix  

> The moduli of genus-MATH1206, MATH1207-marked MATH1208-semistable quasimaps with calibrated tails to MATH1209 of curve class MATH1210 is defined to be MATH1211.

```
The moduli of genus-MATH 1206 , MATH1207-marked MATH1208-semistable quasimaps with calibrated tails to MATH1209 of curve class MATH1210 is defined to be MATH1211 .
```

**s606** · `prose#189` · assertion · 17 词元  

> By Lemma REF135, this is an Artin stack of finite type with finite-type separated diagonal.

```
By Lemma REF135 , this is an Artin stack of finite type with finite-type separated diagonal .
```

**s607** · `prose#189` · definition · 6 词元  

> Let MATH1212 be any scheme.

```
Let MATH1212 be any scheme .
```

**s608** · `prose#189` · definition · 8 词元  

> We write MATH1213 where MATH1214 and MATH1215.

```
We write MATH1213 where MATH1214 and MATH1215 .
```

**s609** · `prose#190` · assertion · 8 词元  

> We now come to the stability condition.

```
We now come to the stability condition .
```

**s610** · `prose#190` · definition · 9 词元 ⚠ list_syntax  

> Let MATH1216 be a geometric point of MATH1217.

```
Let MATH1216 be a geometric point of MATH1217 .
```

**s611** · `def:constant-tail` · assertion · 21 词元  

> A degree-MATH1218 rational tail MATH1219 is called a constant tail if MATH1220 contains a base point of length MATH1221.

```
A degree-MATH 1218 rational tail MATH1219 is called a constant tail if MATH1220 contains a base point of length MATH1221 .
```

**s612** · `prose#192` · assertion · 25 词元  

> In other words, MATH1222 is a constant tail if and only if the rational map MATH1223 induced by MATH1224 is a constant map.

```
In other words , MATH1222 is a constant tail if and only if the rational map MATH1223 induced by MATH1224 is a constant map .
```

**s613** · `def:mspace-stability/item1` · assertion · 8 词元  

> any constant tail is an entangled tail;

```
any constant tail is an entangled tail ;
```

**s614** · `def:mspace-stability/item2` · assertion · 26 词元  

> if the geometric fiber MATH1225 of MATH1226 has rational tails of degree MATH1227, then those rational tails contain all the length-MATH1228 base points;

```
if the geometric fiber MATH1225 of MATH1226 has rational tails of degree MATH1227 , then those rational tails contain all the length-MATH 1228 base points ;
```

**s615** · `def:mspace-stability/item3` · assertion · 10 词元 ⚠ hyphen_affix、list_syntax  

> if MATH1229, then MATH1230 is an MATH1231-stable quasimap;

```
if MATH1229 , then MATH1230 is an MATH1231-stable quasimap ;
```

**s616** · `def:mspace-stability/item4` · assertion · 10 词元 ⚠ hyphen_affix、list_syntax  

> if MATH1232, then MATH1233 is an MATH1234-stable quasimap.

```
if MATH1232 , then MATH1233 is an MATH1234-stable quasimap .
```

**s617** · `prose#194` · assertion · 13 词元  

> Note that constant tails are allowed neither in MATH1235 nor in MATH1236.

```
Note that constant tails are allowed neither in MATH1235 nor in MATH1236 .
```

**s618** · `prose#194` · assertion · 10 词元  

> Hence they are allowed only when MATH1237 and MATH1238.

```
Hence they are allowed only when MATH1237 and MATH1238 .
```

**s619** · `prose#195` · definition · 24 词元 ⚠ hyphen_affix  

> We denote by MATH1239 the category of genus-MATH1240, MATH1241-marked, MATH1242-stable quasimaps with calibrated tails to MATH1243 of curve class MATH1244.

```
We denote by MATH1239 the category of genus-MATH 1240 , MATH1241-marked , MATH1242-stable quasimaps with calibrated tails to MATH1243 of curve class MATH1244 .
```

**s620** · `prose#195` · assertion · 11 词元  

> Here MATH1245 means "{MATH1246aster} space".

```
Here MATH1245 means " { MATH1246 aster } space " .
```

**s621** · `lem:open-condition` · assertion · 9 词元  

> The stability condition above is an open condition.

```
The stability condition above is an open condition .
```

**s622** · `proof#197` · assertion · 15 词元  

> It is clear that (3) and (4) are open conditions.

```
It is clear that ( 3 ) and ( 4 ) are open conditions .
```

**s623** · `proof#197` · assertion · 17 词元  

> It is easy to see that (1) and (2) are constructible conditions.

```
It is easy to see that ( 1 ) and ( 2 ) are constructible conditions .
```

**s624** · `proof#197` · assertion · 10 词元  

> Thus we can use the valuative criterion for openness.

```
Thus we can use the valuative criterion for openness .
```

**s625** · `proof#197` · assertion · 12 词元  

> We first show that (1) is an open condition.

```
We first show that ( 1 ) is an open condition .
```

**s626** · `proof#197` · assertion · 17 词元 ⚠ hyphen_affix、list_syntax  

> Take any discrete valuation MATH1247-algebra MATH1248 with residue field MATH1249 and consider any semistable family MATH1250.

```
Take any discrete valuation MATH1247-algebra MATH1248 with residue field MATH1249 and consider any semistable family MATH1250 .
```

**s627** · `proof#197` · assertion · 35 词元 ⚠ list_syntax  

> Up to finite base change, let MATH1251 be the degree-MATH1252 rational tails coming from the generic fiber, among which MATH1253 are the entangled tails of the generic fiber (MATH1254).

```
Up to finite base change , let MATH1251 be the degree-MATH 1252 rational tails coming from the generic fiber , among which MATH1253 are the entangled tails of the generic fiber ( MATH1254 ) .
```

**s628** · `proof#197` · definition · 11 词元 ⚠ constraint_from_trigger  

> Let MATH1255 be the special fiber of MATH1256 for MATH1257.

```
Let MATH1255 be the special fiber of MATH1256 for MATH1257 .
```

**s629** · `proof#197` · assumption · 25 词元  

> Suppose the generic fiber does not satisfy (1), say MATH1258 is a constant but not entangled tail in the generic fiber.

```
Suppose the generic fiber does not satisfy ( 1 ) , say MATH1258 is a constant but not entangled tail in the generic fiber .
```

**s630** · `proof#197` · assertion · 7 词元  

> Then MATH1259 is a constant tail.

```
Then MATH1259 is a constant tail .
```

**s631** · `proof#197` · assertion · 11 词元  

> However, by Lemma REF136, MATH1260 is not entangled.

```
However , by Lemma REF136 , MATH1260 is not entangled .
```

**s632** · `proof#197` · assertion · 11 词元  

> Thus (1) is violated by the special fiber.

```
Thus ( 1 ) is violated by the special fiber .
```

**s633** · `proof#197` · assertion · 15 词元  

> Hence the valuative criterion is satisfied and (1) is an open condition.

```
Hence the valuative criterion is satisfied and ( 1 ) is an open condition .
```

**s634** · `proof#197` · assertion · 8 词元  

> We now come to (2).

```
We now come to ( 2 ) .
```

**s635** · `proof#197` · assertion · 35 词元  

> Although (2) itself is not an open condition in general, we will show that (2) is an open condition on the open subset where (1) holds true.

```
Although ( 2 ) itself is not an open condition in general , we will show that ( 2 ) is an open condition on the open subset where ( 1 ) holds true .
```

**s636** · `proof#197` · assertion · 38 词元 ⚠ list_syntax  

> In the same setting as above, suppose that the generic fiber does not satisfy (2), i.e. there is a length-MATH1261 base point in the generic fiber that does not lie on MATH1262.

```
In the same setting as above , suppose that the generic fiber does not satisfy ( 2 ) , i.e. there is a length-MATH 1261 base point in the generic fiber that does not lie on MATH1262 .
```

**s637** · `proof#197` · assertion · 22 词元 ⚠ list_syntax  

> The limit of that will be a length-MATH1263 base point in the special fiber that does not lie on MATH1264.

```
The limit of that will be a length-MATH 1263 base point in the special fiber that does not lie on MATH1264 .
```

**s638** · `proof#197` · assertion · 29 词元  

> Then in the special fiber either (2) is violated or there is a new degree-MATH1265 rational tail MATH1266 that contains a length-MATH1267 base point.

```
Then in the special fiber either ( 2 ) is violated or there is a new degree-MATH 1265 rational tail MATH1266 that contains a length-MATH 1267 base point .
```

**s639** · `proof#197` · assertion · 13 词元  

> In the latter case, MATH1268 is not entangled by Lemma REF137.

```
In the latter case , MATH1268 is not entangled by Lemma REF137 .
```

**s640** · `proof#197` · assertion · 7 词元  

> Thus (1) is violated.

```
Thus ( 1 ) is violated .
```

**s641** · `proof#197` · assertion · 17 词元  

> This prove that (2) is an open condition where (1) holds true.

```
This prove that ( 2 ) is an open condition where ( 1 ) holds true .
```

**s642** · `proof#197` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s643** · `prose#198` · assertion · 9 词元 ⚠ hyphen_affix、relation_chain  

> Consider an MATH1269-stable quasimap with calibrated tails MATH1270.

```
Consider an MATH1269-stable quasimap with calibrated tails MATH1270 .
```

**s644** · `prose#198` · definition · 19 词元 ⚠ constraint_from_trigger、relation_chain  

> Let MATH1271 be a degree-MATH1272 tail and MATH1273 be the node (or marking if MATH1274).

```
Let MATH1271 be a degree-MATH 1272 tail and MATH1273 be the node ( or marking if MATH1274 ) .
```

**s645** · `def:fixed-tails` · definition · 11 词元 ⚠ list_syntax  

> We call MATH1275 a fixed tail if MATH1276 is infinite.

```
We call MATH1275 a fixed tail if MATH1276 is infinite .
```

**s646** · `lem:fixed-tail` · assumption · 14 词元  

> Suppose MATH1277 is a fixed tail, then MATH1278 is a constant tail.

```
Suppose MATH1277 is a fixed tail , then MATH1278 is a constant tail .
```

**s647** · `lem:fixed-tail` · assertion · 14 词元 ⚠ hyphen_affix、list_syntax  

> Moreover, MATH1279 is MATH1280-dimensional, acting nontrivially on the tangent space MATH1281.

```
Moreover , MATH1279 is MATH1280-dimensional , acting nontrivially on the tangent space MATH1281 .
```

**s648** · `proof#201` · assumption · 8 词元  

> Suppose that MATH1282 is a fixed tail.

```
Suppose that MATH1282 is a fixed tail .
```

**s649** · `proof#201` · assertion · 8 词元 ⚠ hyphen_affix、list_syntax  

> Then MATH1283 cannot be an MATH1284-stable quasimap.

```
Then MATH1283 cannot be an MATH1284-stable quasimap .
```

**s650** · `proof#201` · assertion · 13 词元  

> Hence it must have a unique base point MATH1285 of length MATH1286.

```
Hence it must have a unique base point MATH1285 of length MATH1286 .
```

**s651** · `proof#201` · assertion · 7 词元  

> Hence it is a constant tail.

```
Hence it is a constant tail .
```

**s652** · `proof#201` · assertion · 24 词元 ⚠ list_syntax  

> Moreover, the forgetful map MATH1287 factors through MATH1288 and has a finite kernel (c.f. the proof of REF138 and REF139).

```
Moreover , the forgetful map MATH1287 factors through MATH1288 and has a finite kernel ( c.f. the proof of REF138 and REF139 ) .
```

**s653** · `proof#201` · assertion · 6 词元  

> This proves the second statement.

```
This proves the second statement .
```

**s654** · `remark#202` · assertion · 18 词元  

> Indeed, the automorphism group of MATH1289 as a pair of Deligne-Mumford stacks only acts on MATH1290.

```
Indeed , the automorphism group of MATH1289 as a pair of Deligne-Mumford stacks only acts on MATH1290 .
```

**s655** · `remark#202` · assertion · 15 词元  

> The automorphism group MATH1291 as a curve with a trivialized-gerbe-marking does act on MATH1292.

```
The automorphism group MATH1291 as a curve with a trivialized-gerbe-marking does act on MATH1292 .
```

**s656** · `remark#202` · assertion · 19 词元  

> The distinction is not important here, since we only care about whether the automorphism group is finite.

```
The distinction is not important here , since we only care about whether the automorphism group is finite .
```

**s657** · `prose#203` · definition · 22 词元 ⚠ list_syntax  

> We write MATH1293, where MATH1294 are all the entangled tails, MATH1295 is the union of the other irreducible components.

```
We write MATH1293 , where MATH1294 are all the entangled tails , MATH1295 is the union of the other irreducible components .
```

**s658** · `prose#203` · definition · 5 词元 ⚠ constraint_from_trigger  

> Let MATH1296, MATH1297.

```
Let MATH1296 , MATH1297 .
```

**s659** · `lem:auto-eta/item1` · assertion · 10 词元  

> there is at least one degree-MATH1298 tail, and

```
there is at least one degree-MATH 1298 tail , and
```

**s660** · `lem:auto-eta/item2` · assertion · 8 词元  

> each entangled tail is a fixed tail.

```
each entangled tail is a fixed tail .
```

**s661** · `lem:auto-eta/item3` · assertion · 28 词元 ⚠ constraint_from_trigger  

> Moreover, when MATH1299 is infinite, let MATH1300 be the identity component, then MATH1301 acting on each MATH1302 by the same nonzero weight for MATH1303.

```
Moreover , when MATH1299 is infinite , let MATH1300 be the identity component , then MATH1301 acting on each MATH1302 by the same nonzero weight for MATH1303 .
```

**s662** · `rmk:tails-comparison` · assertion · 18 词元  

> Note that (2) is equivalent to that for any degree-MATH1304 tail MATH1305, MATH1306.

```
Note that ( 2 ) is equivalent to that for any degree-MATH 1304 tail MATH1305 , MATH1306 .
```

**s663** · `rmk:tails-comparison` · assertion · 15 词元 ⚠ hyphen_affix  

> While for a general MATH1307-stable MATH1308 we only have the direction "MATH1309".

```
While for a general MATH1307-stable MATH1308 we only have the direction " MATH1309 " .
```

**s664** · `proof#206` · assertion · 7 词元  

> We first make some general observation.

```
We first make some general observation .
```

**s665** · `proof#206` · assertion · 7 词元  

> By definition, MATH1310 is connected.

```
By definition , MATH1310 is connected .
```

**s666** · `proof#206` · assertion · 11 词元  

> Hence it takes each irreducible component of MATH1311 to itself.

```
Hence it takes each irreducible component of MATH1311 to itself .
```

**s667** · `proof#206` · assertion · 11 词元  

> By the stability condition, MATH1312 contains no constant tail.

```
By the stability condition , MATH1312 contains no constant tail .
```

**s668** · `proof#206` · assertion · 13 词元 ⚠ hyphen_affix、list_syntax  

> Hence MATH1313 is an MATH1314-stable quasimap, which has finitely many automorphisms.

```
Hence MATH1313 is an MATH1314-stable quasimap , which has finitely many automorphisms .
```

**s669** · `proof#206` · assertion · 7 词元  

> Hence MATH1315 acts trivially on MATH1316.

```
Hence MATH1315 acts trivially on MATH1316 .
```

**s670** · `proof#206` · assertion · 9 词元  

> In particular it acts trivially on each MATH1317.

```
In particular it acts trivially on each MATH1317 .
```

**s671** · `proof#206` · assertion · 30 词元 ⚠ list_syntax  

> Since MATH1318 is representable, the automorphisms of MATH1319 are the automorphisms of the quasimap MATH1320 that fixes MATH1321, viewed as a point in the fiber of MATH1322.

```
Since MATH1318 is representable , the automorphisms of MATH1319 are the automorphisms of the quasimap MATH1320 that fixes MATH1321 , viewed as a point in the fiber of MATH1322 .
```

**s672** · `proof#206` · assertion · 12 词元 ⚠ big_delimiter  

> By Lemma REF140, this implies MATH1323 acts trivially on MATH1324.

```
By Lemma REF140 , this implies MATH1323 acts trivially on MATH1324 .
```

**s673** · `proof#206` · assertion · 15 词元 ⚠ constraint_from_trigger  

> Hence MATH1325 acts on MATH1326 by the same character of MATH1327, for MATH1328.

```
Hence MATH1325 acts on MATH1326 by the same character of MATH1327 , for MATH1328 .
```

**s674** · `proof#206` · assertion · 19 词元  

> By Lemma REF141, MATH1329 is a fixed tail if and only if MATH1330 acts nontrivially on MATH1331.

```
By Lemma REF141 , MATH1329 is a fixed tail if and only if MATH1330 acts nontrivially on MATH1331 .
```

**s675** · `proof#206` · assertion · 10 词元  

> We now prove the "only if" part.

```
We now prove the " only if " part .
```

**s676** · `proof#206` · assertion · 24 词元  

> If there is no rational tail of degree MATH1332, then MATH1333 and we have shown that MATH1334 is finite in this case.

```
If there is no rational tail of degree MATH1332 , then MATH1333 and we have shown that MATH1334 is finite in this case .
```

**s677** · `proof#206` · assertion · 20 词元  

> Now suppose that some entangled tail MATH1335 is not a fixed tail, then MATH1336 acts trivially on MATH1337.

```
Now suppose that some entangled tail MATH1335 is not a fixed tail , then MATH1336 acts trivially on MATH1337 .
```

**s678** · `proof#206` · assertion · 8 词元  

> Hence MATH1338 acts trivially on each MATH1339.

```
Hence MATH1338 acts trivially on each MATH1339 .
```

**s679** · `proof#206` · assertion · 8 词元  

> Hence MATH1340 acts trivially on each MATH1341.

```
Hence MATH1340 acts trivially on each MATH1341 .
```

**s680** · `proof#206` · assertion · 15 词元  

> Since MATH1342 acts on MATH1343 trivially, MATH1344 is trivial and MATH1345 is finite.

```
Since MATH1342 acts on MATH1343 trivially , MATH1344 is trivial and MATH1345 is finite .
```

**s681** · `proof#206` · assertion · 9 词元  

> We then prove the "if" part.

```
We then prove the " if " part .
```

**s682** · `proof#206` · assumption · 10 词元  

> Suppose all the MATH1346's are fixed tails.

```
Suppose all the MATH1346 ' s are fixed tails .
```

**s683** · `proof#206` · definition · 19 词元 ⚠ constraint_from_trigger  

> Let MATH1347 act on each MATH1348 such that the weights on MATH1349 are the same, for MATH1350.

```
Let MATH1347 act on each MATH1348 such that the weights on MATH1349 are the same , for MATH1350 .
```

**s684** · `proof#206` · assertion · 5 词元  

> Then it preserves MATH1351.

```
Then it preserves MATH1351 .
```

**s685** · `proof#206` · assertion · 11 词元  

> By Lemma REF142, it preserves MATH1352 for each MATH1353.

```
By Lemma REF142 , it preserves MATH1352 for each MATH1353 .
```

**s686** · `proof#206` · assertion · 10 词元  

> Hence MATH1354 is contained in the image of MATH1355.

```
Hence MATH1354 is contained in the image of MATH1355 .
```

**s687** · `proof#206` · assertion · 6 词元  

> Thus MATH1356 must be infinite.

```
Thus MATH1356 must be infinite .
```

**s688** · `lem:finite-auto` · assumption · 5 词元 ⚠ hyphen_affix  

> Suppose MATH1357 is MATH1358-stable.

```
Suppose MATH1357 is MATH1358-stable .
```

**s689** · `lem:finite-auto` · assertion · 7 词元  

> Then MATH1359 has finitely many automorphisms.

```
Then MATH1359 has finitely many automorphisms .
```

**s690** · `proof#208` · definition · 8 词元  

> Let MATH1360 be as in Lemma REF143.

```
Let MATH1360 be as in Lemma REF143 .
```

**s691** · `proof#208` · assertion · 10 词元  

> Since MATH1361, the restriction map MATH1362 is injective.

```
Since MATH1361 , the restriction map MATH1362 is injective .
```

**s692** · `proof#208` · assertion · 13 词元  

> Thus we only need to consider the case when MATH1363 is infinite.

```
Thus we only need to consider the case when MATH1363 is infinite .
```

**s693** · `proof#208` · assertion · 12 词元  

> In this case, MATH1364 has at least one constant tails.

```
In this case , MATH1364 has at least one constant tails .
```

**s694** · `proof#208` · assertion · 8 词元  

> Hence we must have MATH1365 and MATH1366.

```
Hence we must have MATH1365 and MATH1366 .
```

**s695** · `proof#208` · assertion · 15 词元  

> It suffices to show that the subgroup of MATH1367 that fixes MATH1368 is finite.

```
It suffices to show that the subgroup of MATH1367 that fixes MATH1368 is finite .
```

**s696** · `proof#208` · definition · 32 词元 ⚠ list_syntax  

> We write MATH1369, where MATH1370 are the entangled tails as before, MATH1371 are the other degree-MATH1372 tails, and MATH1373 is the union of all other irreducible components.

```
We write MATH1369 , where MATH1370 are the entangled tails as before , MATH1371 are the other degree-MATH 1372 tails , and MATH1373 is the union of all other irreducible components .
```

**s697** · `proof#208` · definition · 5 词元 ⚠ constraint_from_trigger  

> Let MATH1374 for MATH1375.

```
Let MATH1374 for MATH1375 .
```

**s698** · `proof#208` · assertion · 26 词元  

> Then MATH1376 is a nonzero section of the calibration bundle (over a point), which is naturally isomorphic to MATH1377, where MATH1378.

```
Then MATH1376 is a nonzero section of the calibration bundle ( over a point ) , which is naturally isomorphic to MATH1377 , where MATH1378 .
```

**s699** · `proof#208` · assertion · 21 词元 ⚠ list_syntax  

> By the proof of Lemma REF144, MATH1379 acts trivially on MATH1380 and acts by the same weight on MATH1381.

```
By the proof of Lemma REF144 , MATH1379 acts trivially on MATH1380 and acts by the same weight on MATH1381 .
```

**s700** · `proof#208` · assertion · 17 词元  

> Hence the subgroup of MATH1382 acting trivially on MATH1383 is finite and the proof is complete.

```
Hence the subgroup of MATH1382 acting trivially on MATH1383 is finite and the proof is complete .
```

**s701** · `prop:representability` · assertion · 15 词元  

> MATH1384 is a Deligne-Mumford stack of finite type over MATH1385 with finite-type separated diagonal.

```
MATH1384 is a Deligne-Mumford stack of finite type over MATH1385 with finite-type separated diagonal .
```

**s702** · `proof#210` · assertion · 17 词元  

> By Lemma REF145, MATH1386 is an Artin stack of finite type with finite-type separated diagonal.

```
By Lemma REF145 , MATH1386 is an Artin stack of finite type with finite-type separated diagonal .
```

**s703** · `proof#210` · assertion · 12 词元  

> By Lemma REF146, MATH1387 is an open substack of MATH1388.

```
By Lemma REF146 , MATH1387 is an open substack of MATH1388 .
```

**s704** · `proof#210` · assertion · 12 词元  

> By Lemma REF147 and REF148, it is of Deligne-Mumford type.

```
By Lemma REF147 and REF148 , it is of Deligne-Mumford type .
```

### 36. The master space and its virtual fundamental class > The virtual fundamental class

4 句，62 词元。

**s705** · `prose#211` · assertion · 21 词元  

> The virtual fundamental class of MATH1389 is defined in the same way as that for MATH1390 (c.f. REF149).

```
The virtual fundamental class of MATH1389 is defined in the same way as that for MATH1390 ( c.f. REF149 ) .
```

**s706** · `prose#211` · definition · 13 词元  

> Let MATH1391 be the universal curve and MATH1392 be the universal quasimap.

```
Let MATH1391 be the universal curve and MATH1392 be the universal quasimap .
```

**s707** · `prose#211` · assertion · 20 词元  

> Precisely as in the case of MATH1393, the forgetful morphism MATH1394 admits a relative perfect obstruction theory MATH1395.

```
Precisely as in the case of MATH1393 , the forgetful morphism MATH1394 admits a relative perfect obstruction theory MATH1395 .
```

**s708** · `prose#211` · assertion · 8 词元  

> This defines the virtual fundamental class MATH1396.

```
This defines the virtual fundamental class MATH1396 .
```

### 37. The properness of the master space

4 句，53 词元。

**s709** · `prose#212` · assertion · 20 词元  

> The goal of this section is to prove the properness of the master space, via the valuative criterion.

```
The goal of this section is to prove the properness of the master space , via the valuative criterion .
```

**s710** · `prose#212` · assertion · 9 词元  

> The proof will be divided into several cases.

```
The proof will be divided into several cases .
```

**s711** · `prose#212` · assertion · 18 词元  

> In each case the existence part and the uniqueness part of the criterion will be verified together.

```
In each case the existence part and the uniqueness part of the criterion will be verified together .
```

**s712** · `prop:properness` · assertion · 6 词元  

> MATH1397 is proper over MATH1398.

```
MATH1397 is proper over MATH1398 .
```

### 38. The properness of the master space > Warm-up

43 句，637 词元。

**s713** · `prose#214` · definition · 19 词元 ⚠ hyphen_affix  

> Let MATH1399 be a complete discrete valuation MATH1400-algebra with fraction field MATH1401 and residue field MATH1402 as before.

```
Let MATH1399 be a complete discrete valuation MATH1400-algebra with fraction field MATH1401 and residue field MATH1402 as before .
```

**s714** · `prose#214` · assertion · 23 词元 ⚠ relation_chain  

> Given any MATH1403, we will prove that up to finite base change there is a unique extension of MATH1404 to MATH1405.

```
Given any MATH1403 , we will prove that up to finite base change there is a unique extension of MATH1404 to MATH1405 .
```

**s715** · `prose#214` · assertion · 23 词元  

> If MATH1406 (resp. MATH1407), MATH1408 lies in the substack MATH1409 (resp. MATH1410), which is proper REF150.

```
If MATH1406 ( resp. MATH1407 ) , MATH1408 lies in the substack MATH1409 ( resp. MATH1410 ) , which is proper REF150 .
```

**s716** · `prose#214` · assertion · 6 词元  

> Hence the extension exists uniquely.

```
Hence the extension exists uniquely .
```

**s717** · `prose#214` · assertion · 17 词元  

> Hence, without loss of generality, we assume that MATH1411 and MATH1412 are both nonzero.

```
Hence , without loss of generality , we assume that MATH1411 and MATH1412 are both nonzero .
```

**s718** · `lem:entanglement-and-calibration/item1` · assertion · 13 词元 ⚠ list_syntax  

> there is a unique extension MATH1413 of MATH1414, such that MATH1415;

```
there is a unique extension MATH1413 of MATH1414 , such that MATH1415 ;
```

**s719** · `lem:entanglement-and-calibration/item2` · assertion · 13 词元  

> there is at most one extension MATH1416 of MATH1417 as a quasimap.

```
there is at most one extension MATH1416 of MATH1417 as a quasimap .
```

**s720** · `proof#216` · assertion · 14 词元  

> Statement (1) follows from the properness of the representable morphisms MATH1418.

```
Statement ( 1 ) follows from the properness of the representable morphisms MATH1418 .
```

**s721** · `proof#216` · assertion · 21 词元  

> Statement (2) follows from the separatedness of the moduli of quasimaps on a fixed family of nodal curves.

```
Statement ( 2 ) follows from the separatedness of the moduli of quasimaps on a fixed family of nodal curves .
```

**s722** · `proof#216` · assertion · 10 词元  

> See the first paragraph of the proof of REF151.

```
See the first paragraph of the proof of REF151 .
```

**s723** · `proof#216` · assertion · 13 词元  

> The argument also works in the orbifold case (c.f. REF152).

```
The argument also works in the orbifold case ( c.f. REF152 ) .
```

**s724** · `prose#217` · assertion · 16 词元  

> The following lemma will be useful when we contract rational tails in the special fiber.

```
The following lemma will be useful when we contract rational tails in the special fiber .
```

**s725** · `lem:extension-of-map` · definition · 17 词元 ⚠ list_syntax  

> Let MATH1419 be a surface and MATH1420 be closed points of the regular locus of MATH1421.

```
Let MATH1419 be a surface and MATH1420 be closed points of the regular locus of MATH1421 .
```

**s726** · `lem:extension-of-map` · assertion · 14 词元  

> Any morphism MATH1422 uniquely extends to a MATH1423, up to unique isomorphisms.

```
Any morphism MATH1422 uniquely extends to a MATH1423 , up to unique isomorphisms .
```

**s727** · `proof#219` · assertion · 14 词元  

> We first assume that MATH1424 is a scheme near the MATH1425's.

```
We first assume that MATH1424 is a scheme near the MATH1425 ' s .
```

**s728** · `proof#219` · assertion · 7 词元  

> We follow the argument in REF153.

```
We follow the argument in REF153 .
```

**s729** · `proof#219` · assertion · 19 词元 ⚠ hyphen_affix  

> A map from a scheme MATH1426 to MATH1427 is a principal MATH1428-bundle MATH1429 with a section of MATH1430.

```
A map from a scheme MATH1426 to MATH1427 is a principal MATH1428-bundle MATH1429 with a section of MATH1430 .
```

**s730** · `proof#219` · assertion · 8 词元  

> By REF154, the principal bundle extends.

```
By REF154 , the principal bundle extends .
```

**s731** · `proof#219` · assertion · 18 词元  

> The extension is unique up to unique isomorphisms by Hartogs' theorem and the affineness of MATH1431.

```
The extension is unique up to unique isomorphisms by Hartogs ' theorem and the affineness of MATH1431 .
```

**s732** · `proof#219` · assertion · 13 词元  

> Since MATH1432 is affine, the section extends by Hartogs' theorem.

```
Since MATH1432 is affine , the section extends by Hartogs ' theorem .
```

**s733** · `proof#219` · assertion · 14 词元  

> The extension is again unique, by the separatedness of the morphism MATH1433.

```
The extension is again unique , by the separatedness of the morphism MATH1433 .
```

**s734** · `proof#219` · assertion · 10 词元  

> In general, we take an étale cover MATH1434.

```
In general , we take an étale cover MATH1434 .
```

**s735** · `proof#219` · assertion · 14 词元  

> The pullback of MATH1435 to MATH1436 extends to MATH1437 by the previous argument.

```
The pullback of MATH1435 to MATH1436 extends to MATH1437 by the previous argument .
```

**s736** · `proof#219` · assertion · 15 词元  

> Since the extension is unique up to unique isomorphisms, it descends to MATH1438.

```
Since the extension is unique up to unique isomorphisms , it descends to MATH1438 .
```

**s737** · `prose#220` · assertion · 10 词元  

> We now consider the situation of contracting rational bridges.

```
We now consider the situation of contracting rational bridges .
```

**s738** · `lem:contraction-bridge` · definition · 16 词元  

> Let MATH1439 be a family of twisted curves and MATH1440 be a family of quasimaps.

```
Let MATH1439 be a family of twisted curves and MATH1440 be a family of quasimaps .
```

**s739** · `lem:contraction-bridge` · definition · 13 词元 ⚠ constraint_from_trigger  

> Let MATH1441 be a chain of rational bridges in the special fiber.

```
Let MATH1441 be a chain of rational bridges in the special fiber .
```

**s740** · `lem:contraction-bridge` · assumption · 15 词元  

> Suppose that the degree of MATH1442 on any irreducible component of MATH1443 is zero.

```
Suppose that the degree of MATH1442 on any irreducible component of MATH1443 is zero .
```

**s741** · `lem:contraction-bridge` · assertion · 35 词元 ⚠ diagram  

> Then there exists a unique (MATH1444-)commutative diagram MATH1445, where MATH1446 is the contraction of MATH1447 to a (possibly orbifold) point and MATH1448 is a family of quasimaps.

```
Then there exists a unique ( MATH1444 - ) commutative diagram MATH1445 , where MATH1446 is the contraction of MATH1447 to a ( possibly orbifold ) point and MATH1448 is a family of quasimaps .
```

**s742** · `lem:contraction-bridge` · assertion · 8 词元  

> In particular, MATH1449 is also representable.

```
In particular , MATH1449 is also representable .
```

**s743** · `proof#222` · assertion · 17 词元  

> By REF155, MATH1450 is mapped to a single point MATH1451 of the coarse moduli MATH1452.

```
By REF155 , MATH1450 is mapped to a single point MATH1451 of the coarse moduli MATH1452 .
```

**s744** · `proof#222` · assertion · 7 词元  

> We work étale locally on MATH1453.

```
We work étale locally on MATH1453 .
```

**s745** · `proof#222` · assertion · 14 词元  

> Without loss of generality, we assume that MATH1454 is mapped into MATH1455.

```
Without loss of generality , we assume that MATH1454 is mapped into MATH1455 .
```

**s746** · `proof#222` · assertion · 14 词元 ⚠ diagram  

> For any étale chart MATH1456 around MATH1457, form the fibered diagram MATH1458.

```
For any étale chart MATH1456 around MATH1457 , form the fibered diagram MATH1458 .
```

**s747** · `proof#222` · assertion · 10 词元  

> Since MATH1459 is representable, MATH1460 is a scheme.

```
Since MATH1459 is representable , MATH1460 is a scheme .
```

**s748** · `proof#222` · assertion · 30 词元  

> Since the image of MATH1461 contains MATH1462 and the dual graph of MATH1463 has no loop, each connected component of MATH1464 is a disjoint union of rational bridges.

```
Since the image of MATH1461 contains MATH1462 and the dual graph of MATH1463 has no loop , each connected component of MATH1464 is a disjoint union of rational bridges .
```

**s749** · `proof#222` · definition · 15 词元  

> Let MATH1465 be the contraction of each connected component of MATH1466 to single points.

```
Let MATH1465 be the contraction of each connected component of MATH1466 to single points .
```

**s750** · `proof#222` · assertion · 22 词元  

> Since each connect component of MATH1467 is sent to a single point of MATH1468, the map MATH1469 factorizes through MATH1470.

```
Since each connect component of MATH1467 is sent to a single point of MATH1468 , the map MATH1469 factorizes through MATH1470 .
```

**s751** · `proof#222` · assertion · 5 词元  

> The contraction is unique.

```
The contraction is unique .
```

**s752** · `proof#222` · assertion · 22 词元  

> Hence varying MATH1471, we can glue the schemes MATH1472 to form an algebraic stack MATH1473 with a representable morphism MATH1474.

```
Hence varying MATH1471 , we can glue the schemes MATH1472 to form an algebraic stack MATH1473 with a representable morphism MATH1474 .
```

**s753** · `proof#222` · assertion · 6 词元  

> This gives the desired MATH1475.

```
This gives the desired MATH1475 .
```

**s754** · `proof#222` · assertion · 22 词元  

> Any MATH1476 must be locally in the étale site of MATH1477 given by this construction, and the gluing is unique.

```
Any MATH1476 must be locally in the étale site of MATH1477 given by this construction , and the gluing is unique .
```

**s755** · `proof#222` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

### 39. The properness of the master space > Case 1: Creating degree-$d_0$ rational tails

129 句，2222 词元。

**s756** · `prose#223` · definition · 15 词元  

> Let us assume that MATH1478 and MATH1479 does not have degree-MATH1480 rational tails.

```
Let us assume that MATH1478 and MATH1479 does not have degree-MATH 1480 rational tails .
```

**s757** · `prose#223` · assertion · 9 词元 ⚠ hyphen_affix  

> Then MATH1481 is a family of MATH1482-stable quasimaps.

```
Then MATH1481 is a family of MATH1482-stable quasimaps .
```

**s758** · `prose#223` · assertion · 22 词元 ⚠ hyphen_affix  

> By the properness of MATH1483, up to finite base change it uniquely extends to a family of MATH1484-stable quasimaps MATH1485.

```
By the properness of MATH1483 , up to finite base change it uniquely extends to a family of MATH1484-stable quasimaps MATH1485 .
```

**s759** · `prose#223` · assertion · 13 词元 ⚠ hyphen_affix  

> By Lemma REF156, we have an MATH1486-semistable extension of MATH1487 MATH1488.

```
By Lemma REF156 , we have an MATH1486-semistable extension of MATH1487 MATH1488 .
```

**s760** · `prose#223` · definition · 19 词元  

> Set MATH1489, where "MATH1490" means the vanishing order at the unique closed point of MATH1491.

```
Set MATH1489 , where " MATH1490 " means the vanishing order at the unique closed point of MATH1491 .
```

**s761** · `prose#224` · assertion · 19 词元 ⚠ hyphen_affix  

> If MATH1492 or there are no length-MATH1493 base points in the special fiber, MATH1494 is MATH1495-stable.

```
If MATH1492 or there are no length-MATH 1493 base points in the special fiber , MATH1494 is MATH1495-stable .
```

**s762** · `prose#224` · assertion · 15 词元  

> Otherwise, let MATH1496 be the length-MATH1497 base points in the special fiber.

```
Otherwise , let MATH1496 be the length-MATH 1497 base points in the special fiber .
```

**s763** · `prose#224` · assertion · 23 词元  

> In order to obtain a stable extension, we need to modify MATH1498 at those points, possibly after finite base change.

```
In order to obtain a stable extension , we need to modify MATH1498 at those points , possibly after finite base change .
```

**s764** · `prose#224` · assertion · 14 词元  

> Consider a/the totally ramified finite base change MATH1499 of degree MATH1500.

```
Consider a / the totally ramified finite base change MATH1499 of degree MATH1500 .
```

**s765** · `prose#224` · definition · 9 词元  

> Let MATH1501 be the fraction field of MATH1502.

```
Let MATH1501 be the fraction field of MATH1502 .
```

**s766** · `def:modification` · assertion · 21 词元 ⚠ hyphen_affix  

> A modification of MATH1503 of degree MATH1504 is a family of MATH1505-semistable quasimaps MATH1506, together with an isomorphism MATH1507.

```
A modification of MATH1503 of degree MATH1504 is a family of MATH1505-semistable quasimaps MATH1506 , together with an isomorphism MATH1507 .
```

**s767** · `prose#226` · assertion · 32 词元 ⚠ hyphen_affix  

> Up to finite base change, we will classify all those modifications, and we will show that for a unique modification, the corresponding MATH1508 from Lemma REF157 is MATH1509-stable.

```
Up to finite base change , we will classify all those modifications , and we will show that for a unique modification , the corresponding MATH1508 from Lemma REF157 is MATH1509-stable .
```

**s768** · `prose#227` · assertion · 18 词元  

> We first show that the modification is local at those base points MATH1510 in the following sense.

```
We first show that the modification is local at those base points MATH1510 in the following sense .
```

**s769** · `prose#227` · assertion · 10 词元  

> Consider any modification MATH1511 of MATH1512 of degree MATH1513.

```
Consider any modification MATH1511 of MATH1512 of degree MATH1513 .
```

**s770** · `prose#227` · definition · 11 词元  

> We denote the pullback of MATH1514 to MATH1515 by MATH1516.

```
We denote the pullback of MATH1514 to MATH1515 by MATH1516 .
```

**s771** · `lem:morphism-btw-resolutions` · assertion · 22 词元  

> The family of curves MATH1517 is obtained from MATH1518 by contracting the rational tails of degree MATH1519 in the special fiber.

```
The family of curves MATH1517 is obtained from MATH1518 by contracting the rational tails of degree MATH1519 in the special fiber .
```

**s772** · `proof#229` · definition · 16 词元  

> Let MATH1520 be the contraction of the degree-MATH1521 rational tails in the special fiber.

```
Let MATH1520 be the contraction of the degree-MATH 1521 rational tails in the special fiber .
```

**s773** · `proof#229` · assertion · 20 词元  

> It is an isomorphism over an open substack MATH1522, which is the complement of finitely many regular points.

```
It is an isomorphism over an open substack MATH1522 , which is the complement of finitely many regular points .
```

**s774** · `proof#229` · assertion · 15 词元  

> By Lemma REF158, the restriction of MATH1523 to MATH1524 uniquely extends to MATH1525.

```
By Lemma REF158 , the restriction of MATH1523 to MATH1524 uniquely extends to MATH1525 .
```

**s775** · `proof#229` · definition · 3 词元  

> Set MATH1526.

```
Set MATH1526 .
```

**s776** · `proof#229` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> Then MATH1527 is an MATH1528-point of MATH1529, which must be isomorphic to MATH1530 by the separatedness MATH1531.

```
Then MATH1527 is an MATH1528-point of MATH1529 , which must be isomorphic to MATH1530 by the separatedness MATH1531 .
```

**s777** · `proof#229` · assertion · 10 词元  

> In particular the underlying family of curves are isomorphic.

```
In particular the underlying family of curves are isomorphic .
```

**s778** · `prose#230` · assertion · 23 词元  

> Since the extension MATH1532 is totally ramified, the special fiber of MATH1533 is canonically isomorphic to the special fiber of MATH1534.

```
Since the extension MATH1532 is totally ramified , the special fiber of MATH1533 is canonically isomorphic to the special fiber of MATH1534 .
```

**s779** · `prose#230` · assertion · 19 词元  

> Each rational tail in MATH1535 that is contacted must be contracted to one of the MATH1536's.

```
Each rational tail in MATH1535 that is contacted must be contracted to one of the MATH1536 ' s .
```

**s780** · `prose#230` · assertion · 23 词元  

> By (2) of the master-space stability condition in Definition REF159, over each MATH1537 there lies a contracted tail MATH1538.

```
By ( 2 ) of the master-space stability condition in Definition REF159 , over each MATH1537 there lies a contracted tail MATH1538 .
```

**s781** · `prose#230` · assertion · 17 词元 ⚠ hyphen_affix  

> Each MATH1539 intersects the other components of the special fiber at some an MATH1540-singularity of MATH1541.

```
Each MATH1539 intersects the other components of the special fiber at some an MATH1540-singularity of MATH1541 .
```

**s782** · `prose#230` · assertion · 14 词元  

> In particular, MATH1542 if and only if MATH1543 is smooth near MATH1544.

```
In particular , MATH1542 if and only if MATH1543 is smooth near MATH1544 .
```

**s783** · `def:singularity-type` · assertion · 10 词元 ⚠ list_syntax  

> We say that modification MATH1545 has singularity type MATH1546.

```
We say that modification MATH1545 has singularity type MATH1546 .
```

**s784** · `prose#232` · assertion · 15 词元  

> It is clear that a further base change does not change the singularity type.

```
It is clear that a further base change does not change the singularity type .
```

**s785** · `prose#232` · assertion · 8 词元  

> We will only consider sufficiently divisible MATH1547.

```
We will only consider sufficiently divisible MATH1547 .
```

**s786** · `prose#232` · assertion · 19 词元  

> It turns out that the possible singularity types of modifications of a given MATH1548 are bounded from above.

```
It turns out that the possible singularity types of modifications of a given MATH1548 are bounded from above .
```

**s787** · `prose#232` · assertion · 15 词元 ⚠ relation_chain  

> We will define MATH1549, which will be the maximum of possible singularity types.

```
We will define MATH1549 , which will be the maximum of possible singularity types .
```

**s788** · `prose#232` · assertion · 18 词元  

> First consider the special case when there are no length-MATH1550 base points in the generic fiber.

```
First consider the special case when there are no length-MATH 1550 base points in the generic fiber .
```

**s789** · `prose#232` · assertion · 9 词元 ⚠ hyphen_affix  

> In this case, MATH1551 is also MATH1552-stable.

```
In this case , MATH1551 is also MATH1552-stable .
```

**s790** · `prose#232` · definition · 25 词元 ⚠ hyphen_affix、list_syntax  

> We define MATH1553 to be the singularity type of the MATH1554-stable extension of the quasimaps, which is unique up to further base change.

```
We define MATH1553 to be the singularity type of the MATH1554-stable extension of the quasimaps , which is unique up to further base change .
```

**s791** · `prose#233` · assertion · 19 词元  

> In general, let MATH1555 be the length-MATH1556 base locus and MATH1557 be the closure of MATH1558.

```
In general , let MATH1555 be the length-MATH 1556 base locus and MATH1557 be the closure of MATH1558 .
```

**s792** · `prose#233` · assertion · 18 词元 ⚠ list_syntax  

> Say MATH1559 are the length-MATH1560 base points in the special fiber that are contained in MATH1561.

```
Say MATH1559 are the length-MATH 1560 base points in the special fiber that are contained in MATH1561 .
```

**s793** · `prose#233` · assertion · 26 词元  

> Note that since the special fiber does not have base points of length strictly greater than MATH1562, MATH1563 is transversal to the special fiber.

```
Note that since the special fiber does not have base points of length strictly greater than MATH1562 , MATH1563 is transversal to the special fiber .
```

**s794** · `prose#233` · assertion · 10 词元  

> Also, MATH1564 is disjoint from nodes and markings.

```
Also , MATH1564 is disjoint from nodes and markings .
```

**s795** · `prose#233` · assertion · 17 词元  

> Since MATH1565 is complete we can view MATH1566 as a disjoint union of sections of MATH1567.

```
Since MATH1565 is complete we can view MATH1566 as a disjoint union of sections of MATH1567 .
```

**s796** · `prose#234` · assertion · 21 词元 ⚠ constraint_from_trigger  

> The idea is to first define MATH1568 for MATH1569 and we replace MATH1570 by additional (possibly orbifold) markings.

```
The idea is to first define MATH1568 for MATH1569 and we replace MATH1570 by additional ( possibly orbifold ) markings .
```

**s797** · `prose#234` · assertion · 23 词元 ⚠ list_syntax  

> Then the generic fiber do not have length-MATH1571 base points any more and we define MATH1572 as in the previous case.

```
Then the generic fiber do not have length-MATH 1571 base points any more and we define MATH1572 as in the previous case .
```

**s798** · `prose#234` · assertion · 20 词元  

> The argument is standard except for the following lemma, which enables us to replace base points by markings.

```
The argument is standard except for the following lemma , which enables us to replace base points by markings .
```

**s799** · `lem:replace-base-points` · assertion · 55 词元 ⚠ list_syntax  

> There is a unique way to replace MATH1573 by orbifold markings MATH1574, obtaining the family of pointed curves MATH1575, where MATH1576 comes from MATH1577, and MATH1578 comes from MATH1579, such that the restriction of MATH1580 to MATH1581 uniquely extends to a quasimap MATH1582 such that MATH1583 is mapped into MATH1584.

```
There is a unique way to replace MATH1573 by orbifold markings MATH1574 , obtaining the family of pointed curves MATH1575 , where MATH1576 comes from MATH1577 , and MATH1578 comes from MATH1579 , such that the restriction of MATH1580 to MATH1581 uniquely extends to a quasimap MATH1582 such that MATH1583 is mapped into MATH1584 .
```

**s800** · `proof#236` · definition · 16 词元  

> We write MATH1585, where each MATH1586 is the image of a section of MATH1587.

```
We write MATH1585 , where each MATH1586 is the image of a section of MATH1587 .
```

**s801** · `proof#236` · assertion · 29 词元 ⚠ hyphen_affix  

> For a tuple of positive integers MATH1588, let MATH1589 be the stack obtained from MATH1590 via the MATH1591-th root construction along the divisor MATH1592 for all MATH1593.

```
For a tuple of positive integers MATH1588 , let MATH1589 be the stack obtained from MATH1590 via the MATH1591-th root construction along the divisor MATH1592 for all MATH1593 .
```

**s802** · `proof#236` · assertion · 10 词元  

> We view MATH1594 as an open substack of MATH1595.

```
We view MATH1594 as an open substack of MATH1595 .
```

**s803** · `proof#236` · assertion · 35 词元 ⚠ constraint_from_trigger  

> By REF160, there exists a unique MATH1596 such that MATH1597 extends to a morphism MATH1598, where MATH1599 is some open substack of MATH1600 containing both MATH1601 and the generic fiber of MATH1602.

```
By REF160 , there exists a unique MATH1596 such that MATH1597 extends to a morphism MATH1598 , where MATH1599 is some open substack of MATH1600 containing both MATH1601 and the generic fiber of MATH1602 .
```

**s804** · `proof#236` · definition · 24 词元  

> Set MATH1603 to be that MATH1604, MATH1605 to be MATH1606 and MATH1607 to be the universal roots of the MATH1608's.

```
Set MATH1603 to be that MATH1604 , MATH1605 to be MATH1606 and MATH1607 to be the universal roots of the MATH1608 ' s .
```

**s805** · `proof#236` · assertion · 11 词元  

> By Lemma REF161, the map further extends to MATH1609.

```
By Lemma REF161 , the map further extends to MATH1609 .
```

**s806** · `proof#236` · assertion · 17 词元  

> It remains to show that MATH1610 has no base point at MATH1611 in the special fiber.

```
It remains to show that MATH1610 has no base point at MATH1611 in the special fiber .
```

**s807** · `proof#236` · assertion · 25 词元 ⚠ list_syntax  

> To see this, we first take the special fiber of MATH1612 and apply the same construction to replace its base points by markings.

```
To see this , we first take the special fiber of MATH1612 and apply the same construction to replace its base points by markings .
```

**s808** · `proof#236` · assertion · 12 词元 ⚠ list_syntax  

> Thus we obtain a quasimap MATH1613 that is regular along MATH1614.

```
Thus we obtain a quasimap MATH1613 that is regular along MATH1614 .
```

**s809** · `proof#236` · assertion · 12 词元  

> Note that MATH1615 is isomorphic to the special fiber of MATH1616.

```
Note that MATH1615 is isomorphic to the special fiber of MATH1616 .
```

**s810** · `proof#236` · assertion · 13 词元 ⚠ relation_chain  

> We compare the degrees (c.f. page 784 of REF162) MATH1617.

```
We compare the degrees ( c.f. page 784 of REF162 ) MATH1617 .
```

**s811** · `proof#236` · assertion · 21 词元  

> Since MATH1618 has no base point at MATH1619, MATH1620 has no base points at the special fiber of MATH1621.

```
Since MATH1618 has no base point at MATH1619 , MATH1620 has no base points at the special fiber of MATH1621 .
```

**s812** · `proof#236` · assertion · 14 词元  

> Hence MATH1622 has no base point along MATH1623 and the proof is complete.

```
Hence MATH1622 has no base point along MATH1623 and the proof is complete .
```

**s813** · `prose#237` · assertion · 9 词元 ⚠ list_syntax  

> Thus we have finished the definition of MATH1624.

```
Thus we have finished the definition of MATH1624 .
```

**s814** · `lem:modification/item1` · assertion · 13 词元  

> MATH1625 has a modification MATH1626 of degree MATH1627 and singularity type MATH1628;

```
MATH1625 has a modification MATH1626 of degree MATH1627 and singularity type MATH1628 ;
```

**s815** · `lem:modification/item2` · assertion · 5 词元  

> MATH1629 for each MATH1630.

```
MATH1629 for each MATH1630 .
```

**s816** · `lem:modification/item3` · assertion · 45 词元  

> Moreover, assuming that MATH1631 exists, MATH1632 is uniquely determined by MATH1633 and MATH1634; for each MATH1635, MATH1636 contains no length-MATH1637 base point if and only if MATH1638, where MATH1639 is the rational tail of MATH1640 lying over MATH1641.

```
Moreover , assuming that MATH1631 exists , MATH1632 is uniquely determined by MATH1633 and MATH1634 ; for each MATH1635 , MATH1636 contains no length-MATH 1637 base point if and only if MATH1638 , where MATH1639 is the rational tail of MATH1640 lying over MATH1641 .
```

**s817** · `proof#239` · assertion · 29 词元  

> We focus on the case when there are no base points of length MATH1642 in the generic fiber and briefly describe the modification needed in the general case.

```
We focus on the case when there are no base points of length MATH1642 in the generic fiber and briefly describe the modification needed in the general case .
```

**s818** · `proof#239` · assertion · 11 词元  

> We will first assume (2) and construct MATH1643.

```
We will first assume ( 2 ) and construct MATH1643 .
```

**s819** · `proof#239` · assertion · 17 词元  

> Then we will prove the uniqueness by showing that any modification must come from that construction.

```
Then we will prove the uniqueness by showing that any modification must come from that construction .
```

**s820** · `proof#239` · assertion · 13 词元  

> The remaining assertions including the uniqueness then follow from the explicit construction.

```
The remaining assertions including the uniqueness then follow from the explicit construction .
```

**s821** · `proof#239` · assertion · 17 词元  

> Now we assume that there is no base point of length MATH1644 in the generic fiber.

```
Now we assume that there is no base point of length MATH1644 in the generic fiber .
```

**s822** · `proof#239` · assertion · 20 词元 ⚠ hyphen_affix  

> Given sufficiently divisible MATH1645 and MATH1646 satisfying (2), first form the degree-MATH1647 MATH1648-stable modification MATH1649.

```
Given sufficiently divisible MATH1645 and MATH1646 satisfying ( 2 ) , first form the degree-MATH 1647 MATH1648-stable modification MATH1649 .
```

**s823** · `proof#239` · definition · 15 词元 ⚠ list_syntax  

> Let MATH1650 be the degree-MATH1651 rational tails in the special fiber of MATH1652.

```
Let MATH1650 be the degree-MATH 1651 rational tails in the special fiber of MATH1652 .
```

**s824** · `proof#239` · assumption · 31 词元 ⚠ hyphen_affix  

> Suppose that MATH1653 intersects the other components of the special fiber of MATH1654 at the point MATH1655, which is an MATH1656-singularity of MATH1657, by the definition of MATH1658.

```
Suppose that MATH1653 intersects the other components of the special fiber of MATH1654 at the point MATH1655 , which is an MATH1656-singularity of MATH1657 , by the definition of MATH1658 .
```

**s825** · `proof#239` · definition · 12 词元 ⚠ list_syntax  

> Let MATH1659 be the minimal resolution of the singularities at MATH1660.

```
Let MATH1659 be the minimal resolution of the singularities at MATH1660 .
```

**s826** · `proof#239` · assertion · 17 词元  

> The fiber over each MATH1661 is a chain of rational curves as is shown the figure .

```
The fiber over each MATH1661 is a chain of rational curves as is shown the figure .
```

**s827** · `proof#239` · assumption · 10 词元  

> Assume that MATH1662 intersects the proper transform of MATH1663.

```
Assume that MATH1662 intersects the proper transform of MATH1663 .
```

**s828** · `proof#239` · assertion · 8 词元  

> By composition we have the quasimap MATH1664.

```
By composition we have the quasimap MATH1664 .
```

**s829** · `proof#239` · assertion · 8 词元  

> Now apply Lemma REF163 and Lemma REF164.

```
Now apply Lemma REF163 and Lemma REF164 .
```

**s830** · `proof#239` · definition · 9 词元 ⚠ list_syntax  

> Let MATH1665 be the blowing down of MATH1666.

```
Let MATH1665 be the blowing down of MATH1666 .
```

**s831** · `proof#239` · assertion · 6 词元  

> The quasimap descends as MATH1667.

```
The quasimap descends as MATH1667 .
```

**s832** · `proof#239` · assertion · 7 词元  

> Thus we obtain the desired MATH1668.

```
Thus we obtain the desired MATH1668 .
```

**s833** · `proof#239` · assertion · 25 词元  

> Now without assuming (2), we prove that up to further finite base change any modification MATH1669 comes from such a construction.

```
Now without assuming ( 2 ) , we prove that up to further finite base change any modification MATH1669 comes from such a construction .
```

**s834** · `proof#239` · assertion · 22 词元 ⚠ hyphen_affix  

> Given MATH1670, we first construct up to finite base change a family of MATH1671-semistable quasimaps MATH1672 with a MATH1673-morphisms MATH1674.

```
Given MATH1670 , we first construct up to finite base change a family of MATH1671-semistable quasimaps MATH1672 with a MATH1673-morphisms MATH1674 .
```

**s835** · `proof#239` · assertion · 18 词元  

> To obtain MATH1675, we first resolve the degree-MATH1676 base points on each MATH1677 as follows.

```
To obtain MATH1675 , we first resolve the degree-MATH 1676 base points on each MATH1677 as follows .
```

**s836** · `proof#239` · assertion · 13 词元 ⚠ hyphen_affix  

> We add some nonorbifold markings to MATH1678 so that it becomes MATH1679-stable.

```
We add some nonorbifold markings to MATH1678 so that it becomes MATH1679-stable .
```

**s837** · `proof#239` · assertion · 9 词元  

> Thus MATH1680 is no longer a rational tail.

```
Thus MATH1680 is no longer a rational tail .
```

**s838** · `proof#239` · assertion · 7 词元 ⚠ hyphen_affix  

> The generic fiber is still MATH1681-stable.

```
The generic fiber is still MATH1681-stable .
```

**s839** · `proof#239` · assertion · 15 词元 ⚠ hyphen_affix  

> We take the MATH1682-stable modification of this family and then forget the additional markings.

```
We take the MATH1682-stable modification of this family and then forget the additional markings .
```

**s840** · `proof#239` · assertion · 14 词元  

> This replaces the length-MATH1683 base points by a degree-MATH1684 rational tails.

```
This replaces the length-MATH 1683 base points by a degree-MATH 1684 rational tails .
```

**s841** · `proof#239` · assertion · 9 词元  

> The proper transform of MATH1685 contains two nodes.

```
The proper transform of MATH1685 contains two nodes .
```

**s842** · `proof#239` · assertion · 14 词元  

> We then take the minimal resolution of the singularity at those two nodes.

```
We then take the minimal resolution of the singularity at those two nodes .
```

**s843** · `proof#239` · assertion · 13 词元  

> This gives us the desired family MATH1686 together with the map MATH1687.

```
This gives us the desired family MATH1686 together with the map MATH1687 .
```

**s844** · `proof#239` · assertion · 21 词元  

> Having obtained MATH1688, we see that it is indeed the MATH1689 constructed in the first part of the proof.

```
Having obtained MATH1688 , we see that it is indeed the MATH1689 constructed in the first part of the proof .
```

**s845** · `proof#239` · assertion · 11 词元  

> The argument is similar to the one for Lemma REF165.

```
The argument is similar to the one for Lemma REF165 .
```

**s846** · `proof#239` · assertion · 26 词元 ⚠ hyphen_affix  

> We contract the chain of unstable rational bridges in the special fiber of MATH1690 using Lemma REF166, and obtain an MATH1691-stable modification of MATH1692.

```
We contract the chain of unstable rational bridges in the special fiber of MATH1690 using Lemma REF166 , and obtain an MATH1691-stable modification of MATH1692 .
```

**s847** · `proof#239` · assertion · 27 词元 ⚠ hyphen_affix  

> By the uniqueness of MATH1693-stable modifications, it must be equal to the MATH1694 constructed in the first part of the proof up to base change.

```
By the uniqueness of MATH1693-stable modifications , it must be equal to the MATH1694 constructed in the first part of the proof up to base change .
```

**s848** · `proof#239` · assertion · 10 词元  

> Thus we have a (representable) morphism MATH1695.

```
Thus we have a ( representable ) morphism MATH1695 .
```

**s849** · `proof#239` · assertion · 14 词元  

> This morphism contracts a chain of smooth rational curves to each node MATH1696.

```
This morphism contracts a chain of smooth rational curves to each node MATH1696 .
```

**s850** · `proof#239` · assertion · 29 词元  

> Since the special fiber of MATH1697 is reduced, it must be the minimal resolution of the MATH1698's as in the first part of this proof.

```
Since the special fiber of MATH1697 is reduced , it must be the minimal resolution of the MATH1698 ' s as in the first part of this proof .
```

**s851** · `proof#239` · assertion · 27 词元  

> This proves that up to further base change, every modifications is the unique one coming from the construction in the first part of this proof.

```
This proves that up to further base change , every modifications is the unique one coming from the construction in the first part of this proof .
```

**s852** · `proof#239` · assertion · 16 词元  

> Since up to base change the construction only depends on MATH1699, this proves uniqueness.

```
Since up to base change the construction only depends on MATH1699 , this proves uniqueness .
```

**s853** · `proof#239` · assertion · 17 词元  

> The "moreover" part of the Lemma follows from the explicit construction and the uniqueness.

```
The " moreover " part of the Lemma follows from the explicit construction and the uniqueness .
```

**s854** · `proof#239` · assertion · 23 词元  

> In the general case, we first replace the length-MATH1700 base points of MATH1701 by additional markings MATH1702 using Lemma REF167.

```
In the general case , we first replace the length-MATH 1700 base points of MATH1701 by additional markings MATH1702 using Lemma REF167 .
```

**s855** · `proof#239` · assertion · 16 词元  

> The construction above gives us rational tails with desired singularities except at those additional markings.

```
The construction above gives us rational tails with desired singularities except at those additional markings .
```

**s856** · `proof#239` · assertion · 20 词元  

> Then we modify the surface at the additional markings MATH1703 in the special fiber to obtain the desired singularity.

```
Then we modify the surface at the additional markings MATH1703 in the special fiber to obtain the desired singularity .
```

**s857** · `proof#239` · assertion · 26 词元  

> We modify it at MATH1704 via a sequence of MATH1705 blowups followed by one blowdown contracting all the exceptional divisors except for the last one.

```
We modify it at MATH1704 via a sequence of MATH1705 blowups followed by one blowdown contracting all the exceptional divisors except for the last one .
```

**s858** · `proof#239` · assertion · 11 词元  

> This gives us the desired rational tail with prescribed singularity.

```
This gives us the desired rational tail with prescribed singularity .
```

**s859** · `proof#239` · assertion · 33 词元  

> Finally we change the additional markings MATH1706 back into base points: in the generic fiber, use the original quasimaps; near MATH1707 in the special fiber, use Lemma REF168.

```
Finally we change the additional markings MATH1706 back into base points : in the generic fiber , use the original quasimaps ; near MATH1707 in the special fiber , use Lemma REF168 .
```

**s860** · `proof#239` · assertion · 15 词元  

> It is easy to see that any modification must come from such a construction.

```
It is easy to see that any modification must come from such a construction .
```

**s861** · `proof#239` · assertion · 28 词元  

> For each blowup in the construction, the blowup center must be the intersection of the special fiber and the proper transform of the MATH1708's.

```
For each blowup in the construction , the blowup center must be the intersection of the special fiber and the proper transform of the MATH1708 ' s .
```

**s862** · `proof#239` · assertion · 6 词元  

> Hence this construction is unique.

```
Hence this construction is unique .
```

**s863** · `proof#240` · assertion · 20 词元  

> We now prove that up to finite base change MATH1709 has a unique stable extension MATH1710 in Case 1.

```
We now prove that up to finite base change MATH1709 has a unique stable extension MATH1710 in Case 1 .
```

**s864** · `proof#240` · assertion · 28 词元 ⚠ hyphen_affix  

> Recall that up to finite base change we have a unique MATH1711-stable extension MATH1712 of MATH1713, where MATH1714 is the underlying family of quasimaps of MATH1715.

```
Recall that up to finite base change we have a unique MATH1711-stable extension MATH1712 of MATH1713 , where MATH1714 is the underlying family of quasimaps of MATH1715 .
```

**s865** · `proof#240` · assertion · 38 词元  

> For any stable extension MATH1716 of MATH1717 possibly after some degree-MATH1718 finite base change MATH1719, the underlying family of quasimaps MATH1720 of MATH1721 is a modification of MATH1722, in the sense of Definition REF169.

```
For any stable extension MATH1716 of MATH1717 possibly after some degree-MATH 1718 finite base change MATH1719 , the underlying family of quasimaps MATH1720 of MATH1721 is a modification of MATH1722 , in the sense of Definition REF169 .
```

**s866** · `proof#240` · assertion · 9 词元  

> By Lemma REF170, MATH1723 uniquely determines MATH1724.

```
By Lemma REF170 , MATH1723 uniquely determines MATH1724 .
```

**s867** · `proof#240` · assertion · 16 词元  

> By Lemma REF171, MATH1725 is uniquely determined by MATH1726 and its singularity type MATH1727.

```
By Lemma REF171 , MATH1725 is uniquely determined by MATH1726 and its singularity type MATH1727 .
```

**s868** · `proof#240` · assertion · 20 词元  

> We make the convention that MATH1728 if MATH1729 is isomorphic to MATH1730 near MATH1731, up to base change.

```
We make the convention that MATH1728 if MATH1729 is isomorphic to MATH1730 near MATH1731 , up to base change .
```

**s869** · `proof#240` · assertion · 25 词元  

> Note that by (2) of the stability condition in Definition REF172, either MATH1732 for all MATH1733 or MATH1734 for all MATH1735.

```
Note that by ( 2 ) of the stability condition in Definition REF172 , either MATH1732 for all MATH1733 or MATH1734 for all MATH1735 .
```

**s870** · `proof#240` · assertion · 15 词元  

> By Lemma REF173, the entangled tails are those corresponding to the maximal MATH1736.

```
By Lemma REF173 , the entangled tails are those corresponding to the maximal MATH1736 .
```

**s871** · `proof#240` · assertion · 6 词元 ⚠ binder_operator  

> By Lemma REF174, MATH1737.

```
By Lemma REF174 , MATH1737 .
```

**s872** · `proof#240` · assertion · 12 词元  

> First suppose that MATH1738, i.e. MATH1739 at the closed point.

```
First suppose that MATH1738 , i.e. MATH1739 at the closed point .
```

**s873** · `proof#240` · assertion · 13 词元  

> Then MATH1740 is not stable since it has length-MATH1741 base points.

```
Then MATH1740 is not stable since it has length-MATH 1741 base points .
```

**s874** · `proof#240` · assertion · 7 词元  

> Thus a nontrivial modification is needed.

```
Thus a nontrivial modification is needed .
```

**s875** · `proof#240` · definition · 6 词元 ⚠ binder_operator  

> We write MATH1742 and MATH1743.

```
We write MATH1742 and MATH1743 .
```

**s876** · `proof#240` · assertion · 43 词元 ⚠ piecewise、relation_chain  

> By Lemma REF175, we see that given MATH1744 and a sufficiently divisible MATH1745, there is a stable extension MATH1746 whose underlying family of quasimaps is a degree-MATH1747 modification of MATH1748 of singularity type MATH1749 if and only if MATH1750.

```
By Lemma REF175 , we see that given MATH1744 and a sufficiently divisible MATH1745 , there is a stable extension MATH1746 whose underlying family of quasimaps is a degree-MATH 1747 modification of MATH1748 of singularity type MATH1749 if and only if MATH1750 .
```

**s877** · `proof#240` · assertion · 15 词元 ⚠ list_syntax  

> It is easy to see that the system has a unique solution for MATH1751.

```
It is easy to see that the system has a unique solution for MATH1751 .
```

**s878** · `proof#240` · assertion · 18 词元  

> This proves the existence and uniqueness of the stable extension MATH1752, up to finite base change.

```
This proves the existence and uniqueness of the stable extension MATH1752 , up to finite base change .
```

**s879** · `proof#240` · assertion · 11 词元  

> Now suppose MATH1753, i.e. MATH1754 at the close point.

```
Now suppose MATH1753 , i.e. MATH1754 at the close point .
```

**s880** · `proof#240` · assertion · 6 词元  

> Then MATH1755 is already stable.

```
Then MATH1755 is already stable .
```

**s881** · `proof#240` · assertion · 10 词元  

> We claim that this is the unique stable extension.

```
We claim that this is the unique stable extension .
```

**s882** · `proof#240` · assertion · 18 词元  

> Indeed, if MATH1756 for all MATH1757, then the uniqueness follows from the separatedness of MATH1758.

```
Indeed , if MATH1756 for all MATH1757 , then the uniqueness follows from the separatedness of MATH1758 .
```

**s883** · `proof#240` · assertion · 19 词元  

> If MATH1759 for some MATH1760, it means there are degree-MATH1761 rational tails in the special fiber.

```
If MATH1759 for some MATH1760 , it means there are degree-MATH 1761 rational tails in the special fiber .
```

**s884** · `proof#240` · assertion · 12 词元  

> By Lemma REF176, MATH1762, which violates the stability condition.

```
By Lemma REF176 , MATH1762 , which violates the stability condition .
```

### 40. The properness of the master space > Case 2: A single rational tail

59 句，863 词元。

**s885** · `prose#241` · assertion · 7 词元  

> Now we study the case MATH1763.

```
Now we study the case MATH1763 .
```

**s886** · `prose#241` · assertion · 21 词元  

> In this case the curve will never break into irreducible components because rational tails of degree MATH1764 are not allowed.

```
In this case the curve will never break into irreducible components because rational tails of degree MATH1764 are not allowed .
```

**s887** · `prose#241` · assertion · 11 词元  

> Hence there is no "entanglement", i.e. MATH1765.

```
Hence there is no " entanglement " , i.e. MATH1765 .
```

**s888** · `prose#241` · assertion · 19 词元  

> Recall that the calibration bundle is the relative cotangent bundle along the unique marking (Definition REF177).

```
Recall that the calibration bundle is the relative cotangent bundle along the unique marking ( Definition REF177 ) .
```

**s889** · `prose#241` · definition · 14 词元  

> We denote the calibration bundle of a family of curves MATH1766 by MATH1767.

```
We denote the calibration bundle of a family of curves MATH1766 by MATH1767 .
```

**s890** · `prose#242` · assertion · 19 词元  

> As in the previous case, we will start with some extension of MATH1768 and then modify it.

```
As in the previous case , we will start with some extension of MATH1768 and then modify it .
```

**s891** · `prose#242` · assertion · 27 词元 ⚠ hyphen_affix  

> If there is no length-MATH1769 base point in the generic fiber, up to finite base change let MATH1770 be the MATH1771-stable extension of MATH1772.

```
If there is no length-MATH 1769 base point in the generic fiber , up to finite base change let MATH1770 be the MATH1771-stable extension of MATH1772 .
```

**s892** · `prose#242` · assertion · 20 词元  

> If there is a length-MATH1773 base point in the generic fiber, take any semistable extension of MATH1774.

```
If there is a length-MATH 1773 base point in the generic fiber , take any semistable extension of MATH1774 .
```

**s893** · `prose#242` · assertion · 11 词元  

> We still call it MATH1775, to unify the notation.

```
We still call it MATH1775 , to unify the notation .
```

**s894** · `prose#242` · assertion · 12 词元  

> In both cases, fix a nonvanishing section MATH1776 of MATH1777.

```
In both cases , fix a nonvanishing section MATH1776 of MATH1777 .
```

**s895** · `prose#243` · assertion · 10 词元  

> Recall the definition of a modification in Definition REF178.

```
Recall the definition of a modification in Definition REF178 .
```

**s896** · `prose#243` · assertion · 25 词元  

> Given a modification MATH1778 over the degree MATH1779 base change MATH1780, the pullback of MATH1781 extends to a rational section MATH1782 of MATH1783.

```
Given a modification MATH1778 over the degree MATH1779 base change MATH1780 , the pullback of MATH1781 extends to a rational section MATH1782 of MATH1783 .
```

**s897** · `def:order-and-degree` · definition · 37 词元  

> We define the degree of the modification MATH1784 to be MATH1785, and define the order of MATH1786 to be MATH1787, where MATH1788 is the vanishing order of MATH1789 at the closed point of MATH1790.

```
We define the degree of the modification MATH1784 to be MATH1785 , and define the order of MATH1786 to be MATH1787 , where MATH1788 is the vanishing order of MATH1789 at the closed point of MATH1790 .
```

**s898** · `prose#245` · assertion · 12 词元  

> Clearly, a further base change does not affect the order.

```
Clearly , a further base change does not affect the order .
```

**s899** · `prose#245` · assertion · 16 词元  

> When there is no length-MATH1791 base point in the generic fiber, set MATH1792.

```
When there is no length-MATH 1791 base point in the generic fiber , set MATH1792 .
```

**s900** · `prose#245` · assertion · 4 词元  

> Otherwise set MATH1793.

```
Otherwise set MATH1793 .
```

**s901** · `lem:modification2/item1` · assertion · 9 词元  

> MATH1794 is uniquely determined by MATH1795 and MATH1796;

```
MATH1794 is uniquely determined by MATH1795 and MATH1796 ;
```

**s902** · `lem:modification2/item2` · assertion · 9 词元 ⚠ hyphen_affix  

> MATH1797 is MATH1798-stable if and only if MATH1799.

```
MATH1797 is MATH1798-stable if and only if MATH1799 .
```

**s903** · `proof#247` · assertion · 10 词元  

> The proof is similar to that of Lemma REF179.

```
The proof is similar to that of Lemma REF179 .
```

**s904** · `proof#247` · assertion · 27 词元  

> Hence we only sketch the proof here, and we only consider the case when there is no length-MATH1800 base point in the generic fiber.

```
Hence we only sketch the proof here , and we only consider the case when there is no length-MATH 1800 base point in the generic fiber .
```

**s905** · `proof#247` · assertion · 10 词元  

> The other easier case is left to the reader.

```
The other easier case is left to the reader .
```

**s906** · `proof#247` · assertion · 8 词元 ⚠ relation_chain  

> Given MATH1801, we prove the existence.

```
Given MATH1801 , we prove the existence .
```

**s907** · `proof#247` · assertion · 21 词元  

> First take the degree-MATH1802 base change and we still use MATH1803 to denote the family by abuse of notation.

```
First take the degree-MATH 1802 base change and we still use MATH1803 to denote the family by abuse of notation .
```

**s908** · `proof#247` · assertion · 9 词元  

> If MATH1804, there is nothing to do.

```
If MATH1804 , there is nothing to do .
```

**s909** · `proof#247` · assertion · 13 词元  

> Otherwise blow up MATH1805 at the unique marking in the special fiber.

```
Otherwise blow up MATH1805 at the unique marking in the special fiber .
```

**s910** · `proof#247` · assertion · 19 词元  

> Then blow up the new surface at the proper transform of the unique marking in the special fiber.

```
Then blow up the new surface at the proper transform of the unique marking in the special fiber .
```

**s911** · `proof#247` · assertion · 14 词元 ⚠ implicit_product_or_application  

> Repeating this process, we perform MATH1806 blowups and obtain the surface MATH1807.

```
Repeating this process , we perform MATH1806 blowups and obtain the surface MATH1807 .
```

**s912** · `proof#247` · assertion · 23 词元  

> Finally blow down all the irreducible components in the special fiber of MATH1808 except for the exceptional divisor of the last blowup.

```
Finally blow down all the irreducible components in the special fiber of MATH1808 except for the exceptional divisor of the last blowup .
```

**s913** · `proof#247` · assertion · 5 词元  

> Thus we obtain MATH1809.

```
Thus we obtain MATH1809 .
```

**s914** · `proof#247` · assertion · 11 词元  

> By Lemma REF180, the quasimaps uniquely extends to MATH1810.

```
By Lemma REF180 , the quasimaps uniquely extends to MATH1810 .
```

**s915** · `proof#247` · assertion · 5 词元  

> Thus we obtain MATH1811.

```
Thus we obtain MATH1811 .
```

**s916** · `proof#247` · assertion · 16 词元  

> A local computation near the unique marking shows that MATH1812 is indeed of order MATH1813.

```
A local computation near the unique marking shows that MATH1812 is indeed of order MATH1813 .
```

**s917** · `proof#247` · assertion · 14 词元  

> For the uniqueness, we show that any MATH1814 is obtained this way.

```
For the uniqueness , we show that any MATH1814 is obtained this way .
```

**s918** · `proof#247` · assertion · 22 词元 ⚠ hyphen_affix  

> Given MATH1815, if it is MATH1816-stable, then it must be isomorphic to MATH1817, up to finite base change.

```
Given MATH1815 , if it is MATH1816-stable , then it must be isomorphic to MATH1817 , up to finite base change .
```

**s919** · `proof#247` · assertion · 7 词元  

> In particular it has order MATH1818.

```
In particular it has order MATH1818 .
```

**s920** · `proof#247` · assertion · 23 词元 ⚠ hyphen_affix  

> From now on, suppose that it is not MATH1819-stable, i.e. the special fiber has a base point of length MATH1820.

```
From now on , suppose that it is not MATH1819-stable , i.e. the special fiber has a base point of length MATH1820 .
```

**s921** · `proof#247` · assertion · 8 词元  

> We will recover the MATH1821 constructed above.

```
We will recover the MATH1821 constructed above .
```

**s922** · `proof#247` · assertion · 16 词元 ⚠ hyphen_affix  

> We add an additional (non-orbifold) marking to MATH1822 such that it becomes MATH1823-stable.

```
We add an additional ( non-orbifold ) marking to MATH1822 such that it becomes MATH1823-stable .
```

**s923** · `proof#247` · assertion · 15 词元 ⚠ hyphen_affix  

> Then possibly after finite base change take the MATH1824-stable modification of this MATH1825-stable family.

```
Then possibly after finite base change take the MATH1824-stable modification of this MATH1825-stable family .
```

**s924** · `proof#247` · assertion · 21 词元  

> Thus the special fiber has two irreducible components MATH1826, where MATH1827 has degree MATH1828 and MATH1829 has two markings.

```
Thus the special fiber has two irreducible components MATH1826 , where MATH1827 has degree MATH1828 and MATH1829 has two markings .
```

**s925** · `proof#247` · assertion · 9 词元  

> Take the minimal resolution of singularity at MATH1830.

```
Take the minimal resolution of singularity at MATH1830 .
```

**s926** · `proof#247` · assertion · 6 词元  

> Thus we obtain some MATH1831.

```
Thus we obtain some MATH1831 .
```

**s927** · `proof#247` · assertion · 21 词元  

> It remains to show that MATH1832 is the one constructed above and that MATH1833 is obtained from blowing down MATH1834.

```
It remains to show that MATH1832 is the one constructed above and that MATH1833 is obtained from blowing down MATH1834 .
```

**s928** · `proof#247` · assertion · 12 词元  

> It follows from the properness of MATH1835 and MATH1836, respectively.

```
It follows from the properness of MATH1835 and MATH1836 , respectively .
```

**s929** · `proof#247` · assertion · 15 词元  

> The argument is similar to that in Lemma REF181 and we omit the details.

```
The argument is similar to that in Lemma REF181 and we omit the details .
```

**s930** · `proof#247` · assertion · 13 词元  

> Thus we have shown that any MATH1837 comes from the construction above.

```
Thus we have shown that any MATH1837 comes from the construction above .
```

**s931** · `proof#247` · assertion · 13 词元 ⚠ hyphen_affix  

> Note that if it is not MATH1838-stable then we must have MATH1839.

```
Note that if it is not MATH1838-stable then we must have MATH1839 .
```

**s932** · `proof#247` · assertion · 28 词元  

> Also note that the blow up centers of the sequence of blowups MATH1840 must be at the proper transform of the unique marking in the special fiber.

```
Also note that the blow up centers of the sequence of blowups MATH1840 must be at the proper transform of the unique marking in the special fiber .
```

**s933** · `proof#247` · assertion · 10 词元  

> Hence MATH1841 is uniquely determined by MATH1842 and MATH1843.

```
Hence MATH1841 is uniquely determined by MATH1842 and MATH1843 .
```

**s934** · `proof#247` · assertion · 5 词元  

> This proves the uniqueness.

```
This proves the uniqueness .
```

**s935** · `proof#247` · assertion · 15 词元  

> The other statements of the Lemma follow from the explicit construction and the uniqueness.

```
The other statements of the Lemma follow from the explicit construction and the uniqueness .
```

**s936** · `proof#248` · assertion · 20 词元  

> We now prove that up to finite base change MATH1844 has a unique stable extension MATH1845 in Case 2.

```
We now prove that up to finite base change MATH1844 has a unique stable extension MATH1845 in Case 2 .
```

**s937** · `proof#248` · definition · 14 词元  

> Let MATH1846 be a modification of MATH1847 of order MATH1848 and degree MATH1849.

```
Let MATH1846 be a modification of MATH1847 of order MATH1848 and degree MATH1849 .
```

**s938** · `proof#248` · assertion · 15 词元  

> By Lemma REF182, MATH1850 and MATH1851 uniquely determine MATH1852 and MATH1853, respectively.

```
By Lemma REF182 , MATH1850 and MATH1851 uniquely determine MATH1852 and MATH1853 , respectively .
```

**s939** · `proof#248` · assertion · 30 词元  

> By the definition of the order of MATH1854 (Definition REF183), we have MATH1855, where "MATH1856" means the vanishing order at the closed point.

```
By the definition of the order of MATH1854 ( Definition REF183 ) , we have MATH1855 , where " MATH1856 " means the vanishing order at the closed point .
```

**s940** · `proof#248` · definition · 3 词元  

> Write MATH1857.

```
Write MATH1857 .
```

**s941** · `proof#248` · assertion · 12 词元 ⚠ piecewise、relation_chain  

> By Lemma REF184, the stability of MATH1858 translates to MATH1859.

```
By Lemma REF184 , the stability of MATH1858 translates to MATH1859 .
```

**s942** · `proof#248` · assertion · 7 词元  

> There is a unique solution MATH1860.

```
There is a unique solution MATH1860 .
```

**s943** · `proof#248` · assertion · 15 词元  

> Hence, there is a unique MATH1861 such that the associated MATH1862 is stable.

```
Hence , there is a unique MATH1861 such that the associated MATH1862 is stable .
```

### 41. The properness of the master space > Case 3: Reparametrizing degree-$d_0$ rational tails

35 句，529 词元。

**s944** · `prose#249` · assertion · 17 词元  

> In this subsection we assume that there are degree-MATH1863 rational tails in the generic fiber.

```
In this subsection we assume that there are degree-MATH 1863 rational tails in the generic fiber .
```

**s945** · `prose#249` · assertion · 19 词元  

> Possibly after a finite base change, let MATH1864 be the entangled rational tails in the generic fiber.

```
Possibly after a finite base change , let MATH1864 be the entangled rational tails in the generic fiber .
```

**s946** · `prose#249` · definition · 21 词元 ⚠ list_syntax  

> Let MATH1865 be the union of the other components, i.e. the closure of the complement of MATH1866 in MATH1867.

```
Let MATH1865 be the union of the other components , i.e. the closure of the complement of MATH1866 in MATH1867 .
```

**s947** · `prose#249` · assertion · 14 词元  

> Note that MATH1868 may contain degree-MATH1869 rational tails that are not entangled.

```
Note that MATH1868 may contain degree-MATH 1869 rational tails that are not entangled .
```

**s948** · `prose#250` · assertion · 8 词元  

> The markings MATH1870 are contained in MATH1871.

```
The markings MATH1870 are contained in MATH1871 .
```

**s949** · `prose#250` · assertion · 20 词元 ⚠ relation_chain  

> We view the nodes as new markings MATH1872 on MATH1873 to obtain a family of quasimaps over MATH1874 MATH1875.

```
We view the nodes as new markings MATH1872 on MATH1873 to obtain a family of quasimaps over MATH1874 MATH1875 .
```

**s950** · `prose#250` · assertion · 14 词元 ⚠ relation_chain  

> Also consider the node on MATH1876 as new marking MATH1877 to obtain MATH1878.

```
Also consider the node on MATH1876 as new marking MATH1877 to obtain MATH1878 .
```

**s951** · `prose#250` · assertion · 10 词元 ⚠ hyphen_affix  

> Recall from Section REF185 the definition of MATH1879-semistable quasimaps.

```
Recall from Section REF185 the definition of MATH1879-semistable quasimaps .
```

**s952** · `lem:glue-tails` · assertion · 34 词元 ⚠ hyphen_affix  

> For any stable extension MATH1880, its underlying family of quasimaps MATH1881 is obtained by gluing MATH1882-semistable extensions MATH1883 of MATH1884 and MATH1885-stable extension MATH1886 of MATH1887 along the markings MATH1888 and MATH1889.

```
For any stable extension MATH1880 , its underlying family of quasimaps MATH1881 is obtained by gluing MATH1882-semistable extensions MATH1883 of MATH1884 and MATH1885-stable extension MATH1886 of MATH1887 along the markings MATH1888 and MATH1889 .
```

**s953** · `proof#252` · assertion · 17 词元 ⚠ hyphen_affix  

> It is clear that any such MATH1890 is obtained by gluing some MATH1891-semistable MATH1892 and MATH1893.

```
It is clear that any such MATH1890 is obtained by gluing some MATH1891-semistable MATH1892 and MATH1893 .
```

**s954** · `proof#252` · assertion · 10 词元 ⚠ hyphen_affix  

> We need to show that MATH1894 must be MATH1895-stable.

```
We need to show that MATH1894 must be MATH1895-stable .
```

**s955** · `proof#252` · assertion · 12 词元  

> Indeed, by Lemma REF186, MATH1896 contains no entangled tails.

```
Indeed , by Lemma REF186 , MATH1896 contains no entangled tails .
```

**s956** · `proof#252` · assertion · 15 词元  

> Since constant tails are required to be entangled, MATH1897 contains no constant tails.

```
Since constant tails are required to be entangled , MATH1897 contains no constant tails .
```

**s957** · `proof#252` · assertion · 6 词元 ⚠ hyphen_affix  

> Hence MATH1898 must be MATH1899-stable.

```
Hence MATH1898 must be MATH1899-stable .
```

**s958** · `proof#253` · assertion · 22 词元 ⚠ list_syntax  

> Using the notation introduced above, for each choice of MATH1900, we obtain MATH1901 from the gluing in Lemma REF187.

```
Using the notation introduced above , for each choice of MATH1900 , we obtain MATH1901 from the gluing in Lemma REF187 .
```

**s959** · `proof#253` · assertion · 9 词元  

> Then MATH1902 uniquely determines MATH1903 by Lemma REF188.

```
Then MATH1902 uniquely determines MATH1903 by Lemma REF188 .
```

**s960** · `proof#253` · assertion · 22 词元  

> The existence and uniqueness of MATH1904 follows from the properness of MATH1905, where MATH1906 is the curve class of MATH1907.

```
The existence and uniqueness of MATH1904 follows from the properness of MATH1905 , where MATH1906 is the curve class of MATH1907 .
```

**s961** · `proof#253` · assertion · 21 词元 ⚠ list_syntax  

> We will show that up to base change there is a unique choice of MATH1908 such that MATH1909 is stable.

```
We will show that up to base change there is a unique choice of MATH1908 such that MATH1909 is stable .
```

**s962** · `proof#253` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> We first pick any MATH1910-semistable extensions MATH1911 of MATH1912 as in Case 2, possibly after base change.

```
We first pick any MATH1910-semistable extensions MATH1911 of MATH1912 as in Case 2 , possibly after base change .
```

**s963** · `proof#253` · assertion · 7 词元  

> It induces MATH1913 by Lemma REF189.

```
It induces MATH1913 by Lemma REF189 .
```

**s964** · `proof#253` · assertion · 9 词元  

> We are in the situation of Section REF190.

```
We are in the situation of Section REF190 .
```

**s965** · `proof#253` · assertion · 17 词元 ⚠ list_syntax  

> The tuple of integers MATH1914 defined there determines which tails in the special fiber are entangled.

```
The tuple of integers MATH1914 defined there determines which tails in the special fiber are entangled .
```

**s966** · `proof#253` · assertion · 27 词元  

> Recall that MATH1915 is defined as the order of some sections of MATH1916, where MATH1917 is the space of infinitesimal smoothings of the node MATH1918.

```
Recall that MATH1915 is defined as the order of some sections of MATH1916 , where MATH1917 is the space of infinitesimal smoothings of the node MATH1918 .
```

**s967** · `proof#253` · assertion · 7 词元  

> We have a canonical isomorphism MATH1919.

```
We have a canonical isomorphism MATH1919 .
```

**s968** · `proof#253` · assertion · 13 词元  

> Hence modifying MATH1920 changes of MATH1921 and MATH1922 in the same way.

```
Hence modifying MATH1920 changes of MATH1921 and MATH1922 in the same way .
```

**s969** · `proof#253` · assertion · 23 词元 ⚠ list_syntax  

> Consider any modifications MATH1923 of MATH1924 of orders MATH1925 and degree MATH1926, in the sense of Definition REF191 and Definition REF192.

```
Consider any modifications MATH1923 of MATH1924 of orders MATH1925 and degree MATH1926 , in the sense of Definition REF191 and Definition REF192 .
```

**s970** · `proof#253` · assertion · 29 词元 ⚠ list_syntax  

> We replace MATH1927 by MATH1928 for each MATH1929, to obtain MATH1930 and MATH1931 by the same procedure as before, then the MATH1932 is replaced by MATH1933.

```
We replace MATH1927 by MATH1928 for each MATH1929 , to obtain MATH1930 and MATH1931 by the same procedure as before , then the MATH1932 is replaced by MATH1933 .
```

**s971** · `proof#253` · definition · 5 词元 ⚠ binder_operator  

> Write MATH1934 and MATH1935.

```
Write MATH1934 and MATH1935 .
```

**s972** · `proof#253` · assertion · 23 词元  

> Note that we have MATH1936, where MATH1937 is some line bundle defined in terms of MATH1938 and will never be changed.

```
Note that we have MATH1936 , where MATH1937 is some line bundle defined in terms of MATH1938 and will never be changed .
```

**s973** · `proof#253` · assertion · 10 词元  

> There is an relation similar to REF193 for MATH1939.

```
There is an relation similar to REF193 for MATH1939 .
```

**s974** · `proof#253` · assertion · 5 词元  

> Hence we have MATH1940.

```
Hence we have MATH1940 .
```

**s975** · `proof#253` · definition · 14 词元 ⚠ constraint_from_trigger  

> Let MATH1941 if MATH1942 has no length-MATH1943 base point and MATH1944 otherwise.

```
Let MATH1941 if MATH1942 has no length-MATH 1943 base point and MATH1944 otherwise .
```

**s976** · `proof#253` · assertion · 16 词元 ⚠ piecewise、relation_chain  

> By Lemma REF194 and Lemma REF195, the stability condition for MATH1945 translates to MATH1946.

```
By Lemma REF194 and Lemma REF195 , the stability condition for MATH1945 translates to MATH1946 .
```

**s977** · `proof#253` · assertion · 9 词元 ⚠ list_syntax  

> This system has a unique solution for MATH1947.

```
This system has a unique solution for MATH1947 .
```

**s978** · `proof#253` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

### 42. Localization on the master space

5 句，53 词元。

**s979** · `prose#254` · assertion · 10 词元 ⚠ hyphen_affix  

> Consider the MATH1948-action on MATH1949 defined by scaling MATH1950:

```
Consider the MATH1948-action on MATH1949 defined by scaling MATH1950 :
```

**s980** · `prose#254` · assertion · 2 词元 ⚠ relation_chain  

> MATH1951.

```
MATH1951 .
```

**s981** · `prose#254` · assertion · 15 词元  

> We will use the virtual localization REF196 to get relations among the fixed-point components.

```
We will use the virtual localization REF196 to get relations among the fixed-point components .
```

**s982** · `prose#254` · assertion · 17 词元  

> By a fixed-point component we mean the union of several connected components of the fixed-point locus.

```
By a fixed-point component we mean the union of several connected components of the fixed-point locus .
```

**s983** · `prose#254` · assertion · 9 词元  

> There will be three types of fixed-point components.

```
There will be three types of fixed-point components .
```

### 43. Localization on the master space > $\epsilon_+$-stable quasimaps with entangled tails

5 句，72 词元。

**s984** · `prose#255` · assertion · 12 词元  

> The Cartier divisor MATH1952 defined by MATH1953 is a fixed-point component.

```
The Cartier divisor MATH1952 defined by MATH1953 is a fixed-point component .
```

**s985** · `prose#255` · assertion · 12 词元 ⚠ list_syntax  

> It is easy to see that MATH1954, by forgetting MATH1955.

```
It is easy to see that MATH1954 , by forgetting MATH1955 .
```

**s986** · `prose#255` · assertion · 8 词元  

> Under this isomorphism, we have MATH1956.

```
Under this isomorphism , we have MATH1956 .
```

**s987** · `prose#255` · assertion · 23 词元 ⚠ hyphen_affix  

> The virtual normal bundle is MATH1957, the calibration bundle of MATH1958 in Definition REF197, with a MATH1959-action of weight MATH1960.

```
The virtual normal bundle is MATH1957 , the calibration bundle of MATH1958 in Definition REF197 , with a MATH1959-action of weight MATH1960 .
```

**s988** · `prose#255` · assertion · 17 词元  

> We will see that the first Chern class of MATH1961 is irrelevant to the wall-crossing formula.

```
We will see that the first Chern class of MATH1961 is irrelevant to the wall-crossing formula .
```

### 44. Localization on the master space > $\epsilon_-$-stable quasimaps

6 句，79 词元。

**s989** · `prose#256` · assertion · 14 词元  

> Similarly, the Cartier divisor MATH1962 defined by MATH1963 is a fixed component.

```
Similarly , the Cartier divisor MATH1962 defined by MATH1963 is a fixed component .
```

**s990** · `prose#256` · assertion · 4 词元 ⚠ relation_chain  

> We have MATH1964.

```
We have MATH1964 .
```

**s991** · `prose#256` · assertion · 18 词元 ⚠ relation_chain  

> Note that, in particular, MATH1965 is nonvanishing when MATH1966 is empty, e.g. when MATH1967.

```
Note that , in particular , MATH1965 is nonvanishing when MATH1966 is empty , e.g. when MATH1967 .
```

**s992** · `prose#256` · assertion · 25 词元  

> When it is nonempty, the virtual normal bundle is the line bundle MATH1968, the dual of the calibration bundle MATH1969 of MATH1970.

```
When it is nonempty , the virtual normal bundle is the line bundle MATH1968 , the dual of the calibration bundle MATH1969 of MATH1970 .
```

**s993** · `prose#256` · assertion · 9 词元 ⚠ hyphen_affix  

> And the MATH1971-action on MATH1972 has weight MATH1973.

```
And the MATH1971-action on MATH1972 has weight MATH1973 .
```

**s994** · `prose#256` · assertion · 9 词元  

> Again its first Chern class will be irrelevant.

```
Again its first Chern class will be irrelevant .
```

### 45. Localization on the master space > The correction terms: the graph space revisited

23 句，378 词元。

**s995** · `prose#257` · assertion · 21 词元  

> The other fixed-point components will contribute to the so-called correction terms (the MATH1974 terms) in the wall-crossing formula.

```
The other fixed-point components will contribute to the so-called correction terms ( the MATH1974 terms ) in the wall-crossing formula .
```

**s996** · `prose#257` · assertion · 22 词元 ⚠ constraint_from_trigger、hyphen_affix  

> Their contribution involves the coefficient of MATH1975 in the MATH1976-function with MATH1977, which is defined via the graph space MATH1978.

```
Their contribution involves the coefficient of MATH1975 in the MATH1976-function with MATH1977 , which is defined via the graph space MATH1978 .
```

**s997** · `prose#257` · definition · 13 词元  

> Let MATH1979 be the open substack where the domain curve is irreducible.

```
Let MATH1979 be the open substack where the domain curve is irreducible .
```

**s998** · `prose#257` · assertion · 9 词元 ⚠ hyphen_affix  

> The definition of the MATH1980-function only involves MATH1981.

```
The definition of the MATH1980-function only involves MATH1981 .
```

**s999** · `prose#257` · assertion · 13 词元  

> This allows us to simplify the perfect obstruction theory, as follows.

```
This allows us to simplify the perfect obstruction theory , as follows .
```

**s1000** · `prose#258` · assertion · 24 词元  

> Recall that MATH1982 admits a relative perfect obstruction theory MATH1983, where MATH1984 is the universal curve and MATH1985 is the universal map.

```
Recall that MATH1982 admits a relative perfect obstruction theory MATH1983 , where MATH1984 is the universal curve and MATH1985 is the universal map .
```

**s1001** · `prose#258` · assertion · 23 词元 ⚠ list_syntax  

> Now restrict it to MATH1986 and consider the forgetful morphism MATH1987, forgetting MATH1988 and the orbifold structure at the unique marking.

```
Now restrict it to MATH1986 and consider the forgetful morphism MATH1987 , forgetting MATH1988 and the orbifold structure at the unique marking .
```

**s1002** · `prose#258` · assertion · 9 词元  

> It admits a relative perfect obstruction theory MATH1989.

```
It admits a relative perfect obstruction theory MATH1989 .
```

**s1003** · `prose#258` · assertion · 10 词元  

> Note that the evaluation map MATH1990 is an isomorphism.

```
Note that the evaluation map MATH1990 is an isomorphism .
```

**s1004** · `prose#258` · assertion · 23 词元  

> The two relative perfect obstruction theories REF198 and REF199 induce the same equivariant absolute perfect obstruction theory MATH1991 (c.f. REF200).

```
The two relative perfect obstruction theories REF198 and REF199 induce the same equivariant absolute perfect obstruction theory MATH1991 ( c.f. REF200 ) .
```

**s1005** · `prose#258` · assertion · 10 词元  

> Thus we have a distinguished triangle on MATH1992 MATH1993.

```
Thus we have a distinguished triangle on MATH1992 MATH1993 .
```

**s1006** · `prose#258` · assertion · 7 词元  

> We have suppressed some obvious pullbacks.

```
We have suppressed some obvious pullbacks .
```

**s1007** · `prose#258` · assertion · 25 词元  

> Recall that MATH1994 is the fixed-point component where the marking is at MATH1995 and MATH1996 has a base point of length MATH1997 at MATH1998.

```
Recall that MATH1994 is the fixed-point component where the marking is at MATH1995 and MATH1996 has a base point of length MATH1997 at MATH1998 .
```

**s1008** · `prose#258` · assertion · 23 词元  

> Restricting REF201 to MATH1999, MATH2000 becomes isomorphic to the constant line bundle formed by the cotangent space to MATH2001 at MATH2002.

```
Restricting REF201 to MATH1999 , MATH2000 becomes isomorphic to the constant line bundle formed by the cotangent space to MATH2001 at MATH2002 .
```

**s1009** · `prose#258` · assertion · 8 词元  

> Hence it is in the moving part.

```
Hence it is in the moving part .
```

**s1010** · `prose#258` · assertion · 11 词元  

> Hence the morphism MATH2003 between fixed parts is an isomorphism.

```
Hence the morphism MATH2003 between fixed parts is an isomorphism .
```

**s1011** · `prose#258` · assertion · 19 词元  

> In other words, the induced virtual cycle MATH2004 is defined by the absolute perfect obstruction theory MATH2005.

```
In other words , the induced virtual cycle MATH2004 is defined by the absolute perfect obstruction theory MATH2005 .
```

**s1012** · `prose#258` · assertion · 17 词元  

> Recall that MATH2006 is the locally constant function on MATH2007 that takes value MATH2008 on MATH2009.

```
Recall that MATH2006 is the locally constant function on MATH2007 that takes value MATH2008 on MATH2009 .
```

**s1013** · `prose#258` · definition · 8 词元  

> We define the operational Chow class MATH2010.

```
We define the operational Chow class MATH2010 .
```

**s1014** · `prose#258` · assertion · 10 词元 ⚠ binder_operator、hyphen_affix  

> Thus the MATH2011-function REF202 can be rewritten as MATH2012.

```
Thus the MATH2011-function REF202 can be rewritten as MATH2012 .
```

**s1015** · `remark#259` · assertion · 17 词元  

> In the formation of REF203 we have taken the underlying coarse moduli of the domain curves.

```
In the formation of REF203 we have taken the underlying coarse moduli of the domain curves .
```

**s1016** · `remark#259` · assertion · 28 词元  

> This causes no trouble to the relative perfect obstruction theory, since the forgetful morphism MATH2013 is an isomorphism over the locus where the curve is smooth.

```
This causes no trouble to the relative perfect obstruction theory , since the forgetful morphism MATH2013 is an isomorphism over the locus where the curve is smooth .
```

**s1017** · `remark#259` · assertion · 28 词元  

> Here MATH2014 is the moduli of curve with a gerbe marking (without trivialization of the gerbe), and MATH2015 is the moduli of non-orbifold curves.

```
Here MATH2014 is the moduli of curve with a gerbe marking ( without trivialization of the gerbe ) , and MATH2015 is the moduli of non-orbifold curves .
```

### 46. Localization on the master space > The correction terms: $g=0, n=1, \deg(\beta)=d_0$ case

21 句，295 词元。

**s1018** · `prose#260` · assertion · 9 词元 ⚠ relation_chain  

> We now study the case MATH2016 and MATH2017.

```
We now study the case MATH2016 and MATH2017 .
```

**s1019** · `prose#260` · assertion · 15 词元  

> In this case, the curve must be irreducible and MATH2018 is never zero.

```
In this case , the curve must be irreducible and MATH2018 is never zero .
```

**s1020** · `prose#260` · assertion · 7 词元 ⚠ relation_chain  

> The fixed-point component MATH2019 parametrizes MATH2020.

```
The fixed-point component MATH2019 parametrizes MATH2020 .
```

**s1021** · `prose#260` · definition · 13 词元  

> Let MATH2021 be the domain curve and MATH2022 be the unique marking.

```
Let MATH2021 be the domain curve and MATH2022 be the unique marking .
```

**s1022** · `prose#260` · definition · 14 词元  

> Let MATH2023 be the pullback of MATH2024 via the evaluation map at MATH2025.

```
Let MATH2023 be the pullback of MATH2024 via the evaluation map at MATH2025 .
```

**s1023** · `prose#260` · assertion · 13 词元  

> The calibration bundle is by definition the relative cotangent space at MATH2026.

```
The calibration bundle is by definition the relative cotangent space at MATH2026 .
```

**s1024** · `prose#260` · assertion · 15 词元  

> Fix once and for all a nonzero tangent vector MATH2027 at MATH2028 to MATH2029.

```
Fix once and for all a nonzero tangent vector MATH2027 at MATH2028 to MATH2029 .
```

**s1025** · `prose#260` · assertion · 24 词元  

> There is a unique morphism MATH2030 sending MATH2031 to MATH2032, the unique base point to MATH2033, and sending MATH2034 to MATH2035.

```
There is a unique morphism MATH2030 sending MATH2031 to MATH2032 , the unique base point to MATH2033 , and sending MATH2034 to MATH2035 .
```

**s1026** · `prose#260` · assertion · 17 词元 ⚠ hyphen_affix  

> This determines a point in MATH2036, which is MATH2037-fixed since MATH2038 is a fixed tail.

```
This determines a point in MATH2036 , which is MATH2037-fixed since MATH2038 is a fixed tail .
```

**s1027** · `prose#260` · assertion · 9 词元  

> Hence it lands in the fixed-point locus MATH2039.

```
Hence it lands in the fixed-point locus MATH2039 .
```

**s1028** · `prose#260` · assertion · 15 词元  

> By working over an arbitrary base scheme instead, we obtain a morphism MATH2040.

```
By working over an arbitrary base scheme instead , we obtain a morphism MATH2040 .
```

**s1029** · `lem:correction-term-special-degree` · assertion · 8 词元  

> This morhphism is étale of degree MATH2041.

```
This morhphism is étale of degree MATH2041 .
```

**s1030** · `proof#262` · assertion · 23 词元 ⚠ hyphen_affix  

> It follows from the observation that lifting a morphism MATH2042 to MATH2043 is the same as choosing an MATH2044-th root of MATH2045.

```
It follows from the observation that lifting a morphism MATH2042 to MATH2043 is the same as choosing an MATH2044-th root of MATH2045 .
```

**s1031** · `proof#262` · assertion · 21 词元  

> Note that this makes sense since in the definition of graph spaces we are using twisted curves with trivialized gerbes.

```
Note that this makes sense since in the definition of graph spaces we are using twisted curves with trivialized gerbes .
```

**s1032** · `prose#263` · assertion · 9 词元  

> We now come to the perfect obstruction theory.

```
We now come to the perfect obstruction theory .
```

**s1033** · `lem:correction-term-special-contr` · assertion · 17 词元  

> Via the morphism above, the pullback of MATH2046 is equal to MATH2047, and MATH2048.

```
Via the morphism above , the pullback of MATH2046 is equal to MATH2047 , and MATH2048 .
```

**s1034** · `proof#265` · assertion · 11 词元  

> Recall that MATH2049 has a relative perfect obstruction theory MATH2050.

```
Recall that MATH2049 has a relative perfect obstruction theory MATH2050 .
```

**s1035** · `proof#265` · assertion · 22 词元  

> Restricting to MATH2051, MATH2052 becomes canonically isomorphic to the cotangent space to MATH2053 at MATH2054, shifted into degree MATH2055.

```
Restricting to MATH2051 , MATH2052 becomes canonically isomorphic to the cotangent space to MATH2053 at MATH2054 , shifted into degree MATH2055 .
```

**s1036** · `proof#265` · definition · 12 词元  

> Let MATH2056 be the absolute perfect obstruction theory induced by REF204.

```
Let MATH2056 be the absolute perfect obstruction theory induced by REF204 .
```

**s1037** · `proof#265` · assertion · 11 词元  

> Then the morphism between fixed parts MATH2057 is an isomorphism.

```
Then the morphism between fixed parts MATH2057 is an isomorphism .
```

**s1038** · `proof#265` · assertion · 10 词元  

> The Lemma follows from comparing this to Section REF205.

```
The Lemma follows from comparing this to Section REF205 .
```

### 47. Localization on the master space > The correction terms, $2g - 2 + n + \epsilon_0 d > 0$ case

166 句，2590 词元。

**s1039** · `lem:fixed-point-with-fixed-tails/item1` · assertion · 10 词元  

> there is at least one degree-MATH2058 tail, and

```
there is at least one degree-MATH 2058 tail , and
```

**s1040** · `lem:fixed-point-with-fixed-tails/item2` · assertion · 13 词元  

> each entangled tail is a fixed tail (c.f. Definition REF206).

```
each entangled tail is a fixed tail ( c.f. Definition REF206 ) .
```

**s1041** · `proof#268` · assertion · 18 词元  

> Since MATH2059 and MATH2060 are both nonzero, MATH2061 is a nonzero section of the calibration bundle.

```
Since MATH2059 and MATH2060 are both nonzero , MATH2061 is a nonzero section of the calibration bundle .
```

**s1042** · `proof#268` · assertion · 21 词元 ⚠ list_syntax  

> Thus MATH2062 is fixed if and only if the action of MATH2063 on the calibration bundle induces a surjection MATH2064.

```
Thus MATH2062 is fixed if and only if the action of MATH2063 on the calibration bundle induces a surjection MATH2064 .
```

**s1043** · `proof#268` · assertion · 22 词元  

> Thus the Lemma follows from Lemma REF207 and the description of the calibration bundle in terms of MATH2065 in Section REF208.

```
Thus the Lemma follows from Lemma REF207 and the description of the calibration bundle in terms of MATH2065 in Section REF208 .
```

**s1044** · `prose#269` · assertion · 30 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> For each MATH2066-tuple MATH2067 of effective curve classes such that MATH2068 and MATH2069 for each MATH2070, we have a fixed-point component (which may be empty) MATH2071.

```
For each MATH2066-tuple MATH2067 of effective curve classes such that MATH2068 and MATH2069 for each MATH2070 , we have a fixed-point component ( which may be empty ) MATH2071 .
```

**s1045** · `prose#269` · assertion · 18 词元  

> It is easy to see from Lemma REF209 that MATH2072 and MATH2073 contain all the fixed points.

```
It is easy to see from Lemma REF209 that MATH2072 and MATH2073 contain all the fixed points .
```

**s1046** · `prose#269` · assertion · 13 词元  

> To define MATH2074 as a substack, we need the following lemma.

```
To define MATH2074 as a substack , we need the following lemma .
```

**s1047** · `lemma#270` · assertion · 5 词元  

> Each MATH2075 is closed.

```
Each MATH2075 is closed .
```

**s1048** · `lemma#270` · assertion · 14 词元  

> Hence it is an open and closed substack of the fixed-point substack MATH2076.

```
Hence it is an open and closed substack of the fixed-point substack MATH2076 .
```

**s1049** · `proof#271` · assertion · 10 词元  

> It is easy to see that MATH2077 is constructible.

```
It is easy to see that MATH2077 is constructible .
```

**s1050** · `proof#271` · assertion · 9 词元 ⚠ hyphen_affix  

> Consider any MATH2078-parameter family of objects in MATH2079.

```
Consider any MATH2078-parameter family of objects in MATH2079 .
```

**s1051** · `proof#271` · assertion · 16 词元  

> It is easy to see that the limit cannot be in MATH2080 or in MATH2081.

```
It is easy to see that the limit cannot be in MATH2080 or in MATH2081 .
```

**s1052** · `proof#271` · assertion · 12 词元 ⚠ hyphen_affix  

> Hence the limit must be in MATH2082 for some MATH2083-tuple MATH2084.

```
Hence the limit must be in MATH2082 for some MATH2083-tuple MATH2084 .
```

**s1053** · `proof#271` · assertion · 21 词元  

> In the limit there are at least MATH2085 fixed tails and at most MATH2086 entangled tails (Lemma REF210).

```
In the limit there are at least MATH2085 fixed tails and at most MATH2086 entangled tails ( Lemma REF210 ) .
```

**s1054** · `proof#271` · assertion · 24 词元  

> Recall that the stability condition (Definition REF211) requires that any fixed tail is an entangled tail (c.f. Remark REF212).

```
Recall that the stability condition ( Definition REF211 ) requires that any fixed tail is an entangled tail ( c.f. Remark REF212 ) .
```

**s1055** · `proof#271` · assertion · 6 词元  

> Hence we must have MATH2087.

```
Hence we must have MATH2087 .
```

**s1056** · `proof#271` · assertion · 23 词元  

> Thus the entangled tails in the limit are precisely the limit of the entangled tails of the generic member of the family.

```
Thus the entangled tails in the limit are precisely the limit of the entangled tails of the generic member of the family .
```

**s1057** · `proof#271` · assertion · 6 词元  

> Hence we must have MATH2088.

```
Hence we must have MATH2088 .
```

**s1058** · `proof#271` · assertion · 12 词元  

> Hence the limit is always in MATH2089 and MATH2090 is closed.

```
Hence the limit is always in MATH2089 and MATH2090 is closed .
```

**s1059** · `prose#272` · assertion · 8 词元  

> We now describe the structure of MATH2091.

```
We now describe the structure of MATH2091 .
```

**s1060** · `prose#272` · assertion · 6 词元  

> The goal is Lemma REF213.

```
The goal is Lemma REF213 .
```

**s1061** · `prose#272` · assertion · 28 词元  

> We first show that for a family of objects in MATH2092 over a (possibly nonreduced) base scheme, we can split off the entangled tails.

```
We first show that for a family of objects in MATH2092 over a ( possibly nonreduced ) base scheme , we can split off the entangled tails .
```

**s1062** · `prose#272` · assertion · 24 词元  

> More precisely, recall that MATH2093 is the locally closed smooth substack where there are exactly MATH2094 entangled tails (Lemma REF214).

```
More precisely , recall that MATH2093 is the locally closed smooth substack where there are exactly MATH2094 entangled tails ( Lemma REF214 ) .
```

**s1063** · `lem:F-beta-factor-through-E-k-1` · assertion · 8 词元  

> The forgetful morphism MATH2095 factors through MATH2096.

```
The forgetful morphism MATH2095 factors through MATH2096 .
```

**s1064** · `proof#274` · assertion · 14 词元  

> It is clear that any closed point of MATH2097 is mapped into MATH2098.

```
It is clear that any closed point of MATH2097 is mapped into MATH2098 .
```

**s1065** · `proof#274` · assertion · 7 词元  

> Hence MATH2099 is mapped to MATH2100.

```
Hence MATH2099 is mapped to MATH2100 .
```

**s1066** · `proof#274` · assertion · 19 词元 ⚠ hyphen_affix  

> By Lemma REF215 and Lemma REF216, the pullback of the normal bundle MATH2101 has a nontrivial MATH2102-action.

```
By Lemma REF215 and Lemma REF216 , the pullback of the normal bundle MATH2101 has a nontrivial MATH2102-action .
```

**s1067** · `proof#274` · assertion · 12 词元 ⚠ hyphen_affix  

> Since MATH2103 is MATH2104-fixed, it must be mapped into MATH2105.

```
Since MATH2103 is MATH2104-fixed , it must be mapped into MATH2105 .
```

**s1068** · `prose#275` · assertion · 23 词元  

> Recall that MATH2106 is the proper transform of the locus MATH2107 where there are at least MATH2108 rational tails of degree MATH2109.

```
Recall that MATH2106 is the proper transform of the locus MATH2107 where there are at least MATH2108 rational tails of degree MATH2109 .
```

**s1069** · `prose#275` · assertion · 13 词元  

> By the construction of MATH2110, we have a natural morphism MATH2111.

```
By the construction of MATH2110 , we have a natural morphism MATH2111 .
```

**s1070** · `prose#275` · assertion · 32 词元  

> Also recall REF217 that MATH2112 is the morphism that glues the universal curves of MATH2113 to the last MATH2114 markings of the universal curve of MATH2115 as degree-MATH2116 rational tails.

```
Also recall REF217 that MATH2112 is the morphism that glues the universal curves of MATH2113 to the last MATH2114 markings of the universal curve of MATH2115 as degree-MATH 2116 rational tails .
```

**s1071** · `prose#275` · assertion · 26 词元  

> It is an étale morphism whose fibers are the choices of the ordering of those tails and the trivialization of gerbes at the new nodes.

```
It is an étale morphism whose fibers are the choices of the ordering of those tails and the trivialization of gerbes at the new nodes .
```

**s1072** · `prose#275` · definition · 21 词元 ⚠ hyphen_affix  

> Let MATH2117 be the locally constant function whose value is the order the automorphism group of the MATH2118-th new node.

```
Let MATH2117 be the locally constant function whose value is the order the automorphism group of the MATH2118-th new node .
```

**s1073** · `prose#275` · assertion · 7 词元 ⚠ binder_operator  

> Then MATH2119 is of degree MATH2120.

```
Then MATH2119 is of degree MATH2120 .
```

**s1074** · `prose#276` · assertion · 7 词元 ⚠ diagram  

> We form the fibered diagram MATH2121.

```
We form the fibered diagram MATH2121 .
```

**s1075** · `prose#276` · definition · 20 词元  

> Let MATH2122 be the universal curve over MATH2123 (i.e. the pullback of the universal curve of MATH2124).

```
Let MATH2122 be the universal curve over MATH2123 ( i.e. the pullback of the universal curve of MATH2124 ) .
```

**s1076** · `prose#276` · definition · 28 词元 ⚠ list_syntax  

> Let MATH2125 be the pullback to MATH2126 of the universal curve of MATH2127, and MATH2128 be the pullback to MATH2129 of the universal curve of MATH2130.

```
Let MATH2125 be the pullback to MATH2126 of the universal curve of MATH2127 , and MATH2128 be the pullback to MATH2129 of the universal curve of MATH2130 .
```

**s1077** · `prose#276` · assertion · 15 词元 ⚠ list_syntax  

> Then MATH2131 is obtained by gluing MATH2132 to the last MATH2133 markings of MATH2134.

```
Then MATH2131 is obtained by gluing MATH2132 to the last MATH2133 markings of MATH2134 .
```

**s1078** · `prose#276` · definition · 11 词元  

> We denote the node of MATH2135 on MATH2136 by MATH2137.

```
We denote the node of MATH2135 on MATH2136 by MATH2137 .
```

**s1079** · `prose#276` · assertion · 11 词元  

> Restricting the universal quasimap to MATH2138 gives rise to MATH2139.

```
Restricting the universal quasimap to MATH2138 gives rise to MATH2139 .
```

**s1080** · `prose#277` · definition · 28 词元  

> Let MATH2140 be the calibration bundle on MATH2141, and MATH2142 be the calibration bundle on MATH2143, i.e. the restriction of the calibration bundle on MATH2144.

```
Let MATH2140 be the calibration bundle on MATH2141 , and MATH2142 be the calibration bundle on MATH2143 , i.e. the restriction of the calibration bundle on MATH2144 .
```

**s1081** · `prose#277` · assertion · 8 词元  

> We will suppress obvious pullback notation below.

```
We will suppress obvious pullback notation below .
```

**s1082** · `prose#277` · assertion · 37 词元  

> Then we have canonical isomorphisms of line bundles on MATH2145 MATH2146, where MATH2147 is the line bundle formed by the relative (orbifold) tangent spaces along MATH2148 (c.f. Section REF218), etc.

```
Then we have canonical isomorphisms of line bundles on MATH2145 MATH2146 , where MATH2147 is the line bundle formed by the relative ( orbifold ) tangent spaces along MATH2148 ( c.f. Section REF218 ) , etc .
```

**s1083** · `prose#277` · assertion · 12 词元 ⚠ relation_chain  

> By Lemma REF219, we have canonical isomorphisms on MATH2149 MATH2150.

```
By Lemma REF219 , we have canonical isomorphisms on MATH2149 MATH2150 .
```

**s1084** · `prose#277` · definition · 12 词元  

> We write MATH2151 for MATH2152 as a line bundle on MATH2153.

```
We write MATH2151 for MATH2152 as a line bundle on MATH2153 .
```

**s1085** · `prose#277` · assertion · 10 词元  

> Then we have a canonical isomorphism MATH2154 on MATH2155.

```
Then we have a canonical isomorphism MATH2154 on MATH2155 .
```

**s1086** · `prose#277` · definition · 24 词元 ⚠ hyphen_affix  

> Let MATH2156 be the stack of MATH2157-th roots of the pullback to MATH2158 of MATH2159, and MATH2160 be the universal MATH2161-th root.

```
Let MATH2156 be the stack of MATH2157-th roots of the pullback to MATH2158 of MATH2159 , and MATH2160 be the universal MATH2161-th root .
```

**s1087** · `prose#277` · assertion · 7 词元  

> Then REF220 gives rise to MATH2162.

```
Then REF220 gives rise to MATH2162 .
```

**s1088** · `prose#278` · assertion · 8 词元  

> We now come to the entangled tails.

```
We now come to the entangled tails .
```

**s1089** · `prose#278` · assertion · 21 词元  

> We want to compare the restriction of the quasimaps to MATH2163 with the fixed-domain quasimaps parameterized by the graph space.

```
We want to compare the restriction of the quasimaps to MATH2163 with the fixed-domain quasimaps parameterized by the graph space .
```

**s1090** · `prose#278` · assertion · 13 词元  

> However, MATH2164 is in general not a trivial family of curves.

```
However , MATH2164 is in general not a trivial family of curves .
```

**s1091** · `prose#278` · assertion · 17 词元  

> Indeed, it is twisted by a line bundle on MATH2165, in the following sense.

```
Indeed , it is twisted by a line bundle on MATH2165 , in the following sense .
```

**s1092** · `prose#278` · definition · 13 词元  

> Let MATH2166 be the total space of MATH2167 minus its zero section.

```
Let MATH2166 be the total space of MATH2167 minus its zero section .
```

**s1093** · `prose#278` · definition · 7 词元 ⚠ relation_chain  

> Define MATH2168, and set MATH2169.

```
Define MATH2168 , and set MATH2169 .
```

**s1094** · `prose#278` · assertion · 17 词元 ⚠ hyphen_affix  

> Thus an MATH2170-point of MATH2171 is a morphism MATH2172 together with nonvanishing sections MATH2173, MATH2174.

```
Thus an MATH2170-point of MATH2171 is a morphism MATH2172 together with nonvanishing sections MATH2173 , MATH2174 .
```

**s1095** · `prose#278` · assertion · 17 词元 ⚠ hyphen_affix  

> Moreover, MATH2175 is the MATH2176-th entangled tail of the induced family of curve over MATH2177.

```
Moreover , MATH2175 is the MATH2176-th entangled tail of the induced family of curve over MATH2177 .
```

**s1096** · `prose#278` · assertion · 16 词元  

> We will see that the coarse moduli of the fibers are canonically isomorphic to MATH2178.

```
We will see that the coarse moduli of the fibers are canonically isomorphic to MATH2178 .
```

**s1097** · `prose#279` · assertion · 20 词元  

> Note that MATH2179 is canonically isomorphic to the tangent space to the coarse moduli of MATH2180 at the node.

```
Note that MATH2179 is canonically isomorphic to the tangent space to the coarse moduli of MATH2180 at the node .
```

**s1098** · `prose#279` · assertion · 11 词元  

> Fix a nonzero tangent vector MATH2181 to MATH2182 at MATH2183.

```
Fix a nonzero tangent vector MATH2181 to MATH2182 at MATH2183 .
```

**s1099** · `prose#279` · assertion · 28 词元  

> There are unique morphisms MATH2184, sending the marking MATH2185 to MATH2186, the unique base point on MATH2187 to MATH2188 and the vector MATH2189 to MATH2190.

```
There are unique morphisms MATH2184 , sending the marking MATH2185 to MATH2186 , the unique base point on MATH2187 to MATH2188 and the vector MATH2189 to MATH2190 .
```

**s1100** · `prose#279` · assertion · 19 词元 ⚠ hyphen_affix、list_syntax  

> Consider the standard MATH2191-action on MATH2192 by scaling the MATH2193, and consider its trivial action on MATH2194.

```
Consider the standard MATH2191-action on MATH2192 by scaling the MATH2193 , and consider its trivial action on MATH2194 .
```

**s1101** · `prose#279` · assertion · 7 词元  

> This induces an action on MATH2195.

```
This induces an action on MATH2195 .
```

**s1102** · `prose#279` · assertion · 16 词元 ⚠ hyphen_affix  

> Also consider the MATH2196-action on MATH2197 induced by the MATH2198-action REF221 on the master space.

```
Also consider the MATH2196-action on MATH2197 induced by the MATH2198-action REF221 on the master space .
```

**s1103** · `prose#279` · assertion · 13 词元 ⚠ hyphen_affix  

> Lift it to a MATH2199-action on MATH2200 by acting trivially on MATH2201.

```
Lift it to a MATH2199-action on MATH2200 by acting trivially on MATH2201 .
```

**s1104** · `prose#279` · assertion · 10 词元 ⚠ hyphen_affix  

> Finally recall the MATH2202-action on MATH2203 defined by REF222.

```
Finally recall the MATH2202-action on MATH2203 defined by REF222 .
```

**s1105** · `lem:equivariant-action-P1-bundle` · assertion · 11 词元 ⚠ diagram、mark_dropped、relation_chain  

> For any MATH2204, the following diagram MATH2205 is commutative.

```
For any MATH2204 , the following diagram MATH2205 is commutative .
```

**s1106** · `proof#281` · assertion · 4 词元  

> This is straightforward.

```
This is straightforward .
```

**s1107** · `proof#281` · assertion · 16 词元  

> It suffices to verify that the two composite arrows MATH2206 both send MATH2207 to MATH2208.

```
It suffices to verify that the two composite arrows MATH2206 both send MATH2207 to MATH2208 .
```

**s1108** · `proof#281` · assertion · 21 词元  

> Note that the first MATH2209 acts diagonally on MATH2210 (c.f. Lemma REF223 and the proof of Lemma REF224).

```
Note that the first MATH2209 acts diagonally on MATH2210 ( c.f. Lemma REF223 and the proof of Lemma REF224 ) .
```

**s1109** · `proof#281` · assertion · 15 词元  

> Hence its weight on the calibration bundle is MATH2211 times its weight on MATH2212.

```
Hence its weight on the calibration bundle is MATH2211 times its weight on MATH2212 .
```

**s1110** · `prose#282` · assertion · 9 词元  

> Consider the family of curves MATH2213 introduced above.

```
Consider the family of curves MATH2213 introduced above .
```

**s1111** · `prose#282` · assertion · 10 词元  

> We have quasimaps MATH2214 coming from the quasimaps MATH2215.

```
We have quasimaps MATH2214 coming from the quasimaps MATH2215 .
```

**s1112** · `prose#282` · assertion · 13 词元  

> Combining this with the MATH2216 above, we obtain a morphism MATH2217.

```
Combining this with the MATH2216 above , we obtain a morphism MATH2217 .
```

**s1113** · `prose#282` · assertion · 11 词元  

> Since MATH2218 is a fixed tail, so is MATH2219.

```
Since MATH2218 is a fixed tail , so is MATH2219 .
```

**s1114** · `prose#282` · assertion · 7 词元  

> Hence this map lands in MATH2220.

```
Hence this map lands in MATH2220 .
```

**s1115** · `prose#282` · assertion · 18 词元 ⚠ hyphen_affix  

> Since MATH2221 is fixed by the MATH2222-action induced by the action on MATH2223, this map is invariant

```
Since MATH2221 is fixed by the MATH2222-action induced by the action on MATH2223 , this map is invariant
```

**s1116** · `prose#283` · assertion · 9 词元 ⚠ hyphen_affix  

> under the MATH2224-action on MATH2225 by Lemma REF225.

```
under the MATH2224-action on MATH2225 by Lemma REF225 .
```

**s1117** · `prose#283` · assertion · 6 词元  

> Hence it descends to MATH2226.

```
Hence it descends to MATH2226 .
```

**s1118** · `prose#284` · assertion · 21 词元  

> Consider the evaluation map at the last MATH2227 markings MATH2228, and the evaluation map MATH2229 at the unique marking.

```
Consider the evaluation map at the last MATH2227 markings MATH2228 , and the evaluation map MATH2229 at the unique marking .
```

**s1119** · `prose#284` · definition · 15 词元  

> Let MATH2230 be the composition of MATH2231 with the involution MATH2232 inverting the banding.

```
Let MATH2230 be the composition of MATH2231 with the involution MATH2232 inverting the banding .
```

**s1120** · `prose#284` · assertion · 11 词元 ⚠ binder_operator  

> Using MATH2233 and MATH2234 we form the fiber product MATH2235.

```
Using MATH2233 and MATH2234 we form the fiber product MATH2235 .
```

**s1121** · `lem:structure-F-beta` · assertion · 20 词元 ⚠ binder_operator  

> The morphism MATH2236, induced by REF226 and REF227 is representable, finite, étale, of degree MATH2237.

```
The morphism MATH2236 , induced by REF226 and REF227 is representable , finite , étale , of degree MATH2237 .
```

**s1122** · `proof#286` · assertion · 7 词元  

> It is a morphism over MATH2238.

```
It is a morphism over MATH2238 .
```

**s1123** · `proof#286` · assertion · 20 词元  

> To prove the lemma, it suffices to work over a faithfully flat (representable) cover of MATH2239.

```
To prove the lemma , it suffices to work over a faithfully flat ( representable ) cover of MATH2239 .
```

**s1124** · `proof#286` · assertion · 14 词元  

> We construct a cover MATH2240 over which MATH2241 and MATH2242 are canonically trivialized.

```
We construct a cover MATH2240 over which MATH2241 and MATH2242 are canonically trivialized .
```

**s1125** · `proof#286` · assertion · 14 词元  

> The construction is similar to that of MATH2243 and we omit the details.

```
The construction is similar to that of MATH2243 and we omit the details .
```

**s1126** · `proof#286` · assertion · 18 词元  

> After base change to MATH2244 we will see that MATH2245 is isomorphic to a finite étale cover.

```
After base change to MATH2244 we will see that MATH2245 is isomorphic to a finite étale cover .
```

**s1127** · `proof#286` · assertion · 38 词元 ⚠ binder_operator、hyphen_affix  

> Given an MATH2246-point MATH2247 of MATH2248, we want to show that a lifting to an MATH2249-point of MATH2250 is equivalent to the choice of an MATH2251-th root of a nonzero section of a certain line bundle.

```
Given an MATH2246-point MATH2247 of MATH2248 , we want to show that a lifting to an MATH2249-point of MATH2250 is equivalent to the choice of an MATH2251-th root of a nonzero section of a certain line bundle .
```

**s1128** · `proof#286` · assertion · 28 词元 ⚠ hyphen_affix  

> Given MATH2252, we first glue the rational curves MATH2253 from MATH2254 to the MATH2255-th marking of the curves MATH2256 from MATH2257, and glue the quasimaps.

```
Given MATH2252 , we first glue the rational curves MATH2253 from MATH2254 to the MATH2255-th marking of the curves MATH2256 from MATH2257 , and glue the quasimaps .
```

**s1129** · `proof#286` · definition · 10 词元  

> Let MATH2258 be the family of curves thus obtained.

```
Let MATH2258 be the family of curves thus obtained .
```

**s1130** · `proof#286` · assertion · 15 词元  

> Note that the tails MATH2259 are ordered and the new nodes are trivialized gerbes.

```
Note that the tails MATH2259 are ordered and the new nodes are trivialized gerbes .
```

**s1131** · `proof#286` · assertion · 35 词元 ⚠ hyphen_affix  

> To obtain an MATH2260-point of MATH2261, we need to define the entanglement (i.e. a morphism MATH2262 that lifts the classifying morphism MATH2263) and the calibration (i.e. MATH2264 and MATH2265).

```
To obtain an MATH2260-point of MATH2261 , we need to define the entanglement ( i.e. a morphism MATH2262 that lifts the classifying morphism MATH2263 ) and the calibration ( i.e. MATH2264 and MATH2265 ) .
```

**s1132** · `proof#286` · assertion · 11 词元  

> For the entanglement, we need to make a choice.

```
For the entanglement , we need to make a choice .
```

**s1133** · `proof#286` · definition · 13 词元  

> Let MATH2266 be the new node on MATH2267 that comes from gluing.

```
Let MATH2266 be the new node on MATH2267 that comes from gluing .
```

**s1134** · `proof#286` · assertion · 14 词元  

> Recall that MATH2268 is a fixed nonzero tangent vector at MATH2269 to MATH2270.

```
Recall that MATH2268 is a fixed nonzero tangent vector at MATH2269 to MATH2270 .
```

**s1135** · `proof#286` · assertion · 18 词元  

> It gives a canonical trivialization MATH2271 of MATH2272 via the (relative) tangent map of MATH2273.

```
It gives a canonical trivialization MATH2271 of MATH2272 via the ( relative ) tangent map of MATH2273 .
```

**s1136** · `proof#286` · definition · 14 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> We choose an MATH2274-th root of MATH2275 for MATH2276, and obtain MATH2277.

```
We choose an MATH2274-th root of MATH2275 for MATH2276 , and obtain MATH2277 .
```

**s1137** · `proof#286` · assertion · 16 词元 ⚠ relation_chain  

> Using MATH2278, we have MATH2279, since we have fixed such isomorphisms on MATH2280.

```
Using MATH2278 , we have MATH2279 , since we have fixed such isomorphisms on MATH2280 .
```

**s1138** · `proof#286` · assertion · 10 词元 ⚠ constraint_from_trigger  

> Thus we obtain nonvanishing sections of MATH2281 for MATH2282.

```
Thus we obtain nonvanishing sections of MATH2281 for MATH2282 .
```

**s1139** · `proof#286` · assertion · 21 词元  

> By Lemma REF228 and Lemma REF229, this is equivalent to a lifting of the classifying morphism MATH2283 to MATH2284.

```
By Lemma REF228 and Lemma REF229 , this is equivalent to a lifting of the classifying morphism MATH2283 to MATH2284 .
```

**s1140** · `proof#286` · assertion · 6 词元  

> Recall that we have MATH2285.

```
Recall that we have MATH2285 .
```

**s1141** · `proof#286` · assertion · 5 词元  

> Thus we obtain MATH2286.

```
Thus we obtain MATH2286 .
```

**s1142** · `proof#286` · assertion · 12 词元 ⚠ list_syntax  

> This defines the entanglement and MATH2287 are precisely the entangled tails.

```
This defines the entanglement and MATH2287 are precisely the entangled tails .
```

**s1143** · `proof#286` · assertion · 17 词元  

> For the calibration, we first set MATH2288 to be the trivial bundle and set MATH2289.

```
For the calibration , we first set MATH2288 to be the trivial bundle and set MATH2289 .
```

**s1144** · `proof#286` · definition · 9 词元  

> Let MATH2290 be the calibration bundle of MATH2291.

```
Let MATH2290 be the calibration bundle of MATH2291 .
```

**s1145** · `proof#286` · assertion · 38 词元  

> Using the relations MATH2292 on MATH2293, the isomorphisms MATH2294 on MATH2295, the trivializations of (the pullbacks of) MATH2296 coming from MATH2297, and the isomorphisms REF230, we obtain a trivialization of MATH2298.

```
Using the relations MATH2292 on MATH2293 , the isomorphisms MATH2294 on MATH2295 , the trivializations of ( the pullbacks of ) MATH2296 coming from MATH2297 , and the isomorphisms REF230 , we obtain a trivialization of MATH2298 .
```

**s1146** · `proof#286` · definition · 7 词元  

> Set MATH2299 to be that trivialization.

```
Set MATH2299 to be that trivialization .
```

**s1147** · `proof#286` · assertion · 10 词元  

> This defines the calibration, independent of any choice.

```
This defines the calibration , independent of any choice .
```

**s1148** · `proof#286` · assertion · 41 词元 ⚠ binder_operator、hyphen_affix  

> In summary, we have obtained a natural equivalence of categories between the groupoids of MATH2300-points of MATH2301 and the groupoids of MATH2302-points of MATH2303 together with a choice of an MATH2304-th root of each MATH2305, which is nonvanishing.

```
In summary , we have obtained a natural equivalence of categories between the groupoids of MATH2300-points of MATH2301 and the groupoids of MATH2302-points of MATH2303 together with a choice of an MATH2304-th root of each MATH2305 , which is nonvanishing .
```

**s1149** · `proof#286` · assertion · 5 词元  

> This proves the Lemma.

```
This proves the Lemma .
```

**s1150** · `prose#287` · definition · 34 词元  

> Let MATH2306 be the flat pullback of MATH2307, and let MATH2308 be the flat pullback of MATH2309, the virtual cycle defined by the fixed part of the absolute perfect obstruction theory.

```
Let MATH2306 be the flat pullback of MATH2307 , and let MATH2308 be the flat pullback of MATH2309 , the virtual cycle defined by the fixed part of the absolute perfect obstruction theory .
```

**s1151** · `prose#287` · definition · 27 词元 ⚠ hyphen_affix  

> Let MATH2310 be the orbifold MATH2311-class of the rational tail MATH2312 at the node and MATH2313 be the orbifold MATH2314-class at the MATH2315-th marking of MATH2316.

```
Let MATH2310 be the orbifold MATH2311-class of the rational tail MATH2312 at the node and MATH2313 be the orbifold MATH2314-class at the MATH2315-th marking of MATH2316 .
```

**s1152** · `prose#287` · definition · 14 词元 ⚠ hyphen_affix  

> Let MATH2317 and MATH2318 be the coarse MATH2319-classes (c.f. Section REF231).

```
Let MATH2317 and MATH2318 be the coarse MATH2319-classes ( c.f. Section REF231 ) .
```

**s1153** · `prose#287` · assertion · 22 词元  

> Recall from Section REF232 that the divisor MATH2320 is the closure of the locus where there are exactly MATH2321 entangled tails.

```
Recall from Section REF232 that the divisor MATH2320 is the closure of the locus where there are exactly MATH2321 entangled tails .
```

**s1154** · `prose#287` · assertion · 5 词元  

> Recall MATH2322 from REF233.

```
Recall MATH2322 from REF233 .
```

**s1155** · `lem:obstruction-theory-F-beta` · assertion · 15 词元 ⚠ binder_operator  

> Via the morphism MATH2323 in Lemma REF234, we have MATH2324, and MATH2325.

```
Via the morphism MATH2323 in Lemma REF234 , we have MATH2324 , and MATH2325 .
```

**s1156** · `rmk:entanglement-implies-equation-of-psi` · assertion · 20 词元 ⚠ list_syntax、relation_chain  

> Note that since MATH2326 are the entangled tails, we have MATH2327 on MATH2328 (c.f. Lemma REF235).

```
Note that since MATH2326 are the entangled tails , we have MATH2327 on MATH2328 ( c.f. Lemma REF235 ) .
```

**s1157** · `proof#290` · definition · 20 词元 ⚠ relation_chain  

> Let MATH2329 be the intersection of the open substack MATH2330 and the preimage of the locally closed substack MATH2331.

```
Let MATH2329 be the intersection of the open substack MATH2330 and the preimage of the locally closed substack MATH2331 .
```

**s1158** · `proof#290` · assertion · 23 词元  

> Using MATH2332, we form the pullback MATH2333, where MATH2334 is the gluing morphism in Lemma REF236, which is étale.

```
Using MATH2332 , we form the pullback MATH2333 , where MATH2334 is the gluing morphism in Lemma REF236 , which is étale .
```

**s1159** · `proof#290` · assertion · 11 词元  

> Note that MATH2335 factors through MATH2336, by Lemma REF237.

```
Note that MATH2335 factors through MATH2336 , by Lemma REF237 .
```

**s1160** · `proof#290` · definition · 13 词元  

> Let MATH2337 be the universal curve and MATH2338 be the universal map.

```
Let MATH2337 be the universal curve and MATH2338 be the universal map .
```

**s1161** · `proof#290` · definition · 11 词元  

> Let MATH2339 be the absolute perfect obstruction theory on MATH2340.

```
Let MATH2339 be the absolute perfect obstruction theory on MATH2340 .
```

**s1162** · `proof#290` · definition · 4 词元  

> We write MATH2341.

```
We write MATH2341 .
```

**s1163** · `proof#290` · assertion · 10 词元  

> Then we have the distinguished triangle on MATH2342 MATH2343.

```
Then we have the distinguished triangle on MATH2342 MATH2343 .
```

**s1164** · `proof#290` · assertion · 10 词元  

> We claim that we have a natural isomorphism MATH2344.

```
We claim that we have a natural isomorphism MATH2344 .
```

**s1165** · `proof#290` · assertion · 30 词元  

> Indeed, the normal bundle of MATH2345 in MATH2346 is isomorphic to the normal bundle of MATH2347 in MATH2348, which is in the moving part by Lemma REF238.

```
Indeed , the normal bundle of MATH2345 in MATH2346 is isomorphic to the normal bundle of MATH2347 in MATH2348 , which is in the moving part by Lemma REF238 .
```

**s1166** · `proof#290` · assertion · 3 词元 ⚠ relation_chain  

> Hence MATH2349.

```
Hence MATH2349 .
```

**s1167** · `proof#290` · assertion · 6 词元  

> Consider the composition of MATH2350.

```
Consider the composition of MATH2350 .
```

**s1168** · `proof#290` · assertion · 45 词元  

> We see that MATH2351 is isomorphic to MATH2352, where MATH2353 is the dual of the sheaf of infinitesimal automorphisms of all the tails MATH2354 that fixes the node on MATH2355 and acts trivially on the relative tangent space to MATH2356 at the node.

```
We see that MATH2351 is isomorphic to MATH2352 , where MATH2353 is the dual of the sheaf of infinitesimal automorphisms of all the tails MATH2354 that fixes the node on MATH2355 and acts trivially on the relative tangent space to MATH2356 at the node .
```

**s1169** · `proof#290` · assertion · 24 词元  

> Hence MATH2357 is dual to the direct sum of the relative tangent spaces along the unique base point on the MATH2358's.

```
Hence MATH2357 is dual to the direct sum of the relative tangent spaces along the unique base point on the MATH2358 ' s .
```

**s1170** · `proof#290` · assertion · 10 词元  

> In particular, it is in the moving part.

```
In particular , it is in the moving part .
```

**s1171** · `proof#290` · assertion · 12 词元  

> Thus the claim follows from the distinguished triangle of cotangent complexes.

```
Thus the claim follows from the distinguished triangle of cotangent complexes .
```

**s1172** · `proof#290` · assertion · 14 词元  

> Thus MATH2359 is defined by the relative perfect obstruction theory MATH2360 over MATH2361.

```
Thus MATH2359 is defined by the relative perfect obstruction theory MATH2360 over MATH2361 .
```

**s1173** · `proof#290` · assertion · 15 词元 ⚠ binder_operator  

> Moreover, MATH2362, by the above discussion, Lemma REF239 and Lemma REF240.

```
Moreover , MATH2362 , by the above discussion , Lemma REF239 and Lemma REF240 .
```

**s1174** · `proof#290` · definition · 26 词元 ⚠ binder_operator、hyphen_affix  

> Let MATH2363 be the universal curve obtained from gluing the unique marking of MATH2364 to the MATH2365-th marking of MATH2366 (c.f. Lemma REF241).

```
Let MATH2363 be the universal curve obtained from gluing the unique marking of MATH2364 to the MATH2365-th marking of MATH2366 ( c.f. Lemma REF241 ) .
```

**s1175** · `proof#290` · definition · 7 词元  

> Let MATH2367 be the universal map.

```
Let MATH2367 be the universal map .
```

**s1176** · `proof#290` · definition · 3 词元  

> Write MATH2368.

```
Write MATH2368 .
```

**s1177** · `proof#290` · assertion · 39 词元 ⚠ binder_operator  

> Using the discussion in Section REF242 and a standard splitting-node argument (c.f. Lemma REF243), the virtual cycle MATH2369 is defined by the relative perfect obstruction theory MATH2370 relative to MATH2371 (c.f. Section REF244).

```
Using the discussion in Section REF242 and a standard splitting-node argument ( c.f. Lemma REF243 ) , the virtual cycle MATH2369 is defined by the relative perfect obstruction theory MATH2370 relative to MATH2371 ( c.f. Section REF244 ) .
```

**s1178** · `proof#290` · assertion · 8 词元  

> We want to compare MATH2372 and MATH2373.

```
We want to compare MATH2372 and MATH2373 .
```

**s1179** · `proof#290` · assertion · 8 词元 ⚠ diagram  

> We already have the fibered diagram MATH2374.

```
We already have the fibered diagram MATH2374 .
```

**s1180** · `proof#290` · assertion · 30 词元  

> Since MATH2375 is defined via the universal property of MATH2376, it is equipped with an isomorphism of the universal curves MATH2377 that commutes with the maps to MATH2378.

```
Since MATH2375 is defined via the universal property of MATH2376 , it is equipped with an isomorphism of the universal curves MATH2377 that commutes with the maps to MATH2378 .
```

**s1181** · `proof#290` · assertion · 6 词元  

> Hence it induces an isomorphism MATH2379

```
Hence it induces an isomorphism MATH2379
```

**s1182** · `proof#290` · assertion · 6 词元  

> We now consider group actions.

```
We now consider group actions .
```

**s1183** · `proof#290` · definition · 41 词元  

> Let MATH2380 act on MATH2381: the first factor acts on MATH2382 by REF245 and acts trivially on MATH2383; the second factor acts trivially on MATH2384 and acts on MATH2385 by the standard scaling of the fibers of MATH2386.

```
Let MATH2380 act on MATH2381 : the first factor acts on MATH2382 by REF245 and acts trivially on MATH2383 ; the second factor acts trivially on MATH2384 and acts on MATH2385 by the standard scaling of the fibers of MATH2386 .
```

**s1184** · `proof#290` · definition · 49 词元 ⚠ hyphen_affix  

> Let MATH2387 act on MATH2388: the first factor acts on MATH2389 by the product of the MATH2390-actions REF246 on the graph spaces MATH2391 and acts trivially on MATH2392; the action of the second factor is defined in the same way as the second factor of MATH2393.

```
Let MATH2387 act on MATH2388 : the first factor acts on MATH2389 by the product of the MATH2390-actions REF246 on the graph spaces MATH2391 and acts trivially on MATH2392 ; the action of the second factor is defined in the same way as the second factor of MATH2393 .
```

**s1185** · `proof#290` · assertion · 16 词元 ⚠ binder_operator  

> These also define actions on MATH2394 and MATH2395, where the first factors act trivially.

```
These also define actions on MATH2394 and MATH2395 , where the first factors act trivially .
```

**s1186** · `proof#290` · assertion · 9 词元 ⚠ hyphen_affix  

> Thus MATH2396 is MATH2397-equivariant and MATH2398 is MATH2399-equivariant.

```
Thus MATH2396 is MATH2397-equivariant and MATH2398 is MATH2399-equivariant .
```

**s1187** · `proof#290` · assertion · 21 词元 ⚠ diagram、relation_chain  

> Applying Lemma REF247 to all the entangled tails, for any MATH2400, we have a natural commutative diagram MATH2401.

```
Applying Lemma REF247 to all the entangled tails , for any MATH2400 , we have a natural commutative diagram MATH2401 .
```

**s1188** · `proof#290` · assertion · 14 词元 ⚠ hyphen_affix、list_syntax  

> Now we view all MATH2402-actions also as MATH2403-actions via the group homomorphism MATH2404.

```
Now we view all MATH2402-actions also as MATH2403-actions via the group homomorphism MATH2404 .
```

**s1189** · `proof#290` · assertion · 5 词元 ⚠ hyphen_affix  

> Then MATH2405 is MATH2406-equivariant.

```
Then MATH2405 is MATH2406-equivariant .
```

**s1190** · `proof#290` · assertion · 5 词元  

> Hence so is MATH2407.

```
Hence so is MATH2407 .
```

**s1191** · `proof#290` · assertion · 8 词元  

> Note that MATH2408 acts trivially on MATH2409.

```
Note that MATH2408 acts trivially on MATH2409 .
```

**s1192** · `proof#290` · assertion · 16 词元 ⚠ hyphen_affix  

> We take the MATH2410-invariant part of REF248 and obtain an isomorphism MATH2411 of MATH2412-equivariant objects.

```
We take the MATH2410-invariant part of REF248 and obtain an isomorphism MATH2411 of MATH2412-equivariant objects .
```

**s1193** · `proof#290` · assertion · 6 词元  

> Note that MATH2413 and MATH2414.

```
Note that MATH2413 and MATH2414 .
```

**s1194** · `proof#290` · assertion · 27 词元 ⚠ hyphen_affix  

> Using the equivalence between the MATH2415-equivariant derived category of MATH2416 and the derived category of MATH2417, we obtain an isomorphism between the fixed parts MATH2418.

```
Using the equivalence between the MATH2415-equivariant derived category of MATH2416 and the derived category of MATH2417 , we obtain an isomorphism between the fixed parts MATH2418 .
```

**s1195** · `proof#290` · assertion · 17 词元  

> The construction is natural and the isomorphism commutes with the maps to the relative cotangent complexes.

```
The construction is natural and the isomorphism commutes with the maps to the relative cotangent complexes .
```

**s1196** · `proof#290` · assertion · 11 词元  

> This proves that they induce the same virtual fundamental class.

```
This proves that they induce the same virtual fundamental class .
```

**s1197** · `proof#290` · assertion · 13 词元  

> We now come to the moving part of MATH2419 and MATH2420 respectively.

```
We now come to the moving part of MATH2419 and MATH2420 respectively .
```

**s1198** · `proof#290` · assertion · 9 词元  

> We first work in the equivariant derived category.

```
We first work in the equivariant derived category .
```

**s1199** · `proof#290` · definition · 21 词元 ⚠ list_syntax  

> Let MATH2421 be the equivariant parameters of MATH2422, and let MATH2423 be the equivariant parameter of MATH2424 as before.

```
Let MATH2421 be the equivariant parameters of MATH2422 , and let MATH2423 be the equivariant parameter of MATH2424 as before .
```

**s1200** · `proof#290` · assertion · 4 词元  

> We obtain MATH2425.

```
We obtain MATH2425 .
```

**s1201** · `proof#290` · assertion · 7 词元  

> Using REF249, we have MATH2426.

```
Using REF249 , we have MATH2426 .
```

**s1202** · `proof#290` · assertion · 8 词元  

> We have suppressed some obvious pullback notation.

```
We have suppressed some obvious pullback notation .
```

**s1203** · `proof#290` · assertion · 23 词元 ⚠ hyphen_affix  

> Using the canonical isomorphism between the MATH2427-equivariant intersection theory of MATH2428 and the MATH2429-equivariant intersection theory of MATH2430, we obtain MATH2431.

```
Using the canonical isomorphism between the MATH2427-equivariant intersection theory of MATH2428 and the MATH2429-equivariant intersection theory of MATH2430 , we obtain MATH2431 .
```

**s1204** · `proof#290` · assertion · 12 词元  

> Combining this with REF250, we obtain the desired formula REF251.

```
Combining this with REF250 , we obtain the desired formula REF251 .
```

### 48. The wall-crossing formula > General discussion

17 句，235 词元。

**s1205** · `prose#292` · assertion · 15 词元  

> We will use the so-called master space technique to obtain the desired wall-crossing formulas.

```
We will use the so-called master space technique to obtain the desired wall-crossing formulas .
```

**s1206** · `prose#292` · assertion · 5 词元  

> First suppose that MATH2432.

```
First suppose that MATH2432 .
```

**s1207** · `prose#292` · assertion · 38 词元 ⚠ binder_operator  

> By the virtual localization formula REF252, we have MATH2433, where the sum is over all the fixed-point components MATH2434 and MATH2435 in the previous section, and MATH2436 is the inclusion of MATH2437 into MATH2438.

```
By the virtual localization formula REF252 , we have MATH2433 , where the sum is over all the fixed-point components MATH2434 and MATH2435 in the previous section , and MATH2436 is the inclusion of MATH2437 into MATH2438 .
```

**s1208** · `prose#293` · definition · 5 词元 ⚠ list_syntax  

> Define the morphism MATH2439 by

```
Define the morphism MATH2439 by
```

**s1209** · `prose#294/item` · assertion · 6 词元  

> composing the quasimaps with REF253,

```
composing the quasimaps with REF253 ,
```

**s1210** · `prose#295/item` · assertion · 9 词元  

> taking the coarse moduli of the domain curves,

```
taking the coarse moduli of the domain curves ,
```

**s1211** · `prose#296/item` · assertion · 10 词元 ⚠ hyphen_affix  

> taking the MATH2440-stabilization of the obtained quasimaps to MATH2441.

```
taking the MATH2440-stabilization of the obtained quasimaps to MATH2441 .
```

**s1212** · `prose#297` · assertion · 7 词元 ⚠ hyphen_affix  

> Consider the trivial MATH2442-action on MATH2443.

```
Consider the trivial MATH2442-action on MATH2443 .
```

**s1213** · `prose#297` · assertion · 5 词元 ⚠ hyphen_affix  

> Then MATH2444 is MATH2445-equivariant.

```
Then MATH2444 is MATH2445-equivariant .
```

**s1214** · `prose#297` · assertion · 10 词元 ⚠ binder_operator  

> We pushforward relation REF254 along MATH2446 and obtain MATH2447.

```
We pushforward relation REF254 along MATH2446 and obtain MATH2447 .
```

**s1215** · `prose#297` · assertion · 16 词元  

> Since the right hand side lies in MATH2448, so does the left hand side.

```
Since the right hand side lies in MATH2448 , so does the left hand side .
```

**s1216** · `prose#297` · assertion · 15 词元  

> In particular, the residue at MATH2449 of the left hand side is zero.

```
In particular , the residue at MATH2449 of the left hand side is zero .
```

**s1217** · `prose#297` · assertion · 11 词元  

> This is the master space technique that we will use.

```
This is the master space technique that we will use .
```

**s1218** · `prose#298` · assertion · 14 词元  

> To simplify the notation, we will suppress the pushforward notation whenever possible.

```
To simplify the notation , we will suppress the pushforward notation whenever possible .
```

**s1219** · `prose#298` · assertion · 21 词元 ⚠ binder_operator、relation_chain  

> When MATH2450 is a moduli space with a morphism MATH2451 that is obvious from the context, we write MATH2452.

```
When MATH2450 is a moduli space with a morphism MATH2451 that is obvious from the context , we write MATH2452 .
```

**s1220** · `prose#298` · assertion · 21 词元 ⚠ list_syntax  

> Note that we have MATH2453 that replaces the last MATH2454 markings by length-MATH2455 base points (c.f. REF255).

```
Note that we have MATH2453 that replaces the last MATH2454 markings by length-MATH 2455 base points ( c.f. REF255 ) .
```

**s1221** · `prose#299` · assertion · 27 词元 ⚠ relation_chain  

> The case MATH2456 is similar, the only difference being that we replace MATH2457 by MATH2458 and pushforward the relations along MATH2459 (c.f. REF256).

```
The case MATH2456 is similar , the only difference being that we replace MATH2457 by MATH2458 and pushforward the relations along MATH2459 ( c.f. REF256 ) .
```

### 49. The wall-crossing formula > The $g=0,n=1$ and $d=d_0$ case

7 句，84 词元。

**s1222** · `prose#300` · assertion · 13 词元  

> Recall the locally constant function MATH2460 from Section REF257 and set MATH2461.

```
Recall the locally constant function MATH2460 from Section REF257 and set MATH2461 .
```

**s1223** · `lem:genus-zero-special-case` · assertion · 2 词元 ⚠ binder_operator  

> MATH2462.

```
MATH2462 .
```

**s1224** · `proof#302` · definition · 10 词元 ⚠ hyphen_affix  

> Let MATH2463 be the equivalent orbifold MATH2464-class on MATH2465.

```
Let MATH2463 be the equivalent orbifold MATH2464-class on MATH2465 .
```

**s1225** · `proof#302` · assertion · 18 词元 ⚠ binder_operator、relation_chain  

> By Lemma REF258, Lemma REF259, REF260, and the localization formula, we have MATH2466.

```
By Lemma REF258 , Lemma REF259 , REF260 , and the localization formula , we have MATH2466 .
```

**s1226** · `proof#302` · assertion · 17 词元  

> Here MATH2467 is the (non-equivariant) first Chern class of the calibration bundle on MATH2468.

```
Here MATH2467 is the ( non-equivariant ) first Chern class of the calibration bundle on MATH2468 .
```

**s1227** · `proof#302` · assertion · 11 词元 ⚠ binder_operator  

> Taking the residues of both sides, we obtain MATH2469.

```
Taking the residues of both sides , we obtain MATH2469 .
```

**s1228** · `proof#302` · assertion · 13 词元  

> Applying the change of variable MATH2470, we obtain the desired formula.

```
Applying the change of variable MATH2470 , we obtain the desired formula .
```

### 50. The wall-crossing formula > The main case

42 句，803 词元。

**s1229** · `prose#303` · assertion · 7 词元  

> We now study the case MATH2471.

```
We now study the case MATH2471 .
```

**s1230** · `prose#303` · definition · 22 词元 ⚠ hyphen_affix  

> Let MATH2472 be the locally constant function indicating the order the automorphism group at the MATH2473-th marking as in Section REF261.

```
Let MATH2472 be the locally constant function indicating the order the automorphism group at the MATH2473-th marking as in Section REF261 .
```

**s1231** · `prose#303` · assertion · 21 词元 ⚠ binder_operator  

> By Lemma REF262, the contribution from MATH2474 to the residue of the left hand side of REF263 is MATH2475.

```
By Lemma REF262 , the contribution from MATH2474 to the residue of the left hand side of REF263 is MATH2475 .
```

**s1232** · `prose#303` · assertion · 10 词元  

> See the paragraph before Lemma REF264 for the notation.

```
See the paragraph before Lemma REF264 for the notation .
```

**s1233** · `prose#303` · assertion · 14 词元 ⚠ binder_operator  

> Note that the factor MATH2476 comes from the degree of MATH2477 in REF265.

```
Note that the factor MATH2476 comes from the degree of MATH2477 in REF265 .
```

**s1234** · `prose#304` · assertion · 14 词元 ⚠ binder_operator  

> Recall that we have morphisms (see REF266 and Lemma REF267) MATH2478.

```
Recall that we have morphisms ( see REF266 and Lemma REF267 ) MATH2478 .
```

**s1235** · `prose#304` · assertion · 13 词元  

> We want to apply the projection formula to pushforward REF268 to MATH2479.

```
We want to apply the projection formula to pushforward REF268 to MATH2479 .
```

**s1236** · `prose#304` · assertion · 30 词元 ⚠ relation_chain  

> Apply the change of variable, which does not change the residue (c.f. Remark REF269) MATH2480, and use the relation MATH2481 (c.f. Section REF270).

```
Apply the change of variable , which does not change the residue ( c.f. Remark REF269 ) MATH2480 , and use the relation MATH2481 ( c.f. Section REF270 ) .
```

**s1237** · `prose#304` · assertion · 5 词元 ⚠ binder_operator  

> Thus REF271 becomes MATH2482.

```
Thus REF271 becomes MATH2482 .
```

**s1238** · `prose#304` · assertion · 40 词元  

> By (2) of Lemma REF272, the pullback (as a divisor class) of MATH2483 to MATH2484 is equal to the pullback of MATH2485, where the MATH2486's are the boundary divisors of MATH2487.

```
By ( 2 ) of Lemma REF272 , the pullback ( as a divisor class ) of MATH2483 to MATH2484 is equal to the pullback of MATH2485 , where the MATH2486 ' s are the boundary divisors of MATH2487 .
```

**s1239** · `prose#305` · assertion · 6 词元  

> Now apply the projection formula.

```
Now apply the projection formula .
```

**s1240** · `prose#305` · assertion · 7 词元  

> Note that MATH2488 has degree MATH2489.

```
Note that MATH2488 has degree MATH2489 .
```

**s1241** · `prose#305` · assertion · 34 词元 ⚠ binder_operator  

> Using Lemma REF273, Lemma REF274, and REF275, we see that REF276 becomes MATH2490, where we have extended the definition of MATH2491 by linearity in powers of MATH2492 and MATH2493.

```
Using Lemma REF273 , Lemma REF274 , and REF275 , we see that REF276 becomes MATH2490 , where we have extended the definition of MATH2491 by linearity in powers of MATH2492 and MATH2493 .
```

**s1242** · `prose#305` · assertion · 14 词元  

> We have also suppressed the subscripts of MATH2494 and MATH2495 inside the MATH2496.

```
We have also suppressed the subscripts of MATH2494 and MATH2495 inside the MATH2496 .
```

**s1243** · `prose#305` · assertion · 9 词元  

> This convention will be adopted from now on.

```
This convention will be adopted from now on .
```

**s1244** · `prose#306` · assertion · 4 词元 ⚠ binder_operator  

> We expand MATH2497.

```
We expand MATH2497 .
```

**s1245** · `prose#306` · assertion · 7 词元 ⚠ binder_operator  

> Recall that for MATH2498, MATH2499.

```
Recall that for MATH2498 , MATH2499 .
```

**s1246** · `lem:intergral-D-r-1-term` · assertion · 39 词元 ⚠ big_delimiter、binder_operator、constraint_from_trigger、hyphen_affix  

> For MATH2500, MATH2501, we have MATH2502, where MATH2503 runs through all MATH2504-tuples of effective curves classes such that MATH2505, MATH2506 for MATH2507; MATH2508 runs through all MATH2509-tuples of non-negative integers such that MATH2510.

```
For MATH2500 , MATH2501 , we have MATH2502 , where MATH2503 runs through all MATH2504-tuples of effective curves classes such that MATH2505 , MATH2506 for MATH2507 ; MATH2508 runs through all MATH2509-tuples of non-negative integers such that MATH2510 .
```

**s1247** · `proof#308` · assertion · 34 词元 ⚠ binder_operator  

> By Lemma REF277, we have MATH2511, where MATH2512 is the inflated projective bundle as in Lemma REF278 (c.f. Definition REF279, Lemma REF280), and MATH2513 is as above.

```
By Lemma REF277 , we have MATH2511 , where MATH2512 is the inflated projective bundle as in Lemma REF278 ( c.f. Definition REF279 , Lemma REF280 ) , and MATH2513 is as above .
```

**s1248** · `proof#308` · assertion · 62 词元 ⚠ binder_operator、hyphen_affix、list_syntax  

> By Lemma REF281, the restriction of MATH2514 to MATH2515 is equal to MATH2516, where MATH2517 are the tautological divisors of the inflated projective bundle (c.f. Section REF282), and MATH2518 is the tensor product of two orbifold relative tangent bundles, one at the MATH2519-th marking of MATH2520 and the other at the unique marking of MATH2521.

```
By Lemma REF281 , the restriction of MATH2514 to MATH2515 is equal to MATH2516 , where MATH2517 are the tautological divisors of the inflated projective bundle ( c.f. Section REF282 ) , and MATH2518 is the tensor product of two orbifold relative tangent bundles , one at the MATH2519-th marking of MATH2520 and the other at the unique marking of MATH2521 .
```

**s1249** · `proof#308` · assertion · 41 词元 ⚠ binder_operator、hyphen_affix  

> Then by Lemma REF283 and the projection formula, the integral REF284 is equal to MATH2522, where MATH2523, MATH2524 is the orbifold MATH2525-class of MATH2526 at the MATH2527-th marking, and MATH2528 is the orbifold MATH2529-class of MATH2530.

```
Then by Lemma REF283 and the projection formula , the integral REF284 is equal to MATH2522 , where MATH2523 , MATH2524 is the orbifold MATH2525-class of MATH2526 at the MATH2527-th marking , and MATH2528 is the orbifold MATH2529-class of MATH2530 .
```

**s1250** · `proof#308` · assertion · 17 词元 ⚠ binder_operator  

> We integrate the powers of MATH2531 against MATH2532 using Lemma REF285, and REF286 becomes MATH2533.

```
We integrate the powers of MATH2531 against MATH2532 using Lemma REF285 , and REF286 becomes MATH2533 .
```

**s1251** · `proof#308` · assertion · 6 词元 ⚠ binder_operator  

> This is equal to MATH2534.

```
This is equal to MATH2534 .
```

**s1252** · `proof#308` · assertion · 14 词元  

> Apply the change of variable MATH2535, which does not change the residue.

```
Apply the change of variable MATH2535 , which does not change the residue .
```

**s1253** · `proof#308` · assertion · 8 词元  

> Observe that MATH2536 and recall Lemma REF287.

```
Observe that MATH2536 and recall Lemma REF287 .
```

**s1254** · `proof#308` · assertion · 7 词元  

> Then we obtain the desired formula.

```
Then we obtain the desired formula .
```

**s1255** · `prose#309` · assertion · 14 词元  

> Using this Lemma and the expansion REF288, we rewrite REF289 as follows.

```
Using this Lemma and the expansion REF288 , we rewrite REF289 as follows .
```

**s1256** · `lem:contr-F-beta-form2` · assertion · 41 词元 ⚠ binder_operator、hyphen_affix  

> The contribution to the left hand side of REF290 from MATH2537 is MATH2538, where MATH2539 runs through all decompositions of MATH2540 as in Lemma REF291, and MATH2541 runs through all MATH2542-tuples of integers such that MATH2543 and MATH2544.

```
The contribution to the left hand side of REF290 from MATH2537 is MATH2538 , where MATH2539 runs through all decompositions of MATH2540 as in Lemma REF291 , and MATH2541 runs through all MATH2542-tuples of integers such that MATH2543 and MATH2544 .
```

**s1257** · `proof#311` · assertion · 13 词元  

> This is a straightforward computation and we leave it to the reader.

```
This is a straightforward computation and we leave it to the reader .
```

**s1258** · `prose#312` · assertion · 10 词元  

> We are finally ready to prove the main theorem.

```
We are finally ready to prove the main theorem .
```

**s1259** · `prose#312` · assertion · 29 词元  

> Recall that for any MATH2545, MATH2546 is the coefficient of MATH2547 in MATH2548, where MATH2549 means the truncation obtained by taking only nonnegative powers of MATH2550.

```
Recall that for any MATH2545 , MATH2546 is the coefficient of MATH2547 in MATH2548 , where MATH2549 means the truncation obtained by taking only nonnegative powers of MATH2550 .
```

**s1260** · `prose#312` · assertion · 7 词元  

> Note that for MATH2551, MATH2552.

```
Note that for MATH2551 , MATH2552 .
```

**s1261** · `thm:main-case` · assertion · 22 词元 ⚠ binder_operator、hyphen_affix  

> MATH2553 where MATH2554 runs through all the MATH2555-tuples of effective curve classes MATH2556 such that MATH2557 and MATH2558 for all MATH2559.

```
MATH2553 where MATH2554 runs through all the MATH2555-tuples of effective curve classes MATH2556 such that MATH2557 and MATH2558 for all MATH2559 .
```

**s1262** · `proof#314` · assertion · 21 词元  

> By the localization formula, the sum of residues at MATH2560 of the left hand side of REF292 is zero.

```
By the localization formula , the sum of residues at MATH2560 of the left hand side of REF292 is zero .
```

**s1263** · `proof#314` · assertion · 33 词元 ⚠ list_syntax  

> Apply Corollary REF293 and replace MATH2561 by MATH2562, i.e. the markings MATH2563 in Corollary REF294 are re-labeled as MATH2564, and the markings MATH2565 in Corollary REF295 are re-labeled as MATH2566.

```
Apply Corollary REF293 and replace MATH2561 by MATH2562 , i.e. the markings MATH2563 in Corollary REF294 are re-labeled as MATH2564 , and the markings MATH2565 in Corollary REF295 are re-labeled as MATH2566 .
```

**s1264** · `proof#314` · assertion · 5 词元  

> Also revoke Lemma REF296.

```
Also revoke Lemma REF296 .
```

**s1265** · `proof#314` · assertion · 24 词元 ⚠ binder_operator、hyphen_affix  

> Thus we obtain MATH2567, where MATH2568 is as above and MATH2569 runs through all MATH2570-tuples of integers such that MATH2571 and MATH2572.

```
Thus we obtain MATH2567 , where MATH2568 is as above and MATH2569 runs through all MATH2570-tuples of integers such that MATH2571 and MATH2572 .
```

**s1266** · `proof#314` · assertion · 37 词元 ⚠ binder_operator、constraint_from_trigger、hyphen_affix  

> Using the symmetry of the last MATH2573 markings, we rewrite it as MATH2574, where MATH2575 is as before and MATH2576 runs through all MATH2577-tuples of integers such that MATH2578 and MATH2579 for each MATH2580.

```
Using the symmetry of the last MATH2573 markings , we rewrite it as MATH2574 , where MATH2575 is as before and MATH2576 runs through all MATH2577-tuples of integers such that MATH2578 and MATH2579 for each MATH2580 .
```

**s1267** · `proof#314` · assertion · 27 词元 ⚠ constraint_from_trigger、piecewise  

> For each fixed MATH2581, it is easy to see that MATH2582, where the sum runs through all MATH2583 such that MATH2584 for each MATH2585.

```
For each fixed MATH2581 , it is easy to see that MATH2582 , where the sum runs through all MATH2583 such that MATH2584 for each MATH2585 .
```

**s1268** · `proof#314` · assertion · 14 词元  

> Finally observe that MATH2586 for all MATH2587 implies that MATH2588 for all MATH2589.

```
Finally observe that MATH2586 for all MATH2587 implies that MATH2588 for all MATH2589 .
```

**s1269** · `proof#314` · assertion · 7 词元  

> Hence we obtain the desired formula.

```
Hence we obtain the desired formula .
```

**s1270** · `proof#314` · assertion · 14 词元  

> Note the change of variable MATH2590 does not affect the degree-MATH2591 term.

```
Note the change of variable MATH2590 does not affect the degree-MATH 2591 term .
```

### 51. The wall-crossing formula > The genus-$0$ case

7 句，99 词元。

**s1271** · `proof#316` · assertion · 17 词元  

> By Corollary REF297, we see that Theorem REF298 holds true modulo the constant-in-MATH2592 terms.

```
By Corollary REF297 , we see that Theorem REF298 holds true modulo the constant-in-MATH 2592 terms .
```

**s1272** · `proof#316` · definition · 8 词元 ⚠ binder_operator、relation_chain  

> Let MATH2593 as before and let MATH2594.

```
Let MATH2593 as before and let MATH2594 .
```

**s1273** · `proof#316` · assertion · 7 词元  

> It suffices to prove that MATH2595.

```
It suffices to prove that MATH2595 .
```

**s1274** · `proof#316` · assertion · 28 词元 ⚠ binder_operator  

> By definition, its right hand side equals to MATH2596, where MATH2597 is basis for MATH2598 and MATH2599 is its dual basis under the pairing REF299.

```
By definition , its right hand side equals to MATH2596 , where MATH2597 is basis for MATH2598 and MATH2599 is its dual basis under the pairing REF299 .
```

**s1275** · `proof#316` · assertion · 10 词元 ⚠ binder_operator  

> By Theorem REF300, this is equal to MATH2600.

```
By Theorem REF300 , this is equal to MATH2600 .
```

**s1276** · `proof#316` · assertion · 19 词元 ⚠ binder_operator  

> Comparing this to the left hand side of REF301, we see that it suffices to prove MATH2601.

```
Comparing this to the left hand side of REF301 , we see that it suffices to prove MATH2601 .
```

**s1277** · `proof#316` · assertion · 10 词元  

> This follows immediately from the definitions and Theorem REF302.

```
This follows immediately from the definitions and Theorem REF302 .
```

### 52. Intersection theory on inflated projective bundles

37 句，539 词元。

**s1278** · `prose#317` · assertion · 11 词元  

> Recall from Section REF303 the definition of inflated projective bundles.

```
Recall from Section REF303 the definition of inflated projective bundles .
```

**s1279** · `lem_inflated_projective_bundle` · definition · 15 词元 ⚠ list_syntax  

> Let MATH2602 be any Deligne-Mumford stack, and MATH2603 be line bundles on MATH2604.

```
Let MATH2602 be any Deligne-Mumford stack , and MATH2603 be line bundles on MATH2604 .
```

**s1280** · `lem_inflated_projective_bundle` · definition · 11 词元 ⚠ list_syntax  

> Let MATH2605 be the inflated projective bundle associated to MATH2606.

```
Let MATH2605 be the inflated projective bundle associated to MATH2606 .
```

**s1281** · `lem_inflated_projective_bundle` · assertion · 11 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH2607, let MATH2608 be the MATH2609-th tautological divisor.

```
For MATH2607 , let MATH2608 be the MATH2609-th tautological divisor .
```

**s1282** · `lem_inflated_projective_bundle` · assertion · 13 词元 ⚠ binder_operator、constraint_from_trigger  

> Then for any MATH2610 and any integer MATH2611, we have MATH2612.

```
Then for any MATH2610 and any integer MATH2611 , we have MATH2612 .
```

**s1283** · `proof#319/item1` · assertion · 14 词元 ⚠ constraint_from_trigger  

> the restriction of MATH2613 to MATH2614 is isomorphic to MATH2615, for MATH2616;

```
the restriction of MATH2613 to MATH2614 is isomorphic to MATH2615 , for MATH2616 ;
```

**s1284** · `proof#319/item2` · assertion · 15 词元 ⚠ hyphen_affix  

> the MATH2617-theory class of the normal bundle of MATH2618 in MATH2619 equals to MATH2620.

```
the MATH2617-theory class of the normal bundle of MATH2618 in MATH2619 equals to MATH2620 .
```

**s1285** · `proof#319/item3` · assertion · 10 词元  

> Each MATH2621 is isomorphic to MATH2622 via the projection.

```
Each MATH2621 is isomorphic to MATH2622 via the projection .
```

**s1286** · `proof#319/item3` · definition · 20 词元 ⚠ list_syntax  

> Let MATH2623 be the non-equivariant first Chern class of MATH2624, let MATH2625 be the equivalent parameters of MATH2626.

```
Let MATH2623 be the non-equivariant first Chern class of MATH2624 , let MATH2625 be the equivalent parameters of MATH2626 .
```

**s1287** · `proof#319/item3` · assertion · 10 词元 ⚠ big_delimiter、binder_operator  

> By the localization formula REF304, we have MATH2627.

```
By the localization formula REF304 , we have MATH2627 .
```

**s1288** · `proof#319/item3` · assertion · 12 词元  

> The desired formula then follows from the following elementary Lemma REF305.

```
The desired formula then follows from the following elementary Lemma REF305 .
```

**s1289** · `proof#319/item3` · assertion · 11 词元  

> We now reduced the general case to the special case.

```
We now reduced the general case to the special case .
```

**s1290** · `proof#319/item3` · assertion · 8 词元  

> We first slightly generalize the desired formula.

```
We first slightly generalize the desired formula .
```

**s1291** · `proof#319/item3` · assertion · 23 词元 ⚠ constraint_from_trigger  

> For any MATH2628 and any MATH2629, replacing MATH2630 by MATH2631 and MATH2632 by MATH2633, both sides produce classes in MATH2634.

```
For any MATH2628 and any MATH2629 , replacing MATH2630 by MATH2631 and MATH2632 by MATH2633 , both sides produce classes in MATH2634 .
```

**s1292** · `proof#319/item3` · assertion · 29 词元  

> It is easy to see that both sides of the desired formula, as operations on MATH2635, are operational Chow classes in MATH2636 (c.f. REF306).

```
It is easy to see that both sides of the desired formula , as operations on MATH2635 , are operational Chow classes in MATH2636 ( c.f. REF306 ) .
```

**s1293** · `proof#319/item3` · assertion · 16 词元  

> Fix MATH2637, let MATH2638 be the total space of MATH2639 minus its zero section.

```
Fix MATH2637 , let MATH2638 be the total space of MATH2639 minus its zero section .
```

**s1294** · `proof#319/item3` · assertion · 3 词元  

> Consider MATH2640.

```
Consider MATH2640 .
```

**s1295** · `proof#319/item3` · assertion · 9 词元  

> Then the flat pullback MATH2641 is an isomorphism.

```
Then the flat pullback MATH2641 is an isomorphism .
```

**s1296** · `proof#319/item3` · assertion · 16 词元  

> Hence it suffices to verify the desired formula on MATH2642 for the line bundles MATH2643.

```
Hence it suffices to verify the desired formula on MATH2642 for the line bundles MATH2643 .
```

**s1297** · `proof#319/item3` · assertion · 17 词元  

> The MATH2644 tautological sections of MATH2645 give rise to a map MATH2646, such that MATH2647.

```
The MATH2644 tautological sections of MATH2645 give rise to a map MATH2646 , such that MATH2647 .
```

**s1298** · `proof#319/item3` · assertion · 18 词元  

> Hence it suffices to verify the desired formula as an identify of operational Chow classes on MATH2648.

```
Hence it suffices to verify the desired formula as an identify of operational Chow classes on MATH2648 .
```

**s1299** · `proof#319/item3` · assertion · 34 词元  

> By the Poincaré duality between Chow groups and operational Chow groups for smooth varieties, it suffice to take MATH2649 to be the fundamental class of MATH2650 and varify the identity in MATH2651.

```
By the Poincaré duality between Chow groups and operational Chow groups for smooth varieties , it suffice to take MATH2649 to be the fundamental class of MATH2650 and varify the identity in MATH2651 .
```

**s1300** · `proof#319/item3` · assertion · 11 词元  

> This reduces the general case to the special case MATH2652.

```
This reduces the general case to the special case MATH2652 .
```

**s1301** · `lem:comb` · definition · 10 词元 ⚠ list_syntax  

> Let MATH2653 be the group of permutations of MATH2654.

```
Let MATH2653 be the group of permutations of MATH2654 .
```

**s1302** · `lem:comb` · assertion · 11 词元 ⚠ binder_operator、constraint_from_trigger、list_syntax  

> For MATH2655, we have an equation in MATH2656 MATH2657.

```
For MATH2655 , we have an equation in MATH2656 MATH2657 .
```

**s1303** · `proof#321` · assertion · 11 词元 ⚠ relation_chain  

> We only need to prove the identity for generic MATH2658.

```
We only need to prove the identity for generic MATH2658 .
```

**s1304** · `proof#321` · assumption · 10 词元  

> We assume that the MATH2659's are distinct.

```
We assume that the MATH2659 ' s are distinct .
```

**s1305** · `proof#321` · assertion · 12 词元  

> Fixing MATH2660, we define a rational function in MATH2661 MATH2662.

```
Fixing MATH2660 , we define a rational function in MATH2661 MATH2662 .
```

**s1306** · `proof#321` · assertion · 14 词元  

> Then the right hand side of (REF307) is equal to MATH2663.

```
Then the right hand side of ( REF307 ) is equal to MATH2663 .
```

**s1307** · `proof#321` · assertion · 23 词元  

> The function MATH2664 has no residue at MATH2665, hence the sum of residues at all finite poles is equal to zero.

```
The function MATH2664 has no residue at MATH2665 , hence the sum of residues at all finite poles is equal to zero .
```

**s1308** · `proof#321` · assertion · 4 词元  

> We compute MATH2666.

```
We compute MATH2666 .
```

**s1309** · `proof#321` · assertion · 10 词元 ⚠ binder_operator、constraint_from_trigger  

> It remains to show that for each MATH2667, MATH2668

```
It remains to show that for each MATH2667 , MATH2668
```

**s1310** · `proof#321` · assertion · 25 词元  

> To prove (REF308), we view both sides as functions in the single variable MATH2669 and view other variables as distinct constants.

```
To prove ( REF308 ) , we view both sides as functions in the single variable MATH2669 and view other variables as distinct constants .
```

**s1311** · `proof#321` · assertion · 18 词元  

> We verify that all poles are simple poles of equal residues on both sides (REF309).

```
We verify that all poles are simple poles of equal residues on both sides ( REF309 ) .
```

**s1312** · `proof#321` · assertion · 29 词元 ⚠ binder_operator、constraint_from_trigger  

> Indeed, for MATH2670 the residue at MATH2671 of the left hand side is MATH2672; while on the right hand side the residue at MATH2673 is MATH2674.

```
Indeed , for MATH2670 the residue at MATH2671 of the left hand side is MATH2672 ; while on the right hand side the residue at MATH2673 is MATH2674 .
```

**s1313** · `proof#321` · assertion · 8 词元  

> They are equal by induction on MATH2675.

```
They are equal by induction on MATH2675 .
```

**s1314** · `proof#321` · assertion · 17 词元  

> Now (REF310) follows from the fact that both sides converge to MATH2676 as MATH2677.

```
Now ( REF310 ) follows from the fact that both sides converge to MATH2676 as MATH2677 .
```
