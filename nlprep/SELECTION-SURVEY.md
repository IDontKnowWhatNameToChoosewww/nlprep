# 需要保留的句子长什么样：100 篇调研

2026-11-22。为"选句"这一步做的调研：从骨架与形式化的角度，哪些句子必须保留，它们经典的写法是什么，
以及仅靠环境名能选对多少。**只读调研，没有改代码。**

## 0. 样本与方法

| 项 | 值 |
|:--|:--|
| 样本 | `newarticle/manifest.tsv` 按 id 排序后每 56 篇取 1 篇，共 **100 篇**（id 列表见 `out/selection-survey/papers.txt`） |
| 处理 | 当前 HEAD（`d0d3a12`）的 `normalize.py` + `latex2nl.py --canonical`，不调模型 |
| 失败 | 0 篇 |
| 规模 | **71,862 句**；单元 15,000+ |
| 归类 | 环境名按正则归到"用途"（见 §1）；列表条目按单元 id 的 `/item` 前缀并回所属单元 |
| 句型 | 首词与关键词的正则匹配，**是近似统计**；数字用来看分布和量级，不是精确计数 |
| 复现 | `out/selection-survey/` 下四个脚本，依次运行 `survey_keep.py`、`survey_agg.py`、`survey_ex.py`、`survey_more.py` |

例句里 `$…$` 是公式（超过 40 字截断为 `…`），`[ref:标签]`、`[cite:键]` 是引用；`‖` 分隔同一单元里的句子。

---

## 1. 全景：句子落在哪里

| 用途 | 句数 | 占比 | 出现的论文数 | 环境名（按句数） |
|:--|--:|--:|--:|:--|
| 正文 | 32,398 | 45.1% | 100 | `prose`（列表条目另计 854 个单元） |
| 证明 | 25,305 | 35.2% | 96 | `proof` |
| **断言** | **8,570** | **11.9%** | **99** | lemma 3,044、proposition 2,341、theorem 2,320、corollary 771、fact 53、claim 20、observation 13、property 6 |
| 注记与例子 | 3,064 | 4.3% | 83 | remark 2,198、example 866 |
| **定义** | **1,682** | **2.3%** | **77** | definition 1,638、construction 44 |
| 名字认不出的环境 | 563 | 0.8% | 11 | `taller` 491、`main` 30、`step` 14、`rewriting` 12、acknowledgments 8 … |
| **记号** | **137** | 0.2% | 10 | notation 124、convention 7、terminology 6 |
| **未断言** | **110** | 0.2% | 27 | conjecture 76、question 20、problem 14 |
| **设定** | **33** | 0.05% | 7 | assumption 29、hypothesis 3、setting 1 |

要点：

- **陈述类环境（断言 + 定义 + 记号 + 设定 + 未断言）合计 10,532 句、3,918 个单元，占 14.7%。**
- 环境名的长尾不可忽视：`taller`（1512.07573，`\newtheorem{taller}[lemma]{$\!\!$}`，显示名为空，**实际是 491 句的定理类环境**）按名字归不了类；`main`、`step` 也是论文自定义名。按名字列清单的做法一定会漏。
- 设定与记号环境很少（7 篇、10 篇），说明**多数论文把约定写在正文里**，不写成环境（§4）。

---

## 2. 陈述单元的形状

| 每单元句数 | 1 | 2 | 3 | 4 | 5 | ≥6 |
|:--|--:|--:|--:|--:|--:|--:|
| 单元数 | 1,166 | 1,157 | 683 | 403 | 209 | 300 |

- **70% 的陈述单元不止一句**（2,752 / 3,918），所以必须按单元选，不能按句子选；
- **574 个单元（15%）带列表条目**，(a)(b)(c) 是并列的结论或条件；
- 陈述句长度：中位 14 词、p90 30 词、最长 168 词。

---

## 3. 经典句型

### 3.1 断言（3,233 个单元）

按单元第一句的开头分类：

| 开头 | 单元数 | 占比 | 骨架含义 |
|:--|--:|--:|:--|
| `Let …` | 1,325 | 41% | 引入变量与假设，结论在后面 |
| `The / A <名词> …` | 336 | 10% | 直接断言 |
| `For all / any / every / each …` | 247 | 8% | 全称量词 |
| `Suppose / Assume …` | 243 | 8% | 假设 |
| `If …` | 181 | 6% | 条件 |
| `There exists / There is …` | 168 | 5% | 存在量词 |
| `For <其他> …` | 133 | 4% | 多为参数范围（`For $d\ge 2$`） |
| 公式开头 | 72 | 2% | 公式作主语 |
| `We …` | 55 | 2% | `We have …`、`We can …` |
| 条目编号开头 | 49 | 2% | 列表式陈述 |
| `Fix …` | 41 | 1% | 引入变量 |
| `Under / With / In the setting of …` | 39 | 1% | **引用前文设定** |
| `Given …` | 34 | 1% | 引入变量 |
| 其他 | 约 310 | 10% | — |

单元内部出现的结构词（一个单元可多项）：

| 结构 | 单元数 | 结构 | 单元数 |
|:--|--:|:--|--:|
| `then` | 1,895 | `where …`（后置定义） | 508 |
| `there exists / there is` | 992 | `not / no` | 230 |
| `for all / any / every / each` | 980 | `iff / if and only if` | 174 |
| `such that` | 910 | `in particular` | 168 |
| 引用本文标签 `[ref:]` | 560 | 至多 / 至少 / 有限多个 | 147 |
| `satisfying / satisfies` | 299 | `unique` | 119 |
| `the following are equivalent / hold` | 89 | 引用外部文献 `[cite:]` | 85 |

**典型写法与例句**（单元数是关键词匹配的近似值）：

**A1 `Let … . Then …`**（911 个单元，最常见的形态）

> Let $\Gamma$ be a finitely generated group of exponential growth. ‖ Then the Martin boundary of $\Gamma$ with respect to any non-degenerate probability measure $\mu$ on $\Gamma$ is non-trivial.（1906.11723，theorem）

> Let $U \subset \subset M \setminus \partial M$ be a neighborhood of $\Sigma$, and $\beta \in (0, 1)$. ‖ Then, for sufficiently large $i$, $\varepsilon_i |\nabla u_i| \geq c > 0$ on $U \cap \{ |u_i| \leq 1-\beta \}$.（1803.02716，lemma）

**A3 `Suppose / Assume … . Then …`**（243）

> Assume that $f: X\rightarrow X$ is a $q$-straight endomorphism for some $q\geq 1$. ‖ Then for every $j\in G(X)$, we have $\alpha^-_j(f)=\alpha_j(f)=q^{j/2}$.（2412.01216，corollary）

**A4 `If …, then …`**（181）

> If two rewritings steps in ${}^\circ \mathsf{S}$ apply to the same cup and cap, then they are ${}^\circ \mathsf{E}$-congruent.（2502.03028，lemma）

**A5 全称量词开头**（247）

> For each $i\geq 0$ the map $L_i\colon H_i(V_b)\rightarrow H_{i+1}(M,…$ is injective.（1607.08880，proposition）

**A6 存在**（168）

> There exists ${C} \ll_{X,\alpha}1$ so that for all $\ell\in\mathbb{N}$ and all $y\in Y$, we have $\nu^{(\ell)}* f_Y(y)\leq e^{-\ell} f_Y(y…$.（2112.14562，lemma）

**A7 等价条件或条目清单**（184）

> If $X$ is a complete CAT $(0)$ space and $\Gamma<\mathrm{Isom}(X)$, then the following conditions are equivalent: ‖ $\Gamma$ has a bounded orbit in $X$; ‖ all $\Gamma$-orbits in $X$ are bounded; ‖ $\fix(\Gamma)$ is non-empty.（2505.00943，proposition）

**A8 直接断言 `The X is …`**（336）

> The projection $\pi_2: \mathcal{I} \rightarrow …$ is a $\mathbb{C}^*$-equivariant birational map.（1905.12404，lemma）

**A9 公式作主语**（51）

> $i^\ast_e:\operatorname{Qch}_\alpha(G,…$ is also an equivalence of categories.（2007.04924，corollary）

**A10 引用前文设定**（23 个以此开头；整体见 §5）

> In the setting of Proposition [ref:prop:piY_surjective], if $W_1$, $W_2$, and $W_3$ are irreducible $\mathcal{L}(p)$-modules, then …（2202.05496，proposition）

> Under the above assumptions, $\Lambda$ is automatically mixing (and even Bernoulli).（1711.08665，theorem）

**A11 充要条件**（174）

> Let $X$ be a group and let $Y\trianglelefteq X$ be a normal subgroup. ‖ If $\chi$ and $\psi$ are virtual characters of $Y$, then $\chi\uparrow^X=\psi\uparrow^X$ if and only if $\chi\uparrow^X|_Y=\psi\uparrow^X|_Y$.（1710.08780，proposition）

**后置定义 `…, where …`**（508 个单元）：断言里先用、句尾才定义的符号。

> Every Ford circle $C_0 = (q^2, 1 + 2 pq \mathbf{i})$ is part of a proper quadruple $(C_0,C_1,C_2,C_3)$, where $C_1 = (q_1^2, …)$, $C_2 = (q_2^2, …)$, and $C_3 = (0,-1)$.（1309.3267）

### 3.2 定义（577 个单元）

| 开头 | 单元数 | 骨架含义 |
|:--|--:|:--|
| `Let …` | 172 | 先引入对象，下一句给出定义 |
| `The / A <名词> …` | 102 | |
| `A/An <名词> … is called / is said …` | 69 | 被定义词在句中 |
| `We say / We call / We define …` | 42 | |
| `Given …` | 29 | 带参数的定义 |
| `For …` | 38 | |
| 条目编号开头 | 19 | 条件清单 |
| `Define …` | 14 | |

单元内：`is called / is said to be / we say` 185、`for all/any/every/each` 165、`such that` 140、`where` 114。

**D1 `We say … if …` / `X is called … if …`**（185）——被定义的词是一个形容词或名词，定义体是条件：

> We call a cohomological correspondence $c\in \mathcal C(X,X)$ effective if it takes form $c=cl(\Gamma)$ where $\Gamma$ is an effective cycle in $X\times X$ of dimension $d$.（2412.01216）

> A regular polyhedral decomposition $\mathscr{P}$ is called elementary if for any cell $\sigma\in\mathscr{P}$, the dual cell $\check{\sigma}$ is an elementary simplex.（2004.00523）

**D2 `A/An <名词> is …`**（63）——定义性的 is：

> A K3 surface $X$ is a compact, complex surface with $h^1(X)=0$ and $K_X=\mathcal{O}_X$.（2101.12186）

**D3 `Let / Define X := …`**（257）——用公式下定义：

> Given a bipartite graph $G=(\mathcal{V},\mathcal{W},\mathcal{E})$, we define the neighbourhood sets by $\Gamma_G(v):=\{w\in\mathcal{W}:(v,w)\in…$, and $\Gamma_G(w):=\{v\in\mathcal{V}:…$.（2404.14628）

**D5 条件清单**（52）：

> A function $W \in C^{\infty}(\mathbf{R})$ is a double-well potential if: ‖ 1. $W$ is non-negative and vanishes precisely at $\pm 1$; ‖ 2. $W$ satisfies $W'(0) = 0$, … ‖ 3. $W''(\pm 1) =2$;（1803.02716）

### 3.3 记号、设定、未断言（环境形式）

| 类 | 例句 |
|:--|:--|
| 记号（38 单元） | For a natural number $n$, we denote by $t_n\colon\mathbb Z\rightarrow\mathbb Z$ the monotone map given by $i\mapsto i+1$ …（1811.02461，notation） |
| 设定（11 单元） | All polyhedral decompositions in this paper are assumed to be regular; in particular, they are integral and toric.（2004.00523，assumption） |
| 设定·条件清单 | i. $F$ satisfies the ellipticity condition ([ref:second-derivative1]). ‖ i. The second derivative of $F$ is non-negative …（1708.05648，assumption） |
| 未断言（59 单元） | Is the Menger property preserved by finite products of metrizable spaces under $\mathfrak u<\mathfrak g$?（1806.10385，question） |

未断言类里，conjecture 的句型与断言相同，question 和 problem 是问句。

---

## 4. 正文里的上下文（32,398 句正文）

不在任何陈述环境里、却是理解陈述所必需的句子：

| 类 | 句数 | 出现的论文 | 典型写法 |
|:--|--:|--:|:--|
| **记号引入** | 2,239 | 98 | `Let …`、`We denote by …`、`Write …` |
| **正文里的定义** | 1,126 | 94 | `we say`、`we call`、`is called`、`is said to be`、`is defined as` |
| **用公式下定义** | 862 | 76 | `We put $\mathrm{Fix}(f) := \{…\}$` |
| **全局或局部约定** | 119 | — | `Throughout`、`Henceforth`、`From now on`、`Unless otherwise stated` |
| **Fix** | 141 | 58 | `We fix a compact spin manifold $X$ …` |
| 章节导览（**不是**约定） | 385 | — | `In this section, we give three examples …` |

例句：

> We denote by $m(f,\zeta)$ the fixed-point multiplicity of $f$ at $\zeta\in\mathrm{Fix}(f)$.（0708.2512，记号）

> When this holds, we say that the matrix $A$ is integer superharmonic, and we call $g$ an integer superharmonic representative for $A$.（1309.3267，正文定义）

> For $d \geq 2$, we put $\mathrm{Poly}_d := \{f \in \mathbb{C}[z] …\}$.（0708.2512，公式定义）

> Throughout the whole article, unless otherwise stated, we will write $A \lesssim B$ if there is an absolute constant $C>0$ such that $A\leq CB$.（1504.04132，约定）

> Unless otherwise stated, the statements we underline in this paper will be assumed through out the rest of this paper.（1508.02032，约定）

> We fix our notation first, which is valid throughout Sections [ref:sec.5] and [ref:sec.6].（0708.2512，带范围的约定）

要点：

- **正文里的上下文比环境形式的记号/设定多得多**：环境里的记号和设定只有 49 个单元，正文里的记号、定义、约定加起来超过 4,000 句，几乎每篇都有；
- **`In this section …` 绝大多数是导览**，不是约定，不能用"In this section"作约定判据；真正的约定词是 `Throughout`、`Henceforth`、`From now on`、`Unless otherwise stated`；
- 约定常带**生效范围**："throughout this paper"、"throughout Sections 5 and 6"、"in this section"，选句要记下范围。

---

## 5. 陈述对外的依赖

陈述单元里出现的引用（1,172 处）：

| 指向 | 次数 |
|:--|--:|
| 本文标签，但从标签名看不出类型 | 480 |
| 公式编号（`eq:`、`e:` …） | 286 |
| 另一个陈述或定义（`thm:`、`lem:`、`def:` …） | 220 |
| 外部文献 | 148 |
| 章节 | 38 |

- **标签名不可靠**：480 处看不出类型（`C:Akmn`、`mthm.1`、`nor.conv2`、`be_d_exist`……），判断引用指向什么必须**按标签找到目标单元，看它的环境**，不能看名字；
- 引用公式编号的 286 处，被引用的公式通常是正文或前一个陈述里的 display，**它本身也要被带上**；
- 陈述单元以代词或连接词开头（`It`、`This`、`These`、`Then`、`Moreover`）的只有 13 个，比预想的少：作者在陈述环境里通常会把主语写全。

**带标题的陈述**：476 个单元有可选标题，其中 111 个是命名结果（"Fixed point theorem"、"Motivic Hurewicz Theorem; see Theorem …"），31 个标题里是出处（`{[B]}`、`Thurston`）。标题里有出处，说明这是**引述别人的结果**。

**引言里的重述**：3,233 个断言单元里有 315 个（10%）位于 Introduction 节，主定理常在引言先叙述一遍、后文再正式陈述，要去重。

---

## 6. 脚注

| 项 | 值 |
|:--|--:|
| 有脚注的论文 | 49 / 100 |
| 脚注总数 | 262 |
| 其中在定义或说明记号 | 约 19 |

例：

> As notation suggests, this does not depend on $R^+$.（1511.02418）

> Following [BFN2] we denote $\lambda^\ast = - w_0 \lambda$, where $w_0 \in W$ is the longest element.（2005.01702；主定理用到的 λ* 只在这里定义）

管线现在把脚注整段丢掉（`drop:footnote`）。数量不大，但**丢掉的恰是记号定义时，后面就补不回来**。

---

## 7. 顺带发现的切分缺陷

- **1811.02461**：**73 个单元**的第一句以 `\th` 开头（`\th Let MATH248 and set MATH249.`），是一个论文
  自定义的定理编号宏漏进了正文；这些句子的开头分类因此全错。原先写的 45 只是**断言四类**
  （proposition 16、theorem 13、lemma 8、corollary 8）的和，另有 definition 14、remark 10、
  example/notation/construction/prose 各 1，按句子数是 75 句（`out/selection-survey/RUN.md`）；
- **1512.07573** 的 `taller` 环境：显示名是空的 `$\!\!$`，现有环境表把它当成未知环境，491 句没有被识别为定理类。

这两条属于切分层，应进 `OPEN.md`。

---

## 8. 对选句规则的结论

| # | 结论 | 依据 |
|--:|:--|:--|
| 1 | **按单元选**，列表条目并回所属单元 | 70% 的陈述单元多于一句；15% 带条目 |
| 2 | **按环境用途选，不按名字选**；论文自定义名按 `\newtheorem` 的继承关系（`[lemma]`）与显示名归类，归不了的进待办 | `taller`、`main`、`step` 等长尾 |
| 3 | 选五类：断言、定义、记号、设定、未断言（后者标"未断言"） | §1 |
| 4 | 单元内按开头给句子角色：`Let/Suppose/Assume/Fix/Given/For …` 是前提或变量，`Then …` 之后是结论，条目是并列项 | §3.1：`Let` 开头 41%，`then` 出现在 59% 的断言单元 |
| 5 | **正文上下文必须选**：记号引入、正文定义、公式定义、约定、Fix；约定记生效范围 | §4：每篇都有，量是环境形式的 80 倍 |
| 6 | 约定判据用 `Throughout / Henceforth / From now on / Unless otherwise stated`，**不用** `In this section` | §4：后者 385 句几乎都是导览 |
| 7 | **沿引用闭包**：按 `ref_target` 找到目标单元或公式，带上它；类型看目标的环境，不看标签名 | §5：480 处标签名看不出类型 |
| 8 | **后置定义**（`…, where …`）在同一句内，不必额外找上下文，但骨架里要把它当作变量定义 | §3.1：508 个单元 |
| 9 | 标题里有出处的标为"引述"；引言里的重述按 `\label`/`\ref` 去重 | §5 |
| 10 | 脚注要保留为单独的单元，可被引用 | §6 |

## 8.5 重跑记录

`out/selection-survey/RUN.md` 记了 2026-11-22 的重跑：100 篇、0 失败、71,862 句与本文一致；
两处修正（`\th` 的 73 个单元 / 75 句；`taller` 的 491 句确认）和正文断言的 2,090 句。

## 9. 这次没有回答的

- **召回率**：上面的规则能覆盖多少"理解陈述所必需的前文"，只能在标准集上量——标注时让人标出每条陈述实际用到的前文句子；
- **正文里的断言**：正文中也有不在环境里的结论（`It follows that …`、`we obtain …`）。
  **2026-11-22 补测**：带断言线索（`thus`/`hence`/`therefore`/`it follows`/`we obtain`/`we get`/
  `we conclude`/`consequently`/`this shows`）的正文句子 **2,090 句 / 100 篇**，约占正文的 6.5%、
  每篇平均 21 句；线索分布见 `out/selection-survey/RUN.md`。是否选它们取决于形式化的范围；
- **句型统计是正则近似**：例如 `The / A <名词>` 一类混有定义性的 is 与普通断言。
