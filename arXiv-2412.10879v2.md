# 分词检查表 — `arXiv-2412.10879v2`

由 `review_tokens.py` 从 `out/arXiv-2412.10879v2/sentences.jsonl` 生成，请勿手改；改分词器后重新生成。

## 概览

| 项 | 值 |
|:--|:--|
| 句子 | 843 |
| 词元 | 14694 |
| 类型（distinct） | 3357 |
| 平均每句词元 | 17.4 |
| 最长句 | s463，63 词元 |
| 往返检查（词元拼回 = 去空白原句） | 843/843 通过 |
| `sentences.tok.txt` 与 jsonl 逐行一致 | 是 |
| 句末标点 | . 716 句、: 64 句、, 28 句、and 6 句、) 4 句、have 4 句、? 2 句、or 2 句、MATH325 1 句、MATH459 1 句、MATH494 1 句、MATH502 1 句、MATH575 1 句、MATH621 1 句、; 1 句、MATH767 1 句、MATH821 1 句、MATH997 1 句、MATH1052 1 句、MATH1062 1 句、MATH1136 1 句、MATH1173 1 句、MATH1226 1 句、that 1 句、MATH1456 1 句 |
| 公式角色复核 | 38 条中已判 38，改变 20 |

### 词元分类

| 类别 | 个数 | 说明 |
|:--|--:|:--|
| `word` | 10273 | 普通词 |
| `punct` | 2057 | 单独标点 |
| `number` | 193 | 数字 |
| `placeholder` | 1758 | 公式占位符 |
| `affix` | 307 | 占位符+后缀 |
| `possessive` | 26 | 所有格 `'s` |
| `hyphenated` | 60 | 连字符复合词 |
| `abbreviation` | 4 | 缩写 |
| `glued` | 16 | 未归类粘连 |

单独标点分布：`,` 874、`.` 716、`(` 166、`)` 165、`:` 75、`-` 35、`'` 12、`;` 5、`"` 4、`?` 2、`/` 2、`–` 1

## 复核清单

把结论写在最后一列；发现问题就在「结论」里写该词元或句号。

| # | 检查项 | 期望 | 实际 | 结论 |
|--:|:--|:--|:--|:--|
| 1 | 每句都有结尾标点 | 843 句 | . 716；: 64；, 28；and 6；) 4；have 4；? 2；or 2；MATH325 1；MATH459 1；MATH494 1；MATH502 1；MATH575 1；MATH621 1；; 1；MATH767 1；MATH821 1；MATH997 1；MATH1052 1；MATH1062 1；MATH1136 1；MATH1173 1；MATH1226 1；that 1；MATH1456 1 |  |
| 2 | 占位符+后缀不被拆开 | 307 个整词 | 307 |  |
| 3 | 所有格分成 `词` + `'s` | 26 处 | 26 |  |
| 4 | 连字符复合词整体保留 | — | 60 |  |
| 5 | 没有标点粘在字母上 | 0 | 16 |  |
| 6 | 句中小数点只出现在公式里 | — | 0 句中句中出现 `.` |

> 第 1 项有例外：`s18`、`s176`、`s181`、`s182`、`s183`、`s193`、`s194`、`s195`、`s196`、`s199`、`s207`、`s208`、`s209`、`s212`、`s213`、`s217`、`s244`、`s263`、`s268`、`s300`、`s321`、`s326`、`s330`、`s382`、`s402`、`s467`、`s492`、`s495`、`s498`、`s499`、`s500`、`s504`、`s519`、`s520`、`s521`、`s522`、`s523`、`s526`、`s527`、`s528`、`s529`、`s530`、`s554`、`s559`、`s563`、`s564`、`s565`、`s568`、`s578`、`s593`、`s605`、`s649`、`s689`、`s690`、`s708`、`s711`、`s716`、`s731`、`s780`、`s786`、`s804` 结尾不是句读符。

两句以 `:` 结尾的是引出下文的句子，属正常（`s29`、`s36`、`s37`、`s50`、`s125`、`s180`、`s299`、`s301`、`s305`、`s309`、`s311`、`s320`、`s335`、`s337`、`s349`、`s359`、`s370`、`s398`、`s421`、`s425`、`s438`、`s441`、`s448`、`s453`、`s460`、`s461`、`s472`、`s475`、`s484`、`s486`、`s488`、`s494`、`s531`、`s535`、`s536`、`s538`、`s543`、`s545`、`s548`、`s596`、`s604`、`s621`、`s623`、`s627`、`s646`、`s659`、`s697`、`s701`、`s706`、`s715`、`s729`、`s753`、`s756`、`s762`、`s778`、`s789`、`s791`、`s793`、`s795`、`s798`、`s802`、`s812`、`s828`、`s841`）。

### 建议先看这几句

都是分词器做了判断的地方，看一遍就能确认规则对不对。

| 句子 | 看什么 |
|:--|:--|
| `s19` | `MATH11-page` |
| `s23` | `MATH16-page` |
| `s27` | `MATH19-page` |
| `s28` | `MATH22-Adams` |
| `s17` | `'s` |
| `s20` | `'s` |
| `s39` | `'s` |
| `s3` | `Mahowald-Tangora` |
| `s6` | `PL-manifold` |
| `s30` | 分段公式所在句 |
| `s156` | 行间公式后是否断句未定 |
| `s176` | 分段公式所在句 |
| `s259` | 行间公式后的标点被丢弃（以后文大小写为准） |
| `s294` | 分段公式所在句 |
| `s295` | 分段公式所在句 |
| `s312` | 分段公式所在句 |
| `s330` | 行间公式后是否断句未定 |
| `s431` | 行间公式后的标点被丢弃（以后文大小写为准） |
| `s463` | 行间公式后是否断句未定 |
| `s578` | 行间公式后的标点被丢弃（以后文大小写为准） |

## 需要注意的句子形态

- `Let MATH10 .` 这类：行间公式紧跟在 `Let` 后面，被并回同一句。原句本来就是这样断的，属预期。
- `Consequently , MATH166 .`：同上，公式自身就是那句话的宾语。
- `Norine 's`：所有格按 CCGbank 的习惯拆成两个词元。

### 带后缀的占位符

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `MATH11-page` | s19 |  |
| `MATH16-page` | s23 |  |
| `MATH19-page` | s27 |  |
| `MATH22-Adams` | s28 |  |
| `MATH25-line` | s29 |  |
| `MATH38-page` | s39 |  |
| `MATH43-differential` | s41 |  |
| `MATH45-differential` | s41 |  |
| `MATH48-differential` | s42 |  |
| `MATH71-page` | s60 |  |
| `MATH72-page` | s61 |  |
| `MATH73-method` | s67 |  |
| `MATH79-synthetic` | s75 |  |
| `MATH80-synthetic` | s76 |  |
| `MATH81-motivic` | s76 |  |
| `MATH82-synthetic` | s77 |  |
| `MATH84-pages` | s81 |  |
| `MATH86-for` | s83 |  |
| `MATH87-differentials` | s84 |  |
| `MATH88-synthetic` | s87 |  |
| `MATH89-page` | s87 |  |
| `MATH90-page` | s88 |  |
| `MATH91-synthetic` | s89 |  |
| `MATH92-synthetic` | s95 |  |
| `MATH98-page` | s96 |  |
| `MATH99-page` | s97 |  |
| `MATH104-extension` | s100 |  |
| `MATH105-pages` | s101 |  |
| `MATH106-extension` | s101 |  |
| `MATH109-page` | s103 |  |
| `MATH110-pages` | s103 |  |
| `MATH114-synthetic` | s105 |  |
| `MATH115-synthetic` | s106 |  |
| `MATH116-page` | s107 |  |
| `MATH117-synthetic` | s107 |  |
| `MATH120-Adams` | s120 |  |
| `MATH124-extension` | s122 |  |
| `MATH125-pages` | s122 |  |
| `MATH126-based` | s122 |  |
| `MATH128-extension` | s124 |  |
| `MATH129-ESS` | s124 |  |
| `MATH131-page` | s125 |  |
| `MATH132-pages` | s125 |  |
| `MATH136-differential` | s126 |  |
| `MATH138-pages` | s126 |  |
| `MATH142-extension` | s128 |  |
| `MATH149-homology` | s130 |  |
| `MATH153-extension` | s131 |  |
| `MATH156-extension` | s132 |  |
| `MATH173-extension` | s139 |  |
| `MATH177-ESS` | s139 |  |
| `MATH178-extension` | s140 |  |
| `MATH181-page` | s140 |  |
| `MATH182-ESS` | s140 |  |
| `MATH190-extension` | s144 |  |
| `MATH194-ESS` | s144 |  |
| `MATH197-extension` | s145 |  |
| `MATH201-page` | s145 |  |
| `MATH202-ESS` | s145 |  |
| `MATH210-extension` | s147 |  |
| `MATH219-ESS` | s148 |  |
| `MATH225-extension` | s150 |  |
| `MATH241-homology` | s155 |  |
| `MATH255-extension` | s158 |  |
| `MATH261-extension` | s158 |  |
| `MATH265-extension` | s159 |  |
| `MATH270-extension` | s159 |  |
| `MATH274-extension` | s160 |  |
| `MATH277-extension` | s161 |  |
| `MATH281-extension` | s162 |  |
| `MATH287-extension` | s165 |  |
| `MATH292-extension` | s166 |  |
| `MATH297-differentials` | s167 |  |
| `MATH298-ESS` | s167 |  |
| `MATH313-extension` | s172 |  |
| `MATH317-extension` | s174 |  |
| `MATH327-ESS` | s180 |  |
| `MATH328-extensions` | s180 |  |
| `MATH337-extension` | s185 |  |
| `MATH339-page` | s186 |  |
| `MATH340-ESS` | s186 |  |
| `MATH341-differential` | s186 |  |
| `MATH343-extension` | s187 |  |
| `MATH346-extension` | s187 |  |
| `MATH349-extension` | s188 |  |
| `MATH358-extension` | s191 |  |
| `MATH361-extension` | s192 |  |
| `MATH377-pages` | s204 |  |
| `MATH381-extension` | s206 |  |
| `MATH403-ESS` | s223 |  |
| `MATH404-ESS` | s223 |  |
| `MATH425-ESS` | s227 |  |
| `MATH439-ESS` | s234 |  |
| `MATH440-ESS` | s234 |  |
| `MATH445-cycles` | s237 |  |
| `MATH446-differentials` | s237 |  |
| `MATH449-torsion` | s240 |  |
| `MATH460-synthetic` | s247 |  |
| `MATH461-synthetic` | s248 |  |
| `MATH462-motivic` | s248 |  |
| `MATH463-synthetic` | s249 |  |
| `MATH464-category` | s250 |  |
| `MATH466-synthetic` | s250 |  |
| `MATH468-category` | s250 |  |
| `MATH473-synthetic` | s255 |  |
| `MATH478-synthetic` | s257 |  |
| `MATH490-object` | s261 |  |
| `MATH509-page` | s271 |  |
| `MATH513-page` | s272 |  |
| `MATH522-linear` | s274 |  |
| `MATH523-page` | s275 |  |
| `MATH527-synthetic` | s277 |  |
| `MATH533-Bockstein` | s279 |  |
| `MATH536-Bockstein` | s280 |  |
| `MATH537-synthetic` | s284 |  |
| `MATH557-page` | s294 |  |
| `MATH560-page` | s295 |  |
| `MATH581-page` | s307 |  |
| `MATH587-multiples` | s308 |  |
| `MATH588-page` | s309 |  |
| `MATH589-free` | s309 |  |
| `MATH592-torsion` | s309 |  |
| `MATH595-cycle` | s311 |  |
| `MATH601-free` | s314 |  |
| `MATH603-page` | s314 |  |
| `MATH607-page` | s315 |  |
| `MATH624-homology` | s322 |  |
| `MATH633-torsion` | s325 |  |
| `MATH635-homology` | s326 |  |
| `MATH638-homology` | s327 |  |
| `MATH646-Bockstein` | s331 |  |
| `MATH650-Bockstein` | s332 |  |
| `MATH656-multiples` | s335 |  |
| `MATH662-page` | s340 |  |
| `MATH663-free` | s340 |  |
| `MATH666-torsion` | s341 |  |
| `MATH669-pages` | s342 |  |
| `MATH670-free` | s342 |  |
| `MATH672-differential` | s343 |  |
| `MATH675-torsion` | s344 |  |
| `MATH676-torsion` | s344 |  |
| `MATH677-torsion` | s344 |  |
| `MATH679-Bockstein` | s345 |  |
| `MATH685-page` | s346 |  |
| `MATH686-Bockstein` | s346 |  |
| `MATH690-synthetic` | s347 |  |
| `MATH692-synthetic` | s348 |  |
| `MATH694-extension` | s349 |  |
| `MATH701-synthetic` | s354 |  |
| `MATH729-extension` | s369 |  |
| `MATH764-Bockstein` | s379 |  |
| `MATH772-pages` | s384 |  |
| `MATH812-ESS` | s397 |  |
| `MATH814-pages` | s400 |  |
| `MATH828-page` | s405 |  |
| `MATH833-page` | s408 |  |
| `MATH835-page` | s410 |  |
| `MATH836-extension` | s410 |  |
| `MATH846-page` | s413 |  |
| `MATH848-extensions` | s414 |  |
| `MATH857-bidegree` | s419 |  |
| `MATH863-page` | s421 |  |
| `MATH865-extensions` | s423 |  |
| `MATH866-page` | s423 |  |
| `MATH873-page` | s427 |  |
| `MATH874-ESS` | s427 |  |
| `MATH884-extension` | s431 |  |
| `MATH888-extension` | s431 |  |
| `MATH894-extension` | s432 |  |
| `MATH895-extension` | s432 |  |
| `MATH896-ESS` | s432 |  |
| `MATH898-extension` | s433 |  |
| `MATH899-extension` | s433 |  |
| `MATH900-extension` | s434 |  |
| `MATH905-extension` | s436 |  |
| `MATH907-extension` | s438 |  |
| `MATH914-extension` | s440 |  |
| `MATH920-extension` | s441 |  |
| `MATH927-page` | s443 |  |
| `MATH928-extension` | s444 |  |
| `MATH930-extension` | s444 |  |
| `MATH935-page` | s445 |  |
| `MATH939-page` | s445 |  |
| `MATH941-extension` | s447 |  |
| `MATH944-extension` | s448 |  |
| `MATH953-extension` | s451 |  |
| `MATH955-extension` | s453 |  |
| `MATH960-page` | s455 |  |
| `MATH964-extension` | s457 |  |
| `MATH970-multiple` | s458 |  |
| `MATH974-multiple` | s459 |  |
| `MATH975-extension` | s460 |  |
| `MATH977-extension` | s461 |  |
| `MATH979-extension` | s463 |  |
| `MATH981-extension` | s463 |  |
| `MATH990-extension` | s465 |  |
| `MATH992-extension` | s465 |  |
| `MATH1006-extension` | s472 |  |
| `MATH1010-extensions` | s474 |  |
| `MATH1012-extension` | s475 |  |
| `MATH1014-extension` | s477 |  |
| `MATH1018-extension` | s478 |  |
| `MATH1024-extension` | s479 |  |
| `MATH1025-extension` | s480 |  |
| `MATH1028-extension` | s481 |  |
| `MATH1029-extension` | s481 |  |
| `MATH1033-extension` | s484 |  |
| `MATH1037-extension` | s486 |  |
| `MATH1040-differential` | s488 |  |
| `MATH1041-extension` | s488 |  |
| `MATH1049-ESS` | s493 |  |
| `MATH1050-ESS` | s493 |  |
| `MATH1051-pages` | s494 |  |
| `MATH1053-page` | s496 |  |
| `MATH1054-page` | s496 |  |
| `MATH1055-extensions` | s496 |  |
| `MATH1056-extensions` | s496 |  |
| `MATH1060-page` | s501 |  |
| `MATH1069-differential` | s513 |  |
| `MATH1070-differential` | s513 |  |
| `MATH1085-extension` | s535 |  |
| `MATH1087-extension` | s536 |  |
| `MATH1089-extension` | s536 |  |
| `MATH1091-extensions` | s538 |  |
| `MATH1095-extension` | s540 |  |
| `MATH1097-extension` | s540 |  |
| `MATH1099-extension` | s541 |  |
| `MATH1104-page` | s541 |  |
| `MATH1106-divisible` | s541 |  |
| `MATH1111-extension` | s543 |  |
| `MATH1116-extension` | s545 |  |
| `MATH1123-extension` | s547 |  |
| `MATH1125-pages` | s551 |  |
| `MATH1126-extension` | s551 |  |
| `MATH1151-extension` | s565 |  |
| `MATH1152-page` | s565 |  |
| `MATH1182-page` | s580 |  |
| `MATH1197-differential` | s592 |  |
| `MATH1199-differential` | s593 |  |
| `MATH1204-page` | s596 |  |
| `MATH1205-extension` | s596 |  |
| `MATH1207-extension` | s598 |  |
| `MATH1208-extension` | s598 |  |
| `MATH1210-extension` | s599 |  |
| `MATH1211-extensions` | s599 |  |
| `MATH1212-extension` | s599 |  |
| `MATH1214-extension` | s601 |  |
| `MATH1228-ESS` | s606 |  |
| `MATH1229-ESS` | s606 |  |
| `MATH1232-extension` | s609 |  |
| `MATH1244-extension` | s612 |  |
| `MATH1253-extension` | s618 |  |
| `MATH1261-extension` | s620 |  |
| `MATH1263-extension` | s621 |  |
| `MATH1267-page` | s623 |  |
| `MATH1268-extension` | s623 |  |
| `MATH1270-extension` | s626 |  |
| `MATH1271-extension` | s627 |  |
| `MATH1274-page` | s630 |  |
| `MATH1279-page` | s632 |  |
| `MATH1286-page` | s635 |  |
| `MATH1294-torsion` | s638 |  |
| `MATH1299-torsion` | s642 |  |
| `MATH1310-page` | s646 |  |
| `MATH1313-page` | s650 |  |
| `MATH1317-page` | s652 |  |
| `MATH1320-page` | s653 |  |
| `MATH1325-page` | s657 |  |
| `MATH1339-extension` | s665 |  |
| `MATH1341-extension` | s665 |  |
| `MATH1368-torsion` | s677 |  |
| `MATH1401-differentials` | s684 |  |
| `MATH1418-multiple` | s691 |  |
| `MATH1421-multiple` | s692 |  |
| `MATH1425-multiple` | s694 |  |
| `MATH1426-free` | s694 |  |
| `MATH1443-page` | s709 |  |
| `MATH1450-page` | s713 |  |
| `MATH1457-differential` | s717 |  |
| `MATH1459-page` | s717 |  |
| `MATH1474-divisible` | s721 |  |
| `MATH1491-divisible` | s727 |  |
| `MATH1496-page` | s732 |  |
| `MATH1505-differential` | s736 |  |
| `MATH1524-multiple` | s743 |  |
| `MATH1528-divisible` | s744 |  |
| `MATH1543-differential` | s749 |  |
| `MATH1550-multiple` | s752 |  |
| `MATH1559-differentials` | s756 |  |
| `MATH1561-page` | s757 |  |
| `MATH1580-extension` | s771 |  |
| `MATH1599-page` | s781 |  |
| `MATH1604-differential` | s785 |  |
| `MATH1606-differential` | s786 |  |
| `MATH1610-extension` | s789 |  |
| `MATH1626-page` | s805 |  |
| `MATH1628-page` | s806 |  |
| `MATH1638-multiple` | s811 |  |
| `MATH1650-differential` | s816 |  |
| `MATH1655-differentials` | s817 |  |
| `MATH1664-differential` | s820 |  |
| `MATH1670-multiple` | s822 |  |
| `MATH1679-differential` | s824 |  |
| `MATH1686-pages` | s829 |  |
| `MATH1687-pages` | s830 |  |
| `MATH1688-differentials` | s831 |  |
| `MATH1698-page` | s839 |  |

### 所有格

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `'s` | s17 |  |
| `'s` | s20 |  |
| `'s` | s39 |  |
| `'s` | s39 |  |
| `'s` | s61 |  |
| `'s` | s62 |  |
| `'s` | s64 |  |
| `'s` | s68 |  |
| `'s` | s72 |  |
| `'s` | s79 |  |
| `'s` | s81 |  |
| `'s` | s89 |  |
| `'s` | s98 |  |
| `'s` | s265 |  |
| `'s` | s270 |  |
| `'s` | s407 |  |
| `'s` | s515 |  |
| `'s` | s517 |  |
| `'s` | s540 |  |
| `'s` | s586 |  |
| `'s` | s588 |  |
| `'s` | s592 |  |
| `'s` | s758 |  |
| `'s` | s758 |  |
| `'s` | s827 |  |
| `'s` | s828 |  |

### 连字符复合词

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `Mahowald-Tangora` | s3 |  |
| `Barratt-Jones-Mahowald` | s3 |  |
| `Hill-Hopkins-Ravenel` | s3 |  |
| `PL-manifold` | s6 |  |
| `Kervaire-Milnor` | s9 |  |
| `Mahowald-Tangora` | s12 |  |
| `Barratt-Jones-Mahowald` | s12 |  |
| `Hill-Hopkins-Ravenel` | s12 |  |
| `non-trivial` | s37 |  |
| `Mahowald-Tangora` | s41 |  |
| `Isaksen-Wang-Xu` | s42 |  |
| `Barratt-Jones-Mahowald` | s44 |  |
| `Hill-Hopkins-Ravenel` | s45 |  |
| `Hill-Hopkins-Ravenel` | s47 |  |
| `non-existence` | s47 |  |
| `Barratt-Jones-Mahowald` | s47 |  |
| `Barratt-Jones-Mahowald` | s53 |  |
| `Barratt-Mahowald-Tangora` | s64 |  |
| `Wang-Xu` | s67 |  |
| `Kahn-Priddy` | s68 |  |
| `Wang-Xu` | s68 |  |
| `Gheorghe-Isaksen-Wang-Xu` | s71 |  |
| `Gheorghe-Wang-Xu` | s72 |  |
| `Isaksen-Wang-Xu` | s74 |  |
| `Adams-Novikov` | s76 |  |
| `Burklund-Isaksen-Xu` | s77 |  |
| `Isaksen-Wang-Xu` | s77 |  |
| `three-fold` | s78 |  |
| `jump-of-filtration` | s88 |  |
| `human-readable` | s92 |  |
| `Barratt-Jones-Mahowald` | s95 |  |
| `Burklund-Xu` | s95 |  |
| `jump-of-filtration` | s104 |  |
| `Burklund-Hahn-Senger` | s248 |  |
| `Hu-Kriz-Ormsby` | s248 |  |
| `Gheorghe-Wang-Xu` | s248 |  |
| `Gheorghe-Isaksen-Krause-Ricka` | s248 |  |
| `Gheorghe-Wang-Xu` | s266 |  |
| `p-completed` | s266 |  |
| `p-completed` | s269 |  |
| `Hu-Kriz-Ormsby` | s281 |  |
| `Adams-Novikov` | s281 |  |
| `Gheorghe-Wang-Xu` | s281 |  |
| `Burklund-Xu` | s282 |  |
| `Cartan-Eilenberg` | s282 |  |
| `Adams-Novikov` | s284 |  |
| `right-hand` | s395 |  |
| `counter-intuitive` | s408 |  |
| `non-trivial` | s481 |  |
| `no-crossing` | s512 |  |
| `no-crossing` | s514 |  |
| `no-crossing` | s515 |  |
| `counter-example` | s517 |  |
| `no-crossing` | s534 |  |
| `no-crossing` | s538 |  |
| `no-crossing` | s588 |  |
| `Barratt-Jones-Mahowald` | s631 |  |
| `Burklund-Xu` | s631 |  |
| `right-hand` | s774 |  |
| `Bruner-Rognes` | s832 |  |

### 缩写

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `i.e.` | s144 |  |
| `i.e.` | s145 |  |
| `i.e.` | s227 |  |
| `i.e.` | s346 |  |

### 未归类粘连（应为空）

| 词元 | 句中位置 | 结论 |
|:--|:--|:--|
| `J.` | s15 |  |
| `problems.` | s69 |  |
| `’s` | s83 |  |
| `’s` | s85 |  |
| `’s` | s91 |  |
| `REF77.` | s157 |  |
| `REF80.` | s199 |  |
| `spectra.` | s330 |  |
| `MATH762.` | s379 |  |
| `inessential.` | s492 |  |
| `’s` | s547 |  |
| `REF239.` | s568 |  |
| `REF268.` | s612 |  |
| `MATH1469.` | s721 |  |
| `’s` | s834 |  |
| `’s` | s843 |  |

## 公式角色复核

来自 `out/roles.json`（`roles.py`）：38 条公式、19 句，已判 38 条，改变 20 条，待判 0 条。判定依据见最后一列，都写在 `judgements_roles.json` 里。

| 公式 | 句子 | 先验 | 判定 | 引言词 | 内容 | 依据 |  |
|:--|:--|:--|:--|:--|:--|:--|:--|
| `MATH152` | s131 | None | constraint | let | `\prescript{f\!}{}{Z}^{s,t}_n(X)\subset E^{s,t}_\infty(X)` |  | **changed** |
| `MATH155` | s132 | None | constraint | let | `\prescript{f\!}{}{B}^{s,t}_n(Y)\subset E^{s,t}_\infty(Y)` |  | **changed** |
| `MATH158` | s133 | None | constraint | we define | `\prescript{f\!}{}{B}^{s,t}_{-1}(Y)=0` |  | **changed** |
| `MATH159` | s133 | None | constraint | define and | `\prescript{f\!}{}{Z}^{s,t}_{-1}(X)=E^{s,t}_\infty(X)` |  | **changed** |
| `MATH299` | s169 | None | constraint | there exists | `[x]\in \{x\}` |  | **changed** |
| `MATH300` | s169 | None | constraint | such that | `f[x]=[y']\notin \{y\}` |  | **changed** |
| `MATH399` | s222 | None | constraint | assume | `\prescript{p\!}{}{E}_0^{*,*}=\prescript{p\!}{}{E}_r^{*,*` |  | **changed** |
| `MATH400` | s222 | None | constraint | assume and | `\prescript{q\!}{}{E}_0^{*,*}=\prescript{q\!}{}{E}_r^{*,*` |  | **changed** |
| `MATH401` | s222 | None | constraint | for some | `r\ge 0` |  | **changed** |
| `MATH431` | s231 | None | constraint | let | `[y]=f([x])\in \{y\}` |  | **changed** |
| `MATH432` | s231 | None | proposition | we have | `g([y])=g(f([x]))=0` |  | **changed** |
| `MATH447` | s239 | None | constraint | assume that | `y\in E^{*,*}_\infty(Y)` |  | **changed** |
| `MATH641` | s329 | None | constraint | such that | `e(f)+e(g)+e(h)=1` |  | **changed** |
| `MATH824` | s404 | None | constraint | suppose | `r\ge n+1` |  | **changed** |
| `MATH825` | s404 | None | constraint | suppose and | `d_r(x)=y` |  | **changed** |
| `MATH826` | s404 | None | constraint | and where | `x\in E_2^{s,t}(X), \hspace{0.5cm} y\in E_2^{s+r,t+r-1}(X` |  | **changed** |
| `MATH881` | s430 | None | constraint | let | `x\in Z^{s,t}_{r-1}(X)` |  | **changed** |
| `MATH882` | s430 | None | constraint | let and | `y\in Z^{s+n,t+n}_{r-1-n+e(f)}(Y)` |  | **changed** |
| `MATH883` | s430 | None | constraint | for some | `e(f)\le n\le r-2+e(f)` |  | **changed** |
| `MATH1216` | s601 | None | constraint | extension where | `x\in Z_{r-1}^{s,t}(X)` |  | **changed** |
| `MATH1217` | s601 | None | constraint | where and | `y\in Z_{r-1-n+e(f)}^{s+n,t+n}(Y)` |  | **changed** |
| `MATH1252` | s618 | None | constraint | suppose | `r\ge r'` |  | **changed** |
| `MATH1258` | s619 | None | constraint | for any | `b>0` |  | **changed** |
| `MATH1259` | s619 | None | constraint | for any | `0<a\le n-e(f)` |  | **changed** |
| `MATH1276` | s632 | None | constraint | let | `\theta_5 = [h_5^2]` |  | **changed** |
| `MATH1451` | s714 | None | constraint | let | `\alpha_1 = [x_{123,9}+h_0x_{123,8}] \in \pi_{123,123+9} ` |  | **changed** |
| `MATH29` | s31 | None | ? | the bidegree | `(s, t)=(1, 2^j)` |  |  |
| `MATH301` | s169 | None | ? | detected by | `y'\in E_\infty(Y)` |  |  |
| `MATH302` | s169 | None | ? | by with | `\mathrm{AF}(y')\ge p` |  |  |
| `MATH320` | s174 | None | ? | to with | `p\le \mathrm{AF}(y')\le \mathrm{AF}(y)` |  |  |
| `MATH455` | s242 | None | ? | detected by | `x\in E^{*,*}_\infty(X)` |  |  |
| `MATH623` | s322 | None | ? | spectra with | `\mathrm{AF}(h)>0` |  |  |
| `MATH1215` | s601 | None | ? | an extension | `d^{f,E_r}_n(x)=y` |  |  |
| `MATH1254` | s618 | None | ? | an extension | `d^{f,E_{r'}}_n(x)=y` |  |  |
| `MATH1255` | s618 | None | ? | extension for | `x\in Z_{r-1}^{s,t}(X)` |  |  |
| `MATH1256` | s618 | None | ? | for and | `y\in Z_{r'-1-n+e(f)}^{s+n,t+n}(Y)` |  |  |
| `MATH1257` | s619 | None | ? | the form | `d^{f,E_{r'-a}}_{n-a-b}(x')=y'` |  |  |
| `MATH1260` | s619 | None | ? | any and | `x'\in Z_{r'-1-a}^{s+a,t+a}(X)\backslash Z_{r-1-a}^{s+a,t` |  |  |

## 逐句清单

每句给出原句和分词结果。⚠ 后面的标记来自这句所含公式的 `flags`，说明那句话在哪一步做了自动判断。

### 1. (front matter)

3 句，84 词元。

**s1** · `abstract#1` · assertion · 16 词元  

> We prove that the element MATH1 is a permanent cycle in the Adams spectral sequence.

```
We prove that the element MATH1 is a permanent cycle in the Adams spectral sequence .
```

**s2** · `abstract#1` · assertion · 31 词元  

> As a result, we establish the existence of smooth framed manifolds with Kervaire invariant one in dimension 126, thereby resolving the final case of the Kervaire invariant problem.

```
As a result , we establish the existence of smooth framed manifolds with Kervaire invariant one in dimension 126 , thereby resolving the final case of the Kervaire invariant problem .
```

**s3** · `abstract#1` · assertion · 37 词元 ⚠ list_syntax  

> Combining this result with the theorems of Browder, Mahowald-Tangora, Barratt-Jones-Mahowald, and Hill-Hopkins-Ravenel, we conclude that smooth framed manifolds with Kervaire invariant one exist in and only in dimensions MATH2, and MATH3.

```
Combining this result with the theorems of Browder , Mahowald-Tangora , Barratt-Jones-Mahowald , and Hill-Hopkins-Ravenel , we conclude that smooth framed manifolds with Kervaire invariant one exist in and only in dimensions MATH2 , and MATH3 .
```

### 2. Introduction

115 句，2582 词元。

**s4** · `prose#2` · assertion · 50 词元  

> For a smooth framed manifold in dimension MATH4, the Kervaire invariant, taking values in MATH5, determines whether the manifold could be converted into a homotopy sphere via surgery - it takes value 0 if the manifold can be converted to a homotopy sphere and 1 otherwise.

```
For a smooth framed manifold in dimension MATH4 , the Kervaire invariant , taking values in MATH5 , determines whether the manifold could be converted into a homotopy sphere via surgery - it takes value 0 if the manifold can be converted to a homotopy sphere and 1 otherwise .
```

**s5** · `prose#2` · assertion · 30 词元  

> Formally speaking, the Kervaire invariant is defined as the Arf invariant of the quadratic refinement of the intersection pairing in the cohomology of the manifold with MATH6 coefficients.

```
Formally speaking , the Kervaire invariant is defined as the Arf invariant of the quadratic refinement of the intersection pairing in the cohomology of the manifold with MATH6 coefficients .
```

**s6** · `prose#2` · assertion · 20 词元  

> Using this invariant, Kervaire REF1 discovered a PL-manifold in dimension 10 that does not admit any smooth structure.

```
Using this invariant , Kervaire REF1 discovered a PL-manifold in dimension 10 that does not admit any smooth structure .
```

**s7** · `prose#3` · assertion · 21 词元  

> The Kervaire invariant problem seeks to identify the dimensions in which there exist framed smooth manifolds with Kervaire invariant one.

```
The Kervaire invariant problem seeks to identify the dimensions in which there exist framed smooth manifolds with Kervaire invariant one .
```

**s8** · `prose#3` · assertion · 27 词元  

> In these dimensions, exactly half of the cobordism classes of framed manifolds have Kervaire invariant one, and the other half have Kervaire invariant 0.

```
In these dimensions , exactly half of the cobordism classes of framed manifolds have Kervaire invariant one , and the other half have Kervaire invariant 0 .
```

**s9** · `prose#3` · assertion · 28 词元  

> The Kervaire invariant problem is closely related to many problems in differential topology, especially Kervaire-Milnor's classification theorem REF2 on exotic smooth structures on spheres.

```
The Kervaire invariant problem is closely related to many problems in differential topology , especially Kervaire-Milnor ' s classification theorem REF2 on exotic smooth structures on spheres .
```

**s10** · `prose#4` · assertion · 10 词元  

> In this paper we prove the following Theorem REF3.

```
In this paper we prove the following Theorem REF3 .
```

**s11** · `thm:main` · assertion · 12 词元  

> There exist framed manifolds of Kervaire invariant one in dimension 126.

```
There exist framed manifolds of Kervaire invariant one in dimension 126 .
```

**s12** · `prose#6` · assertion · 29 词元  

> Together with previous results by Browder REF4, Mahowald-Tangora REF5, Barratt-Jones-Mahowald REF6, and Hill-Hopkins-Ravenel REF7, this is the last case of the Kervaire invariant problem.

```
Together with previous results by Browder REF4 , Mahowald-Tangora REF5 , Barratt-Jones-Mahowald REF6 , and Hill-Hopkins-Ravenel REF7 , this is the last case of the Kervaire invariant problem .
```

**s13** · `corollary#7` · assertion · 25 词元  

> The dimensions that there exist framed manifolds of Kervaire invariant one are 2, 6, 14, 30, 62, and 126.

```
The dimensions that there exist framed manifolds of Kervaire invariant one are 2 , 6 , 14 , 30 , 62 , and 126 .
```

**s14** · `prose#8` · assertion · 23 词元 ⚠ list_syntax  

> In dimensions 2, 6, and 14, the product of spheres MATH7 can be framed to have Kervarie invariant one.

```
In dimensions 2 , 6 , and 14 , the product of spheres MATH7 can be framed to have Kervarie invariant one .
```

**s15** · `prose#8` · assertion · 20 词元  

> In dimension 30, an explicit framed manifold of Kervarie invariant one was constructed by J.Jones in REF8.

```
In dimension 30 , an explicit framed manifold of Kervarie invariant one was constructed by J. Jones in REF8 .
```

**s16** · `prose#8` · assertion · 37 词元  

> For dimensions 62 and 126, we would like to comment that no explicit manifold of Kervarie invariant one was known, although MATH8 of all framed manifolds in these two dimensions have Kervarie invariant one.

```
For dimensions 62 and 126 , we would like to comment that no explicit manifold of Kervarie invariant one was known , although MATH8 of all framed manifolds in these two dimensions have Kervarie invariant one .
```

**s17** · `prose#9` · assertion · 26 词元  

> Our Theorem REF9 is a consequence of Browder's theorem (Theorem REF10) and the following main theorem of this paper, Theorem REF11.

```
Our Theorem REF9 is a consequence of Browder 's theorem ( Theorem REF10 ) and the following main theorem of this paper , Theorem REF11 .
```

**s18** · `thm:browder/item1` · assertion · 3 词元  

> MATH9, and

```
MATH9 , and
```

**s19** · `thm:browder/item2` · assertion · 13 词元 ⚠ hyphen_affix  

> the element MATH10 in the Adams spectral sequence survives to the MATH11-page.

```
the element MATH10 in the Adams spectral sequence survives to the MATH11-page .
```

**s20** · `prose#11` · assertion · 30 词元  

> The Adams spectral sequence REF12 converges to the stable homotopy groups of spheres, which, by Pontryagin's theorem, correspond to framed manifolds up to framed cobordism.

```
The Adams spectral sequence REF12 converges to the stable homotopy groups of spheres , which , by Pontryagin 's theorem , correspond to framed manifolds up to framed cobordism .
```

**s21** · `prose#11` · assertion · 32 词元  

> When the element MATH12 survives (see below for an introduction to the Adams spectral sequence and the element MATH13), the homotopy classes it detects are denoted by MATH14.

```
When the element MATH12 survives ( see below for an introduction to the Adams spectral sequence and the element MATH13 ) , the homotopy classes it detects are denoted by MATH14 .
```

**s22** · `prose#11` · assertion · 14 词元  

> Browder showed that these classes correspond to framed manifolds with Kervaire invariant one.

```
Browder showed that these classes correspond to framed manifolds with Kervaire invariant one .
```

**s23** · `thm:h62` · assertion · 13 词元 ⚠ hyphen_affix  

> The element MATH15 survives to the MATH16-page in the Adams spectral sequence.

```
The element MATH15 survives to the MATH16-page in the Adams spectral sequence .
```

**s24** · `prose#13` · assertion · 30 词元  

> In addition to Theorem REF13, further implications of Theorem REF14, particularly in manifold topology and unstable homotopy theory, can be found in REF15, among others.

```
In addition to Theorem REF13 , further implications of Theorem REF14 , particularly in manifold topology and unstable homotopy theory , can be found in REF15 , among others .
```

**s25** · `prose#14` · assertion · 14 词元  

> Recall that the 2-primary Adams spectral sequence has the following form.

```
Recall that the 2 - primary Adams spectral sequence has the following form .
```

**s26** · `prose#14` · assertion · 4 词元  

> MATH17, MATH18.

```
MATH17 , MATH18 .
```

**s27** · `prose#14` · assertion · 39 词元 ⚠ hyphen_affix  

> Here the MATH19-page is the cohomology of the mod 2 Steenrod algebra A, MATH20 is the 2-completed sphere spectrum, and the spectral sequence converges to the 2-completed stable homotopy groups of spheres.

```
Here the MATH19-page is the cohomology of the mod 2 Steenrod algebra A , MATH20 is the 2 - completed sphere spectrum , and the spectral sequence converges to the 2 - completed stable homotopy groups of spheres .
```

**s28** · `prose#14` · assertion · 28 词元 ⚠ hyphen_affix  

> In general, for a spectrum MATH21, its MATH22-Adams spectral sequence is denoted by MATH23, converging to the 2-completed homotopy groups of MATH24.

```
In general , for a spectrum MATH21 , its MATH22-Adams spectral sequence is denoted by MATH23 , converging to the 2 - completed homotopy groups of MATH24 .
```

**s29** · `prose#15` · assertion · 11 词元 ⚠ hyphen_affix  

> For the sphere, Adams REF16 computed the Adams MATH25-line:

```
For the sphere , Adams REF16 computed the Adams MATH25-line :
```

**s30** · `prose#15` · assertion · 2 词元 ⚠ piecewise、relation_chain  

> MATH26.

```
MATH26 .
```

**s31** · `prose#15` · definition · 12 词元  

> Denote by MATH27 the generator of MATH28 in the bidegree MATH29.

```
Denote by MATH27 the generator of MATH28 in the bidegree MATH29 .
```

**s32** · `prose#15` · assertion · 26 词元  

> Adams REF17 proved that the element MATH30 survives in the Adams spectral sequence if and only if MATH31, resolving the famous Hopf invariant problem.

```
Adams REF17 proved that the element MATH30 survives in the Adams spectral sequence if and only if MATH31 , resolving the famous Hopf invariant problem .
```

**s33** · `prose#15` · assertion · 8 词元 ⚠ relation_chain  

> In fact, Adams proved that MATH32.

```
In fact , Adams proved that MATH32 .
```

**s34** · `prose#16` · assertion · 30 词元  

> The Kervaire invariant element MATH33 lives on the Adams 2-line, which is generated by elements of the form MATH34 that are subject to the relations MATH35.

```
The Kervaire invariant element MATH33 lives on the Adams 2 - line , which is generated by elements of the form MATH34 that are subject to the relations MATH35 .
```

**s35** · `prose#16` · assertion · 28 词元  

> Notably, MATH36 was the last unknown element on the Adams 2-line whose survival in the Adams spectral sequence remained uncertain prior to our work.

```
Notably , MATH36 was the last unknown element on the Adams 2 - line whose survival in the Adams spectral sequence remained uncertain prior to our work .
```

**s36** · `prose#16` · assertion · 10 词元  

> As a corollary of Theorem REF18, we have:

```
As a corollary of Theorem REF18 , we have :
```

**s37** · `cor:2line` · assertion · 20 词元  

> On the Adams 2-line, the only non-trivial elements that survive in the Adams spectral sequence are:

```
On the Adams 2 - line , the only non-trivial elements that survive in the Adams spectral sequence are :
```

**s38** · `cor:2line` · assertion · 2 词元 ⚠ relation_chain  

> MATH37.

```
MATH37 .
```

**s39** · `proof#18` · assertion · 39 词元 ⚠ hyphen_affix、relation_chain  

> From Adams's Hopf invariant one differentials, Lin's computations of the Adams 4-line REF19, and the Leibniz rule, we know that the only elements that survive to the Adams MATH38-page are MATH39.

```
From Adams 's Hopf invariant one differentials , Lin 's computations of the Adams 4 - line REF19 , and the Leibniz rule , we know that the only elements that survive to the Adams MATH38-page are MATH39 .
```

**s40** · `proof#18` · assertion · 14 词元 ⚠ constraint_from_trigger  

> May REF20 proved that the first three elements and MATH40 for MATH41 survive.

```
May REF20 proved that the first three elements and MATH40 for MATH41 survive .
```

**s41** · `proof#18` · assertion · 20 词元 ⚠ hyphen_affix  

> Mahowald-Tangora REF21 proved that MATH42 supports a nonzero MATH43-differential, MATH44 supports a nonzero MATH45-differential, and MATH46 survives.

```
Mahowald-Tangora REF21 proved that MATH42 supports a nonzero MATH43-differential , MATH44 supports a nonzero MATH45-differential , and MATH46 survives .
```

**s42** · `proof#18` · assertion · 10 词元 ⚠ hyphen_affix  

> Isaksen-Wang-Xu REF22 proved that MATH47 supports a nonzero MATH48-differential.

```
Isaksen-Wang-Xu REF22 proved that MATH47 supports a nonzero MATH48-differential .
```

**s43** · `proof#18` · assertion · 9 词元 ⚠ constraint_from_trigger  

> Mahowald REF23 proved that MATH49 for MATH50 survive.

```
Mahowald REF23 proved that MATH49 for MATH50 survive .
```

**s44** · `proof#18` · assertion · 14 词元  

> Barratt-Jones-Mahowald REF24 proved that MATH51 survives (see REF25 for alternative proofs).

```
Barratt-Jones-Mahowald REF24 proved that MATH51 survives ( see REF25 for alternative proofs ) .
```

**s45** · `proof#18` · assertion · 21 词元 ⚠ constraint_from_trigger  

> Hill-Hopkins-Ravenel REF26 proved that MATH52 supports nonzero differentials for MATH53 (the targets of these differentials are still unknown).

```
Hill-Hopkins-Ravenel REF26 proved that MATH52 supports nonzero differentials for MATH53 ( the targets of these differentials are still unknown ) .
```

**s46** · `proof#18` · assertion · 9 词元  

> Finally, by Theorem REF27, MATH54 survives.

```
Finally , by Theorem REF27 , MATH54 survives .
```

**s47** · `prose#19` · assertion · 47 词元 ⚠ constraint_from_trigger、relation_chain  

> Before Hill-Hopkins-Ravenel's proof on the non-existence of MATH55 for MATH56, Barratt-Jones-Mahowald REF28 had an inductive argument trying to establish the existence of all MATH57: They proved that if there exists a MATH58 satisfying MATH59, then there exists a MATH60 satisfying MATH61.

```
Before Hill-Hopkins-Ravenel ' s proof on the non-existence of MATH55 for MATH56 , Barratt-Jones-Mahowald REF28 had an inductive argument trying to establish the existence of all MATH57 : They proved that if there exists a MATH58 satisfying MATH59 , then there exists a MATH60 satisfying MATH61 .
```

**s48** · `prose#19` · assertion · 22 词元  

> In particular, the problem of whether a MATH62 of order 2 exists is known as the strong Kervaire invariant problem.

```
In particular , the problem of whether a MATH62 of order 2 exists is known as the strong Kervaire invariant problem .
```

**s49** · `prose#19` · assertion · 18 词元 ⚠ constraint_from_trigger  

> It was known that MATH63 for MATH64 (see REF29 for MATH65 and REF30 for MATH66).

```
It was known that MATH63 for MATH64 ( see REF29 for MATH65 and REF30 for MATH66 ) .
```

**s50** · `prose#19` · assertion · 17 词元  

> Although we prove that MATH67 exists in this paper, the following questions are still open:

```
Although we prove that MATH67 exists in this paper , the following questions are still open :
```

**s51** · `que:2theta6` · assertion · 10 词元  

> Does there exist a MATH68 that has order 2?

```
Does there exist a MATH68 that has order 2 ?
```

**s52** · `que:theta5sq` · assertion · 9 词元  

> Does there exist a MATH69 such that MATH70?

```
Does there exist a MATH69 such that MATH70 ?
```

**s53** · `prose#22` · assertion · 31 词元  

> By Barratt-Jones-Mahowald's theorem REF34, if the answer to Question REF31 is positive, then it would imply our Theorem REF32 and a positive answer to Question REF33.

```
By Barratt-Jones-Mahowald ' s theorem REF34 , if the answer to Question REF31 is positive , then it would imply our Theorem REF32 and a positive answer to Question REF33 .
```

**s54** · `prose#22` · assertion · 11 词元  

> We plan to study these questions in a future project.

```
We plan to study these questions in a future project .
```

**s55** · `prose#23` · assertion · 22 词元  

> As suggested by the proof of Corollary REF35, computation of differentials in the Adams spectral sequence has a long history.

```
As suggested by the proof of Corollary REF35 , computation of differentials in the Adams spectral sequence has a long history .
```

**s56** · `prose#23` · assertion · 25 词元  

> See Section 2 of REF36 for a brief summary at all primes and computations at the prime 2 up to around 60-stem.

```
See Section 2 of REF36 for a brief summary at all primes and computations at the prime 2 up to around 60 - stem .
```

**s57** · `prose#23` · assertion · 14 词元  

> For more recent computations up to around 90-stem, see REF37.

```
For more recent computations up to around 90 - stem , see REF37 .
```

**s58** · `prose#24` · assertion · 13 词元  

> Many methods were introduced to compute differentials in the Adams spectral sequence.

```
Many methods were introduced to compute differentials in the Adams spectral sequence .
```

**s59** · `prose#24` · assertion · 10 词元  

> We highlight some of the major methods as follows.

```
We highlight some of the major methods as follows .
```

**s60** · `prose#25/item` · assertion · 11 词元 ⚠ hyphen_affix  

> Multiplicative structure of the Adams MATH71-page and the Leibniz rule.

```
Multiplicative structure of the Adams MATH71-page and the Leibniz rule .
```

**s61** · `prose#25/item` · assertion · 35 词元 ⚠ hyphen_affix  

> By computing the Adams MATH72-page with its multiplicative structure via the May spectral sequence, and comparing with Toda's unstable computations, May REF38 computed all differentials up to the 28-stem.

```
By computing the Adams MATH72-page with its multiplicative structure via the May spectral sequence , and comparing with Toda 's unstable computations , May REF38 computed all differentials up to the 28 - stem .
```

**s62** · `prose#26/item` · assertion · 17 词元  

> Higher product structure - interactions between Massey products and Toda brackets through Moss's theorem REF39.

```
Higher product structure - interactions between Massey products and Toda brackets through Moss 's theorem REF39 .
```

**s63** · `prose#27/item` · assertion · 13 词元  

> The Mahowald trick REF40, which translates between differentials and extension problems.

```
The Mahowald trick REF40 , which translates between differentials and extension problems .
```

**s64** · `prose#27/item` · assertion · 37 词元  

> By using both Moss's theorem and the Mahowald trick, Barratt-Mahowald-Tangora REF41 computed all but one differentials up to the 45-stem; The remaining one was computed by Bruner REF42 using power operations.

```
By using both Moss 's theorem and the Mahowald trick , Barratt-Mahowald-Tangora REF41 computed all but one differentials up to the 45 - stem ; The remaining one was computed by Bruner REF42 using power operations .
```

**s65** · `prose#28/item` · assertion · 14 词元  

> Comparison with the motivic Adams spectral sequence via the Betti realization functor REF43.

```
Comparison with the motivic Adams spectral sequence via the Betti realization functor REF43 .
```

**s66** · `prose#28/item` · assertion · 52 词元  

> By comparison via the Betti realization functor, Isaksen REF44 gave rigorous arguments for all but one differentials in both the motivic and classical Adams spectral sequence up to the 59-stem; The remaining one was computed by Xu REF45 using the higher Leibniz rule for motivic Massey products.

```
By comparison via the Betti realization functor , Isaksen REF44 gave rigorous arguments for all but one differentials in both the motivic and classical Adams spectral sequence up to the 59 - stem ; The remaining one was computed by Xu REF45 using the higher Leibniz rule for motivic Massey products .
```

**s67** · `prose#29/item` · assertion · 6 词元 ⚠ hyphen_affix  

> Wang-Xu's MATH73-method REF46.

```
Wang-Xu ' s MATH73-method REF46 .
```

**s68** · `prose#29/item` · assertion · 37 词元  

> Using Lin's algebraic Kahn-Priddy theorem REF47, Wang-Xu introduced a technique to prove Adams differentials inductively using differentials in subquotients of MATH74, and completed computations of Adams differentials up to the 61-stem.

```
Using Lin 's algebraic Kahn-Priddy theorem REF47 , Wang-Xu introduced a technique to prove Adams differentials inductively using differentials in subquotients of MATH74 , and completed computations of Adams differentials up to the 61 - stem .
```

**s69** · `prose#29/item` · assertion · 28 词元  

> (See also REF48 for application of this method on extension problems.) There is a nice geometric application of these differentials in stems 60 and 61.

```
( See also REF48 for application of this method on extension problems. ) There is a nice geometric application of these differentials in stems 60 and 61 .
```

**s70** · `prose#29/item` · assertion · 25 词元 ⚠ list_syntax  

> The sphere MATH75 has a unique smooth structure and it is the last odd dimensional case: The only ones are MATH76 and MATH77.

```
The sphere MATH75 has a unique smooth structure and it is the last odd dimensional case : The only ones are MATH76 and MATH77 .
```

**s71** · `prose#30/item` · assertion · 10 词元  

> Gheorghe-Isaksen-Wang-Xu's motivic cofiber of tau method REF49.

```
Gheorghe-Isaksen-Wang-Xu ' s motivic cofiber of tau method REF49 .
```

**s72** · `prose#30/item` · assertion · 54 词元  

> By identifying the algebraicity of the special fiber of a motivic deformation, Gheorghe-Wang-Xu REF50 proved that the motivic Adams spectral sequence of the cofiber of tau is isomorphic to the algebraic Novikov spectral sequence for BPMATH78, which can be completely computed in a large range by Wang's program REF51.

```
By identifying the algebraicity of the special fiber of a motivic deformation , Gheorghe-Wang-Xu REF50 proved that the motivic Adams spectral sequence of the cofiber of tau is isomorphic to the algebraic Novikov spectral sequence for BPMATH 78 , which can be completely computed in a large range by Wang 's program REF51 .
```

**s73** · `prose#30/item` · assertion · 12 词元  

> Then differentials in the classical Adams spectral sequence follow from naturality.

```
Then differentials in the classical Adams spectral sequence follow from naturality .
```

**s74** · `prose#30/item` · assertion · 27 词元  

> Using this method, together with some others, Isaksen-Wang-Xu REF52 computed Adams differentials up to the 90-stem, with only a few exceptions.

```
Using this method , together with some others , Isaksen-Wang-Xu REF52 computed Adams differentials up to the 90 - stem , with only a few exceptions .
```

**s75** · `prose#31/item` · assertion · 7 词元 ⚠ hyphen_affix  

> MATH79-synthetic/filtered spectra method REF53.

```
MATH79-synthetic / filtered spectra method REF53 .
```

**s76** · `prose#31/item` · assertion · 45 词元 ⚠ hyphen_affix  

> The homotopy ring of the MATH80-synthetic sphere REF54 can be viewed as a tool to encode homotopical information of the classical Adams spectral sequence, in analog to the relation between the homotopy ring of the MATH81-motivic sphere REF55 and the Adams-Novikov spectral sequence.

```
The homotopy ring of the MATH80-synthetic sphere REF54 can be viewed as a tool to encode homotopical information of the classical Adams spectral sequence , in analog to the relation between the homotopy ring of the MATH81-motivic sphere REF55 and the Adams-Novikov spectral sequence .
```

**s77** · `prose#31/item` · assertion · 27 词元 ⚠ hyphen_affix  

> By studying the MATH82-synthetic sphere, Burklund-Isaksen-Xu REF56 proved a few Adams differentials up to the 90-stem that were left out by Isaksen-Wang-Xu REF57.

```
By studying the MATH82-synthetic sphere , Burklund-Isaksen-Xu REF56 proved a few Adams differentials up to the 90 - stem that were left out by Isaksen-Wang-Xu REF57 .
```

**s78** · `prose#32` · assertion · 14 词元  

> Our strategy for proving our main Theorem REF58 that MATH83 survives is three-fold.

```
Our strategy for proving our main Theorem REF58 that MATH83 survives is three-fold .
```

**s79** · `prose#33/item` · assertion · 4 词元  

> Lin's Program.

```
Lin 's Program .
```

**s80** · `prose#33/item` · assertion · 27 词元  

> By establishing the theory of noncommutative Gröbner bases for Steenrod algebras REF59, Lin made computer programs that compute Ext groups in a very effective way.

```
By establishing the theory of noncommutative Gröbner bases for Steenrod algebras REF59 , Lin made computer programs that compute Ext groups in a very effective way .
```

**s81** · `prose#33/item` · assertion · 23 词元 ⚠ hyphen_affix  

> We use Lin's program to compute the Adams MATH84-pages for a vast collection of finite spectra and the maps between them.

```
We use Lin 's program to compute the Adams MATH84-pages for a vast collection of finite spectra and the maps between them .
```

**s82** · `prose#33/item` · assertion · 16 词元  

> For a detailed account of the range of Adams MATH85 data computed, see REF60.

```
For a detailed account of the range of Adams MATH85 data computed , see REF60 .
```

**s83** · `prose#33/item` · assertion · 24 词元 ⚠ hyphen_affix  

> Building on the theory of secondary Steenrod algebras REF61, we also leverage Lin’s program to compute Adams MATH86-for certain finite spectra.

```
Building on the theory of secondary Steenrod algebras REF61 , we also leverage Lin ’s program to compute Adams MATH86-for certain finite spectra .
```

**s84** · `prose#33/item` · assertion · 14 词元 ⚠ hyphen_affix  

> Details on the MATH87-differentials we have computed can also be found in REF63.

```
Details on the MATH87-differentials we have computed can also be found in REF63 .
```

**s85** · `prose#33/item` · assertion · 33 词元  

> Additionally, Lin’s program facilitates the propagation of differentials and extensions by employing the Leibniz rule and the naturality of Adams spectral sequences and extension spectral sequences (Definition REF62).

```
Additionally , Lin ’s program facilitates the propagation of differentials and extensions by employing the Leibniz rule and the naturality of Adams spectral sequences and extension spectral sequences ( Definition REF62 ) .
```

**s86** · `prose#34/item` · assertion · 10 词元  

> The Generalized Leibniz Rule and the Generalized Mahowald Trick.

```
The Generalized Leibniz Rule and the Generalized Mahowald Trick .
```

**s87** · `prose#34/item` · assertion · 28 词元 ⚠ hyphen_affix  

> The use of MATH88-synthetic/filtered spectra allows us to discuss elements on the Adams MATH89-page as classes in the homotopy groups of certain synthetic spectra REF64.

```
The use of MATH88-synthetic / filtered spectra allows us to discuss elements on the Adams MATH89-page as classes in the homotopy groups of certain synthetic spectra REF64 .
```

**s88** · `prose#34/item` · assertion · 23 词元 ⚠ hyphen_affix  

> In particular, naturality on synthetic homotopy groups allows us to discuss jump-of-filtration phenomena on any Adams MATH90-page in a rigorous way.

```
In particular , naturality on synthetic homotopy groups allows us to discuss jump-of-filtration phenomena on any Adams MATH90-page in a rigorous way .
```

**s89** · `prose#34/item` · assertion · 49 词元 ⚠ hyphen_affix  

> Using MATH91-synthetic spectra, we develop the Generalized Leibniz Rule (Theorem REF65) and the Generalized Mahowald Trick (Theorem REF66), which can be viewed as generalizations of the classical Mahowald's trick and geometric boundary theorem studies by Ravenel, Behrens and others REF68.

```
Using MATH91-synthetic spectra , we develop the Generalized Leibniz Rule ( Theorem REF65 ) and the Generalized Mahowald Trick ( Theorem REF66 ) , which can be viewed as generalizations of the classical Mahowald 's trick and geometric boundary theorem studies by Ravenel , Behrens and others REF68 .
```

**s90** · `prose#34/item` · assertion · 13 词元  

> We then use them to further propagate differentials from the known ones.

```
We then use them to further propagate differentials from the known ones .
```

**s91** · `prose#34/item` · assertion · 26 词元  

> With the Generalized Leibniz Rule and the Generalized Mahowald Trick, Lin’s program becomes even more powerful, enabling the derivation of additional differentials.

```
With the Generalized Leibniz Rule and the Generalized Mahowald Trick , Lin ’s program becomes even more powerful , enabling the derivation of additional differentials .
```

**s92** · `prose#34/item` · assertion · 23 词元  

> The program rigorously verifies the conditions of the relevant theorems and generates human-readable proofs REF69 for all differentials computed by the machine.

```
The program rigorously verifies the conditions of the relevant theorems and generates human-readable proofs REF69 for all differentials computed by the machine .
```

**s93** · `prose#34/item` · assertion · 23 词元  

> In the Appendix, readers will find tables of Adams differentials that are used in the proof of the main Theorem REF67.

```
In the Appendix , readers will find tables of Adams differentials that are used in the proof of the main Theorem REF67 .
```

**s94** · `prose#35/item` · assertion · 10 词元  

> The inductive approach and adhoc arguments near stem 126.

```
The inductive approach and adhoc arguments near stem 126 .
```

**s95** · `prose#35/item` · assertion · 47 词元 ⚠ hyphen_affix  

> By studying Barratt-Jones-Mahowald's inductive approach REF70 in the MATH92-synthetic context, Burklund-Xu (Proposition 7.19 of REF71) proved that MATH93 is a permanent cycle in the classical Adams spectral sequence if and only if MATH94 in the homotopy group of the synthetic sphere.

```
By studying Barratt-Jones-Mahowald ' s inductive approach REF70 in the MATH92-synthetic context , Burklund-Xu ( Proposition 7.19 of REF71 ) proved that MATH93 is a permanent cycle in the classical Adams spectral sequence if and only if MATH94 in the homotopy group of the synthetic sphere .
```

**s96** · `prose#35/item` · assertion · 28 词元 ⚠ hyphen_affix  

> Here MATH95 is our notation for the synthetic deformation parameter, and MATH96 is any synthetic homotopy class that is detected by MATH97 on the Adams MATH98-page.

```
Here MATH95 is our notation for the synthetic deformation parameter , and MATH96 is any synthetic homotopy class that is detected by MATH97 on the Adams MATH98-page .
```

**s97** · `prose#35/item` · assertion · 30 词元 ⚠ hyphen_affix  

> There are 105 additive generators in stem 125 of the classical Adams MATH99-page - these are the potential targets that could be hit by a nonzero differential from MATH100.

```
There are 105 additive generators in stem 125 of the classical Adams MATH99-page - these are the potential targets that could be hit by a nonzero differential from MATH100 .
```

**s98** · `prose#35/item` · assertion · 20 词元  

> Using Lin's program and the inductive approach, we can rule out 101 out of the 105 elements.

```
Using Lin 's program and the inductive approach , we can rule out 101 out of the 105 elements .
```

**s99** · `prose#35/item` · assertion · 52 词元  

> By further applying the Generalized Leibniz Rule and the Generalized Mahowald Trick, we can reduce the possibility of a nonzero differential supported by MATH101 to only one case: A nonzero MATH102 hits a certain element in stem 125, filtration 14 (see Proposition REF72(2)).

```
By further applying the Generalized Leibniz Rule and the Generalized Mahowald Trick , we can reduce the possibility of a nonzero differential supported by MATH101 to only one case : A nonzero MATH102 hits a certain element in stem 125 , filtration 14 ( see Proposition REF72 ( 2 ) ) .
```

**s100** · `prose#35/item` · assertion · 31 词元 ⚠ hyphen_affix  

> A necessary condition for this nonzero MATH103 is an MATH104-extension from stem 124, filtration 10 to stem 125, filtration 14 (see Proposition REF73(5)).

```
A necessary condition for this nonzero MATH103 is an MATH104-extension from stem 124 , filtration 10 to stem 125 , filtration 14 ( see Proposition REF73 ( 5 ) ) .
```

**s101** · `prose#35/item` · assertion · 54 词元 ⚠ hyphen_affix  

> By a careful inspection of the homotopy groups of the synthetic sphere (and on certain Adams MATH105-pages) near stem 126, we use adhoc arguments to prove that the MATH106-extension in the previous paragraph cannot happen (see Proposition REF74) and conclude that MATH107 survives in the Adams spectral sequence.

```
By a careful inspection of the homotopy groups of the synthetic sphere ( and on certain Adams MATH105-pages ) near stem 126 , we use adhoc arguments to prove that the MATH106-extension in the previous paragraph cannot happen ( see Proposition REF74 ) and conclude that MATH107 survives in the Adams spectral sequence .
```

**s102** · `prose#36` · assertion · 2 词元  

> Organization.

```
Organization .
```

**s103** · `prose#36` · assertion · 54 词元 ⚠ hyphen_affix  

> In Section 2, we setup and discuss properties of an extension spectral sequence for a map MATH108 between two spectra, whose MATH109-page is isomorphic to the direct sum of MATH110-pages of the Adams spectral sequences of MATH111 and MATH112, and differentials correspond to MATH113, filtered by the Adams filtration.

```
In Section 2 , we setup and discuss properties of an extension spectral sequence for a map MATH108 between two spectra , whose MATH109-page is isomorphic to the direct sum of MATH110-pages of the Adams spectral sequences of MATH111 and MATH112 , and differentials correspond to MATH113 , filtered by the Adams filtration .
```

**s104** · `prose#36` · assertion · 11 词元  

> This setup allows us to discuss the jump-of-filtration phenomena rigorously.

```
This setup allows us to discuss the jump-of-filtration phenomena rigorously .
```

**s105** · `prose#36` · assertion · 14 词元 ⚠ hyphen_affix  

> In Section 3, we recall and discuss certain properties of MATH114-synthetic spectra.

```
In Section 3 , we recall and discuss certain properties of MATH114-synthetic spectra .
```

**s106** · `prose#36` · assertion · 20 词元 ⚠ hyphen_affix  

> In Section 4, we discuss the extension spectral sequence from Section 2 in the context of MATH115-synthetic spectra.

```
In Section 4 , we discuss the extension spectral sequence from Section 2 in the context of MATH115-synthetic spectra .
```

**s107** · `prose#36` · assertion · 20 词元 ⚠ hyphen_affix  

> In Section 5, we discuss extensions on a classical Adams MATH116-page, defined in terms of MATH117-synthetic spectra.

```
In Section 5 , we discuss extensions on a classical Adams MATH116-page , defined in terms of MATH117-synthetic spectra .
```

**s108** · `prose#36` · assertion · 25 词元  

> In Section 6, using the language of Sections 4 and 5, we develop the Generalized Leibniz Rule and the Generalized Mahowald Trick.

```
In Section 6 , using the language of Sections 4 and 5 , we develop the Generalized Leibniz Rule and the Generalized Mahowald Trick .
```

**s109** · `prose#36` · assertion · 24 词元  

> In Section 7, we use the inductive approach, and ad hoc arguments prove that MATH118 survives in the Adams spectral sequence.

```
In Section 7 , we use the inductive approach , and ad hoc arguments prove that MATH118 survives in the Adams spectral sequence .
```

**s110** · `prose#36` · assertion · 20 词元  

> Necessary information of the classical Adams spectral sequence for the final ad hoc arguments is included in the Appendix.

```
Necessary information of the classical Adams spectral sequence for the final ad hoc arguments is included in the Appendix .
```

**s111** · `prose#37` · assertion · 2 词元  

> Acknowledgement.

```
Acknowledgement .
```

**s112** · `prose#37` · assertion · 41 词元  

> The second author is partially supported by grants NSFC-12325102, NSFC-12226002, the New Cornerstone Science Foundation, and Shanghai Pilot Program for Basic Research–Fudan University 21TQ1400100 (21TQ002).

```
The second author is partially supported by grants NSFC - 12325102 , NSFC - 12226002 , the New Cornerstone Science Foundation , and Shanghai Pilot Program for Basic Research – Fudan University 21 TQ 1400100 ( 21 TQ 002 ) .
```

**s113** · `prose#37` · assertion · 18 词元  

> The third author is partially supported by NSF Grant DMS 2105462 and the AMS Centennial Research Fellowship.

```
The third author is partially supported by NSF Grant DMS 2105462 and the AMS Centennial Research Fellowship .
```

**s114** · `prose#38` · assertion · 27 词元  

> The authors express their deepest gratitude to Mark Behrens and Peter May for their invaluable guidance, insightful advice, and continuing support throughout this journey.

```
The authors express their deepest gratitude to Mark Behrens and Peter May for their invaluable guidance , insightful advice , and continuing support throughout this journey .
```

**s115** · `prose#39` · assertion · 52 词元  

> We also extend our heartfelt thanks to Soren Galatius, Lars Hesselholt, Mike Hill, Mike Hopkins, Dan Isaksen, Ciprian Manolescu, Haynes Miller, Yi Ni, Doug Ravenel, Gang Tian, Chenyang Xu, and Weiping Zhang for their encouragement and support of this project.

```
We also extend our heartfelt thanks to Soren Galatius , Lars Hesselholt , Mike Hill , Mike Hopkins , Dan Isaksen , Ciprian Manolescu , Haynes Miller , Yi Ni , Doug Ravenel , Gang Tian , Chenyang Xu , and Weiping Zhang for their encouragement and support of this project .
```

**s116** · `prose#39` · assertion · 20 词元  

> The authors also thank Yuchen Wu and Shangjie Zhang for helpful comments on the early drafts of this paper.

```
The authors also thank Yuchen Wu and Shangjie Zhang for helpful comments on the early drafts of this paper .
```

**s117** · `prose#40` · assertion · 24 词元  

> This work is dedicated to the memory of Mark Mahowald, whose groundbreaking contributions to algebraic topology continue to inspire generations of mathematicians.

```
This work is dedicated to the memory of Mark Mahowald , whose groundbreaking contributions to algebraic topology continue to inspire generations of mathematicians .
```

**s118** · `prose#40` · assertion · 17 词元  

> His deep insights and unwavering passion for the field remain a guiding light in our endeavors.

```
His deep insights and unwavering passion for the field remain a guiding light in our endeavors .
```

### 3. A Spectral Sequence for Extensions

127 句，1958 词元。

**s119** · `prose#41` · assertion · 22 词元 ⚠ list_syntax  

> In this paper, we assume that all symbols MATH119 for spectra represent 2-completed connective spectra of finite type.

```
In this paper , we assume that all symbols MATH119 for spectra represent 2 - completed connective spectra of finite type .
```

**s120** · `prose#41` · assertion · 10 词元 ⚠ hyphen_affix  

> In particular, their MATH120-Adams spectral sequences converge strongly.

```
In particular , their MATH120-Adams spectral sequences converge strongly .
```

**s121** · `prose#42` · assertion · 21 词元  

> Consider a map MATH121 between two spectra and we can construct the following chain complex MATH122 whose homology is MATH123.

```
Consider a map MATH121 between two spectra and we can construct the following chain complex MATH122 whose homology is MATH123 .
```

**s122** · `prose#42` · assertion · 19 词元 ⚠ hyphen_affix  

> We encounter MATH124-extension problems when analyzing the homotopy groups through the MATH125-pages of the MATH126-based Adams spectral sequences.

```
We encounter MATH124-extension problems when analyzing the homotopy groups through the MATH125-pages of the MATH126-based Adams spectral sequences .
```

**s123** · `prose#42` · assertion · 12 词元  

> To address these extensions, we introduce the following spectral sequence.

```
To address these extensions , we introduce the following spectral sequence .
```

**s124** · `def:ess` · assertion · 34 词元 ⚠ hyphen_affix  

> For a map MATH127, we define an MATH128-extension spectral sequence (denoted MATH129-ESS) as the spectral sequence derived from filtering the above chain complex according to the Adams filtration on MATH130.

```
For a map MATH127 , we define an MATH128-extension spectral sequence ( denoted MATH129-ESS ) as the spectral sequence derived from filtering the above chain complex according to the Adams filtration on MATH130 .
```

**s125** · `def:ess` · assertion · 24 词元 ⚠ hyphen_affix  

> The MATH131-page of this spectral sequence is isomorphic to the direct sum of MATH132-pages of the Adams spectral sequences of MATH133 and MATH134:

```
The MATH131-page of this spectral sequence is isomorphic to the direct sum of MATH132-pages of the Adams spectral sequences of MATH133 and MATH134 :
```

**s126** · `def:ess` · assertion · 12 词元 ⚠ hyphen_affix  

> MATH135 where the MATH136-differential is induced by MATH137 on the MATH138-pages.

```
MATH135 where the MATH136-differential is induced by MATH137 on the MATH138-pages .
```

**s127** · `def:ess` · assertion · 10 词元  

> Differentials in this spectral sequence has the form MATH139.

```
Differentials in this spectral sequence has the form MATH139 .
```

**s128** · `prose#44` · assertion · 36 词元 ⚠ hyphen_affix  

> To prevent confusion between differentials MATH140 in the Adams spectral sequence of a spectrum MATH141 and those in the MATH142-extension spectral sequence, we denote the latter with a superscript, writing them as MATH143.

```
To prevent confusion between differentials MATH140 in the Adams spectral sequence of a spectrum MATH141 and those in the MATH142-extension spectral sequence , we denote the latter with a superscript , writing them as MATH143 .
```

**s129** · `prose#45` · assertion · 19 词元  

> In the remainder of the paper, we denote by MATH144 the Adams filtration of a map MATH145.

```
In the remainder of the paper , we denote by MATH144 the Adams filtration of a map MATH145 .
```

**s130** · `prose#45` · assertion · 38 词元 ⚠ hyphen_affix、list_syntax  

> Recall that MATH146 if and only if there exist MATH147 composable maps MATH148, each inducing a trivial map in MATH149-homology, such that MATH150 is homotopic to the composition MATH151 (see REF75 for example).

```
Recall that MATH146 if and only if there exist MATH147 composable maps MATH148 , each inducing a trivial map in MATH149-homology , such that MATH150 is homotopic to the composition MATH151 ( see REF75 for example ) .
```

**s131** · `nota:6fb333a2` · definition · 16 词元 ⚠ hyphen_affix、list_syntax  

> Let MATH152 be the subgroup consisting of elements for which the MATH153-extension differentials MATH154 vanish.

```
Let MATH152 be the subgroup consisting of elements for which the MATH153-extension differentials MATH154 vanish .
```

**s132** · `nota:6fb333a2` · definition · 17 词元 ⚠ hyphen_affix、list_syntax  

> Let MATH155 be the subgroup generated by the sum of images of the MATH156-extension differentials MATH157.

```
Let MATH155 be the subgroup generated by the sum of images of the MATH156-extension differentials MATH157 .
```

**s133** · `nota:6fb333a2` · definition · 6 词元  

> We define MATH158 and MATH159.

```
We define MATH158 and MATH159 .
```

**s134** · `nota:6fb333a2` · assertion · 6 词元  

> By definition we have MATH160.

```
By definition we have MATH160 .
```

**s135** · `nota:6fb333a2` · assertion · 9 词元  

> A nonzero MATH161 differential takes the form MATH162.

```
A nonzero MATH161 differential takes the form MATH162 .
```

**s136** · `nota:6fb333a2` · assertion · 21 词元 ⚠ constraint_from_trigger  

> When we write MATH163 for MATH164 and MATH165, it is understood that MATH166 belongs to MATH167, and MATH168.

```
When we write MATH163 for MATH164 and MATH165 , it is understood that MATH166 belongs to MATH167 , and MATH168 .
```

**s137** · `nota:6fb333a2` · assertion · 12 词元  

> Furthermore, we may sometimes write MATH169 for some subgroup MATH170.

```
Furthermore , we may sometimes write MATH169 for some subgroup MATH170 .
```

**s138** · `nota:6fb333a2` · assertion · 8 词元  

> This means that MATH171 for some MATH172.

```
This means that MATH171 for some MATH172 .
```

**s139** · `def:768fba8a` · assertion · 16 词元 ⚠ hyphen_affix  

> We say there is an MATH173-extension from MATH174 to MATH175 if MATH176 in the MATH177-ESS.

```
We say there is an MATH173-extension from MATH174 to MATH175 if MATH176 in the MATH177-ESS .
```

**s140** · `def:768fba8a` · assertion · 21 词元 ⚠ hyphen_affix  

> We say this MATH178-extension is MATH179 if MATH180 is nontrivial in the MATH181-page of the MATH182-ESS, or equivalently MATH183.

```
We say this MATH178-extension is MATH179 if MATH180 is nontrivial in the MATH181-page of the MATH182-ESS , or equivalently MATH183 .
```

**s141** · `def:768fba8a` · assertion · 8 词元  

> Otherwise we refer to it as inessential.

```
Otherwise we refer to it as inessential .
```

**s142** · `notation#48` · assertion · 20 词元 ⚠ constraint_from_trigger  

> For MATH184, we denote by MATH185 the set of all classes in MATH186 that are detected by MATH187.

```
For MATH184 , we denote by MATH185 the set of all classes in MATH186 that are detected by MATH187 .
```

**s143** · `notation#48` · assertion · 24 词元  

> We use MATH188 to refer to a specific class or a general class in MATH189, with the choice understood from the context.

```
We use MATH188 to refer to a specific class or a general class in MATH189 , with the choice understood from the context .
```

**s144** · `prop:8154e6f1/item1` · assertion · 28 词元 ⚠ hyphen_affix  

> There is an MATH190-extension from MATH191 to MATH192, i.e., MATH193 in the MATH194-ESS if and only if there is a class MATH195 such that MATH196.

```
There is an MATH190-extension from MATH191 to MATH192 , i.e. , MATH193 in the MATH194-ESS if and only if there is a class MATH195 such that MATH196 .
```

**s145** · `prop:8154e6f1/item2` · assertion · 40 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> An MATH197-extension from MATH198 to MATH199 is inessential, i.e., MATH200 is trivial in the MATH201-page of the MATH202-ESS if and only if there exists an element MATH203 for MATH204 such that we have an essential differential MATH205.

```
An MATH197-extension from MATH198 to MATH199 is inessential , i.e. , MATH200 is trivial in the MATH201-page of the MATH202-ESS if and only if there exists an element MATH203 for MATH204 such that we have an essential differential MATH205 .
```

**s146** · `prop:8154e6f1/item2` · assertion · 17 词元 ⚠ relation_chain  

> Equivalently, there exists a class MATH206 with AFMATH207AFMATH208, such that MATH209.

```
Equivalently , there exists a class MATH206 with AFMATH 207 AFMATH 208 , such that MATH209 .
```

**s147** · `prop:8154e6f1/item3` · assumption · 13 词元 ⚠ hyphen_affix  

> Suppose we have an MATH210-extension from MATH211 to both MATH212 and MATH213.

```
Suppose we have an MATH210-extension from MATH211 to both MATH212 and MATH213 .
```

**s148** · `prop:8154e6f1/item4` · assertion · 24 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> If MATH214, then MATH215 and there exists an element MATH216 for MATH217 such that we have an essential differential MATH218 in MATH219-ESS.

```
If MATH214 , then MATH215 and there exists an element MATH216 for MATH217 such that we have an essential differential MATH218 in MATH219-ESS .
```

**s149** · `prop:8154e6f1/item4` · assertion · 17 词元 ⚠ relation_chain  

> Equivalently, there exists a class MATH220 with AFMATH221AFMATH222, such that MATH223.

```
Equivalently , there exists a class MATH220 with AFMATH 221 AFMATH 222 , such that MATH223 .
```

**s150** · `prop:8154e6f1/item5` · assertion · 13 词元 ⚠ hyphen_affix  

> If MATH224, then the MATH225-extension from MATH226 to MATH227 is inessential.

```
If MATH224 , then the MATH225-extension from MATH226 to MATH227 is inessential .
```

**s151** · `proof#50` · assertion · 18 词元  

> Part (1) is straightforward from the setup of the extension spectral sequence and Definition REF76.

```
Part ( 1 ) is straightforward from the setup of the extension spectral sequence and Definition REF76 .
```

**s152** · `proof#50` · assertion · 15 词元  

> Parts (2) and (3) follow from Part (1).

```
Parts ( 2 ) and ( 3 ) follow from Part ( 1 ) .
```

**s153** · `corollary#51` · assertion · 14 词元 ⚠ constraint_from_trigger  

> If the Adams filtration of MATH228 is MATH229, then MATH230 for MATH231.

```
If the Adams filtration of MATH228 is MATH229 , then MATH230 for MATH231 .
```

**s154** · `proof#52` · assertion · 22 词元  

> When MATH232, it is clear that MATH233, which means that for any MATH234 and MATH235, we have MATH236.

```
When MATH232 , it is clear that MATH233 , which means that for any MATH234 and MATH235 , we have MATH236 .
```

**s155** · `proof#52` · assertion · 33 词元 ⚠ hyphen_affix、relation_chain  

> Since MATH237, we know that there exist MATH238 maps MATH239 such that each MATH240 induces trivial map in MATH241-homology (hence MATH242) and MATH243 is homotopic to the composition MATH244.

```
Since MATH237 , we know that there exist MATH238 maps MATH239 such that each MATH240 induces trivial map in MATH241-homology ( hence MATH242 ) and MATH243 is homotopic to the composition MATH244 .
```

**s156** · `proof#52` · assertion · 15 词元 ⚠ relation_chain、sentence_end_unclear  

> Then for any MATH245 and MATH246, inductively we have MATH247 MATH248 MATH249 MATH250.

```
Then for any MATH245 and MATH246 , inductively we have MATH247 MATH248 MATH249 MATH250 .
```

**s157** · `proof#52` · assertion · 16 词元 ⚠ constraint_from_trigger  

> By Proposition REF77.(1) this means that MATH251 for any MATH252 and MATH253.

```
By Proposition REF77. ( 1 ) this means that MATH251 for any MATH252 and MATH253 .
```

**s158** · `def:98skj23/item1` · assertion · 40 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> For MATH254, we say that the an MATH255-extension MATH256 has a crossing that hits Adams filtration MATH257 for some MATH258, if there exists an element MATH259 with MATH260 and an MATH261-extension MATH262 for MATH263 such that MATH264.

```
For MATH254 , we say that the an MATH255-extension MATH256 has a crossing that hits Adams filtration MATH257 for some MATH258 , if there exists an element MATH259 with MATH260 and an MATH261-extension MATH262 for MATH263 such that MATH264 .
```

**s159** · `def:98skj23/item2` · assertion · 35 词元 ⚠ constraint_from_trigger、hyphen_affix、relation_chain  

> We say that an MATH265-extension MATH266 has no crossing that hits the range AF MATH267 if there does not exist an element MATH268 with MATH269 and an MATH270-extension MATH271 for MATH272 such that MATH273.

```
We say that an MATH265-extension MATH266 has no crossing that hits the range AF MATH267 if there does not exist an element MATH268 with MATH269 and an MATH270-extension MATH271 for MATH272 such that MATH273 .
```

**s160** · `def:98skj23/item3` · assertion · 21 词元 ⚠ hyphen_affix  

> We say that an MATH274-extension MATH275 has no crossing if it has no crossing that hits the range AFMATH276.

```
We say that an MATH274-extension MATH275 has no crossing if it has no crossing that hits the range AFMATH 276 .
```

**s161** · `remark#54/item1` · assertion · 13 词元 ⚠ hyphen_affix  

> An MATH277-extension MATH278 has no crossing that hits the range AFMATH279.

```
An MATH277-extension MATH278 has no crossing that hits the range AFMATH 279 .
```

**s162** · `remark#54/item2` · assertion · 24 词元 ⚠ constraint_from_trigger、hyphen_affix  

> If for any MATH280 there is an MATH281-extension from MATH282 to some nontrivial MATH283, then AFMATH284 or AFMATH285AFMATH286.

```
If for any MATH280 there is an MATH281-extension from MATH282 to some nontrivial MATH283 , then AFMATH 284 or AFMATH 285 AFMATH 286 .
```

**s163** · `remark#55` · assertion · 19 词元  

> We do not require the crossings in Definition REF78 (1)(2) to be essential.

```
We do not require the crossings in Definition REF78 ( 1 ) ( 2 ) to be essential .
```

**s164** · `remark#55` · assertion · 15 词元  

> A crossing implies the existence of an essential crossing, possibly a shorter one.

```
A crossing implies the existence of an essential crossing , possibly a shorter one .
```

**s165** · `prop:i8r47oe/item1` · assertion · 20 词元 ⚠ hyphen_affix  

> An MATH287-extension from MATH288 to MATH289 has no crossing if and only if for all MATH290 we have MATH291.

```
An MATH287-extension from MATH288 to MATH289 has no crossing if and only if for all MATH290 we have MATH291 .
```

**s166** · `prop:i8r47oe/item2` · assertion · 16 词元 ⚠ hyphen_affix  

> An MATH292-extension MATH293 has no crossing if and only if for all MATH294, MATH295.

```
An MATH292-extension MATH293 has no crossing if and only if for all MATH294 , MATH295 .
```

**s167** · `prop:i8r47oe/item3` · assertion · 13 词元 ⚠ hyphen_affix  

> If MATH296, then all MATH297-differentials have no crossing in the MATH298-ESS.

```
If MATH296 , then all MATH297-differentials have no crossing in the MATH298-ESS .
```

**s168** · `proof#57` · assertion · 8 词元  

> First we prove the only if part.

```
First we prove the only if part .
```

**s169** · `proof#57` · assumption · 17 词元 ⚠ constraint_from_trigger、relation_chain  

> Assume by contradiction that there exists MATH299 such that MATH300 is detected by MATH301 with MATH302.

```
Assume by contradiction that there exists MATH299 such that MATH300 is detected by MATH301 with MATH302 .
```

**s170** · `proof#57` · assertion · 11 词元  

> Then there is an MATH303 extension from MATH304 to MATH305.

```
Then there is an MATH303 extension from MATH304 to MATH305 .
```

**s171** · `proof#57` · assertion · 33 词元  

> By Proposition REF79 (3), MATH306 (if MATH307) or MATH308 (if MATH309) or MATH310 (if MATH311) should be hit by a shorter MATH312 differential.

```
By Proposition REF79 ( 3 ) , MATH306 ( if MATH307 ) or MATH308 ( if MATH309 ) or MATH310 ( if MATH311 ) should be hit by a shorter MATH312 differential .
```

**s172** · `proof#57` · assertion · 22 词元 ⚠ hyphen_affix  

> This shorter differential is a crossing of the MATH313-extension from MATH314 to MATH315 that hits MATH316, which is a contradiction.

```
This shorter differential is a crossing of the MATH313-extension from MATH314 to MATH315 that hits MATH316 , which is a contradiction .
```

**s173** · `proof#57` · assertion · 7 词元  

> Now we prove the if part.

```
Now we prove the if part .
```

**s174** · `proof#57` · assumption · 14 词元 ⚠ hyphen_affix、relation_chain  

> Assume that the MATH317-extension has a crossing from MATH318 to MATH319 with MATH320.

```
Assume that the MATH317-extension has a crossing from MATH318 to MATH319 with MATH320 .
```

**s175** · `proof#57` · assertion · 8 词元  

> Then there exists MATH321 such that MATH322.

```
Then there exists MATH321 such that MATH322 .
```

**s176** · `proof#57` · assertion · 9 词元 ⚠ piecewise、relation_chain  

> Note that MATH323 since MATH324, we have MATH325

```
Note that MATH323 since MATH324 , we have MATH325
```

**s177** · `proof#57` · assertion · 20 词元  

> However, by assumption we should have MATH326 and it is contradictory to the equation above in either case.

```
However , by assumption we should have MATH326 and it is contradictory to the equation above in either case .
```

**s178** · `proof#57` · assertion · 7 词元  

> Hence the main statement is true.

```
Hence the main statement is true .
```

**s179** · `proof#57` · assertion · 24 词元  

> Part (1) (2) are special cases of the main statement and Part (3) holds for degree reasons.

```
Part ( 1 ) ( 2 ) are special cases of the main statement and Part ( 3 ) holds for degree reasons .
```

**s180** · `example#58/item1` · assertion · 17 词元 ⚠ hyphen_affix  

> In the MATH327-ESS, we have the following nonzero differentials - these are the essential MATH328-extensions:

```
In the MATH327-ESS , we have the following nonzero differentials - these are the essential MATH328-extensions :
```

**s181** · `example#58/item2` · assertion · 5 词元  

> MATH329 in AFMATH330,

```
MATH329 in AFMATH 330 ,
```

**s182** · `example#58/item3` · assertion · 5 词元  

> MATH331 in AFMATH332,

```
MATH331 in AFMATH 332 ,
```

**s183** · `example#58/item4` · assertion · 5 词元  

> MATH333 in AFMATH334,

```
MATH333 in AFMATH 334 ,
```

**s184** · `example#58/item5` · assertion · 5 词元  

> MATH335 in AFMATH336.

```
MATH335 in AFMATH 336 .
```

**s185** · `example#58/item6` · assertion · 6 词元 ⚠ hyphen_affix  

> The MATH337-extension MATH338 is inessential.

```
The MATH337-extension MATH338 is inessential .
```

**s186** · `example#58/item6` · assertion · 20 词元 ⚠ hyphen_affix  

> This is a zero differential on the MATH339-page of the MATH340-ESS due to the nonzero MATH341-differential that hits MATH342.

```
This is a zero differential on the MATH339-page of the MATH340-ESS due to the nonzero MATH341-differential that hits MATH342 .
```

**s187** · `example#58/item6` · assertion · 31 词元 ⚠ hyphen_affix  

> Note that although this MATH343-extension is inessential, we still have a class MATH344 such that MATH345, due to the presence of an essential MATH346-extension from MATH347 to MATH348.

```
Note that although this MATH343-extension is inessential , we still have a class MATH344 such that MATH345 , due to the presence of an essential MATH346-extension from MATH347 to MATH348 .
```

**s188** · `example#58/item7` · assertion · 11 词元 ⚠ hyphen_affix  

> The MATH349-extension MATH350 has a crossing that hits AFMATH351.

```
The MATH349-extension MATH350 has a crossing that hits AFMATH 351 .
```

**s189** · `example#58/item7` · assertion · 17 词元  

> In fact, both the essential extension MATH352 and the inessential extension MATH353 are such crossings.

```
In fact , both the essential extension MATH352 and the inessential extension MATH353 are such crossings .
```

**s190** · `example#58/item7` · assertion · 23 词元  

> Due to the existence of a crossing, the following statement is NOT true: For all MATH354, we have MATH355.

```
Due to the existence of a crossing , the following statement is NOT true : For all MATH354 , we have MATH355 .
```

**s191** · `example#58/item7` · assertion · 21 词元 ⚠ hyphen_affix  

> In fact, there exists a class MATH356 such that MATH357 due to the crossing MATH358-extension from MATH359 to MATH360.

```
In fact , there exists a class MATH356 such that MATH357 due to the crossing MATH358-extension from MATH359 to MATH360 .
```

**s192** · `example#58/item8` · assertion · 12 词元 ⚠ hyphen_affix  

> The MATH361-extension MATH362 has no crossing by part (3).

```
The MATH361-extension MATH362 has no crossing by part ( 3 ) .
```

**s193** · `thm:4114f70c/item1` · assertion · 2 词元  

> MATH363,

```
MATH363 ,
```

**s194** · `thm:4114f70c/item2` · assertion · 2 词元  

> MATH364,

```
MATH364 ,
```

**s195** · `thm:4114f70c/item3` · assertion · 17 词元  

> the differential in (1) or the differential in (2) has no crossing,

```
the differential in ( 1 ) or the differential in ( 2 ) has no crossing ,
```

**s196** · `thm:4114f70c/item4` · assertion · 13 词元  

> MATH365, and has no crossing that hits the range AF MATH366,

```
MATH365 , and has no crossing that hits the range AF MATH366 ,
```

**s197** · `thm:4114f70c/item5` · assertion · 7 词元  

> MATH367, and has no crossing.

```
MATH367 , and has no crossing .
```

**s198** · `thm:4114f70c/item6` · assertion · 3 词元  

> Then MATH368.

```
Then MATH368 .
```

**s199** · `thm:4114f70c/item6` · assertion · 5 词元  

> (See Figure REF80.)

```
( See Figure REF80. )
```

**s200** · `proof#60` · assertion · 14 词元  

> First we find a representative MATH369 of MATH370 such that MATH371 and MATH372.

```
First we find a representative MATH369 of MATH370 such that MATH371 and MATH372 .
```

**s201** · `proof#60` · assertion · 46 词元  

> If (1) has no crossing, by (2) we can pick MATH373 such that (REF81) holds; If (2) has no crossing, by (1) we can pick MATH374 such that (REF82) holds.

```
If ( 1 ) has no crossing , by ( 2 ) we can pick MATH373 such that ( REF81 ) holds ; If ( 2 ) has no crossing , by ( 1 ) we can pick MATH374 such that ( REF82 ) holds .
```

**s202** · `proof#60` · assertion · 15 词元  

> In both cases the other equation also holds because of the no crossing condition.

```
In both cases the other equation also holds because of the no crossing condition .
```

**s203** · `proof#60` · assertion · 22 词元  

> By (5), (REF83) and Proposition REF84 (2) we know that MATH375 has AF MATH376.

```
By ( 5 ) , ( REF83 ) and Proposition REF84 ( 2 ) we know that MATH375 has AF MATH376 .
```

**s204** · `proof#60` · assertion · 13 词元 ⚠ hyphen_affix、relation_chain  

> Since the diagram on the Adams MATH377-pages commutes, we have MATH378.

```
Since the diagram on the Adams MATH377-pages commutes , we have MATH378 .
```

**s205** · `proof#60` · assertion · 16 词元  

> Combining with (4), (REF85) and Proposition REF86 we have MATH379.

```
Combining with ( 4 ) , ( REF85 ) and Proposition REF86 we have MATH379 .
```

**s206** · `proof#60` · assertion · 17 词元 ⚠ hyphen_affix  

> Therefore, MATH380 and by (REF87) there is a MATH381-extension from MATH382 to MATH383.

```
Therefore , MATH380 and by ( REF87 ) there is a MATH381-extension from MATH382 to MATH383 .
```

**s207** · `cor:0012nik/item1` · assertion · 2 词元  

> MATH384,

```
MATH384 ,
```

**s208** · `cor:0012nik/item2` · assertion · 2 词元  

> MATH385,

```
MATH385 ,
```

**s209** · `cor:0012nik/item3` · assertion · 17 词元  

> the differential in (1) or the differential in (2) has no crossing,

```
the differential in ( 1 ) or the differential in ( 2 ) has no crossing ,
```

**s210** · `cor:0012nik/item4` · assertion · 7 词元  

> MATH386, and has no crossing.

```
MATH386 , and has no crossing .
```

**s211** · `cor:0012nik/item5` · assertion · 3 词元  

> Then MATH387.

```
Then MATH387 .
```

**s212** · `cor:166dc180/item1` · assertion · 2 词元  

> MATH388,

```
MATH388 ,
```

**s213** · `cor:166dc180/item2` · assertion · 2 词元  

> MATH389,

```
MATH389 ,
```

**s214** · `cor:166dc180/item3` · assertion · 17 词元  

> the differential in (1) or the differential in (2) has no crossing.

```
the differential in ( 1 ) or the differential in ( 2 ) has no crossing .
```

**s215** · `cor:166dc180/item4` · assertion · 3 词元  

> Then MATH390.

```
Then MATH390 .
```

**s216** · `proof#63` · assertion · 13 词元  

> This is a special case of Corollary REF88 when MATH391 and MATH392.

```
This is a special case of Corollary REF88 when MATH391 and MATH392 .
```

**s217** · `cor:290d35ce/item1` · assertion · 2 词元  

> MATH393,

```
MATH393 ,
```

**s218** · `cor:290d35ce/item2` · assertion · 7 词元  

> MATH394, and has no crossing.

```
MATH394 , and has no crossing .
```

**s219** · `cor:290d35ce/item3` · assertion · 3 词元  

> Then MATH395.

```
Then MATH395 .
```

**s220** · `proof#65` · assertion · 13 词元  

> This is a special case of Corollary REF89 when MATH396 and MATH397.

```
This is a special case of Corollary REF89 when MATH396 and MATH397 .
```

**s221** · `cor:e7b20ae2` · assertion · 9 词元 ⚠ diagram  

> Consider a homotopy commutative diagram of spectra MATH398.

```
Consider a homotopy commutative diagram of spectra MATH398 .
```

**s222** · `cor:e7b20ae2` · assumption · 8 词元  

> Assume MATH399 and MATH400 for some MATH401.

```
Assume MATH399 and MATH400 for some MATH401 .
```

**s223** · `cor:e7b20ae2` · assertion · 12 词元 ⚠ hyphen_affix  

> Then MATH402 induces a map from the MATH403-ESS to the MATH404-ESS.

```
Then MATH402 induces a map from the MATH403-ESS to the MATH404-ESS .
```

**s224** · `proof#67` · assertion · 15 词元  

> Since MATH405 and MATH406, we know that MATH407, MATH408 have no crossings.

```
Since MATH405 and MATH406 , we know that MATH407 , MATH408 have no crossings .
```

**s225** · `proof#67` · assertion · 18 词元  

> By Corollary REF90, we have MATH409 and therefore MATH410 induces a map from MATH411 to MATH412.

```
By Corollary REF90 , we have MATH409 and therefore MATH410 induces a map from MATH411 to MATH412 .
```

**s226** · `proof#67` · assertion · 24 词元  

> Inductively we can apply Corollary REF91 again and show that MATH413 induces a map from MATH414 to MATH415 and MATH416 for all MATH417.

```
Inductively we can apply Corollary REF91 again and show that MATH413 induces a map from MATH414 to MATH415 and MATH416 for all MATH417 .
```

**s227** · `cor:aed3d1a4` · assertion · 39 词元 ⚠ constraint_from_trigger、hyphen_affix  

> If the composition MATH418 of two maps MATH419, MATH420 is trivial, and MATH421 for MATH422 and MATH423, then MATH424 is a permanent cycle in the MATH425-ESS, i.e., we have MATH426 for all MATH427.

```
If the composition MATH418 of two maps MATH419 , MATH420 is trivial , and MATH421 for MATH422 and MATH423 , then MATH424 is a permanent cycle in the MATH425-ESS , i.e. , we have MATH426 for all MATH427 .
```

**s228** · `proof#69` · assertion · 13 词元 ⚠ diagram  

> This follows immediately from the following commutative diagram MATH428 and Corollary REF92.

```
This follows immediately from the following commutative diagram MATH428 and Corollary REF92 .
```

**s229** · `proof#69` · assertion · 10 词元  

> There is a second short proof using homotopy groups.

```
There is a second short proof using homotopy groups .
```

**s230** · `proof#69` · assertion · 14 词元  

> By Proposition REF93, we know that there exists MATH429 such that MATH430.

```
By Proposition REF93 , we know that there exists MATH429 such that MATH430 .
```

**s231** · `proof#69` · definition · 7 词元 ⚠ relation_chain  

> Let MATH431 and we have MATH432.

```
Let MATH431 and we have MATH432 .
```

**s232** · `proof#69` · assertion · 8 词元  

> Hence MATH433 is a permanent MATH434 cycle.

```
Hence MATH433 is a permanent MATH434 cycle .
```

**s233** · `prop:cfe810af` · assumption · 20 词元  

> Suppose that the sequence of spectra MATH435 induces a sequence of homotopy groups MATH436 that is exact in MATH437.

```
Suppose that the sequence of spectra MATH435 induces a sequence of homotopy groups MATH436 that is exact in MATH437 .
```

**s234** · `prop:cfe810af` · assertion · 15 词元 ⚠ hyphen_affix  

> Then all permanent cycles in MATH438 of the MATH439-ESS are boundaries in the MATH440-ESS.

```
Then all permanent cycles in MATH438 of the MATH439-ESS are boundaries in the MATH440-ESS .
```

**s235** · `proof#71` · assertion · 32 词元  

> If we consider the following sequence MATH441 and treat it as a chain complex filtered by the Adams filtration, we obtain an extension spectral sequence comprising MATH442 and MATH443 differentials.

```
If we consider the following sequence MATH441 and treat it as a chain complex filtered by the Adams filtration , we obtain an extension spectral sequence comprising MATH442 and MATH443 differentials .
```

**s236** · `proof#71` · assertion · 17 词元  

> The abutment of this spectral sequence, when projected onto the MATH444 component, is zero.

```
The abutment of this spectral sequence , when projected onto the MATH444 component , is zero .
```

**s237** · `proof#71` · assertion · 10 词元 ⚠ hyphen_affix  

> Therefor, all permanent MATH445-cycles are killed by MATH446-differentials.

```
Therefor , all permanent MATH445-cycles are killed by MATH446-differentials .
```

**s238** · `proof#71` · assertion · 9 词元  

> Again we offer another proof via homotopy groups.

```
Again we offer another proof via homotopy groups .
```

**s239** · `proof#71` · assumption · 9 词元  

> Assume that MATH447 is a permanent MATH448 cycle.

```
Assume that MATH447 is a permanent MATH448 cycle .
```

**s240** · `proof#71` · assertion · 16 词元 ⚠ hyphen_affix  

> By the convergence of ESS we know that it detects an MATH449-torsion MATH450 with MATH451.

```
By the convergence of ESS we know that it detects an MATH449-torsion MATH450 with MATH451 .
```

**s241** · `proof#71` · assertion · 10 词元  

> Hence there exists MATH452 such that MATH453 by exactness.

```
Hence there exists MATH452 such that MATH453 by exactness .
```

**s242** · `proof#71` · assumption · 8 词元  

> Assume that MATH454 is detected by MATH455.

```
Assume that MATH454 is detected by MATH455 .
```

**s243** · `proof#71` · assertion · 11 词元  

> Then there exists an MATH456 extension from MATH457 to MATH458.

```
Then there exists an MATH456 extension from MATH457 to MATH458 .
```

**s244** · `prose#72` · assertion · 24 词元  

> Corollary REF94 and Proposition REF95 are particularly useful because they provide numerous potential applications whenever we have a cofiber sequence of the form MATH459

```
Corollary REF94 and Proposition REF95 are particularly useful because they provide numerous potential applications whenever we have a cofiber sequence of the form MATH459
```

**s245** · `prose#72` · assertion · 15 词元  

> These results can also be implemented in a computer program to facilitate their application.

```
These results can also be implemented in a computer program to facilitate their application .
```

### 4. $\mathrm{H}{\mathbb F}_2$-synthetic spectra

101 句，1912 词元。

**s246** · `prose#74` · assertion · 30 词元  

> In Section REF96, we explored classical extension problems in the context of commutative diagrams and cofiber sequences of spectra, framed in terms of the extension spectral sequence.

```
In Section REF96 , we explored classical extension problems in the context of commutative diagrams and cofiber sequences of spectra , framed in terms of the extension spectral sequence .
```

**s247** · `prose#74` · assertion · 32 词元 ⚠ hyphen_affix  

> The power of the extension spectral sequence can be further enhanced by generalizing and applying it to the category of MATH460-synthetic spectra, a topic we will discuss in Section REF97.

```
The power of the extension spectral sequence can be further enhanced by generalizing and applying it to the category of MATH460-synthetic spectra , a topic we will discuss in Section REF97 .
```

**s248** · `prose#75` · assertion · 47 词元 ⚠ hyphen_affix  

> In this section, we recall some recent work of Pstragowski REF98 and Appendix A of Burklund-Hahn-Senger REF99 on MATH461-synthetic spectra, which is strongly motivated by the work of Hu-Kriz-Ormsby REF100, Isaksen REF101, Gheorghe-Wang-Xu REF102, and Gheorghe-Isaksen-Krause-Ricka REF103 on the MATH462-motivic spectra.

```
In this section , we recall some recent work of Pstragowski REF98 and Appendix A of Burklund-Hahn-Senger REF99 on MATH461-synthetic spectra , which is strongly motivated by the work of Hu-Kriz-Ormsby REF100 , Isaksen REF101 , Gheorghe-Wang-Xu REF102 , and Gheorghe-Isaksen-Krause-Ricka REF103 on the MATH462-motivic spectra .
```

**s249** · `prose#75` · assertion · 17 词元 ⚠ hyphen_affix  

> We will specialize some of these results to MATH463-synthetic spectra, refining and highlighting specific properties.

```
We will specialize some of these results to MATH463-synthetic spectra , refining and highlighting specific properties .
```

**s250** · `prose#76` · assertion · 30 词元 ⚠ hyphen_affix  

> The stable, presentable, symmetric monoidal MATH464-category MATH465 of MATH466-synthetic spectra is constructed in REF104, along with a functor MATH467, from the MATH468-category of spectra MATH469.

```
The stable , presentable , symmetric monoidal MATH464-category MATH465 of MATH466-synthetic spectra is constructed in REF104 , along with a functor MATH467 , from the MATH468-category of spectra MATH469 .
```

**s251** · `prose#76` · assertion · 11 词元  

> This functor is lax symmetric monoidal and preserves filtered colimits.

```
This functor is lax symmetric monoidal and preserves filtered colimits .
```

**s252** · `prose#76` · assertion · 10 词元  

> However, MATH470 does not generally preserve cofiber sequences.

```
However , MATH470 does not generally preserve cofiber sequences .
```

**s253** · `prose#76` · assertion · 6 词元  

> Instead, the following holds.

```
Instead , the following holds .
```

**s254** · `prop:1f7950df` · assumption · 10 词元  

> Suppose that MATH471 is a cofiber sequence of spectra.

```
Suppose that MATH471 is a cofiber sequence of spectra .
```

**s255** · `prop:1f7950df` · assertion · 20 词元 ⚠ hyphen_affix  

> Then MATH472 is a cofiber sequence of MATH473-synthetic spectra if and only if MATH474 is a short exact sequence.

```
Then MATH472 is a cofiber sequence of MATH473-synthetic spectra if and only if MATH474 is a short exact sequence .
```

**s256** · `definition#78` · assertion · 12 词元  

> The bigraded spheres MATH475 are the synthetic spectra defined by MATH476.

```
The bigraded spheres MATH475 are the synthetic spectra defined by MATH476 .
```

**s257** · `definition#79` · assertion · 16 词元 ⚠ hyphen_affix、relation_chain  

> The natural comparison map MATH477 in the category of MATH478-synthetic spectra is denoted by MATH479.

```
The natural comparison map MATH477 in the category of MATH478-synthetic spectra is denoted by MATH479 .
```

**s258** · `definition#79` · definition · 9 词元  

> We denote by MATH480 the cofiber of MATH481.

```
We denote by MATH480 the cofiber of MATH481 .
```

**s259** · `definition#79` · assertion · 25 词元 ⚠ mark_dropped  

> In general for synthetic MATH482 the following MATH483 is a natural transformation and by abuse of notation this map is also denoted by MATH484.

```
In general for synthetic MATH482 the following MATH483 is a natural transformation and by abuse of notation this map is also denoted by MATH484 .
```

**s260** · `definition#79` · definition · 14 词元  

> We denote by MATH485 the cofiber of MATH486 which is equivalent to MATH487.

```
We denote by MATH485 the cofiber of MATH486 which is equivalent to MATH487 .
```

**s261** · `remark#80` · assertion · 17 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For every MATH488, MATH489 is an MATH490-object in MATH491 (see REF105 for example).

```
For every MATH488 , MATH489 is an MATH490-object in MATH491 ( see REF105 for example ) .
```

**s262** · `rem:deformation` · assertion · 20 词元  

> The element MATH492 can be viewed as a parameter of a categorical deformation on MATH493 (see REF106).

```
The element MATH492 can be viewed as a parameter of a categorical deformation on MATH493 ( see REF106 ) .
```

**s263** · `rem:deformation` · assertion · 1 词元 ⚠ diagram  

> MATH494

```
MATH494
```

**s264** · `rem:deformation` · assertion · 19 词元  

> Inverting MATH495, the generic fiber is equivalent to the classical category of 2-completed spectra MATH496.

```
Inverting MATH495 , the generic fiber is equivalent to the classical category of 2 - completed spectra MATH496 .
```

**s265** · `rem:deformation` · assertion · 27 词元  

> Modding out by MATH497, the special fiber is equivalent to Hovey's derived category REF107 of comodules over the mod 2 dual Steenrod algebra MATH498.

```
Modding out by MATH497 , the special fiber is equivalent to Hovey 's derived category REF107 of comodules over the mod 2 dual Steenrod algebra MATH498 .
```

**s266** · `rem:deformation` · assertion · 37 词元  

> Historically, this synthetic deformation is motivated by, and analogous to, the motivic deformation conjectured by Isaksen and proven by Gheorghe-Wang-Xu REF108: Specifically, there exists a map MATH499 between p-completed motivic spheres.

```
Historically , this synthetic deformation is motivated by , and analogous to , the motivic deformation conjectured by Isaksen and proven by Gheorghe-Wang-Xu REF108 : Specifically , there exists a map MATH499 between p-completed motivic spheres .
```

**s267** · `rem:deformation` · assertion · 22 词元  

> This element MATH500 can be viewed as a parameter of a categorical deformation on the category of cellular objects over MATH501.

```
This element MATH500 can be viewed as a parameter of a categorical deformation on the category of cellular objects over MATH501 .
```

**s268** · `rem:deformation` · assertion · 1 词元 ⚠ diagram  

> MATH502

```
MATH502
```

**s269** · `rem:deformation` · assertion · 17 词元  

> Inverting MATH503, the generic fiber is equivalent to the classical category of p-completed spectra MATH504.

```
Inverting MATH503 , the generic fiber is equivalent to the classical category of p-completed spectra MATH504 .
```

**s270** · `rem:deformation` · assertion · 23 词元  

> Modding out by MATH505, the special fiber is equivalent to Hovey's derived category of comodules over the Hopf algebroid MATH506.

```
Modding out by MATH505 , the special fiber is equivalent to Hovey 's derived category of comodules over the Hopf algebroid MATH506 .
```

**s271** · `thm:rigid` · assertion · 16 词元 ⚠ hyphen_affix  

> The synthetic Adams spectral sequence for MATH507 MATH508 has an MATH509-page MATH510 with differentials MATH511.

```
The synthetic Adams spectral sequence for MATH507 MATH508 has an MATH509-page MATH510 with differentials MATH511 .
```

**s272** · `thm:rigid` · assertion · 10 词元 ⚠ hyphen_affix  

> Here MATH512 is the classical Adams MATH513-page of MATH514.

```
Here MATH512 is the classical Adams MATH513-page of MATH514 .
```

**s273** · `thm:rigid` · assertion · 20 词元 ⚠ list_syntax  

> An element in MATH515 is viewed as having tridegree MATH516 in MATH517, and MATH518 is in tridegree MATH519.

```
An element in MATH515 is viewed as having tridegree MATH516 in MATH517 , and MATH518 is in tridegree MATH519 .
```

**s274** · `thm:rigid` · assertion · 28 词元 ⚠ hyphen_affix  

> Given a classical Adams differential MATH520, the corresponding synthetic differential is MATH521, which is MATH522-linear, and all synthetic Adams differentials arise in this way.

```
Given a classical Adams differential MATH520 , the corresponding synthetic differential is MATH521 , which is MATH522-linear , and all synthetic Adams differentials arise in this way .
```

**s275** · `remark#83` · assertion · 22 词元 ⚠ hyphen_affix  

> Here, we use a third grading of the synthetic Adams MATH523-page that differs from REF109 but more compatible with REF110.

```
Here , we use a third grading of the synthetic Adams MATH523-page that differs from REF109 but more compatible with REF110 .
```

**s276** · `remark#83` · assertion · 19 词元 ⚠ list_syntax  

> Specifically, we view elements in MATH524 as having tridegree MATH525, instead of MATH526 as in REF111.

```
Specifically , we view elements in MATH524 as having tridegree MATH525 , instead of MATH526 as in REF111 .
```

**s277** · `remark#83` · assertion · 28 词元 ⚠ hyphen_affix  

> This choice ensures that differentials and maps preserve the third degree, which proves convenient for the extension spectral sequence in the MATH527-synthetic category in Section REF112.

```
This choice ensures that differentials and maps preserve the third degree , which proves convenient for the extension spectral sequence in the MATH527-synthetic category in Section REF112 .
```

**s278** · `thm:17e90ac0/item1` · assertion · 2 词元  

> MATH528.

```
MATH528 .
```

**s279** · `thm:17e90ac0/item2` · assertion · 29 词元 ⚠ hyphen_affix、relation_chain  

> If we have a classical Adams differential MATH529 for MATH530, then MATH531 admits a lift to MATH532 whose image under the MATH533-Bockstein MATH534 is equal to MATH535.

```
If we have a classical Adams differential MATH529 for MATH530 , then MATH531 admits a lift to MATH532 whose image under the MATH533-Bockstein MATH534 is equal to MATH535 .
```

**s280** · `remark#85` · assertion · 41 词元 ⚠ hyphen_affix  

> The isomorphism with the MATH536-Bockstein spectral sequence in Theorem REF113 and the correspondence of differentials between the classical and synthetic Adams spectral sequences in Theorem REF114 can be interpreted as manifestations of the rigidity of the synthetic Adams spectral sequence.

```
The isomorphism with the MATH536-Bockstein spectral sequence in Theorem REF113 and the correspondence of differentials between the classical and synthetic Adams spectral sequences in Theorem REF114 can be interpreted as manifestations of the rigidity of the synthetic Adams spectral sequence .
```

**s281** · `remark#85` · assertion · 35 词元  

> This type of rigidity was first observed by Hu-Kriz-Ormsby REF116 and Isaksen REF117 in the context of the motivic Adams-Novikov spectral sequence, and it was utilized extensively in the work of Gheorghe-Wang-Xu REF118.

```
This type of rigidity was first observed by Hu-Kriz-Ormsby REF116 and Isaksen REF117 in the context of the motivic Adams-Novikov spectral sequence , and it was utilized extensively in the work of Gheorghe-Wang-Xu REF118 .
```

**s282** · `remark#85` · assertion · 21 词元  

> Subsequently, Burklund-Xu REF119 uncovered the rigidity of the motivic Cartan-Eilenberg spectral sequence and performed computations based on this property.

```
Subsequently , Burklund-Xu REF119 uncovered the rigidity of the motivic Cartan-Eilenberg spectral sequence and performed computations based on this property .
```

**s283** · `remark#85` · assertion · 13 词元  

> See also REF120, REF121 for applications of this type of rigidity.

```
See also REF120 , REF121 for applications of this type of rigidity .
```

**s284** · `remark#85` · assertion · 37 词元 ⚠ hyphen_affix  

> Together with Remark REF115, MATH537-synthetic spectra can be seen as a categorification of the classical Adams spectral sequence, just as cellular motivic spectra can be viewed a categorification of the classical Adams-Novikov spectral sequence.

```
Together with Remark REF115 , MATH537-synthetic spectra can be seen as a categorification of the classical Adams spectral sequence , just as cellular motivic spectra can be viewed a categorification of the classical Adams-Novikov spectral sequence .
```

**s285** · `notation#86` · assertion · 9 词元  

> Consider the classical Adams spectral sequence of MATH538.

```
Consider the classical Adams spectral sequence of MATH538 .
```

**s286** · `notation#86` · definition · 18 词元 ⚠ list_syntax  

> Let MATH539 denote the subgroups of MATH540 generated by the sum of images of Adams differentials MATH541.

```
Let MATH539 denote the subgroups of MATH540 generated by the sum of images of Adams differentials MATH541 .
```

**s287** · `notation#86` · definition · 15 词元 ⚠ list_syntax  

> Let MATH542 denote the subgroup of MATH543 consisting of elements on which MATH544 vanish.

```
Let MATH542 denote the subgroup of MATH543 consisting of elements on which MATH544 vanish .
```

**s288** · `notation#86` · assertion · 9 词元 ⚠ constraint_from_trigger  

> For MATH545, we define MATH546 and MATH547.

```
For MATH545 , we define MATH546 and MATH547 .
```

**s289** · `notation#86` · assertion · 21 词元 ⚠ constraint_from_trigger  

> For MATH548, let MATH549 be the intersection of all MATH550, and MATH551 be the union of all MATH552.

```
For MATH548 , let MATH549 be the intersection of all MATH550 , and MATH551 be the union of all MATH552 .
```

**s290** · `notation#86` · assertion · 8 词元 ⚠ relation_chain  

> We then have the following inclusions MATH553.

```
We then have the following inclusions MATH553 .
```

**s291** · `notation#86` · assertion · 27 词元  

> In this article, we interpret a classical Adams differential MATH554 as the map MATH555, and follow the pattern in Notation REF122 for writing differentials.

```
In this article , we interpret a classical Adams differential MATH554 as the map MATH555 , and follow the pattern in Notation REF122 for writing differentials .
```

**s292** · `prose#87` · assertion · 9 词元  

> The following two propositions are taken from REF123.

```
The following two propositions are taken from REF123 .
```

**s293** · `prose#87` · assertion · 16 词元  

> Note that our third grading, MATH556, differs from that used in the reference.

```
Note that our third grading , MATH556 , differs from that used in the reference .
```

**s294** · `prop:30e8b746` · assertion · 15 词元 ⚠ hyphen_affix、piecewise、relation_chain  

> The MATH557-page of the synthetic Adams spectral sequence for MATH558 is given by MATH559.

```
The MATH557-page of the synthetic Adams spectral sequence for MATH558 is given by MATH559 .
```

**s295** · `prop:59f111f` · assertion · 17 词元 ⚠ constraint_from_trigger、hyphen_affix、piecewise、relation_chain  

> The MATH560-page of the synthetic Adams spectral sequence for MATH561 for MATH562 is given by MATH563.

```
The MATH560-page of the synthetic Adams spectral sequence for MATH561 for MATH562 is given by MATH563 .
```

**s296** · `notation#90` · assertion · 17 词元  

> For convenience, whenever MATH564 or MATH565, we will define MATH566 as a trivial group.

```
For convenience , whenever MATH564 or MATH565 , we will define MATH566 as a trivial group .
```

**s297** · `notation#90` · assertion · 25 词元  

> This is a bit counterintuitive to the definition of MATH567 and MATH568 but it allows us to consistently express the following MATH569 and MATH570.

```
This is a bit counterintuitive to the definition of MATH567 and MATH568 but it allows us to consistently express the following MATH569 and MATH570 .
```

**s298** · `remark#91` · assertion · 19 词元 ⚠ relation_chain  

> The isomorphisms in Propositions REF124 and REF125 are compatible with the synthetic maps MATH571 and MATH572 for MATH573.

```
The isomorphisms in Propositions REF124 and REF125 are compatible with the synthetic maps MATH571 and MATH572 for MATH573 .
```

**s299** · `remark#91` · assertion · 17 词元  

> The induced map MATH574 corresponds to the quotient map (when all subscripts are positive):

```
The induced map MATH574 corresponds to the quotient map ( when all subscripts are positive ) :
```

**s300** · `remark#91` · assertion · 1 词元  

> MATH575

```
MATH575
```

**s301** · `remark#91` · assertion · 19 词元  

> Similarly, the induced map MATH576 corresponds to the embedding map (when all subscripts are positive):

```
Similarly , the induced map MATH576 corresponds to the embedding map ( when all subscripts are positive ) :
```

**s302** · `remark#91` · assertion · 2 词元  

> MATH577.

```
MATH577 .
```

**s303** · `remark#91` · assertion · 9 词元  

> These data do not extend beyond classical information.

```
These data do not extend beyond classical information .
```

**s304** · `remark#91` · assertion · 23 词元  

> However, when we consider a map MATH578, we can obtain interesting extensions, as will be discussed in Section REF126.

```
However , when we consider a map MATH578 , we can obtain interesting extensions , as will be discussed in Section REF126 .
```

**s305** · `exam:synEinfty` · assertion · 23 词元  

> Consider the first few nonzero differentials in the classical Adams spectral sequence from the 15-stem to the 14-stem:

```
Consider the first few nonzero differentials in the classical Adams spectral sequence from the 15 - stem to the 14 - stem :
```

**s306** · `exam:synEinfty` · assertion · 5 词元 ⚠ relation_chain  

> MATH579, where MATH580.

```
MATH579 , where MATH580 .
```

**s307** · `exam:synEinfty` · assertion · 20 词元 ⚠ hyphen_affix、relation_chain  

> The MATH581-page of the synthetic Adams spectral sequence for MATH582 has the form MATH583, and we have MATH584.

```
The MATH581-page of the synthetic Adams spectral sequence for MATH582 has the form MATH583 , and we have MATH584 .
```

**s308** · `exam:synEinfty` · assertion · 16 词元 ⚠ hyphen_affix、relation_chain  

> The corresponding nonzero synthetic Adams differentials for MATH585 are MATH586, along with their MATH587-multiples.

```
The corresponding nonzero synthetic Adams differentials for MATH585 are MATH586 , along with their MATH587-multiples .
```

**s309** · `exam:synEinfty` · assertion · 28 词元 ⚠ hyphen_affix  

> As a result, the 14-stem of the synthetic MATH588-page is generated by MATH589-free elements MATH590 and MATH591, along with the following MATH592-torsion elements:

```
As a result , the 14 - stem of the synthetic MATH588-page is generated by MATH589-free elements MATH590 and MATH591 , along with the following MATH592-torsion elements :
```

**s310** · `exam:synEinfty` · assertion · 2 词元 ⚠ list_syntax  

> MATH593.

```
MATH593 .
```

**s311** · `exam:synEinfty` · assertion · 20 词元 ⚠ hyphen_affix、relation_chain  

> On the other hand, since MATH594 is a MATH595-cycle, we have MATH596, which matches the description:

```
On the other hand , since MATH594 is a MATH595-cycle , we have MATH596 , which matches the description :
```

**s312** · `exam:synEinfty` · assertion · 2 词元 ⚠ piecewise、relation_chain  

> MATH597.

```
MATH597 .
```

**s313** · `exam:synEinfty` · assertion · 11 词元  

> The element MATH598 detects homotopy classes of MATH599 in MATH600.

```
The element MATH598 detects homotopy classes of MATH599 in MATH600 .
```

**s314** · `exam:synEinfty` · assertion · 28 词元 ⚠ hyphen_affix  

> Due to the presence of the MATH601-free element MATH602 in the synthetic MATH603-page, the element MATH604 also detects homotopy classes in MATH605, but with MATH606.

```
Due to the presence of the MATH601-free element MATH602 in the synthetic MATH603-page , the element MATH604 also detects homotopy classes in MATH605 , but with MATH606 .
```

**s315** · `exam:synEinfty` · assertion · 25 词元 ⚠ hyphen_affix  

> This illustrates why it is more convenient to describe the MATH607-page as in Proposition REF127, rather than in terms of synthetic homotopy groups.

```
This illustrates why it is more convenient to describe the MATH607-page as in Proposition REF127 , rather than in terms of synthetic homotopy groups .
```

**s316** · `exam:synEinfty` · assertion · 29 词元 ⚠ list_syntax  

> As a comparison, the only nonzero synthetic Adams differential in the 14-stem for MATH608 is MATH609, and the elements MATH610 are all permanent cycles.

```
As a comparison , the only nonzero synthetic Adams differential in the 14 - stem for MATH608 is MATH609 , and the elements MATH610 are all permanent cycles .
```

**s317** · `exam:synEinfty` · assertion · 27 词元 ⚠ list_syntax、relation_chain  

> For MATH611, the nonzero synthetic Adams differentials in the 14-stem are MATH612, MATH613, and the elements MATH614 are all permanent cycles.

```
For MATH611 , the nonzero synthetic Adams differentials in the 14 - stem are MATH612 , MATH613 , and the elements MATH614 are all permanent cycles .
```

**s318** · `exam:synEinfty` · assertion · 12 词元  

> These results can be compared with the statements in Proposition REF128.

```
These results can be compared with the statements in Proposition REF128 .
```

**s319** · `prop:ef21f9bc` · assertion · 25 词元 ⚠ diagram  

> If a map MATH615 has Adams filtration MATH616, then there exists a factorization MATH617 where MATH618 is called a synthetic lift of MATH619.

```
If a map MATH615 has Adams filtration MATH616 , then there exists a factorization MATH617 where MATH618 is called a synthetic lift of MATH619 .
```

**s320** · `prose#94` · assertion · 13 词元  

> In Proposition REF129 the map MATH620 can be also factorized as follows:

```
In Proposition REF129 the map MATH620 can be also factorized as follows :
```

**s321** · `prose#94` · assertion · 1 词元 ⚠ diagram  

> MATH621

```
MATH621
```

**s322** · `prop:41561db2` · assumption · 23 词元 ⚠ hyphen_affix  

> Suppose that we have a distinguished triangle of spectra MATH622 with MATH623, and consequently a short exact sequence on MATH624-homology MATH625.

```
Suppose that we have a distinguished triangle of spectra MATH622 with MATH623 , and consequently a short exact sequence on MATH624-homology MATH625 .
```

**s323** · `prop:41561db2` · assertion · 14 词元  

> Then there exists a distinguished triangle of synthetic spectra MATH626 such that MATH627.

```
Then there exists a distinguished triangle of synthetic spectra MATH626 such that MATH627 .
```

**s324** · `proof#96` · assertion · 10 词元  

> The proof is contained in the proof of REF130.

```
The proof is contained in the proof of REF130 .
```

**s325** · `remark#97` · assertion · 27 词元 ⚠ hyphen_affix  

> For MATH628 in Proposition REF131, let MATH629 be a synthetic map such that MATH630, then MATH631 is equal to MATH632 up to some MATH633-torsion.

```
For MATH628 in Proposition REF131 , let MATH629 be a synthetic map such that MATH630 , then MATH631 is equal to MATH632 up to some MATH633-torsion .
```

**s326** · `not:fhat/item1` · assertion · 15 词元 ⚠ hyphen_affix  

> if MATH634 induces a trivial map or an injection on MATH635-homology, then MATH636;

```
if MATH634 induces a trivial map or an injection on MATH635-homology , then MATH636 ;
```

**s327** · `not:fhat/item2` · assertion · 11 词元 ⚠ hyphen_affix  

> if MATH637 induces a surjection on MATH638-homology, then MATH639.

```
if MATH637 induces a surjection on MATH638-homology , then MATH639 .
```

**s328** · `prose#99` · assertion · 28 词元  

> With the notation above, we can rewrite Proposition REF132 into the following form which will be used in Theorem REF133 and help us unify different cases.

```
With the notation above , we can rewrite Proposition REF132 into the following form which will be used in Theorem REF133 and help us unify different cases .
```

**s329** · `proposition#100` · assumption · 14 词元  

> Suppose that we have a distinguished triangle of spectra MATH640 such that MATH641.

```
Suppose that we have a distinguished triangle of spectra MATH640 such that MATH641 .
```

**s330** · `proposition#100` · assertion · 27 词元 ⚠ sentence_end_unclear  

> Then we have a distinguished triangle of synthetic spectra MATH642 (For simplicity we often omit the suspensions before maps but keep the suspensions before spectra.)

```
Then we have a distinguished triangle of synthetic spectra MATH642 ( For simplicity we often omit the suspensions before maps but keep the suspensions before spectra. )
```

**s331** · `remark#101` · assertion · 43 词元 ⚠ hyphen_affix  

> When MATH643, it is often more advantageous to work with MATH644 rather than MATH645, as the MATH646-Bockstein spectral sequence for MATH647 corresponds to a modified Adams spectral sequence, which differs from the classical one but may provide additional information.

```
When MATH643 , it is often more advantageous to work with MATH644 rather than MATH645 , as the MATH646-Bockstein spectral sequence for MATH647 corresponds to a modified Adams spectral sequence , which differs from the classical one but may provide additional information .
```

**s332** · `remark#101` · assertion · 47 词元 ⚠ hyphen_affix、implicit_product_or_application  

> On the other hand, given the equivalence MATH648 from Notation REF134, the rigidity Theorems REF135 and REF136 imply that the synthetic Adams spectral sequence for MATH649 is isomorphic to the MATH650-Bockstein spectral sequence, and aligns with the classical Adams spectral sequence for MATH651.

```
On the other hand , given the equivalence MATH648 from Notation REF134 , the rigidity Theorems REF135 and REF136 imply that the synthetic Adams spectral sequence for MATH649 is isomorphic to the MATH650-Bockstein spectral sequence , and aligns with the classical Adams spectral sequence for MATH651 .
```

**s333** · `remark#101` · assertion · 27 词元  

> Since the computational data used in this work is based on the classical Adams spectral sequence, we defer the exploration of MATH652 to future work.

```
Since the computational data used in this work is based on the classical Adams spectral sequence , we defer the exploration of MATH652 to future work .
```

**s334** · `remark#101` · assertion · 22 词元  

> To illustrate this in more detail, consider the example of the synthetic lift MATH653 of MATH654, which has MATH655.

```
To illustrate this in more detail , consider the example of the synthetic lift MATH653 of MATH654 , which has MATH655 .
```

**s335** · `remark#101` · assertion · 8 词元 ⚠ hyphen_affix  

> We can examine several MATH656-multiples of MATH657:

```
We can examine several MATH656-multiples of MATH657 :
```

**s336** · `remark#101` · assertion · 2 词元 ⚠ relation_chain  

> MATH658.

```
MATH658 .
```

**s337** · `remark#101` · assertion · 18 词元  

> Now, consider the synthetic 2-cell complexes formed by taking the cofibers of these maps:

```
Now , consider the synthetic 2 - cell complexes formed by taking the cofibers of these maps :
```

**s338** · `remark#101` · assertion · 2 词元 ⚠ relation_chain  

> MATH659.

```
MATH659 .
```

**s339** · `remark#101` · assertion · 18 词元  

> The rigidity Theorems REF137 and REF138 apply only to MATH660, as it is equivalent to MATH661.

```
The rigidity Theorems REF137 and REF138 apply only to MATH660 , as it is equivalent to MATH661 .
```

**s340** · `remark#101` · assertion · 26 词元 ⚠ hyphen_affix  

> In this case, its synthetic Adams MATH662-page is MATH663-free over MATH664; in particular the identity element from the top cell has tridegree MATH665.

```
In this case , its synthetic Adams MATH662-page is MATH663-free over MATH664 ; in particular the identity element from the top cell has tridegree MATH665 .
```

**s341** · `remark#101` · assertion · 26 词元 ⚠ hyphen_affix  

> There is a correspondence of differentials between the classical and synthetic Adams spectral sequence, and a synthetic differential generates MATH666-torsion corresponding to its length.

```
There is a correspondence of differentials between the classical and synthetic Adams spectral sequence , and a synthetic differential generates MATH666-torsion corresponding to its length .
```

**s342** · `remark#101` · assertion · 25 词元 ⚠ hyphen_affix  

> For MATH667 and MATH668, their synthetic Adams MATH669-pages remain MATH670-free, but the identity element from the top cell has tridegree MATH671 respectively.

```
For MATH667 and MATH668 , their synthetic Adams MATH669-pages remain MATH670-free , but the identity element from the top cell has tridegree MATH671 respectively .
```

**s343** · `remark#101` · assertion · 23 词元 ⚠ hyphen_affix、list_syntax  

> As a result, each supports a nonzero Adams MATH672-differential killing MATH673 from the bottom cell when multiplied by MATH674, respectively.

```
As a result , each supports a nonzero Adams MATH672-differential killing MATH673 from the bottom cell when multiplied by MATH674 , respectively .
```

**s344** · `remark#101` · assertion · 13 词元 ⚠ hyphen_affix  

> This leaves no MATH675-torsion, MATH676-torsion and MATH677-torsion in MATH678, respectively.

```
This leaves no MATH675-torsion , MATH676-torsion and MATH677-torsion in MATH678 , respectively .
```

**s345** · `remark#101` · assertion · 41 词元 ⚠ hyphen_affix  

> On the other hand, the MATH679-Bockstein spectral sequences for MATH680 and MATH681 correspond to a modified Adams spectral sequence in the sense of REF139, with the AF of MATH682 "modified" to MATH683 and MATH684, respectively.

```
On the other hand , the MATH679-Bockstein spectral sequences for MATH680 and MATH681 correspond to a modified Adams spectral sequence in the sense of REF139 , with the AF of MATH682 " modified " to MATH683 and MATH684 , respectively .
```

**s346** · `remark#101` · assertion · 25 词元 ⚠ hyphen_affix  

> In particular, the MATH685-page of the MATH686-Bockstein spectral sequence for MATH687, i.e., MATH688, may contain more multiplicative information than MATH689.

```
In particular , the MATH685-page of the MATH686-Bockstein spectral sequence for MATH687 , i.e. , MATH688 , may contain more multiplicative information than MATH689 .
```

### 5. Synthetic Extensions

76 句，1334 词元。

**s347** · `prose#102` · assertion · 15 词元 ⚠ hyphen_affix  

> The extension spectral sequence introduced in Section REF140 can be generalized for MATH690-synthetic spectra.

```
The extension spectral sequence introduced in Section REF140 can be generalized for MATH690-synthetic spectra .
```

**s348** · `prose#102` · assertion · 11 词元 ⚠ hyphen_affix  

> Consider a map MATH691 between two connective finite MATH692-synthetic spectra.

```
Consider a map MATH691 between two connective finite MATH692-synthetic spectra .
```

**s349** · `prose#102` · assertion · 15 词元 ⚠ hyphen_affix  

> By filtering MATH693 using the Adams filtration, we obtain an MATH694-extension spectral sequence:

```
By filtering MATH693 using the Adams filtration , we obtain an MATH694-extension spectral sequence :
```

**s350** · `prose#102` · assertion · 25 词元  

> MATH695 with differential MATH696 where MATH697 and MATH698 are analogous to the notations in Notation REF141, with the addition of an extra degree.

```
MATH695 with differential MATH696 where MATH697 and MATH698 are analogous to the notations in Notation REF141 , with the addition of an extra degree .
```

**s351** · `prose#103` · assertion · 41 词元  

> In fact all the definitions and results in Section REF142 remain valid in this synthetic setting, provided we include the extra weight degree in addition to the topological degree and ensure that all maps also preserve the weight degree.

```
In fact all the definitions and results in Section REF142 remain valid in this synthetic setting , provided we include the extra weight degree in addition to the topological degree and ensure that all maps also preserve the weight degree .
```

**s352** · `prose#103` · assertion · 24 词元  

> For convenience, we will not restate these results here but will occasionally refer to them and apply their synthetic versions when needed.

```
For convenience , we will not restate these results here but will occasionally refer to them and apply their synthetic versions when needed .
```

**s353** · `not:deltaandrho` · assertion · 14 词元  

> There are certain special maps between synthetic spectra that we want to consider.

```
There are certain special maps between synthetic spectra that we want to consider .
```

**s354** · `not:deltaandrho` · assertion · 19 词元 ⚠ hyphen_affix、relation_chain  

> For any MATH699 and a spectrum MATH700, we have the following distinguished triangles of MATH701-synthetic spectra MATH702.

```
For any MATH699 and a spectrum MATH700 , we have the following distinguished triangles of MATH701-synthetic spectra MATH702 .
```

**s355** · `not:deltaandrho` · assertion · 18 词元  

> We simply write MATH703, MATH704 by abuse of notation if MATH705 is understood in the context.

```
We simply write MATH703 , MATH704 by abuse of notation if MATH705 is understood in the context .
```

**s356** · `not:deltaandrho` · assertion · 10 词元  

> When MATH706, this sequence is interpreted as MATH707.

```
When MATH706 , this sequence is interpreted as MATH707 .
```

**s357** · `not:deltaandrho` · assertion · 19 词元  

> Many arguments for finite MATH708 implies the corresponding statement when MATH709 because of MATH710 as shown in REF143.

```
Many arguments for finite MATH708 implies the corresponding statement when MATH709 because of MATH710 as shown in REF143 .
```

**s358** · `not:deltaandrho` · assertion · 27 词元  

> We also note that our grading for the triangulation translation functor is smashing with MATH711, which is consistent with REF144 but is different from REF145.

```
We also note that our grading for the triangulation translation functor is smashing with MATH711 , which is consistent with REF144 but is different from REF145 .
```

**s359** · `prop:9770ae6e` · assertion · 24 词元  

> The only nonzero differentials in the extension spectral sequences for the maps MATH712 and MATH713 from Notation REF146 are the MATH714's:

```
The only nonzero differentials in the extension spectral sequences for the maps MATH712 and MATH713 from Notation REF146 are the MATH714 ' s :
```

**s360** · `prop:9770ae6e` · assertion · 2 词元 ⚠ relation_chain  

> MATH715.

```
MATH715 .
```

**s361** · `prop:9770ae6e` · assertion · 12 词元  

> As a result, these MATH716's have no crossings.

```
As a result , these MATH716 ' s have no crossings .
```

**s362** · `proof#106` · assertion · 26 词元  

> First, we show that the the following sequence is exact in the middle: We apply Proposition REF147 and prove this case by case.

```
First , we show that the the following sequence is exact in the middle : We apply Proposition REF147 and prove this case by case .
```

**s363** · `proof#106` · assertion · 19 词元  

> When MATH717 or MATH718, the middle group MATH719, so the sequence is exact in the middle.

```
When MATH717 or MATH718 , the middle group MATH719 , so the sequence is exact in the middle .
```

**s364** · `proof#106` · assertion · 23 词元 ⚠ relation_chain  

> When MATH720, the sequence is isomorphic to MATH721 which is exact in the middle because the second map is clearly injective.

```
When MATH720 , the sequence is isomorphic to MATH721 which is exact in the middle because the second map is clearly injective .
```

**s365** · `proof#106` · assertion · 23 词元 ⚠ relation_chain  

> When MATH722, the sequence is isomorphic to MATH723 which is exact in the middle because the first map is clearly surjective.

```
When MATH722 , the sequence is isomorphic to MATH723 which is exact in the middle because the first map is clearly surjective .
```

**s366** · `proof#106` · assertion · 16 词元  

> Thus, we have shown that (REF148) is always exact in the middle.

```
Thus , we have shown that ( REF148 ) is always exact in the middle .
```

**s367** · `proof#106` · assertion · 16 词元 ⚠ constraint_from_trigger  

> Combined with Corollary REF149 we conclude that all MATH724, MATH725 are trivial for MATH726.

```
Combined with Corollary REF149 we conclude that all MATH724 , MATH725 are trivial for MATH726 .
```

**s368** · `remark#107` · assertion · 26 词元  

> From the proof above, we see that in (REF150), MATH727 is surjective or trivial, while MATH728 is injective or trivial.

```
From the proof above , we see that in ( REF150 ) , MATH727 is surjective or trivial , while MATH728 is injective or trivial .
```

**s369** · `prose#108` · assertion · 22 词元 ⚠ hyphen_affix  

> However, the MATH729-extension spectral sequence for MATH730 is more complicated, as it encodes classical Adams differentials MATH731 through MATH732.

```
However , the MATH729-extension spectral sequence for MATH730 is more complicated , as it encodes classical Adams differentials MATH731 through MATH732 .
```

**s370** · `remark#109` · assertion · 26 词元  

> For the convenience of readers to check gradings, whenever we write MATH733 for MATH734, MATH735 and MATH736, the following conditions must hold:

```
For the convenience of readers to check gradings , whenever we write MATH733 for MATH734 , MATH735 and MATH736 , the following conditions must hold :
```

**s371** · `remark#109` · assertion · 2 词元 ⚠ relation_chain  

> MATH737.

```
MATH737 .
```

**s372** · `prop:6de7d130/item1` · assertion · 21 词元  

> If MATH738, then we view MATH739 as an element of MATH740, and MATH741 as an element of MATH742.

```
If MATH738 , then we view MATH739 as an element of MATH740 , and MATH741 as an element of MATH742 .
```

**s373** · `prop:6de7d130/item1` · assertion · 11 词元  

> We then have MATH743, which is trivial if MATH744.

```
We then have MATH743 , which is trivial if MATH744 .
```

**s374** · `prop:6de7d130/item2` · assertion · 21 词元  

> If MATH745, then we view MATH746 as an element of MATH747, and MATH748 as an element of MATH749.

```
If MATH745 , then we view MATH746 as an element of MATH747 , and MATH748 as an element of MATH749 .
```

**s375** · `prop:6de7d130/item2` · assertion · 8 词元  

> In this case, we have MATH750.

```
In this case , we have MATH750 .
```

**s376** · `proof#111` · assertion · 25 词元 ⚠ diagram  

> Since MATH751 is the composition of MATH752 and MATH753 as the following MATH754 it suffices to prove the case when MATH755 by Corollary REF151.

```
Since MATH751 is the composition of MATH752 and MATH753 as the following MATH754 it suffices to prove the case when MATH755 by Corollary REF151 .
```

**s377** · `proof#111` · assertion · 11 词元  

> In the rest of the proof we will write MATH756.

```
In the rest of the proof we will write MATH756 .
```

**s378** · `proof#111` · assertion · 18 词元  

> First, we prove by induction on MATH757 that MATH758 when MATH759, and MATH760 when MATH761.

```
First , we prove by induction on MATH757 that MATH758 when MATH759 , and MATH760 when MATH761 .
```

**s379** · `proof#111` · assertion · 28 词元 ⚠ constraint_from_trigger、hyphen_affix  

> (These two expressions coincide when MATH762.) For MATH763, the claim holds since the MATH764-Bockstein spectral sequence is isomorphic to the classical Adams spectral sequence.

```
( These two expressions coincide when MATH762. ) For MATH763 , the claim holds since the MATH764-Bockstein spectral sequence is isomorphic to the classical Adams spectral sequence .
```

**s380** · `proof#111` · assertion · 11 词元 ⚠ constraint_from_trigger  

> Now, assume MATH765 and the claim holds for MATH766.

```
Now , assume MATH765 and the claim holds for MATH766 .
```

**s381** · `proof#111` · assertion · 6 词元  

> Consider the following commutative diagram.

```
Consider the following commutative diagram .
```

**s382** · `proof#111` · assertion · 1 词元 ⚠ diagram  

> MATH767

```
MATH767
```

**s383** · `proof#111` · assertion · 11 词元 ⚠ relation_chain  

> By Corollary REF152, if MATH768, we have MATH769.

```
By Corollary REF152 , if MATH768 , we have MATH769 .
```

**s384** · `proof#111` · assertion · 18 词元 ⚠ hyphen_affix  

> If MATH770, MATH771 can be viewed as an element of the MATH772-pages of MATH773 or MATH774.

```
If MATH770 , MATH771 can be viewed as an element of the MATH772-pages of MATH773 or MATH774 .
```

**s385** · `proof#111` · assertion · 24 词元 ⚠ relation_chain  

> We then have MATH775 which implies MATH776, since MATH777 and hence the indeterminacy MATH778 introduced by dividing MATH779 is contained in MATH780.

```
We then have MATH775 which implies MATH776 , since MATH777 and hence the indeterminacy MATH778 introduced by dividing MATH779 is contained in MATH780 .
```

**s386** · `proof#111` · assertion · 14 词元  

> The induction for (REF153) and (REF154) is now complete.

```
The induction for ( REF153 ) and ( REF154 ) is now complete .
```

**s387** · `proof#111` · assertion · 21 词元  

> We will show that MATH781 in both equations are actually equal to the sum of images of MATH782 through MATH783.

```
We will show that MATH781 in both equations are actually equal to the sum of images of MATH782 through MATH783 .
```

**s388** · `proof#111` · assertion · 16 词元 ⚠ relation_chain  

> Consider any MATH784 and assume that MATH785 is an essential classical Adams differential for MATH786.

```
Consider any MATH784 and assume that MATH785 is an essential classical Adams differential for MATH786 .
```

**s389** · `proof#111` · assertion · 25 词元  

> If MATH787, using (REF155), we have MATH788, and if MATH789, using (REF156), we have MATH790.

```
If MATH787 , using ( REF155 ) , we have MATH788 , and if MATH789 , using ( REF156 ) , we have MATH790 .
```

**s390** · `proof#111` · assertion · 12 词元  

> Notice that the extra indeterminacy here is MATH791 instead of MATH792.

```
Notice that the extra indeterminacy here is MATH791 instead of MATH792 .
```

**s391** · `proof#111` · assertion · 19 词元  

> By induction on MATH793, this shows that MATH794 equals the sum of images of MATH795 through MATH796.

```
By induction on MATH793 , this shows that MATH794 equals the sum of images of MATH795 through MATH796 .
```

**s392** · `proof#111` · assertion · 18 词元  

> Therefore, we can omit MATH797 and simply write MATH798 when MATH799, and MATH800 when MATH801.

```
Therefore , we can omit MATH797 and simply write MATH798 when MATH799 , and MATH800 when MATH801 .
```

**s393** · `remark#112` · assertion · 11 词元  

> The MATH802 we calculated in Proposition REF157 may be inessential.

```
The MATH802 we calculated in Proposition REF157 may be inessential .
```

**s394** · `cor:2a636737` · assertion · 25 词元 ⚠ list_syntax、relation_chain  

> For MATH803 in Proposition REF158 we always have MATH804 if MATH805 and MATH806 (the differential is trivial if MATH807 exceeds this range).

```
For MATH803 in Proposition REF158 we always have MATH804 if MATH805 and MATH806 ( the differential is trivial if MATH807 exceeds this range ) .
```

**s395** · `rmk:qvoewfj` · assertion · 41 词元  

> As indicated in the proof, the right-hand side of equation (REF159) (considered as a subset of MATH808) is a coset of MATH809 which is the same as the value of the classical Adams differential MATH810.

```
As indicated in the proof , the right-hand side of equation ( REF159 ) ( considered as a subset of MATH808 ) is a coset of MATH809 which is the same as the value of the classical Adams differential MATH810 .
```

**s396** · `rmk:qvoewfj` · assertion · 15 词元  

> This implies that the equation (REF160) holds if and only if MATH811.

```
This implies that the equation ( REF160 ) holds if and only if MATH811 .
```

**s397** · `rmk:qvoewfj` · assertion · 14 词元 ⚠ hyphen_affix  

> Therefore the MATH812-ESS encodes the same information as the classical Adams spectral sequence.

```
Therefore the MATH812-ESS encodes the same information as the classical Adams spectral sequence .
```

**s398** · `example#115` · assertion · 21 词元  

> We continue the discussion from Example REF161 regarding the implications of the classical Adams differentials in the 14-stem:

```
We continue the discussion from Example REF161 regarding the implications of the classical Adams differentials in the 14 - stem :
```

**s399** · `example#115` · assertion · 2 词元 ⚠ relation_chain  

> MATH813.

```
MATH813 .
```

**s400** · `example#115` · assertion · 36 词元 ⚠ constraint_from_trigger、hyphen_affix  

> The reader is advised to begin by identifying the elements on the MATH814-pages of the synthetic Adams spectral sequences for MATH815 and MATH816 for MATH817 in the relevant tridegrees, as illustrated in Example REF162.

```
The reader is advised to begin by identifying the elements on the MATH814-pages of the synthetic Adams spectral sequences for MATH815 and MATH816 for MATH817 in the relevant tridegrees , as illustrated in Example REF162 .
```

**s401** · `example#115` · assertion · 7 词元 ⚠ relation_chain  

> For MATH818, we have MATH819.

```
For MATH818 , we have MATH819 .
```

**s402** · `example#115` · assertion · 6 词元 ⚠ relation_chain  

> For MATH820, we have MATH821

```
For MATH820 , we have MATH821
```

**s403** · `example#115` · assertion · 7 词元 ⚠ relation_chain  

> For MATH822, we have MATH823.

```
For MATH822 , we have MATH823 .
```

**s404** · `def:classicalcrossdiff` · assumption · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> Suppose MATH824 and MATH825, where MATH826.

```
Suppose MATH824 and MATH825 , where MATH826 .
```

**s405** · `def:classicalcrossdiff` · assertion · 23 词元 ⚠ hyphen_affix、relation_chain  

> A crossing of MATH827 on the MATH828-page refers to an essential Adams differential MATH829, where MATH830, with MATH831 and MATH832.

```
A crossing of MATH827 on the MATH828-page refers to an essential Adams differential MATH829 , where MATH830 , with MATH831 and MATH832 .
```

**s406** · `def:classicalcrossdiff` · assertion · 4 词元  

> See Figure REF163.

```
See Figure REF163 .
```

**s407** · `remark#117` · assertion · 13 词元  

> The crossing defined here is opposite to crossings in Moss's theorem.

```
The crossing defined here is opposite to crossings in Moss 's theorem .
```

**s408** · `prose#118` · assertion · 18 词元 ⚠ hyphen_affix  

> The emphasis on a crossing occurring "on the MATH833-page" in Definition REF164 may seem counter-intuitive.

```
The emphasis on a crossing occurring " on the MATH833-page " in Definition REF164 may seem counter-intuitive .
```

**s409** · `prose#118` · assertion · 14 词元  

> However, this is clarified in Proposition REF165 and Example REF166 that follow.

```
However , this is clarified in Proposition REF165 and Example REF166 that follow .
```

**s410** · `prop:cross-dr-En` · assertion · 24 词元 ⚠ hyphen_affix  

> The Adams differential MATH834 has a crossing on the MATH835-page if and only if the corresponding MATH836-extension MATH837 for MATH838 has a crossing.

```
The Adams differential MATH834 has a crossing on the MATH835-page if and only if the corresponding MATH836-extension MATH837 for MATH838 has a crossing .
```

**s411** · `proof#120` · assertion · 27 词元 ⚠ relation_chain  

> By Propositions REF167, REF168 and REF169, a crossing of MATH839 takes the form MATH840, where MATH841, MATH842, MATH843, and MATH844.

```
By Propositions REF167 , REF168 and REF169 , a crossing of MATH839 takes the form MATH840 , where MATH841 , MATH842 , MATH843 , and MATH844 .
```

**s412** · `proof#120` · assertion · 17 词元  

> By Corollary REF170, we see that this crossing corresponds to the classical Adams differential MATH845.

```
By Corollary REF170 , we see that this crossing corresponds to the classical Adams differential MATH845 .
```

**s413** · `nocrossE2` · assertion · 25 词元 ⚠ hyphen_affix、relation_chain  

> From Definition REF171, it immediately follows that there are no crossings of any differential on the MATH846-page, as this would require MATH847.

```
From Definition REF171 , it immediately follows that there are no crossings of any differential on the MATH846-page , as this would require MATH847 .
```

**s414** · `nocrossE2` · assertion · 18 词元 ⚠ hyphen_affix  

> According to Proposition REF172, this reflects the fact that MATH848-extensions have no crossings for degree reasons.

```
According to Proposition REF172 , this reflects the fact that MATH848-extensions have no crossings for degree reasons .
```

**s415** · `exam:classcrossdiff/item1` · assertion · 16 词元  

> For the map MATH849, the differential MATH850 is a crossing for the differential MATH851.

```
For the map MATH849 , the differential MATH850 is a crossing for the differential MATH851 .
```

**s416** · `exam:classcrossdiff/item2` · assertion · 16 词元  

> For the map MATH852, the differential MATH853 is a crossing for the differential MATH854.

```
For the map MATH852 , the differential MATH853 is a crossing for the differential MATH854 .
```

**s417** · `exam:classcrossdiff/item2` · assertion · 19 词元  

> In both cases (1) and (2), the target elements have the same weight.

```
In both cases ( 1 ) and ( 2 ) , the target elements have the same weight .
```

**s418** · `exam:classcrossdiff/item3` · assertion · 22 词元  

> In comparison, for the map MATH855, we have the differential MATH856, which does not have any crossing differential.

```
In comparison , for the map MATH855 , we have the differential MATH856 , which does not have any crossing differential .
```

**s419** · `exam:classcrossdiff/item3` · assertion · 21 词元 ⚠ hyphen_affix  

> The only differential whose target resides in the same MATH857-bidegree is MATH858, but its target has a different weight.

```
The only differential whose target resides in the same MATH857-bidegree is MATH858 , but its target has a different weight .
```

**s420** · `exam:classcrossdiff/item4` · assertion · 25 词元 ⚠ constraint_from_trigger  

> For later pages, specifically for MATH859, and considering the synthetic spectrum MATH860, there is still a crossing for the differential MATH861.

```
For later pages , specifically for MATH859 , and considering the synthetic spectrum MATH860 , there is still a crossing for the differential MATH861 .
```

**s421** · `exam:classcrossdiff/item4` · assertion · 23 词元 ⚠ hyphen_affix  

> However, the element MATH862 itself does not survive to the synthetic Adams MATH863-page, as it supports a nonzero Adams differential:

```
However , the element MATH862 itself does not survive to the synthetic Adams MATH863-page , as it supports a nonzero Adams differential :
```

**s422** · `exam:classcrossdiff/item4` · assertion · 2 词元  

> MATH864.

```
MATH864 .
```

### 6. Extensions on a classical $E_r$-page

74 句，1167 词元。

**s423** · `prose#124` · assertion · 32 词元 ⚠ hyphen_affix  

> To state the Generalized Leibniz Rule in terms of the classical Adams spectral sequence, we need to define MATH865-extensions not only on homotopy groups but on the MATH866-page as well.

```
To state the Generalized Leibniz Rule in terms of the classical Adams spectral sequence , we need to define MATH865-extensions not only on homotopy groups but on the MATH866-page as well .
```

**s424** · `notation#125` · assertion · 18 词元  

> For a map between classical spectra MATH867, consider the associated synthetic map from Notation REF173 MATH868.

```
For a map between classical spectra MATH867 , consider the associated synthetic map from Notation REF173 MATH868 .
```

**s425** · `notation#125` · assertion · 15 词元 ⚠ relation_chain  

> For any MATH869, we denote the following mod MATH870 reduction maps by MATH871:

```
For any MATH869 , we denote the following mod MATH870 reduction maps by MATH871 :
```

**s426** · `notation#125` · assertion · 2 词元  

> MATH872.

```
MATH872 .
```

**s427** · `prose#126` · assertion · 10 词元 ⚠ hyphen_affix、relation_chain  

> The MATH873-page of the MATH874-ESS is isomorphic to MATH875.

```
The MATH873-page of the MATH874-ESS is isomorphic to MATH875 .
```

**s428** · `prose#126` · assertion · 20 词元  

> A nontrivial MATH876 differential can be interpreted as a map from the subgroup MATH877 to the quotient group MATH878.

```
A nontrivial MATH876 differential can be interpreted as a map from the subgroup MATH877 to the quotient group MATH878 .
```

**s429** · `prose#126` · assertion · 11 词元 ⚠ relation_chain  

> The differential MATH879 is trivial for degree reasons when MATH880.

```
The differential MATH879 is trivial for degree reasons when MATH880 .
```

**s430** · `def:6c076a33` · definition · 8 词元 ⚠ constraint_from_trigger、relation_chain  

> Let MATH881 and MATH882 for some MATH883.

```
Let MATH881 and MATH882 for some MATH883 .
```

**s431** · `def:6c076a33` · assertion · 55 词元 ⚠ constraint_from_trigger、hyphen_affix、mark_dropped  

> We say that there is an MATH884-extension from MATH885 to MATH886, denoted by MATH887 if there exists a synthetic MATH888-extension MATH889 where MATH890 is viewed as an element of the subgroup (REF174) with MATH891, and MATH892 is viewed as an element of the quotient group (REF175) with MATH893.

```
We say that there is an MATH884-extension from MATH885 to MATH886 , denoted by MATH887 if there exists a synthetic MATH888-extension MATH889 where MATH890 is viewed as an element of the subgroup ( REF174 ) with MATH891 , and MATH892 is viewed as an element of the quotient group ( REF175 ) with MATH893 .
```

**s432** · `def:6c076a33` · assertion · 28 词元 ⚠ hyphen_affix  

> We say that this MATH894-extension in (REF176) is essential if the corresponding synthetic MATH895-extension in (REF177) is an essential differential in the MATH896-ESS.

```
We say that this MATH894-extension in ( REF176 ) is essential if the corresponding synthetic MATH895-extension in ( REF177 ) is an essential differential in the MATH896-ESS .
```

**s433** · `def:6c076a33` · assertion · 14 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH897, we similar define an MATH898-extension using the corresponding synthetic MATH899-extension.

```
For MATH897 , we similar define an MATH898-extension using the corresponding synthetic MATH899-extension .
```

**s434** · `def:fErextess` · assertion · 9 词元 ⚠ hyphen_affix  

> Consider an MATH900-extension MATH901 in (REF178).

```
Consider an MATH900-extension MATH901 in ( REF178 ) .
```

**s435** · `def:fErextess` · assertion · 24 词元  

> The element MATH902 should be interpreted as a coset with indeterminacy given by MATH903, plus the sum of images of MATH904 differentials.

```
The element MATH902 should be interpreted as a coset with indeterminacy given by MATH903 , plus the sum of images of MATH904 differentials .
```

**s436** · `def:fErextess` · assertion · 12 词元 ⚠ hyphen_affix  

> This MATH905-extension is essential if this coset does not contain 0.

```
This MATH905-extension is essential if this coset does not contain 0 .
```

**s437** · `exam:extonEn/item1` · assertion · 3 词元  

> Consider MATH906.

```
Consider MATH906 .
```

**s438** · `exam:extonEn/item1` · assertion · 5 词元 ⚠ hyphen_affix  

> We have an MATH907-extension:

```
We have an MATH907-extension :
```

**s439** · `exam:extonEn/item1` · assertion · 7 词元 ⚠ constraint_from_trigger  

> MATH908, where MATH909 and MATH910.

```
MATH908 , where MATH909 and MATH910 .
```

**s440** · `exam:extonEn/item1` · assertion · 36 词元 ⚠ hyphen_affix  

> In fact, the classical homotopy class MATH911 is detected by MATH912 with MATH913 in Ext, and this MATH914-extension simply states that, in Ext, the product of MATH915 by MATH916 is MATH917.

```
In fact , the classical homotopy class MATH911 is detected by MATH912 with MATH913 in Ext , and this MATH914-extension simply states that , in Ext , the product of MATH915 by MATH916 is MATH917 .
```

**s441** · `exam:extonEn/item2` · assertion · 14 词元 ⚠ hyphen_affix  

> For the same map MATH918 as in MATH919, we have an MATH920-extension:

```
For the same map MATH918 as in MATH919 , we have an MATH920-extension :
```

**s442** · `exam:extonEn/item2` · assertion · 7 词元  

> MATH921, where MATH922 and MATH923.

```
MATH921 , where MATH922 and MATH923 .
```

**s443** · `exam:extonEn/item2` · assertion · 17 词元 ⚠ hyphen_affix  

> By definition, MATH924, detected by MATH925 in tridegree MATH926 of the synthetic Adams MATH927-page.

```
By definition , MATH924 , detected by MATH925 in tridegree MATH926 of the synthetic Adams MATH927-page .
```

**s444** · `exam:extonEn/item2` · assertion · 17 词元 ⚠ hyphen_affix  

> This MATH928-extension states that for the synthetic map MATH929, there exists a synthetic MATH930-extension MATH931.

```
This MATH928-extension states that for the synthetic map MATH929 , there exists a synthetic MATH930-extension MATH931 .
```

**s445** · `exam:extonEn/item2` · assertion · 43 词元 ⚠ hyphen_affix  

> This is equivalent to the existence of a synthetic homotopy class MATH932 in MATH933, detected by MATH934 on the synthetic Adams MATH935-page, that maps to the unique class MATH936 in MATH937, detected by MATH938 on the synthetic Adams MATH939-page.

```
This is equivalent to the existence of a synthetic homotopy class MATH932 in MATH933 , detected by MATH934 on the synthetic Adams MATH935-page , that maps to the unique class MATH936 in MATH937 , detected by MATH938 on the synthetic Adams MATH939-page .
```

**s446** · `exam:extonEn/item2` · assertion · 8 词元  

> In other words, we have MATH940.

```
In other words , we have MATH940 .
```

**s447** · `exam:extonEn/item2` · assertion · 19 词元 ⚠ hyphen_affix  

> We will justify this MATH941-extension later on in Example REF179 using the Generalized Mahowald Trick, Theorem REF180.

```
We will justify this MATH941-extension later on in Example REF179 using the Generalized Mahowald Trick , Theorem REF180 .
```

**s448** · `exam:extonEn/item3` · assertion · 15 词元 ⚠ hyphen_affix  

> For the same map MATH942 as in MATH943, we also have an MATH944-extension:

```
For the same map MATH942 as in MATH943 , we also have an MATH944-extension :
```

**s449** · `exam:extonEn/item3` · assertion · 2 词元  

> MATH945.

```
MATH945 .
```

**s450** · `exam:extonEn/item3` · assertion · 32 词元  

> This is equivalent of saying that the relation in MATH946 from MATH947, can be lifted to a relation MATH948, for some classes MATH949 in MATH950 and MATH951 in MATH952.

```
This is equivalent of saying that the relation in MATH946 from MATH947 , can be lifted to a relation MATH948 , for some classes MATH949 in MATH950 and MATH951 in MATH952 .
```

**s451** · `exam:extonEn/item3` · assertion · 23 词元 ⚠ hyphen_affix  

> We will justify this MATH953-extension later on in Example REF181 using Corollary REF182, which allows us to stretch extensions across pages.

```
We will justify this MATH953-extension later on in Example REF181 using Corollary REF182 , which allows us to stretch extensions across pages .
```

**s452** · `exam:extonEn/item4` · assertion · 3 词元  

> Consider MATH954.

```
Consider MATH954 .
```

**s453** · `exam:extonEn/item4` · assertion · 5 词元 ⚠ hyphen_affix  

> We have an MATH955-extension:

```
We have an MATH955-extension :
```

**s454** · `exam:extonEn/item4` · assertion · 2 词元  

> MATH956.

```
MATH956 .
```

**s455** · `exam:extonEn/item4` · assertion · 17 词元 ⚠ hyphen_affix  

> By definition, MATH957, detected by MATH958 in tridegree MATH959 of the synthetic Adams MATH960-page.

```
By definition , MATH957 , detected by MATH958 in tridegree MATH959 of the synthetic Adams MATH960-page .
```

**s456** · `exam:extonEn/item4` · assertion · 11 词元  

> We remark that there is a relation MATH961 in MATH962.

```
We remark that there is a relation MATH961 in MATH962 .
```

**s457** · `exam:extonEn/item4` · assertion · 26 词元 ⚠ hyphen_affix  

> For the synthetic map MATH963, this MATH964-extension is equivalent to the existence of a synthetic homotopy class MATH965 in MATH966, such that MATH967.

```
For the synthetic map MATH963 , this MATH964-extension is equivalent to the existence of a synthetic homotopy class MATH965 in MATH966 , such that MATH967 .
```

**s458** · `exam:extonEn/item4` · assertion · 31 词元 ⚠ hyphen_affix  

> In fact, by inspection, we learn that MATH968, generated by MATH969, which is an MATH970-multiple of a class MATH971 in a higher Adams filtration than MATH972.

```
In fact , by inspection , we learn that MATH968 , generated by MATH969 , which is an MATH970-multiple of a class MATH971 in a higher Adams filtration than MATH972 .
```

**s459** · `exam:extonEn/item4` · assertion · 12 词元 ⚠ hyphen_affix  

> Therefore, there exists a class MATH973 whose MATH974-multiple is zero.

```
Therefore , there exists a class MATH973 whose MATH974-multiple is zero .
```

**s460** · `exam:extonEn/item4` · assertion · 10 词元 ⚠ hyphen_affix  

> In other words, we have an essential MATH975-extension:

```
In other words , we have an essential MATH975-extension :
```

**s461** · `exam:extonEn/item4` · assertion · 10 词元 ⚠ hyphen_affix  

> MATH976, which makes the following alternative MATH977-extension inessential:

```
MATH976 , which makes the following alternative MATH977-extension inessential :
```

**s462** · `exam:extonEn/item4` · assertion · 2 词元  

> MATH978.

```
MATH978 .
```

**s463** · `def:41d51149` · assertion · 63 词元 ⚠ hyphen_affix、relation_chain、sentence_end_unclear  

> A crossing of the MATH979-extension MATH980 in (REF183) is defined as an essential MATH981-extension from some MATH982 to MATH983 (where MATH984 denotes the difference of sets and it means that MATH985 should survive to the classical Adams MATH986 page while it should not be hit by an Adams differential of length at most MATH987) for MATH988 and MATH989.

```
A crossing of the MATH979-extension MATH980 in ( REF183 ) is defined as an essential MATH981-extension from some MATH982 to MATH983 ( where MATH984 denotes the difference of sets and it means that MATH985 should survive to the classical Adams MATH986 page while it should not be hit by an Adams differential of length at most MATH987 ) for MATH988 and MATH989 .
```

**s464** · `def:41d51149` · assertion · 4 词元  

> See Figure REF184.

```
See Figure REF184 .
```

**s465** · `prop:cross-f-Er` · assertion · 24 词元 ⚠ hyphen_affix  

> An MATH990-extension MATH991 (REF185) has a crossing if and only if the synthetic MATH992-extension MATH993 (REF186) has a crossing.

```
An MATH990-extension MATH991 ( REF185 ) has a crossing if and only if the synthetic MATH992-extension MATH993 ( REF186 ) has a crossing .
```

**s466** · `proof#132` · assertion · 20 词元  

> By definition a crossing of the synthetic extension (REF187) has form MATH994 for some MATH995 and MATH996.

```
By definition a crossing of the synthetic extension ( REF187 ) has form MATH994 for some MATH995 and MATH996 .
```

**s467** · `proof#132` · assertion · 6 词元 ⚠ diagram  

> Consider the following commutative diagram MATH997

```
Consider the following commutative diagram MATH997
```

**s468** · `proof#132` · assertion · 25 词元  

> We see that (REF188) lifts to MATH998 for some MATH999 such that MATH1000 where the indeterminacy MATH1001 is introduced by dividing MATH1002.

```
We see that ( REF188 ) lifts to MATH998 for some MATH999 such that MATH1000 where the indeterminacy MATH1001 is introduced by dividing MATH1002 .
```

**s469** · `proof#132` · assertion · 23 词元  

> Therefore, the differential (REF189) is essential if and only if the differential (REF190) is essential and MATH1003.

```
Therefore , the differential ( REF189 ) is essential if and only if the differential ( REF190 ) is essential and MATH1003 .
```

**s470** · `proof#132` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s471** · `prose#133` · assertion · 19 词元  

> The above Definition REF191, and Proposition REF192 can be similarly defined and stated for the case MATH1004.

```
The above Definition REF191 , and Proposition REF192 can be similarly defined and stated for the case MATH1004 .
```

**s472** · `exam:Ercross/item1` · assertion · 7 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH1005, with an MATH1006-extension:

```
For MATH1005 , with an MATH1006-extension :
```

**s473** · `exam:Ercross/item1` · assertion · 10 词元  

> MATH1007, there are no crossings for degree reasons.

```
MATH1007 , there are no crossings for degree reasons .
```

**s474** · `exam:Ercross/item1` · assertion · 15 词元 ⚠ hyphen_affix  

> In fact, since the map MATH1008 has MATH1009, MATH1010-extensions have no crossings.

```
In fact , since the map MATH1008 has MATH1009 , MATH1010-extensions have no crossings .
```

**s475** · `exam:Ercross/item2` · assertion · 7 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH1011, with an MATH1012-extension:

```
For MATH1011 , with an MATH1012-extension :
```

**s476** · `exam:Ercross/item2` · assertion · 14 词元  

> MATH1013, we can verify that it has no crossings from two perspectives.

```
MATH1013 , we can verify that it has no crossings from two perspectives .
```

**s477** · `exam:Ercross/item2` · assertion · 21 词元 ⚠ hyphen_affix、relation_chain  

> First, by Definition REF193, a crossing of this MATH1014-extension would have MATH1015, MATH1016, which implies MATH1017.

```
First , by Definition REF193 , a crossing of this MATH1014-extension would have MATH1015 , MATH1016 , which implies MATH1017 .
```

**s478** · `exam:Ercross/item2` · assertion · 22 词元 ⚠ hyphen_affix、relation_chain  

> This corresponds to an essential MATH1018-extension from some MATH1019, generated by MATH1020, to some MATH1021, generated by MATH1022.

```
This corresponds to an essential MATH1018-extension from some MATH1019 , generated by MATH1020 , to some MATH1021 , generated by MATH1022 .
```

**s479** · `exam:Ercross/item2` · assertion · 15 词元 ⚠ hyphen_affix、relation_chain  

> However, since in Ext we have MATH1023, this MATH1024-extension has no crossing.

```
However , since in Ext we have MATH1023 , this MATH1024-extension has no crossing .
```

**s480** · `exam:Ercross/item2` · assertion · 23 词元 ⚠ hyphen_affix  

> Alternatively, as seen in Example REF194(2), this is equivalent to a synthetic MATH1025-extension MATH1026, where MATH1027.

```
Alternatively , as seen in Example REF194 ( 2 ) , this is equivalent to a synthetic MATH1025-extension MATH1026 , where MATH1027 .
```

**s481** · `exam:Ercross/item2` · assertion · 30 词元 ⚠ hyphen_affix  

> By Proposition REF195, this MATH1028-extension has a crossing if and only if the synthetic MATH1029-extension has a crossing, which is a non-trivial differential of the form MATH1030.

```
By Proposition REF195 , this MATH1028-extension has a crossing if and only if the synthetic MATH1029-extension has a crossing , which is a non-trivial differential of the form MATH1030 .
```

**s482** · `exam:Ercross/item2` · assertion · 11 词元 ⚠ relation_chain  

> For degree reasons, the only possible candidates are MATH1031.

```
For degree reasons , the only possible candidates are MATH1031 .
```

**s483** · `exam:Ercross/item2` · assertion · 15 词元  

> This again contradicts the relation in Ext, confirming that there is no crossing.

```
This again contradicts the relation in Ext , confirming that there is no crossing .
```

**s484** · `exam:Ercross/item3` · assertion · 7 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH1032, with an MATH1033-extension:

```
For MATH1032 , with an MATH1033-extension :
```

**s485** · `exam:Ercross/item3` · assertion · 20 词元  

> MATH1034, we can similarly confirm, using both perspectives outlined in MATH1035, that it has no crossings.

```
MATH1034 , we can similarly confirm , using both perspectives outlined in MATH1035 , that it has no crossings .
```

**s486** · `exam:Ercross/item4` · assertion · 7 词元 ⚠ constraint_from_trigger、hyphen_affix  

> For MATH1036, with an MATH1037-extension:

```
For MATH1036 , with an MATH1037-extension :
```

**s487** · `exam:Ercross/item4` · assertion · 22 词元  

> MATH1038, the discussion in Example REF196(4) can be rephrased to indicate a crossing of the form MATH1039.

```
MATH1038 , the discussion in Example REF196 ( 4 ) can be rephrased to indicate a crossing of the form MATH1039 .
```

**s488** · `exam:Ercross/item4` · assertion · 14 词元 ⚠ hyphen_affix  

> We comment that this MATH1040-differential is also a crossing of the inessential MATH1041-extension:

```
We comment that this MATH1040-differential is also a crossing of the inessential MATH1041-extension :
```

**s489** · `exam:Ercross/item4` · assertion · 2 词元  

> MATH1042.

```
MATH1042 .
```

**s490** · `proposition#135` · assertion · 7 词元  

> Consider MATH1043, MATH1044 and MATH1045.

```
Consider MATH1043 , MATH1044 and MATH1045 .
```

**s491** · `proposition#135` · assertion · 6 词元  

> Then MATH1046 implies that MATH1047.

```
Then MATH1046 implies that MATH1047 .
```

**s492** · `prose#136` · assertion · 8 词元  

> (The implied differential could be inessential.)

```
( The implied differential could be inessential. )
```

**s493** · `proof#137` · assertion · 21 词元 ⚠ hyphen_affix  

> This follows directly from inverting MATH1048, which induces a map of spectral sequences from the MATH1049-ESS to the MATH1050-ESS.

```
This follows directly from inverting MATH1048 , which induces a map of spectral sequences from the MATH1049-ESS to the MATH1050-ESS .
```

**s494** · `proof#137` · assertion · 12 词元 ⚠ hyphen_affix  

> The induced map on the MATH1051-pages are of the following form:

```
The induced map on the MATH1051-pages are of the following form :
```

**s495** · `proof#137` · assertion · 1 词元 ⚠ diagram  

> MATH1052

```
MATH1052
```

**s496** · `remark#138` · assertion · 26 词元 ⚠ hyphen_affix  

> Since the synthetic Adams MATH1053-page contains more information than the classical Adams MATH1054-page, the MATH1055-extensions similarly provide more information compared to the classical MATH1056-extensions.

```
Since the synthetic Adams MATH1053-page contains more information than the classical Adams MATH1054-page , the MATH1055-extensions similarly provide more information compared to the classical MATH1056-extensions .
```

### 7. The Generalized Leibniz Rule and Generalized Mahowald Trick

132 句，2051 词元。

**s497** · `prose#140` · assertion · 21 词元  

> Now, we introduce the theorem of the Generalized Leibniz Rule, a valuable tool for computing new Adams differentials.

```
Now , we introduce the theorem of the Generalized Leibniz Rule , a valuable tool for computing new Adams differentials .
```

**s498** · `thm:e73f481e/item1` · assertion · 2 词元  

> MATH1057,

```
MATH1057 ,
```

**s499** · `thm:e73f481e/item2` · assertion · 2 词元  

> MATH1058,

```
MATH1058 ,
```

**s500** · `thm:e73f481e/item3` · assertion · 2 词元  

> MATH1059,

```
MATH1059 ,
```

**s501** · `thm:e73f481e/item4` · assertion · 20 词元 ⚠ hyphen_affix  

> the differential in (1) has no crossing on the MATH1060-page or (2) has no crossing.

```
the differential in ( 1 ) has no crossing on the MATH1060-page or ( 2 ) has no crossing .
```

**s502** · `thm:e73f481e/item5` · assertion · 10 词元  

> the differential in (3) has no crossing.

```
the differential in ( 3 ) has no crossing .
```

**s503** · `thm:e73f481e/item6` · assertion · 8 词元  

> Then we have an Adams differential MATH1061.

```
Then we have an Adams differential MATH1061 .
```

**s504** · `proof#142` · assertion · 8 词元 ⚠ diagram  

> Consider the commutative diagram of synthetic spectra MATH1062

```
Consider the commutative diagram of synthetic spectra MATH1062
```

**s505** · `proof#142` · assertion · 13 词元  

> By condition (1) and Proposition REF197, we have MATH1063.

```
By condition ( 1 ) and Proposition REF197 , we have MATH1063 .
```

**s506** · `proof#142` · assertion · 24 词元  

> By conditions (2) and (3), and Definition REF198, we have MATH1064 and MATH1065, which implies MATH1066.

```
By conditions ( 2 ) and ( 3 ) , and Definition REF198 , we have MATH1064 and MATH1065 , which implies MATH1066 .
```

**s507** · `proof#142` · assertion · 45 词元  

> Applying Proposition REF199 and Proposition REF200 to conditions (4) and (5), we know that the differential in (REF201) or (REF202) has no crossing, and that the differential in (REF203) has no crossing.

```
Applying Proposition REF199 and Proposition REF200 to conditions ( 4 ) and ( 5 ) , we know that the differential in ( REF201 ) or ( REF202 ) has no crossing , and that the differential in ( REF203 ) has no crossing .
```

**s508** · `proof#142` · assertion · 11 词元  

> Therefore, we can apply Corollary REF204 and obtain MATH1067.

```
Therefore , we can apply Corollary REF204 and obtain MATH1067 .
```

**s509** · `proof#142` · assertion · 10 词元  

> By Remark REF205, this is equivalent to MATH1068.

```
By Remark REF205 , this is equivalent to MATH1068 .
```

**s510** · `remark#143` · assertion · 19 词元  

> We can further generalize Theorem REF206 by using the conditions in Theorem REF207 rather than those Corollary REF208.

```
We can further generalize Theorem REF206 by using the conditions in Theorem REF207 rather than those Corollary REF208 .
```

**s511** · `remark#143` · assertion · 8 词元  

> We leave this generalization to the reader.

```
We leave this generalization to the reader .
```

**s512** · `prose#144` · assertion · 18 词元  

> We emphasize that the no-crossing conditions in Theorem REF209, the Generalized Leibniz Rule, are crucial.

```
We emphasize that the no-crossing conditions in Theorem REF209 , the Generalized Leibniz Rule , are crucial .
```

**s513** · `prose#144` · assertion · 29 词元 ⚠ hyphen_affix  

> We first demonstrate the strength of the Generalized Leibniz Rule with Example REF210, which uses a MATH1069-differential to prove a MATH1070-differential in the classical Adams spectral sequence.

```
We first demonstrate the strength of the Generalized Leibniz Rule with Example REF210 , which uses a MATH1069-differential to prove a MATH1070-differential in the classical Adams spectral sequence .
```

**s514** · `prose#144` · assertion · 18 词元  

> Additionally, Example REF211 shows that, without the no-crossing condition, the conclusion could be false.

```
Additionally , Example REF211 shows that , without the no-crossing condition , the conclusion could be false .
```

**s515** · `remark#145` · assertion · 23 词元  

> A version of the Generalized Leibniz Rule without the no-crossing conditions is presented in the synthetic setting in Chua's work REF214.

```
A version of the Generalized Leibniz Rule without the no-crossing conditions is presented in the synthetic setting in Chua 's work REF214 .
```

**s516** · `remark#145` · assertion · 12 词元  

> However, there is no doubt that this version is incorrect.

```
However , there is no doubt that this version is incorrect .
```

**s517** · `remark#145` · assertion · 12 词元  

> Indeed, Example REF212 is a counter-example to Chua's theorem.

```
Indeed , Example REF212 is a counter-example to Chua 's theorem .
```

**s518** · `remark#145` · assertion · 8 词元  

> For further details, see Remark REF213.

```
For further details , see Remark REF213 .
```

**s519** · `exam:Leibnizyes/item1` · assertion · 2 词元  

> MATH1071,

```
MATH1071 ,
```

**s520** · `exam:Leibnizyes/item2` · assertion · 9 词元  

> MATH1072, from Example REF215(1),

```
MATH1072 , from Example REF215 ( 1 ) ,
```

**s521** · `exam:Leibnizyes/item3` · assertion · 9 词元  

> MATH1073, from Example REF216(3),

```
MATH1073 , from Example REF216 ( 3 ) ,
```

**s522** · `exam:Leibnizyes/item5` · assertion · 15 词元  

> the differential in (1) has no crossing, from Remark REF217, and

```
the differential in ( 1 ) has no crossing , from Remark REF217 , and
```

**s523** · `exam:Leibnizyes/item6` · assertion · 17 词元  

> the differential in (2) has no crossing, from Example REF218(1),

```
the differential in ( 2 ) has no crossing , from Example REF218 ( 1 ) ,
```

**s524** · `exam:Leibnizyes/item7` · assertion · 17 词元  

> the differential in (3) has no crossing, from Example REF219(3).

```
the differential in ( 3 ) has no crossing , from Example REF219 ( 3 ) .
```

**s525** · `exam:Leibnizyes/item8` · assertion · 20 词元  

> Since all conditions of Theorem REF220 are satisfied, we conclude that there is a classical Adams differential MATH1074.

```
Since all conditions of Theorem REF220 are satisfied , we conclude that there is a classical Adams differential MATH1074 .
```

**s526** · `exam:Leibnizno/item1` · assertion · 2 词元  

> MATH1075,

```
MATH1075 ,
```

**s527** · `exam:Leibnizno/item2` · assertion · 14 词元  

> MATH1076, since the product of MATH1077 by MATH1078 is MATH1079 in Ext,

```
MATH1076 , since the product of MATH1077 by MATH1078 is MATH1079 in Ext ,
```

**s528** · `exam:Leibnizno/item3` · assertion · 9 词元  

> MATH1080, from Example REF221(4),

```
MATH1080 , from Example REF221 ( 4 ) ,
```

**s529** · `exam:Leibnizno/item5` · assertion · 15 词元  

> the differential in (1) has no crossing, from Remark REF222, and

```
the differential in ( 1 ) has no crossing , from Remark REF222 , and
```

**s530** · `exam:Leibnizno/item6` · assertion · 14 词元  

> the differential in (2) has no crossing, for degree reasons,

```
the differential in ( 2 ) has no crossing , for degree reasons ,
```

**s531** · `exam:Leibnizno/item7` · assertion · 10 词元  

> the differential in (3) has a crossing:

```
the differential in ( 3 ) has a crossing :
```

**s532** · `exam:Leibnizno/item7` · assertion · 9 词元  

> MATH1081, from Example REF223(4).

```
MATH1081 , from Example REF223 ( 4 ) .
```

**s533** · `exam:Leibnizno/item8` · assertion · 32 词元  

> For condition MATH1082, if there were no crossing for the differential in MATH1083, then the Generalized Leibniz Rule would imply a classical Adams differential MATH1084, which is incorrect.

```
For condition MATH1082 , if there were no crossing for the differential in MATH1083 , then the Generalized Leibniz Rule would imply a classical Adams differential MATH1084 , which is incorrect .
```

**s534** · `exam:Leibnizno/item8` · assertion · 16 词元  

> This example illustrates that the no-crossing conditions are essential when applying the Generalized Leibniz Rule.

```
This example illustrates that the no-crossing conditions are essential when applying the Generalized Leibniz Rule .
```

**s535** · `remark#148` · assertion · 19 词元 ⚠ hyphen_affix  

> As noted in Example REF224(4) and Example REF225(4), the essential MATH1085-extension:

```
As noted in Example REF224 ( 4 ) and Example REF225 ( 4 ) , the essential MATH1085-extension :
```

**s536** · `remark#148` · assertion · 17 词元 ⚠ hyphen_affix  

> MATH1086, is a crossing for both the MATH1087-extension, MATH1088, and the inessential MATH1089-extension:

```
MATH1086 , is a crossing for both the MATH1087-extension , MATH1088 , and the inessential MATH1089-extension :
```

**s537** · `remark#148` · assertion · 2 词元  

> MATH1090.

```
MATH1090 .
```

**s538** · `remark#148` · assertion · 43 词元 ⚠ hyphen_affix  

> This indicates that, in Example REF226, if we were to disregard the no-crossing condition (5), and apply the Generalized Leibniz Rule to these two cases of the MATH1091-extensions, we would arrive at two conflicting classical statements:

```
This indicates that , in Example REF226 , if we were to disregard the no-crossing condition ( 5 ) , and apply the Generalized Leibniz Rule to these two cases of the MATH1091-extensions , we would arrive at two conflicting classical statements :
```

**s539** · `remark#148` · assertion · 2 词元 ⚠ relation_chain  

> MATH1092.

```
MATH1092 .
```

**s540** · `rem:chuaerror` · assertion · 38 词元 ⚠ hyphen_affix  

> In Chua's work REF227, it is stated that for a synthetic map MATH1093, and an element MATH1094, there exists a differential from a maximal MATH1095-extension of MATH1096 to a maximal MATH1097-extension of MATH1098.

```
In Chua 's work REF227 , it is stated that for a synthetic map MATH1093 , and an element MATH1094 , there exists a differential from a maximal MATH1095-extension of MATH1096 to a maximal MATH1097-extension of MATH1098 .
```

**s541** · `rem:chuaerror` · assertion · 38 词元 ⚠ hyphen_affix  

> According to REF228, a maximal MATH1099-extension of MATH1100 is defined as MATH1101, where MATH1102 represents a lift of MATH1103 to the MATH1104-page, chosen such that MATH1105 is the most MATH1106-divisible among all such lifts.

```
According to REF228 , a maximal MATH1099-extension of MATH1100 is defined as MATH1101 , where MATH1102 represents a lift of MATH1103 to the MATH1104-page , chosen such that MATH1105 is the most MATH1106-divisible among all such lifts .
```

**s542** · `rem:chuaerror` · assertion · 21 词元 ⚠ relation_chain  

> In the context of Example REF229, let MATH1107, MATH1108, and consider MATH1109 in Ext, with MATH1110.

```
In the context of Example REF229 , let MATH1107 , MATH1108 , and consider MATH1109 in Ext , with MATH1110 .
```

**s543** · `rem:chuaerror` · assertion · 12 词元 ⚠ hyphen_affix  

> As noted in Example REF230(4), the MATH1111-extension:

```
As noted in Example REF230 ( 4 ) , the MATH1111-extension :
```

**s544** · `rem:chuaerror` · assertion · 19 词元  

> MATH1112 is equivalent to the existence of a synthetic homotopy class MATH1113 in MATH1114, such that MATH1115.

```
MATH1112 is equivalent to the existence of a synthetic homotopy class MATH1113 in MATH1114 , such that MATH1115 .
```

**s545** · `rem:chuaerror` · assertion · 6 词元 ⚠ hyphen_affix  

> Similarly, the inessential MATH1116-extension:

```
Similarly , the inessential MATH1116-extension :
```

**s546** · `rem:chuaerror` · assertion · 17 词元  

> MATH1117 implies the existence of another synthetic homotopy class MATH1118 in MATH1119, such that MATH1120.

```
MATH1117 implies the existence of another synthetic homotopy class MATH1118 in MATH1119 , such that MATH1120 .
```

**s547** · `rem:chuaerror` · assertion · 22 词元 ⚠ hyphen_affix  

> Between these two lifts of MATH1121, the first MATH1122 is clearly the maximal MATH1123-extension according to Chua’s definition REF231.

```
Between these two lifts of MATH1121 , the first MATH1122 is clearly the maximal MATH1123-extension according to Chua ’s definition REF231 .
```

**s548** · `rem:chuaerror` · assertion · 20 词元  

> Consequently, the incorrect version of the Generalized Leibniz Rule in REF232, would lead to an incorrect conclusion:

```
Consequently , the incorrect version of the Generalized Leibniz Rule in REF232 , would lead to an incorrect conclusion :
```

**s549** · `rem:chuaerror` · assertion · 2 词元  

> MATH1124.

```
MATH1124 .
```

**s550** · `prose#150` · assertion · 9 词元  

> Next, we discuss the Generalized Mahowald Trick.

```
Next , we discuss the Generalized Mahowald Trick .
```

**s551** · `prose#151` · assertion · 32 词元 ⚠ hyphen_affix  

> In order to apply the Generalized Leibniz Rule, we need to provide a method for computing extensions on specific Adams MATH1125-pages, such as the MATH1126-extension MATH1127 in Example REF233.

```
In order to apply the Generalized Leibniz Rule , we need to provide a method for computing extensions on specific Adams MATH1125-pages , such as the MATH1126-extension MATH1127 in Example REF233 .
```

**s552** · `prose#151` · assertion · 13 词元  

> This is provided by Theorem REF234 (the Generalized Mahowald Trick).

```
This is provided by Theorem REF234 ( the Generalized Mahowald Trick ) .
```

**s553** · `prose#151` · assertion · 16 词元  

> The crux of the proof of the Generalized Mahowald Trick lies in the following lemma.

```
The crux of the proof of the Generalized Mahowald Trick lies in the following lemma .
```

**s554** · `lem:452d218c/item1` · assertion · 12 词元  

> MATH1128 and MATH1129 map to the same element in MATH1130, and

```
MATH1128 and MATH1129 map to the same element in MATH1130 , and
```

**s555** · `lem:452d218c/item2` · assertion · 14 词元  

> MATH1131 and MATH1132 map to the same element via boundary maps in MATH1133.

```
MATH1131 and MATH1132 map to the same element via boundary maps in MATH1133 .
```

**s556** · `proof#153` · assertion · 7 词元  

> The proof follows directly from REF235.

```
The proof follows directly from REF235 .
```

**s557** · `proof#153` · assertion · 17 词元  

> In fact, consider MATH1134 in Axiom TC3 of REF236 and the corresponding commutative diagram.

```
In fact , consider MATH1134 in Axiom TC 3 of REF236 and the corresponding commutative diagram .
```

**s558** · `proof#153` · assertion · 15 词元  

> By REF237 we know that MATH1135 is the pull back of the following diagram.

```
By REF237 we know that MATH1135 is the pull back of the following diagram .
```

**s559** · `proof#153` · assertion · 1 词元 ⚠ diagram  

> MATH1136

```
MATH1136
```

**s560** · `proof#153` · assertion · 32 词元  

> Since MATH1137 and MATH1138 map to the same element in MATH1139, we know that we can find MATH1140 such that MATH1141 maps to MATH1142 in MATH1143 and MATH1144 in MATH1145.

```
Since MATH1137 and MATH1138 map to the same element in MATH1139 , we know that we can find MATH1140 such that MATH1141 maps to MATH1142 in MATH1143 and MATH1144 in MATH1145 .
```

**s561** · `proof#153` · assertion · 21 词元 ⚠ relation_chain  

> Then we let MATH1146, where MATH1147 is the map in the commutative diagram in Axiom TC3 of REF238.

```
Then we let MATH1146 , where MATH1147 is the map in the commutative diagram in Axiom TC 3 of REF238 .
```

**s562** · `proof#153` · assertion · 10 词元  

> This lemma follows from the commutativity of the diagram.

```
This lemma follows from the commutativity of the diagram .
```

**s563** · `thm:158d451a/item1` · assertion · 5 词元 ⚠ relation_chain  

> MATH1148, where MATH1149,

```
MATH1148 , where MATH1149 ,
```

**s564** · `thm:158d451a/item2` · assertion · 2 词元  

> MATH1150,

```
MATH1150 ,
```

**s565** · `thm:158d451a/item3` · assertion · 24 词元 ⚠ hyphen_affix  

> the MATH1151-extension in (1) has no crossing, or the Adams differential (2) has no crossing on the MATH1152-page,

```
the MATH1151-extension in ( 1 ) has no crossing , or the Adams differential ( 2 ) has no crossing on the MATH1152-page ,
```

**s566** · `thm:158d451a/item4` · assertion · 2 词元  

> MATH1153.

```
MATH1153 .
```

**s567** · `thm:158d451a/item5` · assertion · 7 词元  

> Then we have MATH1154 and MATH1155.

```
Then we have MATH1154 and MATH1155 .
```

**s568** · `thm:158d451a/item5` · assertion · 5 词元  

> (See Figure REF239.)

```
( See Figure REF239. )
```

**s569** · `proof#155` · assertion · 15 词元  

> Consider the following two distinguished triangles of synthetic spectra MATH1156 and their smash product.

```
Consider the following two distinguished triangles of synthetic spectra MATH1156 and their smash product .
```

**s570** · `proof#155` · assertion · 4 词元  

> See Figure REF240.

```
See Figure REF240 .
```

**s571** · `proof#155` · assertion · 19 词元  

> By condition (1), we have MATH1157 where MATH1158 is the map MATH1159 induced by MATH1160.

```
By condition ( 1 ) , we have MATH1157 where MATH1158 is the map MATH1159 induced by MATH1160 .
```

**s572** · `proof#155` · assertion · 10 词元  

> By condition (2), we have MATH1161.

```
By condition ( 2 ) , we have MATH1161 .
```

**s573** · `proof#155` · assertion · 32 词元  

> Applying Proposition REF241 and Proposition REF242 to condition (3), we know that the differential in (REF243) or the differential in (REF244) has no crossing.

```
Applying Proposition REF241 and Proposition REF242 to condition ( 3 ) , we know that the differential in ( REF243 ) or the differential in ( REF244 ) has no crossing .
```

**s574** · `proof#155` · assertion · 11 词元 ⚠ relation_chain  

> Hence, there exists MATH1162 such that MATH1163 and MATH1164.

```
Hence , there exists MATH1162 such that MATH1163 and MATH1164 .
```

**s575** · `proof#155` · assertion · 10 词元  

> By condition (4), we have MATH1165.

```
By condition ( 4 ) , we have MATH1165 .
```

**s576** · `proof#155` · assertion · 20 词元 ⚠ relation_chain  

> This implies that there exists MATH1166 such that MATH1167, where MATH1168 is the map MATH1169 induced by MATH1170.

```
This implies that there exists MATH1166 such that MATH1167 , where MATH1168 is the map MATH1169 induced by MATH1170 .
```

**s577** · `proof#155` · assertion · 19 词元  

> Due to degree reasons (Proposition REF245), MATH1171 detects a unique element in homotopy, MATH1172.

```
Due to degree reasons ( Proposition REF245 ) , MATH1171 detects a unique element in homotopy , MATH1172 .
```

**s578** · `proof#155` · assertion · 5 词元 ⚠ mark_dropped、relation_chain  

> Therefore, we have MATH1173

```
Therefore , we have MATH1173
```

**s579** · `proof#155` · assertion · 29 词元 ⚠ relation_chain  

> By Lemma REF246, there exists MATH1174, such that MATH1175, where MATH1176 is the map MATH1177, and MATH1178 is the map MATH1179 induced by MATH1180.

```
By Lemma REF246 , there exists MATH1174 , such that MATH1175 , where MATH1176 is the map MATH1177 , and MATH1178 is the map MATH1179 induced by MATH1180 .
```

**s580** · `proof#155` · assertion · 23 词元 ⚠ hyphen_affix  

> The equality in (REF247) indicates that MATH1181 can be lifted to the MATH1182-page of MATH1183, so we have MATH1184.

```
The equality in ( REF247 ) indicates that MATH1181 can be lifted to the MATH1182-page of MATH1183 , so we have MATH1184 .
```

**s581** · `proof#155` · assertion · 10 词元  

> The equation in (REF248) indicates that MATH1185.

```
The equation in ( REF248 ) indicates that MATH1185 .
```

**s582** · `proof#155` · assertion · 18 词元  

> Therefore, by dividing MATH1186, we have MATH1187 for MATH1188 in the MATH1189 page of MATH1190.

```
Therefore , by dividing MATH1186 , we have MATH1187 for MATH1188 in the MATH1189 page of MATH1190 .
```

**s583** · `proof#155` · assertion · 9 词元  

> By definition, this is equivalent to MATH1191.

```
By definition , this is equivalent to MATH1191 .
```

**s584** · `prose#156` · assertion · 41 词元 ⚠ relation_chain  

> We refer to Theorem REF249 as the Generalized Mahowald Trick, as this approach was first utilized by Mahowald and his collaborators in various works (see, for example, REF250), particularly in the case where MATH1192.

```
We refer to Theorem REF249 as the Generalized Mahowald Trick , as this approach was first utilized by Mahowald and his collaborators in various works ( see , for example , REF250 ) , particularly in the case where MATH1192 .
```

**s585** · `prose#156` · assertion · 18 词元 ⚠ relation_chain  

> The synthetic setting advances this method by allowing for the consideration of cases where MATH1193 as well.

```
The synthetic setting advances this method by allowing for the consideration of cases where MATH1193 as well .
```

**s586** · `remark#157` · assertion · 24 词元  

> Several versions of classical generalizations of Mahowald's original trick appear in the literature and are often referred to as geometric boundary theorems.

```
Several versions of classical generalizations of Mahowald 's original trick appear in the literature and are often referred to as geometric boundary theorems .
```

**s587** · `remark#157` · assertion · 13 词元  

> Notable examples include the works of Behrens REF251, and Ma REF252.

```
Notable examples include the works of Behrens REF251 , and Ma REF252 .
```

**s588** · `remark#158` · assertion · 23 词元  

> A synthetic generalization of the Mahowald Trick, again lacking any no-crossing conditions, is also presented in Chua's work REF253.

```
A synthetic generalization of the Mahowald Trick , again lacking any no-crossing conditions , is also presented in Chua 's work REF253 .
```

**s589** · `remark#158` · assertion · 9 词元  

> This version is also incorrect for similar reasons.

```
This version is also incorrect for similar reasons .
```

**s590** · `exam:Mahowald/item1` · assertion · 7 词元  

> MATH1194, since in Ext MATH1195.

```
MATH1194 , since in Ext MATH1195 .
```

**s591** · `exam:Mahowald/item2` · assertion · 2 词元  

> MATH1196.

```
MATH1196 .
```

**s592** · `exam:Mahowald/item2` · assertion · 28 词元 ⚠ hyphen_affix  

> This is a classical Adams MATH1197-differential for MATH1198, and can be computed using Lin's computer program via the method of the secondary Steenrod algebra REF254.

```
This is a classical Adams MATH1197-differential for MATH1198 , and can be computed using Lin 's computer program via the method of the secondary Steenrod algebra REF254 .
```

**s593** · `exam:Mahowald/item4` · assertion · 17 词元 ⚠ hyphen_affix  

> The differential in (1) has no crossing, as it is a MATH1199-differential, and

```
The differential in ( 1 ) has no crossing , as it is a MATH1199-differential , and
```

**s594** · `exam:Mahowald/item5` · assertion · 14 词元  

> the differential in (2) has no crossing, from Remark REF255.

```
the differential in ( 2 ) has no crossing , from Remark REF255 .
```

**s595** · `exam:Mahowald/item6` · assertion · 12 词元  

> MATH1200, as MATH1201 is not divisible by MATH1202 in Ext.

```
MATH1200 , as MATH1201 is not divisible by MATH1202 in Ext .
```

**s596** · `exam:Mahowald/item7` · assertion · 24 词元 ⚠ hyphen_affix  

> Since all conditions of Theorem REF256 are satisfied, we conclude that MATH1203 survives to the MATH1204-page, and there is an MATH1205-extension:

```
Since all conditions of Theorem REF256 are satisfied , we conclude that MATH1203 survives to the MATH1204-page , and there is an MATH1205-extension :
```

**s597** · `exam:Mahowald/item7` · assertion · 5 词元  

> MATH1206, as promised.

```
MATH1206 , as promised .
```

**s598** · `prose#160` · assertion · 38 词元 ⚠ hyphen_affix  

> The outcome of the Generalized Mahowald Trick, as stated in Theorem REF257, is an MATH1207-extension on a specific Adams page, such as the MATH1208-extension MATH1209 in Example REF258(2) and Example REF259.

```
The outcome of the Generalized Mahowald Trick , as stated in Theorem REF257 , is an MATH1207-extension on a specific Adams page , such as the MATH1208-extension MATH1209 in Example REF258 ( 2 ) and Example REF259 .
```

**s599** · `prose#160` · assertion · 40 词元 ⚠ hyphen_affix  

> In practice, the source of an MATH1210-extension may survive to later Adams pages, prompting interest in the MATH1211-extensions, such as the MATH1212-extension MATH1213 in Example REF260(3), which is applied in Example REF261.

```
In practice , the source of an MATH1210-extension may survive to later Adams pages , prompting interest in the MATH1211-extensions , such as the MATH1212-extension MATH1213 in Example REF260 ( 3 ) , which is applied in Example REF261 .
```

**s600** · `prose#160` · assertion · 15 词元  

> The following Propositions REF262 and REF263 describe the relationships between extensions across different pages.

```
The following Propositions REF262 and REF263 describe the relationships between extensions across different pages .
```

**s601** · `prop:dec738d3` · assumption · 13 词元 ⚠ constraint_from_trigger、hyphen_affix  

> Suppose that we have an MATH1214-extension MATH1215, where MATH1216 and MATH1217.

```
Suppose that we have an MATH1214-extension MATH1215 , where MATH1216 and MATH1217 .
```

**s602** · `prop:dec738d3` · assertion · 10 词元 ⚠ relation_chain  

> Then for all MATH1218, we also have MATH1219.

```
Then for all MATH1218 , we also have MATH1219 .
```

**s603** · `prop:dec738d3` · assertion · 34 词元 ⚠ relation_chain  

> Furthermore, if MATH1220 is essential and MATH1221, then (REF264) is inessential if and only if there exists some MATH1222 and an element MATH1223 such that MATH1224 for some MATH1225.

```
Furthermore , if MATH1220 is essential and MATH1221 , then ( REF264 ) is inessential if and only if there exists some MATH1222 and an element MATH1223 such that MATH1224 for some MATH1225 .
```

**s604** · `proof#162` · assertion · 6 词元  

> Consider the following commutative diagram:

```
Consider the following commutative diagram :
```

**s605** · `proof#162` · assertion · 1 词元 ⚠ diagram  

> MATH1226

```
MATH1226
```

**s606** · `proof#162` · assertion · 15 词元 ⚠ hyphen_affix  

> By Corollary REF265, MATH1227 induces a map from the MATH1228-ESS to the MATH1229-ESS.

```
By Corollary REF265 , MATH1227 induces a map from the MATH1228-ESS to the MATH1229-ESS .
```

**s607** · `proof#162` · assertion · 15 词元 ⚠ relation_chain  

> Therefore, by naturality, MATH1230, which, by definition, is MATH1231.

```
Therefore , by naturality , MATH1230 , which , by definition , is MATH1231 .
```

**s608** · `proof#162` · assertion · 11 词元  

> Next, we prove the second part of the proposition.

```
Next , we prove the second part of the proposition .
```

**s609** · `proof#162` · assertion · 42 词元 ⚠ hyphen_affix、relation_chain  

> By Definition REF266, the MATH1232-extension (REF267) is inessential if and only if there exists MATH1233 and MATH1234, such that MATH1235, and this differential is not induced by MATH1236, as we assume that MATH1237 is essential.

```
By Definition REF266 , the MATH1232-extension ( REF267 ) is inessential if and only if there exists MATH1233 and MATH1234 , such that MATH1235 , and this differential is not induced by MATH1236 , as we assume that MATH1237 is essential .
```

**s610** · `proof#162` · assertion · 13 词元  

> There are two scenarios where this differential is not induced by MATH1238.

```
There are two scenarios where this differential is not induced by MATH1238 .
```

**s611** · `proof#162` · assertion · 22 词元  

> The first case occurs when MATH1239 is not in the image of MATH1240 at all, which is equivalent to MATH1241.

```
The first case occurs when MATH1239 is not in the image of MATH1240 at all , which is equivalent to MATH1241 .
```

**s612** · `proof#162` · assertion · 35 词元 ⚠ hyphen_affix  

> (See Figure REF268.) The second case occurs when MATH1242 is in the image of MATH1243, but it supports an essential MATH1244-extension that is strictly shorter than the differential (REF269).

```
( See Figure REF268. ) The second case occurs when MATH1242 is in the image of MATH1243 , but it supports an essential MATH1244-extension that is strictly shorter than the differential ( REF269 ) .
```

**s613** · `proof#162` · assertion · 17 词元  

> To further explore this scenario, we replace MATH1245 with MATH1246 and analyze successive essential extensions.

```
To further explore this scenario , we replace MATH1245 with MATH1246 and analyze successive essential extensions .
```

**s614** · `proof#162` · assertion · 12 词元  

> This process is repeated iteratively until the first case is reached.

```
This process is repeated iteratively until the first case is reached .
```

**s615** · `proof#162` · assertion · 21 词元 ⚠ relation_chain  

> Ultimately, this leads to the existence of some MATH1247 and an element MATH1248 such that MATH1249 for some MATH1250.

```
Ultimately , this leads to the existence of some MATH1247 and an element MATH1248 such that MATH1249 for some MATH1250 .
```

**s616** · `proof#162` · assertion · 7 词元  

> This represents a crossing of MATH1251.

```
This represents a crossing of MATH1251 .
```

**s617** · `prose#163` · assertion · 16 词元  

> The following Corollary REF270 is the contrapositive statement of the second part of Proposition REF271.

```
The following Corollary REF270 is the contrapositive statement of the second part of Proposition REF271 .
```

**s618** · `cor:dfc6043e` · assumption · 13 词元 ⚠ constraint_from_trigger、hyphen_affix  

> Suppose MATH1252 and there exists an MATH1253-extension MATH1254 for MATH1255 and MATH1256.

```
Suppose MATH1252 and there exists an MATH1253-extension MATH1254 for MATH1255 and MATH1256 .
```

**s619** · `cor:dfc6043e` · assumption · 20 词元 ⚠ constraint_from_trigger、relation_chain  

> Assume that this extension has no crossing of the form MATH1257 for any MATH1258, MATH1259, and MATH1260.

```
Assume that this extension has no crossing of the form MATH1257 for any MATH1258 , MATH1259 , and MATH1260 .
```

**s620** · `cor:dfc6043e` · assertion · 11 词元 ⚠ hyphen_affix  

> Under these conditions, we also have an MATH1261-extension MATH1262.

```
Under these conditions , we also have an MATH1261-extension MATH1262 .
```

**s621** · `exam:stretchext` · assertion · 15 词元 ⚠ hyphen_affix  

> In Example REF272, we use the Generalized Mahowald Trick to establish the MATH1263-extension:

```
In Example REF272 , we use the Generalized Mahowald Trick to establish the MATH1263-extension :
```

**s622** · `exam:stretchext` · assertion · 16 词元 ⚠ constraint_from_trigger  

> MATH1264, for the map MATH1265, as discussed in Example REF273(2).

```
MATH1264 , for the map MATH1265 , as discussed in Example REF273 ( 2 ) .
```

**s623** · `exam:stretchext` · assertion · 28 词元 ⚠ hyphen_affix  

> However, to apply the Generalized Leibniz Rule in proving the classical Adams differential MATH1266 in Example REF274, we need the MATH1267-page version of the MATH1268-extension:

```
However , to apply the Generalized Leibniz Rule in proving the classical Adams differential MATH1266 in Example REF274 , we need the MATH1267-page version of the MATH1268-extension :
```

**s624** · `exam:stretchext` · assertion · 2 词元  

> MATH1269.

```
MATH1269 .
```

**s625** · `exam:stretchext` · assertion · 8 词元  

> We apply Corollary REF275 to confirm this.

```
We apply Corollary REF275 to confirm this .
```

**s626** · `exam:stretchext` · assertion · 15 词元 ⚠ hyphen_affix  

> As checked in Example REF276(2), the MATH1270-extension has no crossing.

```
As checked in Example REF276 ( 2 ) , the MATH1270-extension has no crossing .
```

**s627** · `exam:stretchext` · assertion · 12 词元 ⚠ hyphen_affix  

> Consequently, by Corollary REF277, we obtain the required MATH1271-extension:

```
Consequently , by Corollary REF277 , we obtain the required MATH1271-extension :
```

**s628** · `exam:stretchext` · assertion · 2 词元  

> MATH1272.

```
MATH1272 .
```

### 8. Proof of the main theorem

198 句，3343 词元。

**s629** · `prose#166` · assertion · 14 词元  

> In this section, we present the proof of our main Theorem REF278.

```
In this section , we present the proof of our main Theorem REF278 .
```

**s630** · `thm:126survives` · assertion · 13 词元 ⚠ hyphen_affix  

> The element MATH1273 survives to the MATH1274-page in the Adams spectral sequence.

```
The element MATH1273 survives to the MATH1274-page in the Adams spectral sequence .
```

**s631** · `prose#168` · assertion · 31 词元  

> We first recall the following theorem, known as the inductive method, originally by Barratt-Jones-Mahowald REF279 and later extended to the HMATH1275-synthetic setting by Burklund-Xu REF280.

```
We first recall the following theorem , known as the inductive method , originally by Barratt-Jones-Mahowald REF279 and later extended to the HMATH 1275 - synthetic setting by Burklund-Xu REF280 .
```

**s632** · `notation#169` · definition · 17 词元 ⚠ hyphen_affix  

> Let MATH1276 represent any synthetic homotopy class in MATH1277 detected by MATH1278 in the Adams MATH1279-page.

```
Let MATH1276 represent any synthetic homotopy class in MATH1277 detected by MATH1278 in the Adams MATH1279-page .
```

**s633** · `notation#169` · assertion · 25 词元  

> For convenience, we use the same notation, MATH1280, to denote its image in MATH1281 via the map MATH1282 for all MATH1283.

```
For convenience , we use the same notation , MATH1280 , to denote its image in MATH1281 via the map MATH1282 for all MATH1283 .
```

**s634** · `notation#169` · assertion · 5 词元 ⚠ relation_chain  

> Similarly, let MATH1284.

```
Similarly , let MATH1284 .
```

**s635** · `thm:bjmbx/item2` · assertion · 23 词元 ⚠ hyphen_affix  

> The element MATH1285 survives to the MATH1286-page of the classical Adams spectral sequence if and only if for some MATH1287, MATH1288.

```
The element MATH1285 survives to the MATH1286-page of the classical Adams spectral sequence if and only if for some MATH1287 , MATH1288 .
```

**s636** · `thm:bjmbx/item3` · assertion · 24 词元  

> In particular, MATH1289 is a permanent cycle in the classical Adams spectral sequence if and only if for some MATH1290, MATH1291.

```
In particular , MATH1289 is a permanent cycle in the classical Adams spectral sequence if and only if for some MATH1290 , MATH1291 .
```

**s637** · `remark#171` · assertion · 16 词元  

> The statement in Theorem REF281(1) was originally stated as MATH1292 in REF282.

```
The statement in Theorem REF281 ( 1 ) was originally stated as MATH1292 in REF282 .
```

**s638** · `remark#171` · assertion · 35 词元 ⚠ hyphen_affix  

> Upon inspection, MATH1293 doesn't contain any MATH1294-torsion classes, so this is equivalent to the version we stated, which is more consistent with the statement in part (2).

```
Upon inspection , MATH1293 doesn ' t contain any MATH1294-torsion classes , so this is equivalent to the version we stated , which is more consistent with the statement in part ( 2 ) .
```

**s639** · `rem:theta5choice` · assertion · 32 词元  

> Theorem REF283 is proved using the quadratic construction on a map from the mod 2 Moore spectrum to the sphere spectrum, where the restriction on the bottom cell is MATH1295.

```
Theorem REF283 is proved using the quadratic construction on a map from the mod 2 Moore spectrum to the sphere spectrum , where the restriction on the bottom cell is MATH1295 .
```

**s640** · `rem:theta5choice` · assertion · 13 词元  

> Therefore, it is necessary to use a MATH1296 of order 2.

```
Therefore , it is necessary to use a MATH1296 of order 2 .
```

**s641** · `rem:theta5choice` · assertion · 15 词元  

> Notably, REF284 confirms that all classical MATH1297's indeed have order 2.

```
Notably , REF284 confirms that all classical MATH1297 ' s indeed have order 2 .
```

**s642** · `rem:theta5choice` · assertion · 29 词元 ⚠ hyphen_affix  

> Furthermore, from Proposition REF285 and an analysis of the differentials in the classical Adams spectral sequence, we find that MATH1298 doesn't contain any MATH1299-torsion.

```
Furthermore , from Proposition REF285 and an analysis of the differentials in the classical Adams spectral sequence , we find that MATH1298 doesn ' t contain any MATH1299-torsion .
```

**s643** · `rem:theta5choice` · assertion · 23 词元  

> Consequently, all synthetic MATH1300's also have order 2, making it valid to apply Theorem REF286 to any MATH1301.

```
Consequently , all synthetic MATH1300 ' s also have order 2 , making it valid to apply Theorem REF286 to any MATH1301 .
```

**s644** · `rem:theta5choice` · assertion · 36 词元  

> Additionally, since the proof of Theorem REF287 shows that the expression MATH1302 corresponds to the total differential MATH1303 on MATH1304, the value of the expression MATH1305 is consistent for every choice of MATH1306.

```
Additionally , since the proof of Theorem REF287 shows that the expression MATH1302 corresponds to the total differential MATH1303 on MATH1304 , the value of the expression MATH1305 is consistent for every choice of MATH1306 .
```

**s645** · `rem:theta5choice` · assertion · 34 词元  

> (Note that our grading for the triangulation translation functor is smashing with MATH1307, which is consistent with REF288 but is different from REF289, so the target of MATH1308 is MATH1309.

```
( Note that our grading for the triangulation translation functor is smashing with MATH1307 , which is consistent with REF288 but is different from REF289 , so the target of MATH1308 is MATH1309 .
```

**s646** · `prose#173` · assertion · 32 词元 ⚠ hyphen_affix  

> We pay special attention to the following three elements on the classical Adams MATH1310-page (see Figure REF290 and Tables REF291, REF292, REF293, REF294 in the Appendix):

```
We pay special attention to the following three elements on the classical Adams MATH1310-page ( see Figure REF290 and Tables REF291 , REF292 , REF293 , REF294 in the Appendix ) :
```

**s647** · `prose#173` · assertion · 2 词元 ⚠ relation_chain  

> MATH1311.

```
MATH1311 .
```

**s648** · `prose#174` · assertion · 25 词元  

> For the right side of Figure REF295, we use dashed differentials to indicate the shortest possible nonzero differentials that these elements could support.

```
For the right side of Figure REF295 , we use dashed differentials to indicate the shortest possible nonzero differentials that these elements could support .
```

**s649** · `prose#176` · assertion · 19 词元  

> From Figure REF296 and Tables REF297, REF298, REF299, REF300 in the Appendix, we know that

```
From Figure REF296 and Tables REF297 , REF298 , REF299 , REF300 in the Appendix , we know that
```

**s650** · `fact:theta5sqAF/item1` · assertion · 6 词元 ⚠ hyphen_affix  

> MATH1312 survives to the MATH1313-page.

```
MATH1312 survives to the MATH1313-page .
```

**s651** · `fact:theta5sqAF/item2` · assertion · 14 词元  

> MATH1314 is a permanent cycle, and can only be killed by MATH1315.

```
MATH1314 is a permanent cycle , and can only be killed by MATH1315 .
```

**s652** · `fact:theta5sqAF/item3` · assertion · 6 词元 ⚠ hyphen_affix  

> MATH1316 survives to the MATH1317-page.

```
MATH1316 survives to the MATH1317-page .
```

**s653** · `fact:theta5sqAF/item4` · assertion · 17 词元 ⚠ hyphen_affix  

> In MATH1318, the element MATH1319 is the only one that survives to the classical MATH1320-page.

```
In MATH1318 , the element MATH1319 is the only one that survives to the classical MATH1320-page .
```

**s654** · `remark#178` · assertion · 11 词元 ⚠ relation_chain  

> From Table REF301 in the Appendix, we have MATH1321.

```
From Table REF301 in the Appendix , we have MATH1321 .
```

**s655** · `remark#178` · assertion · 9 词元  

> Therefore, the element MATH1322 cannot kill MATH1323.

```
Therefore , the element MATH1322 cannot kill MATH1323 .
```

**s656** · `prose#179` · assertion · 12 词元  

> We will apply Theorem REF302 to prove the following Proposition REF303.

```
We will apply Theorem REF302 to prove the following Proposition REF303 .
```

**s657** · `prop:possibleh62/item1` · assertion · 8 词元 ⚠ hyphen_affix  

> The element MATH1324 survives to the MATH1325-page.

```
The element MATH1324 survives to the MATH1325-page .
```

**s658** · `prop:possibleh62/item2` · assertion · 9 词元  

> There is a nonzero classical Adams differential MATH1326.

```
There is a nonzero classical Adams differential MATH1326 .
```

**s659** · `prop:possibleh62/item3` · assertion · 18 词元  

> Furthermore, statement MATH1327 is true if and only if the following three statements are all true:

```
Furthermore , statement MATH1327 is true if and only if the following three statements are all true :
```

**s660** · `prop:possibleh62/item3` · assertion · 2 词元  

> MATH1328.

```
MATH1328 .
```

**s661** · `prop:possibleh62/item3` · assertion · 12 词元  

> There exists a MATH1329 such that MATH1330 is detected by MATH1331.

```
There exists a MATH1329 such that MATH1330 is detected by MATH1331 .
```

**s662** · `prop:possibleh62/item3` · assertion · 8 词元 ⚠ relation_chain  

> In particular, MATH1332 for some MATH1333.

```
In particular , MATH1332 for some MATH1333 .
```

**s663** · `prop:possibleh62/item3` · assertion · 14 词元  

> There exists a homotopy class MATH1334 such that MATH1335 is detected by MATH1336.

```
There exists a homotopy class MATH1334 such that MATH1335 is detected by MATH1336 .
```

**s664** · `prop:possibleh62/item3` · assertion · 10 词元 ⚠ relation_chain  

> In particular, we have MATH1337 for some MATH1338.

```
In particular , we have MATH1337 for some MATH1338 .
```

**s665** · `prose#181` · assertion · 56 词元 ⚠ hyphen_affix  

> By further analyzing classical Adams differentials, we reduce the MATH1339-extension in statement MATH1340 of Proposition REF304 to a specific 2-extension in stem 125 (Corollary REF305), and then compare it with a particular MATH1341-extension in stem 125 (Lemma REF306) to demonstrate that the 2-extension cannot hold.

```
By further analyzing classical Adams differentials , we reduce the MATH1339-extension in statement MATH1340 of Proposition REF304 to a specific 2 - extension in stem 125 ( Corollary REF305 ) , and then compare it with a particular MATH1341-extension in stem 125 ( Lemma REF306 ) to demonstrate that the 2 - extension cannot hold .
```

**s666** · `prose#181` · assertion · 10 词元  

> This ultimately leads to the proof of Proposition REF307.

```
This ultimately leads to the proof of Proposition REF307 .
```

**s667** · `prop:state5false` · assertion · 16 词元  

> If statement MATH1342 is true, then statement MATH1343 in Proposition REF308 must be false.

```
If statement MATH1342 is true , then statement MATH1343 in Proposition REF308 must be false .
```

**s668** · `proof#183` · assertion · 18 词元  

> From Proposition REF309, at least one of statements MATH1344 or MATH1345 in Proposition REF310 is false.

```
From Proposition REF309 , at least one of statements MATH1344 or MATH1345 in Proposition REF310 is false .
```

**s669** · `proof#183` · assertion · 19 词元  

> Consequently, statement MATH1346 is also false, which confirms that statement MATH1347 in Proposition REF311 is true.

```
Consequently , statement MATH1346 is also false , which confirms that statement MATH1347 in Proposition REF311 is true .
```

**s670** · `prose#184` · assertion · 14 词元  

> In the rest of this section, we prove Propositions REF312 and REF313.

```
In the rest of this section , we prove Propositions REF312 and REF313 .
```

**s671** · `prose#185` · assertion · 36 词元  

> To prove Proposition REF314, we first establish Lemmas REF315 and REF316, which demonstrate that the existential statements MATH1348 and MATH1349 in Proposition REF317 are equivalent to their corresponding universal statements MATH1350 and MATH1351.

```
To prove Proposition REF314 , we first establish Lemmas REF315 and REF316 , which demonstrate that the existential statements MATH1348 and MATH1349 in Proposition REF317 are equivalent to their corresponding universal statements MATH1350 and MATH1351 .
```

**s672** · `lem:equistate4` · assertion · 26 词元  

> The statement MATH1352 in Proposition REF318 is equivalent to the following statement MATH1353: For every MATH1354, we have MATH1355 is detected by MATH1356.

```
The statement MATH1352 in Proposition REF318 is equivalent to the following statement MATH1353 : For every MATH1354 , we have MATH1355 is detected by MATH1356 .
```

**s673** · `lem:equistate4` · assertion · 8 词元 ⚠ relation_chain  

> In particular, MATH1357 for some MATH1358.

```
In particular , MATH1357 for some MATH1358 .
```

**s674** · `proof#187` · assertion · 12 词元  

> We only need to show that statement MATH1359 implies statement MATH1360.

```
We only need to show that statement MATH1359 implies statement MATH1360 .
```

**s675** · `proof#187` · assertion · 16 词元  

> According to REF319, MATH1361, and is generated by MATH1362 and classes of MATH1363.

```
According to REF319 , MATH1361 , and is generated by MATH1362 and classes of MATH1363 .
```

**s676** · `proof#187` · assertion · 24 词元  

> Therefore, the indeterminacy of the classical MATH1364, or the difference of any two choices of classical MATH1365, lies in MATH1366.

```
Therefore , the indeterminacy of the classical MATH1364 , or the difference of any two choices of classical MATH1365 , lies in MATH1366 .
```

**s677** · `proof#187` · assertion · 25 词元 ⚠ hyphen_affix  

> As explained in Remark REF320, MATH1367 contains no MATH1368-torsion, and therefore, the indeterminacy of the synthetic MATH1369 also belongs to MATH1370.

```
As explained in Remark REF320 , MATH1367 contains no MATH1368-torsion , and therefore , the indeterminacy of the synthetic MATH1369 also belongs to MATH1370 .
```

**s678** · `proof#187` · assertion · 17 词元  

> Since every MATH1371 has order 2, the indeterminacy of the synthetic MATH1372 lies in MATH1373.

```
Since every MATH1371 has order 2 , the indeterminacy of the synthetic MATH1372 lies in MATH1373 .
```

**s679** · `proof#187` · assertion · 35 词元  

> Therefore, if for some MATH1374, MATH1375 is detected by this specific element MATH1376, which is nonzero in MATH1377, then for any MATH1378, MATH1379 is nonzero and detected by MATH1380.

```
Therefore , if for some MATH1374 , MATH1375 is detected by this specific element MATH1376 , which is nonzero in MATH1377 , then for any MATH1378 , MATH1379 is nonzero and detected by MATH1380 .
```

**s680** · `lem:equistate5` · assertion · 28 词元  

> The statement MATH1381 in Proposition REF321 is equivalent to the following statement MATH1382: For every homotopy class MATH1383, we have MATH1384 is detected by MATH1385.

```
The statement MATH1381 in Proposition REF321 is equivalent to the following statement MATH1382 : For every homotopy class MATH1383 , we have MATH1384 is detected by MATH1385 .
```

**s681** · `lem:equistate5` · assertion · 10 词元 ⚠ relation_chain  

> In particular, we have MATH1386 for some MATH1387.

```
In particular , we have MATH1386 for some MATH1387 .
```

**s682** · `proof#189` · assertion · 48 词元  

> We only need to show that statement MATH1388 implies statement MATH1389, which is sufficient to show that the indeterminacy of MATH1390, or the difference between any two homotopy classes MATH1391, when multiplied by MATH1392, belongs to MATH1393, given that MATH1394 has MATH1395.

```
We only need to show that statement MATH1388 implies statement MATH1389 , which is sufficient to show that the indeterminacy of MATH1390 , or the difference between any two homotopy classes MATH1391 , when multiplied by MATH1392 , belongs to MATH1393 , given that MATH1394 has MATH1395 .
```

**s683** · `proof#189` · assertion · 17 词元  

> Since MATH1396 has MATH1397, the indeterminacy is generated by cycles in MATH1398 of stem 124.

```
Since MATH1396 has MATH1397 , the indeterminacy is generated by cycles in MATH1398 of stem 124 .
```

**s684** · `proof#189` · assertion · 31 词元 ⚠ hyphen_affix  

> We observe that classical cycles in MATH1399 of stem 124 are all killed by Adams MATH1400 or MATH1401-differentials, and cycles in MATH1402 are all annihilated by MATH1403 in Ext.

```
We observe that classical cycles in MATH1399 of stem 124 are all killed by Adams MATH1400 or MATH1401-differentials , and cycles in MATH1402 are all annihilated by MATH1403 in Ext .
```

**s685** · `proof#189` · assertion · 17 词元  

> Therefore, we conclude that the indeterminacy, when multiplied by MATH1404, belongs to MATH1405.

```
Therefore , we conclude that the indeterminacy , when multiplied by MATH1404 , belongs to MATH1405 .
```

**s686** · `remark#190` · assertion · 42 词元  

> From Fact REF322(2) and the rigidity Theorems REF323 and REF324 for the synthetic Adams spectral sequence for MATH1406, the right side of the equation in statement MATH1407 is nonzero if and only if statement MATH1408 is true.

```
From Fact REF322 ( 2 ) and the rigidity Theorems REF323 and REF324 for the synthetic Adams spectral sequence for MATH1406 , the right side of the equation in statement MATH1407 is nonzero if and only if statement MATH1408 is true .
```

**s687** · `prose#191` · assertion · 27 词元  

> By Lemmas REF325 and REF326, we will freely interchange statements MATH1409 and MATH1410, as well as MATH1411 and MATH1412, depending on the context.

```
By Lemmas REF325 and REF326 , we will freely interchange statements MATH1409 and MATH1410 , as well as MATH1411 and MATH1412 , depending on the context .
```

**s688** · `prose#192` · assertion · 6 词元  

> Now we prove Proposition REF327.

```
Now we prove Proposition REF327 .
```

**s689** · `proof#193/item1` · assertion · 10 词元  

> MATH1413, which is statement (4), or

```
MATH1413 , which is statement ( 4 ) , or
```

**s690** · `proof#193/item2` · assertion · 11 词元  

> MATH1414, where MATH1415 is permanent cycle in MATH1416, or

```
MATH1414 , where MATH1415 is permanent cycle in MATH1416 , or
```

**s691** · `proof#193/item3` · assertion · 5 词元 ⚠ hyphen_affix  

> MATH1417 is a MATH1418-multiple.

```
MATH1417 is a MATH1418-multiple .
```

**s692** · `proof#193/item4` · assertion · 27 词元 ⚠ hyphen_affix  

> Since in Ext, we have MATH1419, we deduce that in either possibilities (b) or (c), MATH1420 is a MATH1421-multiple.

```
Since in Ext , we have MATH1419 , we deduce that in either possibilities ( b ) or ( c ) , MATH1420 is a MATH1421-multiple .
```

**s693** · `proof#193/item4` · assertion · 8 词元  

> In other words, MATH1422 has MATH1423.

```
In other words , MATH1422 has MATH1423 .
```

**s694** · `proof#193/item4` · assertion · 44 词元 ⚠ hyphen_affix  

> In the group MATH1424, the only class that is a MATH1425-multiple is actually MATH1426-free: By Fact REF328(4), it is MATH1427 in MATH1428 and is detected by tmf (see REF329 for the Hurewicz image of tmf).

```
In the group MATH1424 , the only class that is a MATH1425-multiple is actually MATH1426-free : By Fact REF328 ( 4 ) , it is MATH1427 in MATH1428 and is detected by tmf ( see REF329 for the Hurewicz image of tmf ) .
```

**s695** · `proof#193/item4` · assertion · 26 词元  

> Since MATH1429 maps to zero in tmf, we have that MATH1430 maps to zero in tmf and therefore must be zero in this case.

```
Since MATH1429 maps to zero in tmf , we have that MATH1430 maps to zero in tmf and therefore must be zero in this case .
```

**s696** · `proof#193/item4` · assertion · 22 词元  

> This shows that if statement (4) is false, then MATH1431, and therefore MATH1432 is a permanent cycle.

```
This shows that if statement ( 4 ) is false , then MATH1431 , and therefore MATH1432 is a permanent cycle .
```

**s697** · `proof#193/item4` · assertion · 19 词元  

> Hence, we focus on the remaining possibility (a), assuming statement (4) holds:

```
Hence , we focus on the remaining possibility ( a ) , assuming statement ( 4 ) holds :
```

**s698** · `proof#193/item4` · assertion · 2 词元  

> MATH1433.

```
MATH1433 .
```

**s699** · `proof#193/item4` · assertion · 16 词元  

> By the proof of Lemma REF330, the only nonzero possibility for MATH1434 is MATH1435.

```
By the proof of Lemma REF330 , the only nonzero possibility for MATH1434 is MATH1435 .
```

**s700** · `proof#193/item4` · assertion · 32 词元  

> Therefore, if statement (5) is false, then using the same tmf detection argument, we conclude that MATH1436, and consequently, MATH1437 is a permanent cycle.

```
Therefore , if statement ( 5 ) is false , then using the same tmf detection argument , we conclude that MATH1436 , and consequently , MATH1437 is a permanent cycle .
```

**s701** · `proof#193/item4` · assertion · 19 词元  

> Finally, if statement (3) is false, an inspection reveals the only alternative classical differential:

```
Finally , if statement ( 3 ) is false , an inspection reveals the only alternative classical differential :
```

**s702** · `proof#193/item4` · assertion · 2 词元  

> MATH1438.

```
MATH1438 .
```

**s703** · `proof#193/item4` · assertion · 23 词元  

> This, combined with the tmf detection argument, would again imply MATH1439, and consequently, MATH1440 is a permanent cycle.

```
This , combined with the tmf detection argument , would again imply MATH1439 , and consequently , MATH1440 is a permanent cycle .
```

**s704** · `proof#193/item4` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s705** · `prose#194` · assertion · 15 词元  

> Before we prove Proposition REF331, we first state and prove a few lemmas.

```
Before we prove Proposition REF331 , we first state and prove a few lemmas .
```

**s706** · `prose#195` · assertion · 14 词元  

> For Lemma REF332, we draw attention to the following element in Ext:

```
For Lemma REF332 , we draw attention to the following element in Ext :
```

**s707** · `prose#195` · assertion · 2 词元  

> MATH1441.

```
MATH1441 .
```

**s708** · `prose#195` · assertion · 11 词元  

> From Tables REF333, REF334 in the Appendix, we have

```
From Tables REF333 , REF334 in the Appendix , we have
```

**s709** · `fact:x1239/item1` · assertion · 16 词元 ⚠ hyphen_affix  

> MATH1442 survives to the Adams MATH1443-page, and is not killed by any classical differential.

```
MATH1442 survives to the Adams MATH1443-page , and is not killed by any classical differential .
```

**s710** · `fact:x1239/item2` · assertion · 8 词元  

> We have a classical nonzero differential MATH1444.

```
We have a classical nonzero differential MATH1444 .
```

**s711** · `lem:x1239/item1` · assertion · 16 词元 ⚠ relation_chain  

> For any homotopy class MATH1445, there exist homotopy classes MATH1446, such that MATH1447,

```
For any homotopy class MATH1445 , there exist homotopy classes MATH1446 , such that MATH1447 ,
```

**s712** · `lem:x1239/item2` · assertion · 2 词元 ⚠ relation_chain  

> MATH1448.

```
MATH1448 .
```

**s713** · `proof#198` · assertion · 25 词元 ⚠ hyphen_affix  

> From Fact REF335(1), the element MATH1449 survives to the Adams MATH1450-page, and is not killed by any classical differential.

```
From Fact REF335 ( 1 ) , the element MATH1449 survives to the Adams MATH1450-page , and is not killed by any classical differential .
```

**s714** · `proof#198` · definition · 10 词元 ⚠ relation_chain  

> Let MATH1451 denote any homotopy class detected by MATH1452.

```
Let MATH1451 denote any homotopy class detected by MATH1452 .
```

**s715** · `proof#198` · assertion · 23 词元 ⚠ relation_chain  

> For simplicity, we also use MATH1453 to denote its images in MATH1454 for MATH1455, under the following sequence of maps:

```
For simplicity , we also use MATH1453 to denote its images in MATH1454 for MATH1455 , under the following sequence of maps :
```

**s716** · `proof#198` · assertion · 1 词元 ⚠ diagram  

> MATH1456

```
MATH1456
```

**s717** · `proof#198` · assertion · 17 词元 ⚠ hyphen_affix  

> From the nonzero MATH1457-differential in Fact REF336, we have MATH1458, on the classical MATH1459-page.

```
From the nonzero MATH1457-differential in Fact REF336 , we have MATH1458 , on the classical MATH1459-page .
```

**s718** · `proof#198` · assertion · 15 词元 ⚠ relation_chain  

> This implies synthetically, for MATH1460, MATH1461 lies in MATH1462 for any MATH1463.

```
This implies synthetically , for MATH1460 , MATH1461 lies in MATH1462 for any MATH1463 .
```

**s719** · `proof#198` · assertion · 15 词元  

> By inspection, as in the proof of Lemma REF337, MATH1464 has MATH1465.

```
By inspection , as in the proof of Lemma REF337 , MATH1464 has MATH1465 .
```

**s720** · `proof#198` · assertion · 18 词元  

> The only possibility for it to have MATH1466 is that it is detected by the element MATH1467.

```
The only possibility for it to have MATH1466 is that it is detected by the element MATH1467 .
```

**s721** · `proof#198` · assertion · 42 词元 ⚠ hyphen_affix  

> (Note that the class MATH1468 is irrelevant due to the nonzero differential MATH1469.) Since in Ext we have MATH1470, we may choose MATH1471 to be any class detected by MATH1472, with the property that MATH1473 is MATH1474-divisible.

```
( Note that the class MATH1468 is irrelevant due to the nonzero differential MATH1469. ) Since in Ext we have MATH1470 , we may choose MATH1471 to be any class detected by MATH1472 , with the property that MATH1473 is MATH1474-divisible .
```

**s722** · `proof#198` · assertion · 10 词元  

> Thus, there exists an MATH1475 such that MATH1476.

```
Thus , there exists an MATH1475 such that MATH1476 .
```

**s723** · `proof#198` · assertion · 7 词元  

> This proves the required property MATH1477.

```
This proves the required property MATH1477 .
```

**s724** · `proof#198` · assertion · 21 词元  

> For the relation in property MATH1478, we will first prove it in MATH1479 and then map it to MATH1480.

```
For the relation in property MATH1478 , we will first prove it in MATH1479 and then map it to MATH1480 .
```

**s725** · `proof#198` · assertion · 18 词元  

> By Proposition REF338 for the synthetic Adams spectral sequence for MATH1481, the expression MATH1482 has MATH1483.

```
By Proposition REF338 for the synthetic Adams spectral sequence for MATH1481 , the expression MATH1482 has MATH1483 .
```

**s726** · `proof#198` · assertion · 41 词元  

> In particular, the values MATH1484, MATH1485 can be ruled out due to the nonzero Adams differentials MATH1486, MATH1487, in the synthetic Adams spectral sequence for MATH1488, which are zero in the spectral sequence for MATH1489.

```
In particular , the values MATH1484 , MATH1485 can be ruled out due to the nonzero Adams differentials MATH1486 , MATH1487 , in the synthetic Adams spectral sequence for MATH1488 , which are zero in the spectral sequence for MATH1489 .
```

**s727** · `proof#198` · assertion · 10 词元 ⚠ hyphen_affix  

> Therefore, the expression MATH1490 is MATH1491-divisible in MATH1492.

```
Therefore , the expression MATH1490 is MATH1491-divisible in MATH1492 .
```

**s728** · `proof#198` · assertion · 13 词元  

> Mapping it further to MATH1493, we conclude that it is zero.

```
Mapping it further to MATH1493 , we conclude that it is zero .
```

**s729** · `prose#199` · assertion · 14 词元  

> For Lemma REF339, we draw attention to the following element in Ext:

```
For Lemma REF339 , we draw attention to the following element in Ext :
```

**s730** · `prose#199` · assertion · 2 词元  

> MATH1494.

```
MATH1494 .
```

**s731** · `prose#199` · assertion · 9 词元  

> From Table REF340 in the Appendix, we have

```
From Table REF340 in the Appendix , we have
```

**s732** · `fact:h02x1259` · assertion · 18 词元 ⚠ hyphen_affix  

> The element MATH1495 survives to the Adams MATH1496-page, and is not killed by any classical differential.

```
The element MATH1495 survives to the Adams MATH1496-page , and is not killed by any classical differential .
```

**s733** · `lem:toda2ext` · assertion · 29 词元  

> Assuming that both statements MATH1497 and MATH1498 in Proposition REF341 are true, the synthetic Toda bracket MATH1499 does not contain zero, and is detected by MATH1500.

```
Assuming that both statements MATH1497 and MATH1498 in Proposition REF341 are true , the synthetic Toda bracket MATH1499 does not contain zero , and is detected by MATH1500 .
```

**s734** · `lem:toda2ext` · assertion · 12 词元  

> Here MATH1501 refers to the homotopy class described in Lemma REF342.

```
Here MATH1501 refers to the homotopy class described in Lemma REF342 .
```

**s735** · `prose#202` · assertion · 26 词元  

> Note that the synthetic Toda bracket in Lemma REF343 is well defined, as the homotopy class MATH1502 in Lemma REF344 satisfies the relation MATH1503.

```
Note that the synthetic Toda bracket in Lemma REF343 is well defined , as the homotopy class MATH1502 in Lemma REF344 satisfies the relation MATH1503 .
```

**s736** · `rem:h02x1259` · assertion · 19 词元 ⚠ hyphen_affix  

> According to Fact REF345, it is not yet known whether the element MATH1504 supports a nonzero MATH1505-differential.

```
According to Fact REF345 , it is not yet known whether the element MATH1504 supports a nonzero MATH1505-differential .
```

**s737** · `rem:h02x1259` · assertion · 27 词元  

> Assuming that both statements MATH1506 and MATH1507 in Proposition REF346 are true, Lemma REF347 specifically implies that MATH1508 detects a nonzero homotopy class in MATH1509.

```
Assuming that both statements MATH1506 and MATH1507 in Proposition REF346 are true , Lemma REF347 specifically implies that MATH1508 detects a nonzero homotopy class in MATH1509 .
```

**s738** · `rem:h02x1259` · assertion · 11 词元  

> Therefore, under these assumptions, we would have MATH1510.

```
Therefore , under these assumptions , we would have MATH1510 .
```

**s739** · `proof#204` · assumption · 13 词元  

> We assume both statements MATH1511 and MATH1512 in Proposition REF348 are true.

```
We assume both statements MATH1511 and MATH1512 in Proposition REF348 are true .
```

**s740** · `proof#204` · assertion · 8 词元 ⚠ relation_chain  

> From statement MATH1513, we have MATH1514.

```
From statement MATH1513 , we have MATH1514 .
```

**s741** · `proof#204` · assertion · 38 词元 ⚠ relation_chain  

> Mapping this relation to MATH1515, and applying the following relations from Lemma REF349 MATH1516, we have MATH1517, which, from statement MATH1518 and Remark REF350, is nonzero and detected by MATH1519 in MATH1520.

```
Mapping this relation to MATH1515 , and applying the following relations from Lemma REF349 MATH1516 , we have MATH1517 , which , from statement MATH1518 and Remark REF350 , is nonzero and detected by MATH1519 in MATH1520 .
```

**s742** · `proof#204` · assertion · 12 词元 ⚠ relation_chain  

> On the other hand, since MATH1521, we have MATH1522.

```
On the other hand , since MATH1521 , we have MATH1522 .
```

**s743** · `proof#204` · assertion · 22 词元 ⚠ hyphen_affix、list_syntax  

> Therefore, the synthetic Toda bracket MATH1523 does not contain zero, and its MATH1524-multiple is detected by MATH1525 in MATH1526.

```
Therefore , the synthetic Toda bracket MATH1523 does not contain zero , and its MATH1524-multiple is detected by MATH1525 in MATH1526 .
```

**s744** · `proof#204` · assertion · 20 词元 ⚠ hyphen_affix  

> Since MATH1527 is not MATH1528-divisible in Ext, the synthetic Toda bracket is detected by an element in MATH1529.

```
Since MATH1527 is not MATH1528-divisible in Ext , the synthetic Toda bracket is detected by an element in MATH1529 .
```

**s745** · `proof#204` · assertion · 17 词元 ⚠ list_syntax、relation_chain  

> This synthetic Toda bracket MATH1530 lies in MATH1531, whose MATH1532 part is generated by MATH1533.

```
This synthetic Toda bracket MATH1530 lies in MATH1531 , whose MATH1532 part is generated by MATH1533 .
```

**s746** · `proof#204` · assertion · 11 词元 ⚠ relation_chain  

> From Table REF351 in the Appendix, we have MATH1534.

```
From Table REF351 in the Appendix , we have MATH1534 .
```

**s747** · `proof#204` · assertion · 11 词元  

> In both scenarios, MATH1535 remains and is in MATH1536.

```
In both scenarios , MATH1535 remains and is in MATH1536 .
```

**s748** · `proof#204` · assertion · 23 词元  

> For the rest of the proof, we only need to rule out the cases MATH1537 in MATH1538 and MATH1539 in MATH1540.

```
For the rest of the proof , we only need to rule out the cases MATH1537 in MATH1538 and MATH1539 in MATH1540 .
```

**s749** · `proof#204` · assertion · 22 词元 ⚠ hyphen_affix  

> For MATH1541 in MATH1542, due to the nonzero MATH1543-differential MATH1544, it can be chosen to be annihilated by MATH1545.

```
For MATH1541 in MATH1542 , due to the nonzero MATH1543-differential MATH1544 , it can be chosen to be annihilated by MATH1545 .
```

**s750** · `proof#204` · assertion · 18 词元  

> However, from statement MATH1546 and Remark REF352, MATH1547 remains nonzero in the homotopy of MATH1548.

```
However , from statement MATH1546 and Remark REF352 , MATH1547 remains nonzero in the homotopy of MATH1548 .
```

**s751** · `proof#204` · assertion · 12 词元  

> Therefore, the synthetic Toda bracket is not annihilated by MATH1549.

```
Therefore , the synthetic Toda bracket is not annihilated by MATH1549 .
```

**s752** · `proof#204` · assertion · 23 词元 ⚠ hyphen_affix  

> As discussed earlier, its MATH1550-multiple is detected by MATH1551, and thus, this case of MATH1552 can be ruled out.

```
As discussed earlier , its MATH1550-multiple is detected by MATH1551 , and thus , this case of MATH1552 can be ruled out .
```

**s753** · `proof#204` · assertion · 16 词元  

> For MATH1553 in MATH1554, we first consider a classical Toda bracket in stem 125:

```
For MATH1553 in MATH1554 , we first consider a classical Toda bracket in stem 125 :
```

**s754** · `proof#204` · assertion · 2 词元 ⚠ list_syntax  

> MATH1555.

```
MATH1555 .
```

**s755** · `proof#204` · assertion · 25 词元  

> From REF353, MATH1556, so in particular both MATH1557 and MATH1558 have order 2, and this classical Toda bracket is well defined.

```
From REF353 , MATH1556 , so in particular both MATH1557 and MATH1558 have order 2 , and this classical Toda bracket is well defined .
```

**s756** · `proof#204` · assertion · 4 词元 ⚠ hyphen_affix  

> From classical MATH1559-differentials:

```
From classical MATH1559-differentials :
```

**s757** · `proof#204` · assertion · 22 词元 ⚠ hyphen_affix、relation_chain  

> MATH1560, we obtain the following Massey product on the MATH1561-page MATH1562, and we check that it has zero indeterminacy.

```
MATH1560 , we obtain the following Massey product on the MATH1561-page MATH1562 , and we check that it has zero indeterminacy .
```

**s758** · `proof#204` · assertion · 37 词元  

> Further analysis shows that there are no crossing differentials, as per the criteria of Moss's theorem REF354 (noting that crossing differentials in Moss's theorem have a different meaning from our definition).

```
Further analysis shows that there are no crossing differentials , as per the criteria of Moss 's theorem REF354 ( noting that crossing differentials in Moss 's theorem have a different meaning from our definition ) .
```

**s759** · `proof#204` · assertion · 10 词元  

> Therefore, we have a classical Toda bracket MATH1563.

```
Therefore , we have a classical Toda bracket MATH1563 .
```

**s760** · `proof#204` · assertion · 12 词元  

> Synthetically, by inspection, we also have MATH1564 and MATH1565.

```
Synthetically , by inspection , we also have MATH1564 and MATH1565 .
```

**s761** · `proof#204` · assertion · 12 词元  

> It follows that there is a corresponding synthetic Toda bracket MATH1566.

```
It follows that there is a corresponding synthetic Toda bracket MATH1566 .
```

**s762** · `proof#204` · assertion · 7 词元  

> Multiplying by MATH1567, we get:

```
Multiplying by MATH1567 , we get :
```

**s763** · `proof#204` · assertion · 2 词元 ⚠ relation_chain  

> MATH1568.

```
MATH1568 .
```

**s764** · `proof#204` · assertion · 12 词元  

> Note that all expressions in the above equation have zero indeterminacy.

```
Note that all expressions in the above equation have zero indeterminacy .
```

**s765** · `proof#204` · assertion · 26 词元 ⚠ list_syntax  

> If the synthetic Toda bracket MATH1569 were MATH1570, mapping the above equation to MATH1571, we would then have a nonzero equation in MATH1572.

```
If the synthetic Toda bracket MATH1569 were MATH1570 , mapping the above equation to MATH1571 , we would then have a nonzero equation in MATH1572 .
```

**s766** · `proof#204` · assertion · 2 词元 ⚠ relation_chain  

> MATH1573.

```
MATH1573 .
```

**s767** · `proof#204` · assertion · 15 词元  

> For this equation to be nonzero, we must have a nonzero equation MATH1574.

```
For this equation to be nonzero , we must have a nonzero equation MATH1574 .
```

**s768** · `proof#204` · assertion · 16 词元 ⚠ relation_chain  

> However, in Ext, we have MATH1575, so this equation is not possible.

```
However , in Ext , we have MATH1575 , so this equation is not possible .
```

**s769** · `proof#204` · assertion · 19 词元 ⚠ list_syntax  

> We have ruled out the possibility that the synthetic Toda bracket MATH1576 is detected by MATH1577 or MATH1578.

```
We have ruled out the possibility that the synthetic Toda bracket MATH1576 is detected by MATH1577 or MATH1578 .
```

**s770** · `proof#204` · assertion · 12 词元  

> Therefore, we conclude that it must be detected by MATH1579.

```
Therefore , we conclude that it must be detected by MATH1579 .
```

**s771** · `prose#205` · assertion · 13 词元 ⚠ hyphen_affix  

> From the proof of Lemma REF355, we have the following MATH1580-extension.

```
From the proof of Lemma REF355 , we have the following MATH1580-extension .
```

**s772** · `cor:2ext125` · assertion · 30 词元 ⚠ relation_chain  

> Assuming that both statements MATH1581 and MATH1582 in Proposition REF356 are true, we have a relation: For any homotopy class MATH1583, MATH1584, for some MATH1585.

```
Assuming that both statements MATH1581 and MATH1582 in Proposition REF356 are true , we have a relation : For any homotopy class MATH1583 , MATH1584 , for some MATH1585 .
```

**s773** · `proof#207` · assertion · 26 词元 ⚠ list_syntax、relation_chain  

> From the proof of Lemma REF357, there exists a homotopy class MATH1586 contained in the synthetic Toda bracket MATH1587, and we have MATH1588.

```
From the proof of Lemma REF357 , there exists a homotopy class MATH1586 contained in the synthetic Toda bracket MATH1587 , and we have MATH1588 .
```

**s774** · `proof#207` · assertion · 30 词元  

> Since MATH1589 is in a strictly higher filtration than MATH1590, we may choose another class MATH1591 such that the right-hand side of the above equation is simply MATH1592.

```
Since MATH1589 is in a strictly higher filtration than MATH1590 , we may choose another class MATH1591 such that the right-hand side of the above equation is simply MATH1592 .
```

**s775** · `proof#207` · assertion · 39 词元  

> From the discussion of this synthetic Toda bracket in the proof of Lemma REF358, we know that the difference of any two classes detected by MATH1593, when multiplied by MATH1594, is not detected by MATH1595.

```
From the discussion of this synthetic Toda bracket in the proof of Lemma REF358 , we know that the difference of any two classes detected by MATH1593 , when multiplied by MATH1594 , is not detected by MATH1595 .
```

**s776** · `proof#207` · assertion · 11 词元  

> Therefore, the corollary holds for any choice of MATH1596.

```
Therefore , the corollary holds for any choice of MATH1596 .
```

**s777** · `prose#208` · assertion · 12 词元  

> We have one more Lemma REF359 before we prove Proposition REF360.

```
We have one more Lemma REF359 before we prove Proposition REF360 .
```

**s778** · `prose#209` · assertion · 10 词元  

> We draw attention to the following element in Ext:

```
We draw attention to the following element in Ext :
```

**s779** · `prose#209` · assertion · 2 词元  

> MATH1597.

```
MATH1597 .
```

**s780** · `prose#209` · assertion · 9 词元  

> From Table REF361 in the Appendix, we have

```
From Table REF361 in the Appendix , we have
```

**s781** · `fact:h1x1217` · assertion · 18 词元 ⚠ hyphen_affix  

> The element MATH1598 survives to the Adams MATH1599-page, and is not killed by any classical differential.

```
The element MATH1598 survives to the Adams MATH1599-page , and is not killed by any classical differential .
```

**s782** · `lem:nuext125` · assertion · 11 词元 ⚠ relation_chain  

> There exists a homotopy class MATH1600, such that MATH1601.

```
There exists a homotopy class MATH1600 , such that MATH1601 .
```

**s783** · `proof#212/item1` · assertion · 2 词元  

> MATH1602.

```
MATH1602 .
```

**s784** · `proof#212/item2` · assertion · 2 词元  

> MATH1603.

```
MATH1603 .
```

**s785** · `proof#212/item2` · assertion · 16 词元 ⚠ hyphen_affix  

> This is a classical Adams MATH1604-differential for MATH1605, and is obtained from our computations.

```
This is a classical Adams MATH1604-differential for MATH1605 , and is obtained from our computations .
```

**s786** · `proof#212/item4` · assertion · 17 词元 ⚠ hyphen_affix  

> The differential in (1) has no crossing, as it is a MATH1606-differential, and

```
The differential in ( 1 ) has no crossing , as it is a MATH1606-differential , and
```

**s787** · `proof#212/item5` · assertion · 13 词元  

> Upon inspection, the differential in (2) has no crossing.

```
Upon inspection , the differential in ( 2 ) has no crossing .
```

**s788** · `proof#212/item6` · assertion · 12 词元  

> MATH1607, as MATH1608 is not divisible by MATH1609 in Ext.

```
MATH1607 , as MATH1608 is not divisible by MATH1609 in Ext .
```

**s789** · `proof#212/item7` · assertion · 17 词元 ⚠ hyphen_affix  

> Since all conditions of Theorem REF362 are satisfied, we conclude that there is an MATH1610-extension:

```
Since all conditions of Theorem REF362 are satisfied , we conclude that there is an MATH1610-extension :
```

**s790** · `proof#212/item7` · assertion · 2 词元  

> MATH1611.

```
MATH1611 .
```

**s791** · `proof#212/item7` · assertion · 10 词元  

> In other words, we have the following relation:

```
In other words , we have the following relation :
```

**s792** · `proof#212/item7` · assertion · 2 词元 ⚠ relation_chain  

> MATH1612.

```
MATH1612 .
```

**s793** · `proof#212/item7` · assertion · 16 词元  

> Using the map MATH1613 from Notation REF363, we lift the above relation and obtain:

```
Using the map MATH1613 from Notation REF363 , we lift the above relation and obtain :
```

**s794** · `proof#212/item7` · assertion · 2 词元 ⚠ relation_chain  

> MATH1614.

```
MATH1614 .
```

**s795** · `proof#212/item7` · assertion · 19 词元  

> In fact, since MATH1615 in MATH1616 of Ext, we might obtain a relation of the form:

```
In fact , since MATH1615 in MATH1616 of Ext , we might obtain a relation of the form :
```

**s796** · `proof#212/item7` · assertion · 9 词元 ⚠ relation_chain  

> MATH1617, for some element MATH1618 in MATH1619.

```
MATH1617 , for some element MATH1618 in MATH1619 .
```

**s797** · `proof#212/item7` · assertion · 25 词元  

> However, upon inspection, for all MATH1620, the homotopy class MATH1621 either does not exist or can be chosen to be zero.

```
However , upon inspection , for all MATH1620 , the homotopy class MATH1621 either does not exist or can be chosen to be zero .
```

**s798** · `proof#212/item7` · assertion · 20 词元  

> Using the map MATH1622 from Notation REF364, we further push the above relation and obtain the following relation:

```
Using the map MATH1622 from Notation REF364 , we further push the above relation and obtain the following relation :
```

**s799** · `proof#212/item7` · assertion · 2 词元 ⚠ relation_chain  

> MATH1623.

```
MATH1623 .
```

**s800** · `proof#212/item7` · assertion · 5 词元  

> This completes the proof.

```
This completes the proof .
```

**s801** · `prose#213` · assertion · 6 词元  

> Now we prove Proposition REF365.

```
Now we prove Proposition REF365 .
```

**s802** · `prose#214` · assertion · 10 词元  

> We draw attention to the following elements in Ext:

```
We draw attention to the following elements in Ext :
```

**s803** · `prose#214` · assertion · 2 词元 ⚠ relation_chain  

> MATH1624.

```
MATH1624 .
```

**s804** · `prose#214` · assertion · 9 词元  

> From Table REF366 in the Appendix, we have

```
From Table REF366 in the Appendix , we have
```

**s805** · `fact:stem122/item2` · assertion · 9 词元 ⚠ hyphen_affix  

> The element MATH1625 survives to the Adams MATH1626-page.

```
The element MATH1625 survives to the Adams MATH1626-page .
```

**s806** · `fact:stem122/item3` · assertion · 9 词元 ⚠ hyphen_affix  

> The element MATH1627 survives to the Adams MATH1628-page.

```
The element MATH1627 survives to the Adams MATH1628-page .
```

**s807** · `proof#216` · assumption · 11 词元  

> We assume that statement MATH1629 in Proposition REF367 is true.

```
We assume that statement MATH1629 in Proposition REF367 is true .
```

**s808** · `proof#216` · assertion · 15 词元  

> For the sake of a contradiction, we also assume statement MATH1630 is true.

```
For the sake of a contradiction , we also assume statement MATH1630 is true .
```

**s809** · `proof#216` · assertion · 22 词元 ⚠ relation_chain  

> From Lemma REF368 and Corollary REF369, there exists a homotopy class MATH1631, such that MATH1632, for some MATH1633.

```
From Lemma REF368 and Corollary REF369 , there exists a homotopy class MATH1631 , such that MATH1632 , for some MATH1633 .
```

**s810** · `proof#216` · assertion · 30 词元  

> Note that statement MATH1634 in Proposition REF370, Fact REF371(2), and Proposition REF372 imply that the expression MATH1635 is nonzero in the homotopy of MATH1636.

```
Note that statement MATH1634 in Proposition REF370 , Fact REF371 ( 2 ) , and Proposition REF372 imply that the expression MATH1635 is nonzero in the homotopy of MATH1636 .
```

**s811** · `proof#216` · assertion · 27 词元 ⚠ hyphen_affix  

> Since the element detecting MATH1637 in not an MATH1638-multiple in Ext, we must have the expression MATH1639 in MATH1640 be nonzero, and have MATH1641.

```
Since the element detecting MATH1637 in not an MATH1638-multiple in Ext , we must have the expression MATH1639 in MATH1640 be nonzero , and have MATH1641 .
```

**s812** · `proof#216` · assertion · 8 词元  

> Upon inspection, the only possibilities are:

```
Upon inspection , the only possibilities are :
```

**s813** · `proof#216` · assertion · 2 词元 ⚠ relation_chain  

> MATH1642.

```
MATH1642 .
```

**s814** · `proof#216` · assertion · 33 词元  

> From Fact REF373 both MATH1643 and MATH1644 are nonzero permanent cycles in the classical Adams spectral sequence, so either possibility would lift to a relation in the homotopy groups of MATH1645.

```
From Fact REF373 both MATH1643 and MATH1644 are nonzero permanent cycles in the classical Adams spectral sequence , so either possibility would lift to a relation in the homotopy groups of MATH1645 .
```

**s815** · `proof#216` · assertion · 11 词元  

> For the case of MATH1646, consider the expression MATH1647.

```
For the case of MATH1646 , consider the expression MATH1647 .
```

**s816** · `proof#216` · assertion · 19 词元 ⚠ hyphen_affix  

> Since MATH1648 in MATH1649 is killed by a classical MATH1650-differential, we know that MATH1651 is in MATH1652.

```
Since MATH1648 in MATH1649 is killed by a classical MATH1650-differential , we know that MATH1651 is in MATH1652 .
```

**s817** · `proof#216` · assertion · 24 词元 ⚠ hyphen_affix  

> Upon inspection, the permanent cycles in MATH1653 are all killed by MATH1654 or MATH1655-differentials, and thus, MATH1656 is in MATH1657.

```
Upon inspection , the permanent cycles in MATH1653 are all killed by MATH1654 or MATH1655-differentials , and thus , MATH1656 is in MATH1657 .
```

**s818** · `proof#216` · assertion · 19 词元 ⚠ relation_chain  

> Therefore, for the above relation in the homotopy of MATH1658 to hold, we must have MATH1659.

```
Therefore , for the above relation in the homotopy of MATH1658 to hold , we must have MATH1659 .
```

**s819** · `proof#216` · assertion · 11 词元  

> For the case of MATH1660, consider the expression MATH1661.

```
For the case of MATH1660 , consider the expression MATH1661 .
```

**s820** · `proof#216` · assertion · 19 词元 ⚠ hyphen_affix  

> Since MATH1662 in MATH1663 is killed by a classical MATH1664-differential, we know that MATH1665 is in MATH1666.

```
Since MATH1662 in MATH1663 is killed by a classical MATH1664-differential , we know that MATH1665 is in MATH1666 .
```

**s821** · `proof#216` · assertion · 19 词元 ⚠ relation_chain  

> Therefore, for the above relation in the homotopy of MATH1667 to hold, we must have MATH1668.

```
Therefore , for the above relation in the homotopy of MATH1667 to hold , we must have MATH1668 .
```

**s822** · `proof#216` · assertion · 14 词元 ⚠ hyphen_affix  

> In both cases, MATH1669 is a MATH1670-multiple in the homotopy of MATH1671.

```
In both cases , MATH1669 is a MATH1670-multiple in the homotopy of MATH1671 .
```

**s823** · `proof#216` · assertion · 11 词元  

> Since the classical MATH1672 has MATH1673, we have MATH1674.

```
Since the classical MATH1672 has MATH1673 , we have MATH1674 .
```

**s824** · `proof#216` · assertion · 57 词元 ⚠ constraint_from_trigger、hyphen_affix  

> By the rigidity Theorem REF374 of the synthetic Adams spectral sequence for MATH1675, we know that the element MATH1676 must be killed by a synthetic Adams differential, which corresponds to to a statement that in the classical Adams spectral sequence of MATH1677, the element MATH1678 must be killed by a MATH1679-differential for MATH1680.

```
By the rigidity Theorem REF374 of the synthetic Adams spectral sequence for MATH1675 , we know that the element MATH1676 must be killed by a synthetic Adams differential , which corresponds to to a statement that in the classical Adams spectral sequence of MATH1677 , the element MATH1678 must be killed by a MATH1679-differential for MATH1680 .
```

**s825** · `proof#216` · assertion · 50 词元 ⚠ constraint_from_trigger、relation_chain  

> However, from Table REF375 (obtained from REF376 REF377, and can be visualized from REF378), in the classical Adams spectral sequence of MATH1681, the element MATH1682 is not killed by any MATH1683 for MATH1684 (from the range of MATH1685 in stem 126).

```
However , from Table REF375 ( obtained from REF376 REF377 , and can be visualized from REF378 ) , in the classical Adams spectral sequence of MATH1681 , the element MATH1682 is not killed by any MATH1683 for MATH1684 ( from the range of MATH1685 in stem 126 ) .
```

**s826** · `proof#216` · assertion · 8 词元  

> Therefore, we arrive at a contradiction.

```
Therefore , we arrive at a contradiction .
```

### 9. Appendix: The classical Adams spectral sequence in the range $122 \le t-s \le 127, s \le 25$

17 句，263 词元。

**s827** · `prose#218` · assertion · 17 词元  

> We provide a brief overview of Lin's computer program for computing Adams differentials and extensions.

```
We provide a brief overview of Lin 's computer program for computing Adams differentials and extensions .
```

**s828** · `prose#218` · assertion · 15 词元  

> The program's functionality for propagating differentials and extensions relies on the following data:

```
The program 's functionality for propagating differentials and extensions relies on the following data :
```

**s829** · `prose#219/item` · assertion · 10 词元 ⚠ hyphen_affix  

> The Adams MATH1686-pages of a collection of CW spectra.

```
The Adams MATH1686-pages of a collection of CW spectra .
```

**s830** · `prose#220/item` · assertion · 5 词元 ⚠ hyphen_affix  

> Maps between these MATH1687-pages.

```
Maps between these MATH1687-pages .
```

**s831** · `prose#221/item` · assertion · 7 词元 ⚠ hyphen_affix  

> Adams MATH1688-differentials for certain CW spectra.

```
Adams MATH1688-differentials for certain CW spectra .
```

**s832** · `prose#222/item` · assertion · 44 词元  

> There are three manually added differentials: MATH1689 and MATH1690 in the Adams spectral sequence of MATH1691 (from the image of MATH1692), and MATH1693 in the Adams spectral sequence of MATH1694, derived from power operations (Bruner-Rognes REF379).

```
There are three manually added differentials : MATH1689 and MATH1690 in the Adams spectral sequence of MATH1691 ( from the image of MATH1692 ) , and MATH1693 in the Adams spectral sequence of MATH1694 , derived from power operations ( Bruner-Rognes REF379 ) .
```

**s833** · `prose#223` · assertion · 10 词元  

> Detailed descriptions of these data are available in REF380.

```
Detailed descriptions of these data are available in REF380 .
```

**s834** · `prose#223` · assertion · 32 词元  

> Lin’s program extends these results by computing additional Adams differentials using tools such as the Leibniz rule, naturality, the Generalized Leibniz Rule, and the Generalized Mahowald Trick.

```
Lin ’s program extends these results by computing additional Adams differentials using tools such as the Leibniz rule , naturality , the Generalized Leibniz Rule , and the Generalized Mahowald Trick .
```

**s835** · `prose#223` · assertion · 12 词元  

> All computed differentials and extensions are accessible via interactive plots REF381.

```
All computed differentials and extensions are accessible via interactive plots REF381 .
```

**s836** · `prose#224` · assertion · 15 词元  

> Moreover, the proofs provided in REF382 offer more information than the interactive plots.

```
Moreover , the proofs provided in REF382 offer more information than the interactive plots .
```

**s837** · `prose#224` · assertion · 18 词元  

> These proofs include numerous disproofs of potential differentials, even for cases where the differentials remain unresolved.

```
These proofs include numerous disproofs of potential differentials , even for cases where the differentials remain unresolved .
```

**s838** · `prose#224` · assertion · 6 词元  

> For example, consider MATH1695.

```
For example , consider MATH1695 .
```

**s839** · `prose#224` · assertion · 21 词元 ⚠ hyphen_affix  

> The spectral sequence plot for MATH1696 shows that MATH1697 survives to the MATH1698-page, but the value of MATH1699 undetermined.

```
The spectral sequence plot for MATH1696 shows that MATH1697 survives to the MATH1698-page , but the value of MATH1699 undetermined .
```

**s840** · `prose#224` · assertion · 20 词元  

> By analyzing the proofs in REF383, we observe that many potential values for MATH1700 have been ruled out.

```
By analyzing the proofs in REF383 , we observe that many potential values for MATH1700 have been ruled out .
```

**s841** · `prose#224` · assertion · 5 词元  

> Consequently, we conclude:

```
Consequently , we conclude :
```

**s842** · `prose#224` · assertion · 2 词元  

> MATH1701.

```
MATH1701 .
```

**s843** · `prose#225` · assertion · 24 词元 ⚠ relation_chain  

> Tables REF384-REF385 present results from Lin’s program for the classical Adams spectral sequence of the sphere in the range MATH1702.

```
Tables REF384 - REF385 present results from Lin ’s program for the classical Adams spectral sequence of the sphere in the range MATH1702 .
```
