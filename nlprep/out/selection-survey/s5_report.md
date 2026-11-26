# S5：每个词的语义精确率（模型判角色）

样本来自 600 篇（`papers600.txt`），每词最多 20 句；模型按 7 类判，与词表标注一致的算对，`abstain` 不计。≥95% 且 n≥10 才算 S5 通过。

| 词 | 类别 | certainty | s5 | 决定 |
|:--|:--|:--|--:|:--|
| `cand-it-is-clear` | continuation | candidate | 0% | demote |
| `cand-it-remains` | continuation | candidate | 0% | demote |
| `cand-it-suffices` | continuation | candidate | 0% | demote |
| `cand-there-exist` | conclusion | candidate | 0% | demote |
| `cand-there-exists` | conclusion | candidate | 0% | demote |
| `cand-we-need` | continuation | candidate | 0% | demote |
| `cand-we-remark` | continuation | candidate | 0% | demote |
| `cand-we-see` | continuation | candidate | 0% | demote |
| `conclusion-one-obtains` | conclusion | candidate | 0% | demote |
| `conclusion-there-is` | conclusion | candidate | 0% | demote |
| `continuation-as-a-result` | continuation | candidate | 0% | demote |
| `continuation-recall` | continuation | candidate | 0% | demote |
| `ex-in-this-case` | premise | candidate | 0% | demote |
| `ex-in-view-of` | conclusion | candidate | 0% | demote |
| `ex-it-is-well-known` | conclusion | candidate | 0% | demote |
| `ex-it-suffices-to` | continuation | candidate | 0% | demote |
| `cand-it-is-easy` | continuation | candidate | 5% | demote |
| `cand-the-above` | continuation | candidate | 5% | demote |
| `cand-we-may` | continuation | candidate | 5% | demote |
| `cand-we-use` | continuation | candidate | 5% | demote |
| `continuation-notice` | continuation | candidate | 5% | demote |
| `cand-one-can` | continuation | candidate | 10% | demote |
| `cand-we-can` | continuation | candidate | 10% | demote |
| `cand-as-above` | continuation | candidate | 15% | demote |
| `continuation-as-above` | continuation | candidate | 15% | demote |
| `continuation-on-the-other-hand` | continuation | candidate | 15% | demote |
| `cand-in-general` | continuation | candidate | 20% | demote |
| `continuation-observe` | continuation | candidate | 20% | demote |
| `premise-for-all` | premise | candidate | 20% | demote |
| `cand-for-all` | premise | candidate | 25% | demote |
| `conclusion-this-is` | conclusion | candidate | 25% | demote |
| `continuation-also` | continuation | candidate | 25% | demote |
| `continuation-remark-that` | continuation | candidate | 25% | demote |
| `ex-in-the-case` | premise | candidate | 25% | demote |
| `cand-let-us-now` | premise | candidate | 30% | demote |
| `cand-we-note` | continuation | candidate | 30% | demote |
| `cand-we-prove` | conclusion | candidate | 30% | demote |
| `continuation-more-generally` | continuation | candidate | 30% | demote |
| `ex-it-remains-to` | continuation | candidate | 33% | demote |
| `cand-as-before` | continuation | candidate | 35% | demote |
| `cand-in-fact` | continuation | candidate | 35% | demote |
| `continuation-note-that` | continuation | candidate | 35% | demote |
| `cand-for-each` | premise | candidate | 40% | demote |
| `cand-we-also` | continuation | candidate | 40% | demote |
| `cand-we-show` | conclusion | candidate | 40% | demote |
| `cand-let-us` | premise | candidate | 45% | demote |
| `continuation-it-is` | continuation | candidate | 45% | demote |
| `premise-let-us` | premise | candidate | 45% | demote |
| `cand-in-the-sequel` | context | candidate | 50% | demote |
| `context-in-the-sequel` | context | candidate | 50% | demote |
| `ex-for-instance` | continuation | candidate | 50% | demote |
| `cand-we-further` | continuation | candidate | 55% | demote |
| `continuation-similarly` | continuation | candidate | 55% | demote |
| `premise-consider` | premise | candidate | 55% | demote |
| `context-in-this-paper` | context | candidate | 58% | demote |
| `cand-by-corollary` | conclusion | candidate | 60% | demote |
| `conclusion-by-ref` | conclusion | candidate | 60% | demote |
| `continuation-in-other-words` | continuation | candidate | 60% | demote |
| `cand-for-some` | premise | candidate | 63% | demote |
| `conclusion-we-have` | conclusion | candidate | 65% | demote |
| `continuation-in-addition` | continuation | candidate | 65% | demote |
| `premise-for-any` | premise | candidate | 65% | demote |
| `context-in-this-section` | context | candidate | 67% | demote |
| `context-we-write` | context | candidate | 67% | demote |
| `ex-more-precisely` | continuation | candidate | 67% | demote |
| `conclusion-by` | conclusion | candidate | 70% | demote |
| `premise-if` | premise | candidate | 70% | demote |
| `cand-in-this-paper` | context | candidate | 75% | demote |
| `cand-in-this-section` | context | candidate | 75% | demote |
| `conclusion-if-then` | conclusion | candidate | 75% | demote |
| `conclusion-thus` | conclusion | candidate | 75% | demote |
| `context-throughout-the-paper` | context | candidate | 75% | demote |
| `context-we-put` | context | candidate | 75% | demote |
| `continuation-in-particular` | continuation | candidate | 75% | demote |
| `cand-by-theorem` | conclusion | candidate | 80% | demote |
| `cand-for-any` | premise | candidate | 80% | demote |
| `cand-for-every` | premise | candidate | 80% | demote |
| `conclusion-by-the` | conclusion | candidate | 80% | demote |
| `conclusion-we-get` | conclusion | candidate | 80% | demote |
| `ex-in-what-follows` | convention | candidate | 82% | demote |
| `context-let` | context | candidate | 83% | demote |
| `convention-throughout` | convention | candidate | 83% | demote |
| `cand-by-proposition` | conclusion | candidate | 85% | demote |
| `conclusion-this-shows` | conclusion | candidate | 85% | demote |
| `premise-we-fix` | premise | candidate | 85% | demote |
| `conclusion-as-a-consequence` | conclusion | candidate | 90% | demote |
| `conclusion-by-lemma` | conclusion | candidate | 90% | demote |
| `conclusion-since` | conclusion | candidate | 90% | demote |
| `conclusion-then` | conclusion | candidate | 90% | demote |
| `conclusion-therefore` | conclusion | candidate | 90% | demote |
| `conclusion-this-proves` | conclusion | candidate | 90% | demote |
| `conclusion-we-obtain` | conclusion | candidate | 90% | demote |
| `premise-take` | premise | candidate | 90% | demote |
| `context-as-usual` | context | candidate | 92% | demote |
| `conclusion-hence` | conclusion | certain | 95% | pass |
| `conclusion-it-follows` | conclusion | certain | 95% | pass |
| `continuation-further` | continuation | certain | 95% | pass |
| `continuation-furthermore` | continuation | certain | 95% | pass |
| `premise-for-every` | premise | certain | 95% | pass |
| `cand-by-lemma` | conclusion | certain | 100% | pass |
| `conclusion-consequently` | conclusion | certain | 100% | pass |
| `conclusion-this-implies` | conclusion | certain | 100% | pass |
| `conclusion-we-claim` | conclusion | certain | 100% | pass |
| `conclusion-we-conclude` | conclusion | certain | 100% | pass |
| `conclusion-we-deduce` | conclusion | certain | 100% | pass |
| `conclusion-we-obtain2` | conclusion | certain | 100% | pass |
| `conclusion-we-show` | conclusion | candidate | insufficient (8 answered) | insufficient |
| `context-fix` | context | certain | 100% | pass |
| `context-for-the-rest` | context | certain | 100% | pass |
| `context-let-us-denote` | context | certain | 100% | pass |
| `context-we-define` | context | certain | 100% | pass |
| `context-we-denote` | context | certain | 100% | pass |
| `context-we-say` | context | certain | 100% | pass |
| `continuation-moreover` | continuation | certain | 100% | pass |
| `convention-from-now-on` | convention | certain | 100% | pass |
| `convention-henceforth` | convention | certain | 100% | pass |
| `convention-unless-otherwise` | convention | certain | 100% | pass |
| `definition-define` | definition | certain | 100% | pass |
| `definition-is-called` | definition | certain | 100% | pass |
| `definition-is-said-to-be` | definition | certain | 100% | pass |
| `definition-we-say` | definition | certain | 100% | pass |
| `ex-we-call` | definition | certain | 100% | pass |
| `ex-we-conclude-that` | conclusion | certain | 100% | pass |
| `ex-we-denote-by` | definition | certain | 100% | pass |
| `ex-we-may-assume` | premise | certain | 100% | pass |
| `ex-we-say-that` | definition | certain | 100% | pass |
| `leadin-we-now` | leadin | candidate | insufficient (2 answered) | insufficient |
| `premise-assume` | premise | certain | 100% | pass |
| `premise-assume-that` | premise | certain | 100% | pass |
| `premise-choose` | premise | certain | 100% | pass |
| `premise-fix` | premise | certain | 100% | pass |
| `premise-let` | premise | certain | 100% | pass |
| `premise-suppose` | premise | certain | 100% | pass |
| `premise-suppose-that` | premise | certain | 100% | pass |
| `premise-we-assume` | premise | certain | 100% | pass |
| `premise-we-suppose` | premise | certain | 100% | pass |
| `premise-without-loss` | premise | certain | 100% | pass |

## 汇总

| 项 | 数 |
|:--|--:|
| 表内条目 | 153 |
| certain（S4 通过 + S5 ≥95%） | 43 |
| candidate | 110 |
| S5 通过 | 41 |
| S5 低于阈值而降级 | 31 |
| 样本不足 | 2 |
