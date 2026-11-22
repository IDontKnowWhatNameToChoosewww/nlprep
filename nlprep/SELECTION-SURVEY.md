# 需要保留的句子：经典句型调研（100 篇）

2026-11-22。为"选句"和"组装骨架"两步做的调研：**需要保留的句子，经典的写法有哪些**，每种写法
在骨架里对应什么。只读调研，没有改代码。

## 0. 样本与方法

| 项 | 值 |
|:--|:--|
| 样本 | `newarticle/manifest.tsv` 按 id 排序后每 56 篇取 1 篇，**100 篇**（`out/selection-survey/papers.txt`） |
| 处理 | HEAD `d0d3a12` 的 `normalize.py` + `latex2nl.py --canonical`，0 篇失败，共 71,862 句 |
| 统计对象 | **陈述类环境里的句子 11,023 句**（断言、定义、记号、设定、未断言五类环境，含 `taller` 这类自定义名）；**正文里的上下文句 3,329 句**（以 Let/Denote/Write/Define/Fix 开头，或含 we say / is called，或以 Throughout/Henceforth 开头的正文句） |
| 方法 | 66 个句型各写一条正则，逐句匹配；一句可以命中多个句型。另把每个陈述单元的句子依次贴标签，统计单元的整体结构 |
| 复现 | `out/selection-survey/pat_mine.py`（句型）、`pat_seq.py`（单元结构）；结果在同目录的 `pat_mine.json`、`pat_seq.json` |

**数字是正则近似**，用来看哪些句型常见、哪些罕见，不是精确计数。表里"陈述"列是陈述环境内的命中句数，
"正文"列是正文上下文句的命中数，"篇"是出现的论文数。例句里 `$…$` 是公式（超过 40 字截断），
`[ref:…]`/`[cite:…]` 是引用，`‖` 分隔同一单元里的句子。

---

## 1. 单元的整体结构

一个定理或定义通常不止一句。把单元里每句按句型贴标签后，最常见的组合：

| # | 结构 | 单元数 | 例 |
|--:|:--|--:|:--|
| U1 | **Let … be … ‖ Then …** | 241 | Let $p \in (1,\infty)$ and $(N_k)$ be a lacunary sequence. ‖ Then there is a constant $C_p>0$ such that for all $f \in L^1 \cap L^p$ …（1504.04132） |
| U2 | **X is … / X has …**（一句直接断言） | 135 + 63 | The projection $\pi_2: \mathcal I \to …$ is a $\mathbb C^*$-equivariant birational map.（1905.12404） |
| U3 | **If …, then …**（一句） | 131 | If $\mathbb L$ is simple, then the pair $(X_0, \mathcal E_0)$ is smoothable.（2004.00523） |
| U4 | **For every / each … , …**（一句） | 127 | For each $x \in W_{\mathrm{af}}$ and $\xi \in Q^\vee$, the equality … holds.（1808.01468） |
| U5 | **Suppose/Assume … ‖ Then …** | 71 | Suppose that a smooth embedded minimal hypersurface $\Sigma$ is the multiplicity one limit … ‖ Then …（1803.02716） |
| U6 | **Let … ‖ If …, then …** | 67 | Let $X$ be a graph and let $x_1,x_2,y_1,y_2 \in V_X$ such that … ‖ If $(\mathcal H,u)$ is a quantum automorphism of $X$ then $u_{x_1y_1}u_{x_2y_2}=0$.（2208.01310） |
| U7 | **Let ‹公式› ‖ Then …**（范围写在公式里） | 65 | Let $1\le k\le n$, let $\Phi\in …$, and let $S_1,…,S_n$ be segments in $\mathbb R^n$. ‖ Then $\Phi(S_1+…+S_n)=…$.（1602.03438） |
| U8 | **Let … ‖ Suppose … ‖ Then …** | 51 | Let $(X,B)$ be a projective klt pair … ‖ Assume that $D$ is an $\mathbb R$-divisor such that … ‖ Then …（1410.4511） |
| U9 | **There exists / There is …**（一句） | 48 + 46 | There is an irreducible component $M_0$ of $M_\omega(\mathbf v,K_X)$ such that $M_0$ contains a $\mu$-stable locally free sheaf …（1901.04848） |
| U10 | **‹引用前文设定› ‖ Then …** | 42 + 17 | Let Notation [ref:main.n1] hold. ‖ Then the matrix $T^i$ is invertible over $C^*$.（2008.02221） |
| U11 | **Let … ‖ Let … ‖ Then …** | 37 | Let $R$ be a recognizable divisor for $F_M$. ‖ Let $D$ be the decomposition … ‖ Then …（2101.12186） |
| U12 | **Let … ‖ Then … ‖ Moreover …** | 22 + 21 + 14 | Let $\lambda$ be an element of $V_d$. ‖ Then $S_d(\lambda)$ is discrete in $\mathbb P^{d-2}$. ‖ Moreover we always have …（0708.2512） |
| U13 | **Let … ‖ (1) … (2) …**（共同前提 + 并列结论） | 18 + 13 | Let $K$ be an oriented knot. ‖ 1. If $K$ has Alexander polynomial $\Delta_K(t)\doteq 1$, then $K$ is $\mathbb Z$-homotopy ribbon. ‖ 2. If there is a surjection … （1902.05321） |
| U14 | **X satisfies the following: ‖ (a) … (b) …** | 15 + 16 | The tangent map $u_*$ satisfies the following properties: ‖ a. $u_*$ is homogeneous … ‖ a. $u_*$ is a weakly harmonic map.（1708.05648） |
| U15 | **We have ‹公式›.** | 21 | We have $\frac{1}{\sigma(r_2)}\mathrm{Vol}(…)$ …（1603.06269） |
| D-U1 | **We say … is ADJ if …**（定义） | 22 | We say a Hodge structure $\varphi$ is (Mumford-Tate) generic if its associated Mumford-Tate group is $Aut(V,Q)$ …（2110.07080） |
| D-U2 | **… is called N**（定义） | 19 | The variety $\widetilde{X_G(\mathbb F)} := …$ is given as $\{…\}$ and is called the augmentation variety …（1705.01034） |
| D-U3 | **A/An N is (a/an) M …**（定义） | 13 + 15 | A divisor $\lambda$-family is an $M$-quasipolarized nef $\lambda$-family and a relatively big and nef divisor …（2101.12186） |

另有 263 个断言单元、58 个定义单元的句子一个句型都没命中（"other"），主要是长句、以介词短语开头
（`By taking the constants … small, …`）或以公式开头带复杂谓语的句子。

**结论**：断言单元的主干是"**前提段 + 结论段**"。前提段由 Let / Suppose / Assume / Fix / Given / For …
组成，可以连写几句；结论段由 Then 引出，后面可以跟 Moreover / In particular 追加，或者展开成条目。

---

## 2. 句子级句型目录

### 2.1 前提与引入变量（H）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| H1 | **Let X be (a/an) N.** | 1,553 | 979 | 97 | 引入变量 X，类型为 N |
| H2 | **Let ‹X ∈ Y / X ⊂ Y / X ≥ c›.** | 554 | 272 | 85 | 引入变量，范围写在公式里（取顶层关系的左边作变量） |
| H8 | **…, and let X be …**（同句连续引入） | 470 | 152 | 74 | 多个变量，依次引入，后者可依赖前者 |
| H4 | **Suppose (that) … / Assume (that) …** | 541 | 0 | 78 | 假设（前提） |
| H6 | **Given X, …** | 111 | 16 | 34 | 带参数的前提 |
| H5 | **Fix X. / Fix a/an N X.** | 66 | 130 | 64 | 引入并固定一个对象 |
| H7 | **Under the assumptions of [ref] / In the setting of [ref] / Keep the notation of [ref]** | 42 | 2 | 31 | 继承另一个陈述的全部前提 |
| H9 | **…, and set/put X := …** | 32 | 35 | 33 | 在前提里顺带定义缩写 |
| H3 | **Let the assumptions of [ref] hold.** | 6 | 3 | 7 | 同 H7 |

例句：

> **H1** Let $(R, \mathfrak m, k)$ be a local ring of dimension $d$ such that $2$ is invertible in $R$.（1702.02560，theorem）

> **H2** Let $c\in \mathcal C(X,X)$.（2412.01216）

> **H8** Let $\mathcal L_0$ be a relational signature, let $\mathbf M$ be an ultrahomogeneous $\mathcal L_0$-structure with universe $M$ and let $\Gamma = \operatorname{Aut}(\mathbf M)$.（2209.02607）

> **H4** Assume that $\mathscr F(\mathbb Q,G)$ and the families $(\mathscr L_j(X))_{X\ge1}$ for $j=1,…,s$, satisfy Condition [ref:KM_condition_composed].（1709.09637，theorem）

> **H6** Given two covers $\mathcal F'$ and $\mathcal F$ of $n$, we say that $\mathcal F'$ is a refinement of $\mathcal F$ if …（1811.02461，definition）

> **H7** Keep the notation of Proposition [ref:prop:iBAW-levi] and assume that Hypothesis [ref:Hypo-quasi-isolated] (b) holds for $(\mathbf G,F)$ and $\ell$.（2103.00377）

> **H9** Let $C<k<n/C$, and set $\epsilon = \max(e^{-k/C}, C\frac{k}{n})$.（1707.02643）

### 2.2 结论（C）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| C1 | **Then P.** | 1,437 | 17 | 96 | 结论段的开始 |
| C5 | **X is N / X is ADJ.** | 1,460 | 273 | 98 | 谓词作用于 X |
| C6 | **X has / admits / satisfies / contains / induces … P.** | 816 | 67 | 96 | 关系谓词 |
| C4 | **Q if P. / Q whenever P. / Q provided that P.** | 735 | 382 | 98 | 条件后置（前提在后）；**也匹配定义里的 "is called … if"** |
| C9 | **In particular, … / Moreover, … / Furthermore, …** | 505 | 11 | 87 | 追加结论，共享前提 |
| C2 | **If P, then Q.** | 473 | 29 | 84 | 条件句 |
| C7 | **We have ‹公式›. / One has ‹公式›.** | 65 | 0 | 25 | 公式即结论 |
| C3 | **If P, Q.**（省略 then） | 61 | 13 | 38 | 条件句 |
| C10 | **Consequently / Hence / Thus …** | 57 | 0 | 29 | 结论（陈述环境里较少） |
| C11 | **P implies Q.** | 22 | 3 | 16 | 蕴含 |
| C8 | **‹公式›.**（整句只有公式） | 19 | 0 | 5 | 公式即结论 |

例句：

> **C1** Then there exists a dg-algebra isomorphism $\varphi:(\widetilde{\mathcal A}_G, …)$, which restricts to the identity on $\Lambda_G$.（1705.01034，proposition）

> **C5** $i^\ast_e$ is also an equivalence of categories.（2007.04924，corollary）

> **C6** The indecomposable injective objects $Q_\lambda$ in the category $\operatorname{Rep}(S_\infty)$ satisfy:（1706.03645）

> **C4** Theorem [ref:t-term-2] holds if $K_X+B$ is pseudo-effective $/Z$.（1410.4511，proposition）

> **C9** In particular, $\mathcal G_{r,s}$ is a finite-length $\mathcal M(p)$-module in $\mathcal C^0_{\mathcal M(p)}$.（2202.05496，theorem）

> **C2** If $\eta \in \mathcal O_{\vec k}(X)$ is not $\vec k$-prime then there exists a $\vec k$-prime $\mu$ such that $\eta <_{\vec k} \mu$.（2006.04872，proposition）

> **C10** Thus, $\widehat{\mathfrak g}_{\mathrm{crit}}$ admits a unique t-structure making $i_*$ t-exact.（2203.13885，theorem）

### 2.3 量词（Q）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| Q2 | **… for every / each / all / any X.**（句中或句尾） | 1,171 | 164 | 96 | 全称，**辖域要判**（作用于整句还是一个短语） |
| Q4 | **There exists / is (a/an) X such that P.** | 811 | 51 | 90 | 存在，X 是被约束变量，P 是性质 |
| Q5 | **There exists / is (a/an) X …**（无 such that） | 534 | 22 | 83 | 存在，性质写在名词短语里 |
| Q1 | **For every / each / all / any X, P.**（句首） | 400 | 4 | 73 | 全称，辖域是整句 |
| Q10 | **… for some X** | 196 | 35 | 66 | 存在（后置） |
| Q9 | **at most / at least / finitely many / infinitely many** | 191 | 24 | 48 | 计数量词 |
| Q6 | **a unique X / exactly one X** | 162 | 28 | 57 | 唯一存在 |
| Q8 | **There is a constant C (depending only on …) such that …** | 120 | 2 | 33 | 存在常数，**带依赖说明** |
| Q7 | **For sufficiently large / small X, …** | 98 | 23 | 33 | "存在阈值，对超过阈值的都成立" |
| Q3 | **For ‹X ∈ Y / X ≥ c›, P.** | 78 | 2 | 40 | 全称，范围写在公式里 |
| Q11 | **No X … / There is no X …** | 2 | 0 | 2 | 否定存在 |

例句：

> **Q1** For all $d \geq 30$, $N_d > \frac{\sqrt d}{2}$.（1604.07644，theorem）

> **Q2** Suppose that the restriction of the $G$-action to $\kappa^{-1}(p)$ is transitive for every $p\in P$.（2008.02221，theorem）

> **Q4** There exists a Morita equivalence … such that the diagram … is "commutative".（1911.01242，theorem）

> **Q6** There is a unique semifan $\mathfrak F_R$ for which $\overline F_{2d}^{\mathfrak F_R}$ is the normalization of $\overline F_{2d}^R$.（2101.12186，theorem）

> **Q8** There exists a constant $c>0$ that only depends on the geometry of $X$ so that for any $\delta>0$, $\operatorname{Vol}(\Gamma_\delta)\ge …$.（2006.04872，lemma）

> **Q7** Then, for $\varepsilon$ sufficiently small, the family of domains $\Omega^t_\varepsilon$ for $0\le t\le\varepsilon$ satisfies …（1612.09194，lemma）

> **Q3** For $S^{1/u} \leq N$, we have $\|\tilde m_N \tilde\Xi_N^S\|_\infty …$.（1809.03803，lemma）

> **Q10** Let $\mu$ be an ergodic expanding absolutely continuous invariant probability measure with $d\mu/d\mathrm{Leb}\in L^p$ for some $p>1$.（1711.08665，theorem）

> **Q11** No Type III stratum of $\overline F_M^R$ contains a complete curve.（2101.12186，corollary）

### 2.4 逻辑结构与组织（E）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| E5 | **(i) … / (a) … / 1. …**（条目） | 1,451 | 0 | 77 | 并列的结论、条件或情形 |
| E6 | **…, where X is …**（后置定义） | 446 | 138 | 91 | 句内补定义，骨架里当作变量定义 |
| E2 | **The following hold / properties / conditions: (a) … (b) …** | 242 | 2 | 58 | 合取，条目即各个合取项 |
| E3 | **P if and only if Q. / P iff Q.** | 207 | 12 | 55 | 双条件 |
| E7 | **…, respectively.** | 76 | 63 | 54 | 两组对象逐一对应，需要展开成多条 |
| E9 | **Moreover / In addition, if …, then …** | 52 | 1 | 32 | 追加的条件结论 |
| E1 | **The following are equivalent: (i) … (ii) …** | 22 | 0 | 9 | 两两等价 |
| E4 | **P is equivalent to Q.** | 21 | 4 | 14 | 等价 |
| E8 | **… with equality if and only if …** | 13 | 0 | 3 | 不等式 + 等号成立条件 |

例句：

> **E1** Then the following are equivalent for positive weights $w=(w_j)_{j=1}^s$:（1810.03672，theorem）

> **E2** Then $\mathcal H_{\mathcal W}$ has the following properties:（1901.04848，proposition）

> **E3** $A \in S_2$ is integer superharmonic if and only if either $A \le A_C$ for some circle $C\in\mathcal B$, or $\operatorname{trace}(A)\le 0$.（1309.3267，theorem）

> **E4** The Smale conjecture for a lens space is equivalent to the statement that the inclusion of $\mathcal T_{min}(M)$ in $\mathcal T(M)$ is a homotopy equivalence.（2310.05756，theorem）

> **E6** Assume that $u$ satisfies the following dynamic semi-convex condition: $\lambda_{\min}(D^2u)\ge -…$, where $\lambda_{\min}(D^2u)$ denotes the minimum eigenvalue of $D^2u$.（2509.03217，theorem）

> **E7** Let $(X,D)$ and $(X',D')$ be two smooth projective curves of genus $g\ge 6$ and $g'\ge 6$ respectively …（1905.12404，theorem）

> **E8** $g_n(2) \le g_n(k)$ for $2\le k\le n-1$ with equality if and only if $(n,k)\in\{(6,3),(7,3),(9,4)\}$.（2505.00943，lemma）

### 2.5 定义（D）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| D2 | **X is called (a/an) N (if P). / X is said to be ADJ (if P).** | 110 | 287 | 74 | 被定义词 = N 或 ADJ；定义体 = P |
| D5 | **Define X := … / Let X := … / We define X to be …** | 175 | 215 | 81 | 用公式或名词短语定义一个符号 |
| D1 | **We say (that) X is ADJ if P.** | 111 | 169 | 65 | 定义一个形容词（谓词） |
| D3 | **We call X (a/an) N (if P).** | 37 | 146 | 63 | 同 D2，主动式 |
| D6 | **X is defined as / to be / by …** | 64 | 86 | 53 | 被动式定义 |
| D4 | **A/An N is (a/an) M such that / with P.** | 94 | 1 | 32 | 属加种差（N ≔ 满足 P 的 M） |
| D8 | **… if it satisfies the following …: (a) … (b) …** | 37 | 1 | 25 | 条件清单式定义 |
| D7 | **The N of X is …** | 7 | 3 | 9 | 定义一个属性或函数值 |

例句：

> **D1** We say that ${\mathcal V}(\Lambda)$ is very large or acceptable if $\Lambda$ is.（1603.06269，正文）

> **D2** Any current $S$ obtained as in Theorem [ref:th_tangent] is called a tangent current to $T$ along the curve $V$.（1509.07711，definition）

> **D2** A tropical Lagrangian multi-section $\mathbb L$ is called simple if $G_0(\mathbb L)$ has no minimal cycles.（2004.00523，definition）

> **D3** We call $\vartheta$ the Julia invariant of the binary $n$-ic form $f(x,y)$.（1603.06269，正文）

> **D4** A K3 surface $X$ is a compact, complex surface with $h^1(X)=0$ and $K_X=\mathcal O_X$.（2101.12186，definition）

> **D5** We define the complementary polynomial to $P$ of degree $Dr$ to be this polynomial $Q$.（2111.12660，definition）

> **D6** The Julia set $\mathcal J_c$ of a unicritical polynomial $f_c(z)=z^d+c$ is defined as the closure of all repelling periodic points of $f_c$.（1904.09434，正文）

> **D8** A function $W \in C^\infty(\mathbf R)$ is a double-well potential if: ‖ 1. $W$ is non-negative and vanishes precisely at $\pm1$; ‖ 2. … ‖ 3. $W''(\pm1)=2$;（1803.02716，definition）

**定义的位置**：D1、D2、D3、D5、D6 在**正文里比在定义环境里多**（正文合计 903 句，定义环境里 497 句）。
只选定义环境会漏掉多数定义。

### 2.6 记号与约定（N）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| N2 | **We denote N by X. / We write X for N.** | 94 | 341 | 83 | 符号 X 指代对象 N |
| N1 | **(We) denote by X the N.** | 22 | 177 | 55 | 同上，语序相反 |
| N3 | **Let X denote N.** | 42 | 128 | 51 | 同上 |
| N4 | **X stands for / denotes N.** | 60 | 35 | 48 | 同上，常见于 `where …` 和 `Here …` |
| N5 | **Throughout (this paper / section), …** | 1 | 71 | 42 | 约定，**带生效范围** |
| N6 | **Henceforth / From now on, …** | 2 | 46 | 29 | 约定，从此处向后生效 |
| N7 | **Unless otherwise stated, …** | 0 | 9 | 8 | 默认约定，可被局部覆盖 |
| N9 | **By N we mean M.** | 2 | 1 | 3 | 术语释义 |

例句：

> **N1** Denote by $R^{K_X^\ast}$ the curvature of $\nabla^{K^\ast}$ and by $r^X$ the scalar curvature of $(X,g^{TX})$.（2012.12019）

> **N2** Denote the orbit closure of $\omega$ by $X_\omega$.（2002.12421）

> **N3** Let $L$ denote the positive Hopf link whose components are labeled by integers $0\le a,b\le N$.（2211.08409，proposition）

> **N4** Here $\pi^*$ stands for the contragredient representation of $\pi$.（1508.02032，theorem）

> **N5** Throughout, $(M,d)$ is a compact Riemannian manifold and $f:M\to M$ is a local $C^{1+}$ diffeomorphism with singularity set $\mathcal S$.（1711.08665）

> **N5** Throughout this section we adopt the following notational convention: if $p$ is a maximal ideal of $R$, and $M$ is an $R$-module, then $M_p$ denotes the $p$-adic completion of $M$.（1710.08780）

> **N6** From now on, we assume that $\mathbf E$ is a class of flat morphisms between finitely presented $\mathbf T$-algebras such that …（1805.08538，assumption）

> **N7** Unless otherwise stated all formal schemes are $p$-adic, locally of finite type, and equidimensional.（2108.12785）

> **N9** By $\infty$-category we mean quasi-category [cite:Joyal:qCat+Kan].（1512.07573）

约定几乎只出现在正文里（N5–N7：正文 126 句，陈述环境 3 句）。

### 2.7 引用与出处（R）

| 码 | 句型 | 陈述 | 正文 | 篇 | 骨架含义 |
|:--|:--|--:|--:|--:|:--|
| R2 | **… (see [cite]) / due to [cite] / Following [cite], …** | 111 | 64 | 45 | 出处；标题里有出处的陈述是引述 |
| R1 | **By [ref], … / Applying Lemma [ref], …** | 15 | 0 | 5 | 陈述里夹带推理依据（多见于写在环境里的短证明） |
| R3 | **As in [ref], … / As before, …** | 4 | 2 | 5 | 比照前文，要带上被比照的内容 |

> **R2** Following [cite:hosten], we call $X_{\mathscr A,w}$ a scaled projective toric variety.（1810.03672）

> **R1** By Lemma [ref:main.l2] $C_j$ is a strict complete intersection in some open $U_j\subset X$ …（2008.02221，definition）

### 2.8 未断言（O）

| 码 | 句型 | 陈述 | 篇 | 骨架含义 |
|:--|:--|--:|--:|:--|
| O1 | **What / Is / Does …?** | 19 | 9 | 问题，不是断言 |
| O2 | **We conjecture that … / It is conjectured that …** | 1 | 1 | 猜想 |

> **O1** What is the largest class of connected Lie groups that define nontrivial representation volumes?（1703.07443，question）

猜想环境里的句子句型与断言相同（Let … Then …），只是环境标为 conjecture；问句才有自己的句型。

---

## 3. 句型与骨架字段的对应

| 骨架字段 | 来自哪些句型 |
|:--|:--|
| 变量（名字、类型或范围） | H1、H2、H5、H6、H8；Q1、Q3（全称）；Q4、Q5、Q10（存在）；E6（后置定义） |
| 前提 | H4、H6；C2、C3 的 if 部分；C4 的 if 后半；H7、H3（继承前文前提） |
| 结论 | C1 之后的句子；C5、C6、C7、C8；C2、C3 的 then 部分；C4 的前半 |
| 连接 | 合取：E2、E5、C9；双条件：E3、E1、E4；蕴含：C2、C3、C4、C11 |
| 量词 | Q1–Q11；特别注意 Q7（充分大）、Q8（常数及其依赖） |
| 定义（被定义词 ≔ 定义体） | D1–D8 |
| 记号（符号 ≔ 对象） | N1–N4、H9、D5 |
| 约定（带生效范围） | N5–N7 |
| 引用与继承 | H7、H3、R1、R3；`[ref:]` 要按标签找到目标 |
| 未断言标记 | O1、O2 和 conjecture/question/problem 环境 |

---

## 4. 同一意思的不同写法与陷阱

| 现象 | 例 | 对规则的要求 |
|:--|:--|:--|
| **条件可前可后** | `If P, then Q`（C2）、`If P, Q`（C3）、`Q if P`（C4）、`Q whenever P`、`Q provided that P` | 前提位置不能只看句首 |
| **量词可前可后** | `For every x, P`（Q1，400）对 `P for every x`（Q2，1,171） | 句尾的全称更多；辖域要判 |
| **范围写在公式里** | `Let $X \subset Y$`（H2）、`For $d \ge 30$`（Q3） | 变量和范围取公式表顶层关系的左右两边 |
| **定义与条件共用 if** | `X is called simple if …` 里的 if 是"定义为"，不是前提 | 定义句里的 if 要按"当且仅当"处理 |
| **"the following" 后接条目** | E1、E2、D8、C6 冒号结尾 | 冒号结尾的句子要和后面的条目合并成一个结构 |
| **respectively** | E7：两组对象逐一对应 | 骨架要展开成多条 |
| **一句里多次 Let** | H8：470 句 | 变量有先后，后者可依赖前者 |
| **前提里顺带定义** | H9：`Let … , and set $\epsilon := …$` | 定义要提前到使用之前 |
| **结论里夹推理依据** | R1、`By Lemma …, X is …` | 依据不进骨架，但要记作依赖 |
| **公式就是整句** | C7、C8 | 结论只能从公式表取 |
| **定义多在正文里** | D 类正文 903 句，定义环境 497 句 | 选句不能只看定义环境 |
| **约定几乎只在正文里** | N5–N7：正文 126 句，环境里 3 句 | 同上 |

---

## 5. 附录：分布与依赖（数字摘要）

| 项 | 值 |
|:--|:--|
| 陈述类环境的句子 | 10,532 句（14.7%），3,918 个单元；另有 `taller` 这类按名字认不出的定理类环境 |
| 多句单元 | 70%（2,752 / 3,918）；带条目的 15% |
| 陈述句长度 | 中位 14 词、p90 30 词、最长 168 词 |
| 陈述里的引用 | 1,172 处：本文标签 1,024（其中 480 处从标签名看不出类型），外部文献 148 |
| 引言里的重述 | 断言单元的 10%（315 / 3,233）在 Introduction 节 |
| 脚注 | 49 篇、262 条，约 19 条在定义记号；管线目前整段丢弃 |
| 正文里的断言线索 | 2,090 句（thus / hence / therefore / we obtain / it follows …），见 `out/selection-survey/RUN.md` |

调研中发现的两个切分缺陷：

- **1811.02461**：**73 个单元**的第一句以漏进正文的 `\th` 开头（论文自定义的定理编号宏），共 75 句；
- **1512.07573**：`\newtheorem{taller}[lemma]{$\!\!$}` 显示名为空，491 句定理类内容没有被识别为定理。

## 6. 覆盖率、重叠与指代（第二轮，2026-11-22）

§5、§6 留下的三个问题（66 个句型之外还有多少、模糊句型的精度、辖域与指代）各量了一次。
脚本：`out/selection-survey/pat_more.py`、`pat_more2.py`；数字在 `pat_more.json`、`pat_more2.json`。
口径：陈述类环境里的 **10,532 句 / 3,918 个单元**（与 §0 一致）。

### 6.1 66 个句型覆盖了多少

| 项 | 数量 | 占比 |
|:--|--:|--:|
| 陈述句 | 10,532 | — |
| **一个句型都没命中的句子** | **1,318** | 12.5% |
| 一个句型都没命中的单元 | **292** | 7.5% |
| 单元的第一句没命中（后面的句子可能命中） | 561 | 14.3% |

注意两个口径的差别：§5 写的“321 个单元（263 断言 + 58 定义）”是 `pat_seq` 的**结构标签**
（“other”），要求整段没有可识别的骨架；这里是“所有句子都没命中任何句型”，292。两者都在
7–8% 量级，取哪个取决于选句按句还是按单元。

**1,318 句没命中的开头**（按正则归类，每句只归一类）：

| 开头 | 句数 | 例 |
|:--|--:|:--|
| 介词/状语开头（`By …`、`Using …`、`Under …`） | **126** | `By taking the constants $c_1,c_2$ small, the function $X_0$ is injective …` |
| 祈使/引导动词（`Take`、`Choose`、`Consider`、`Write`、`Denote`…） | **100** | `Consider the following diagram …` |
| 光杆主语 + `is/are`（主语里没有公式） | **54** | `The tangent map $u_*$ is homogeneous …`（公式在谓语后，C5 只认公式作主语） |
| 其余 | 约 1,000 | 长句、公式在中间、`Since/If` 从句开头等 |

**可以补的三个句型**（合计覆盖约 280 句，把 12.5% 降到约 9.9%）：

| 新码 | 句型 | 句数 |
|:--|:--|--:|
| C12 | `By / Using / Under … , P.`（状语前置，结论在后半句） | 126 |
| H10 | `Take / Choose / Consider / Write / Denote …`（祈使式引入） | 100 |
| C5b | `The/A/An N is ADJ.`（主语没有公式，`is` 后接谓语） | 54 |

### 6.2 模糊句型的重叠：哪些是“一句多角色”，哪些是精度问题

最常见的成对命中（陈述句）：

| 对 | 句数 | 性质 |
|:--|--:|:--|
| Q2 + Q4 | 307 | 正常：全称 + 存在可以同句（`for every x there is y`） |
| H1 + H8 | 272 | 正常：`Let x be …, and let y be …`（同句两次引入） |
| E5 + Q2 | 260 | 正常：条目里带全称量词 |
| C1 + Q2 / C1 + Q4 | 249 / 248 | 正常：`Then` 后接量词 |
| C1 + C5 | 246 | 正常：`Then X is …`，一个连接词 + 一个谓词 |
| C5 + H4 | 216 | **可疑**：`Suppose … is …` 里的 `is` 是假设内容，不是独立结论 |
| C4 + C5 | 225 | **可疑**：`X is … if …` 可能是定义句（`is called … if`），`if` 不是前提 |
| C4 + E3 | 193 | **可疑**：`iff` 里的 `if` 被 C4 当条件 |
| C6 + E5 | 154 | 正常：条目里的动词断言 |
| H1 + H2 | 153 | **可疑**：`Let $X \subset Y$ …`（H2）与 `Let $x$ be …`（H1）的边界 |

结论：**重叠大多是正常的“一句多字段”**；真正的精度问题集中在 **C4 的 `if`**（定义、iff、条件共用）
与 **C5 的 `is`**（假设句里的 `is`）。规则落地时，C4 应在定义环境里按“定义为”处理，
C5 要先看是否被 H4/H2 覆盖。

### 6.3 指代与辖域

| 项 | 数量 | 占陈述句 |
|:--|--:|--:|
| 以指代词开头（`it` 41、`this` 41、`these` 15、`such` 5、`here` 61） | **163** | 1.5% |
| 同句含 ≥2 个量词句型 | **756** | 7.2% |

量词对：Q2+Q4 193、Q1+Q4 63、Q2+Q5 61、Q2+Q9 36、Q4+Q8 34、Q2+Q4+Q8 30。

**结论**：指代只有 1.5%，可以在选句时用“前两句 + 单元首句”这个小窗口补；辖域（7.2% 的多量词句）
正则判不了，要靠解析树或模型——这是选句之后、组装骨架之前的一步。

## 7. 没有回答的

- **覆盖率**：已量：**1,318 句（12.5%）**、**292 个单元（7.5%）**没有任何句型命中；补三个句型
  （C12 状语前置、H10 祈使引入、C5b 光杆主语）可覆盖约 280 句，余下约 1,000 句是长句/公式居中的写法，
  只能在标准集上继续收；
- **正则精度**：已量重叠：C4+C5 225、C4+E3 193、C5+H4 216、H1+H2 153 属于可疑（定义句的 if、
  iff 的 if、假设里的 is）；其余重叠是正常的一句多字段。规则里 C4 在定义环境要按“定义为”处理；
- **辖域与指代**：已量：以指代词开头 **163 句（1.5%）**，同句 ≥2 个量词 **756 句（7.2%）**。
  指代可用小窗口补；辖域正则判不了，要靠解析树或模型。
