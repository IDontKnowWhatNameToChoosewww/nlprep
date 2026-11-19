# DepCCG：装在哪、跑成什么样、还差什么

2026-11-19。记录接入 DepCCG 的**现状与实测**，以及适配器的规格。源码是 `DepCCG/`
（v3.0.0，MIT，纯 PyTorch，不需要 AllenNLP/Chainer）。

---

## 1. 装在哪

**全部在 WSL 里**（不是 Windows）。理由：产物与脚本都在 WSL 的 ext4 上；WSL 能用 GPU
（`/usr/lib/wsl/lib` 提供 `libcuda`）；跨 OS 调用会把 `/mnt/c` 的慢 I/O 引进路径。

| 件 | 路径 |
|:--|:--|
| venv | `/home/roger/venvs/depccg`（**Python 3.13.12**） |
| 二进制 | `/home/roger/venvs/depccg/bin/depccg_en`（还有 `depccg_ja`、`depccg`） |
| 模型缓存 | `/home/roger/.cache/depccg/tri_headfirst`（`tagger_model.pt` 203 MB，目录 209 MB） |
| 环境变量 | `DEPCCG_HOME=~/.cache/depccg`、`DEPCCG_BIN=~/venvs/depccg/bin/depccg_en` |

**注意**：venv 建在 conda base 之下，用的是 **Python 3.13**，不是系统的 `/usr/bin/python3`（3.12）。
复现时先 `cd /home/roger && python3 -m venv ~/venvs/depccg`，再 `~/venvs/depccg/bin/pip install depccg`。

## 2. 三条踩过的坑

| 坑 | 现象 | 解法 |
|:--|:--|:--|
| **PEP 668** | `pip install --user depccg` 直接 rc=1，`externally-managed-environment` | 用 venv；或 `--break-system-packages`（会与 apt 的 numpy/lxml 抢版本，不推荐） |
| **死代理** | `~/.bashrc` 里 `HTTP(S)_PROXY=http://127.0.0.1:7897` 在 WSL 里没人监听 | 所有联网命令套 `env -u HTTP_PROXY -u HTTPS_PROXY` |
| **CUDA 轮子** | `pip install depccg` 会拉 torch 的 CUDA 版，依赖是一串 `nvidia-*`（cuDNN 700 MB、NCCL 300 MB、cuSPARSELt 300 MB、NVSHMEM 150 MB、Triton 200 MB…），合计 3–4 GB；直连 PyPI 时实测**卡在第 1,544 MB、20 秒 0 MB/s** | 要么走镜像、要么先装 CPU 版 torch（约 200 MB）再 `pip install depccg`（torch 已满足，不会再拉 CUDA） |

**模型权重**（189 MB）来自 Google Drive，**WSL 里不可达**（`000`，12 s 超时）。
做法：Windows 侧下载 `tri_headfirst.tar.gz` → 拷进 `~/.cache/depccg/` → `tar xzf` 解出
`tri_headfirst/`。`load_model_directory(None)` 查的是 `tagger_model.pt`（或旧版的 `weights.th`）。

**`--model basic` 不是合法变体**：源码里只有 `en`（默认，即 `tri_headfirst`）、`en[elmo]`、
`en[rebank]`；传 `basic` 会被当成**路径** `./basic`，报 "model is not available"。正确写法是
**不传 `--model`**，或传模型目录。

## 3. 当前实测（2026-11-19）

| 检查 | 结果 |
|:--|:--|
| 解释器 | Python 3.13.12 |
| torch | **2.15.0+cu132**，`torch.cuda.is_available()` = **True** |
| 冒烟：`printf 'this is a test sentence .' \| depccg_en --silent` | rc=0，**3.5 s**（含载模型），输出完整 `(<T S[dcl] …>)` 树 |
| danmark 全量 | **1,366 / 1,366 句，370.0 s**，**3.7 句/秒**（`--gpu 0 -p 1`），tqdm 走到 100% |
| 句长 | danmark 最长 60 词 < 默认 `--max-length 250`，没有"give up parsing" |
| 输入格式 | `sentences.tok.txt` 已是"每行一句、空格分词"（PTB 风格），正是 `-i` 要的 |

## 4. 输出形状（`-f json`）

一个 JSON 对象，键是**行号**（`"1".."1366"`），值是该句的 n-best 列表：

```json
{"1": [{"type": "rp", "cat": "S[dcl]", "log_prob": -1.2,
        "children": [{"type": "fa", "cat": "S[dcl]",
                      "children": [{"word": "For", "lemma": "XX", "pos": "XX",
                                    "entity": "XX", "chunk": "XX", "cat": "(S/S)/NP"}, …]}]}],
 "2": [...], … "1366": [...]}
```

- 内部节点：`type`（`fa`/`ba`/`rp`/`lx`）、`cat`、`children`、`log_prob`；
- 叶节点：`word`、`lemma`、`pos`、`entity`、`chunk`、`cat`；
- danmark 的产物 **23 MB**，pretty-print 后 313 k 行——**不要按行数核对方数**，要按 JSON 对象的键数。

## 5. 适配器规格（`nlprep/scripts/parse_depccg.py`，待写）

| 项 | 规格 |
|:--|:--|
| 输入 | `OUT/sentences.tok.txt`（每行一句） |
| 占位符 | 1,197 / 1,366 行含占位符，共 **2,808 个**（`MATH12`、`REF3`）。先统一换成一个 token（如 `MATHPL`）再解析，解析后按顺序还原——否则 2,808 个互不相同的 OOV 词，supertagger 给的类不一致 |
| 调用 | `$DEPCCG_BIN`（默认 `~/venvs/depccg/bin/depccg_en`）`-i tmp -f json --gpu 0 -p 1 --silent` |
| 产物 | `OUT/parses.jsonl`，每行 `{sid, tree, log_prob, placeholders}`；**不修改** `sentences.jsonl` 的契约 |
| 检查 | `--check`：键数 == 行数、空解析 0、占位符还原数 == 2,808、`log_prob` 缺失数 |
| 速度 | `-p 1` 时 3.7 句/秒；`-p 2/3` 可加速，但**每个进程各载一份模型**（203 MB），8 GB 显存建议 ≤3 |
| 断点 | 已解析的 sid 跳过，可重跑 |

## 6. 待定的两个决定

| 决定 | 选项 | 倾向 |
|:--|:--|:--|
| 树的存法 | 嵌套 JSON（信息全：pos/lemma/entity）／S-表达式（人读方便、体积小） | 嵌套 JSON |
| 占位符 | 统一成一个 token／保留 `MATHn` 原样 | 统一成一个 token |

## 7. 接进管线还差什么

1. 写 `parse_depccg.py`（第 5 节）+ `tests/probe_depccg.py`（键数、还原、空解析）；
2. `run_paper.sh` 加一步 `parse`（可选开关，默认关：DepCCG 370 s/篇，且模型不在仓库里）；
3. 预算：一篇 370 s，20 篇约 2 小时（单进程）；`-p 2` 约减半；
4. 决策记录：占位符与树的形态定下后写进 `RULES.md` 或本文件第 6 节。

## 8. 复现命令（从零）

```sh
# WSL
cd /home/roger
python3 -m venv ~/venvs/depccg
~/venvs/depccg/bin/pip install -U pip
env -u HTTP_PROXY -u HTTPS_PROXY ~/venvs/depccg/bin/pip install depccg   # 或先装 CPU 版 torch
# 权重（Windows 下载后拷入）
mkdir -p ~/.cache/depccg && cp /mnt/c/Users/asus/Downloads/tri_headfirst.tar.gz ~/.cache/depccg/
cd ~/.cache/depccg && tar xzf tri_headfirst.tar.gz && rm tri_headfirst.tar.gz

# 冒烟与全量
cd /home/roger/gted
printf 'this is a test sentence .\n' | env -u HTTP_PROXY -u HTTPS_PROXY ~/venvs/depccg/bin/depccg_en --silent
env -u HTTP_PROXY -u HTTPS_PROXY ~/venvs/depccg/bin/depccg_en \
  -i test-danmark/danmark/sentences.tok.txt -f json --gpu 0 -p 1 --silent > /tmp/parses.json
```
