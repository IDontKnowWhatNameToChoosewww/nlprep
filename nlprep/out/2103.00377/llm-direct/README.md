# 2103.00377 · LLM-direct pipeline output

Regenerate with scripts/llm_direct.py (classify, assemble), scripts/build_windows.py, scripts/scan_window.py --brief, and scripts/retry_missing.py / retry_classify.py.

- `classes.jsonl`: 777 lines
- `definitions.jsonl`: 263 lines
- `edges.jsonl`: 1129 lines
- `context_windows.jsonl`: 35 lines
- `answers.jsonl`: 1829 lines
- `disagreements.jsonl`: 17 lines
- `reconciled.jsonl`: 0 lines

Measured against out/edge-survey/ground-truth-2103.00377.jsonl:
- edge recall (premise+notation) 35/39 = 89.7%
- CompleteRecall 16/19 = 84.2%
- table recall 47/53 = 88.7%
