# Jev 版本（TypeSafe Jev 1.14）

聊天模型管线（`llm_direct.py` + `scan_window.py`）保持不动。这里是**并行的一条 Jev 路径**：
把两处"模型判断"换成 Jev 的类型化 Choice，其余（装配、窗口、补答、测量）复用同一套脚本。

## 为什么换

| 步骤 | 聊天模型 | Jev |
|:--|:--|:--|
| 输出 | 自由文本 JSON，可能漏答 | 按 question id 返回类型化答案 |
| 校验 | quote 逐字匹配 | 无 |
| 批量 | 问 12 答 8，要补答 | 问几个答几个 |
| 上下文 | 44 候选/命题 | 长上下文一次装下 |

## 跑

```bash
export TYPESAFE_API_KEY=...        # 先填 key（当前留空）
cd nlprep/scripts
./jev_pipeline.sh /tmp/one.txt ~/nlprep-data/one/2103.00377
```

五步：

| 步 | 脚本 | 说明 |
|--:|:--|:--|
| 1 | `jev_classify.py` | 逐句判 `what` + `scope`（两个 Choice） |
| 2 | `llm_direct.py --assemble` | 机械装配 + 定义表 + 候选边（不变） |
| 3 | `build_windows.py` | 组检查窗口（不变） |
| 4 | `jev_check.py` | 每条候选判 `premise/notation/reference/unrelated/abstain` |
| 5 | `edge_metrics.py` | 对真值测边召回 / CompleteRecall |

## API

| 项 | 值 |
|:--|:--|
| endpoint | `https://api.typesafe.ai/v1/systemone` |
| 模型 | `jev-1.14.0`（别名 `jev-latest`） |
| 认证 | `Authorization: Bearer $TYPESAFE_API_KEY` |
| 覆盖 endpoint | `JEV_API_BASE` |

请求形状：

```json
{
  "model": "jev-1.14.0",
  "state": {"statement": "A", "candidates": [{"id": "c0", "text": "B0"}]},
  "questions": {
    "c0": {"type": "choice", "instructions": "...", "criteria": {
      "premise": "...", "notation": "...", "reference": "...",
      "unrelated": "...", "abstain": "..."}}
  }
}
```

## 离线校验

```bash
python3 ../tests/probe_jev.py
python3 ../tests/probe_jev_classify.py
```

两个探针都不发请求，只验请求形状和答案解析。

## 和聊天管线的差异

| 项 | 聊天管线 | Jev 管线 |
|:--|:--|:--|
| 补答 `retry_*` | 必须（模型漏答） | 不需要（按 id 返回） |
| `--brief` | 有 | 不需要（本身就是枚举） |
| 阈值 | argmax | 可拿概率分布定阈值 |
