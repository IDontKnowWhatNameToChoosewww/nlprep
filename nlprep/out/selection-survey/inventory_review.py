import io
import json

P = "/home/roger/gted/nlprep/data/selection_markers.json"
markers = json.load(open(P, encoding="utf-8"))
have = {m["id"] for m in markers}
rx = {m["regex"] for m in markers}

ADD = [
    # premise, sentence-initial, no inner if/then by rule 4
    ("premise-we-assume", "premise", "initial", "^we assume\\b", "假设", "We assume that f is continuous.", "certain"),
    ("premise-we-suppose", "premise", "initial", "^we suppose\\b", "假设", "We suppose that x is odd.", "certain"),
    ("premise-we-fix", "premise", "initial", "^we fix\\b", "固定对象", "We fix a basis.", "certain"),
    ("premise-assume-that", "premise", "initial", "^assume that\\b", "假设", "Assume that X is compact.", "certain"),
    ("premise-suppose-that", "premise", "initial", "^suppose that\\b", "假设", "Suppose that n is even.", "certain"),
    ("premise-for-all", "premise", "initial", "^for all\\b", "全称", "For all x in X, ...", "certain"),
    ("premise-without-loss", "premise", "initial", "^without loss\\b", "不失一般性", "Without loss of generality, x>0.", "certain"),
    ("premise-let-us", "premise", "initial", "^let us\\b", "引入/构造", "Let us define f.", "certain"),
    # conclusion
    ("conclusion-we-obtain2", "conclusion", "initial", "^we obtain\\b", "结论", "We obtain the bound.", "certain"),
    ("conclusion-we-get", "conclusion", "initial", "^we get\\b", "结论", "We get f(x)=0.", "certain"),
    ("conclusion-we-deduce", "conclusion", "initial", "^we deduce\\b", "推论", "We deduce that X is closed.", "certain"),
    ("conclusion-as-a-result", "conclusion", "initial", "^as a result\\b", "结果", "As a result, X is open.", "certain"),
    ("conclusion-this-proves", "conclusion", "initial", "^this proves\\b", "结论", "This proves the claim.", "certain"),
    ("conclusion-this-implies", "conclusion", "initial", "^this implies\\b", "结论", "This implies x=0.", "certain"),
    ("conclusion-one-obtains", "conclusion", "initial", "^one obtains\\b", "结论", "One obtains the estimate.", "certain"),
    # continuation
    ("continuation-also2", "continuation", "initial", "^also\\b", "附加", "Also, f is smooth.", "certain"),
    ("continuation-similarly2", "continuation", "initial", "^similarly\\b", "同理", "Similarly, Y is compact.", "certain"),
    ("continuation-notice", "continuation", "initial", "^notice that\\b", "补充", "Notice that X is dense.", "candidate"),
    ("continuation-remark-that", "continuation", "initial", "^remark that\\b", "补充", "Remark that X is open.", "candidate"),
    # leadin / announcement
    ("leadin-we-now", "leadin", "initial", "^we now\\b", "宣布接下来", "We now prove the claim.", "candidate"),
    ("leadin-we-will", "leadin", "initial", "^we will\\b", "宣布接下来", "We will show that X is closed.", "candidate"),
    ("leadin-to-prove", "leadin", "initial", "^to prove\\b", "宣布目的", "To prove the claim, ...", "candidate"),
    # definition / context
    ("definition-we-define", "definition", "initial", "^we define\\b", "定义", "We define f(x)=x^2.", "candidate"),
    ("definition-define", "definition", "initial", "^define\\b", "定义", "Define f(x)=x.", "candidate"),
    ("context-in-this-section", "context", "initial", "^in this section\\b", "本节约定", "In this section, k is closed.", "certain"),
    ("context-in-the-sequel", "context", "initial", "^in the sequel\\b", "后文约定", "In the sequel, X is a scheme.", "certain"),
    ("context-for-the-rest", "context", "initial", "^for the rest\\b", "后文约定", "For the rest of the paper, n is fixed.", "certain"),
    ("context-as-usual", "context", "initial", "^as usual\\b", "默认约定", "As usual, X denotes ...", "candidate"),
    ("conclusion-by-the", "conclusion", "initial", "^by the\\b", "由前文", "By the above, X is open.", "candidate"),
    ("conclusion-by-ref", "conclusion", "initial", "^by (ref|math)\\d", "由前文结果", "By Lemma 2.1, ...", "candidate"),
]

added = 0
for ident, kind, pos, regex, meaning, example, cert in ADD:
    if ident in have or regex in rx:
        continue
    markers.append({"id": ident, "kind": kind, "position": pos,
                    "regex": regex, "meaning": meaning, "example": example,
                    "certainty": cert, "source": "1,000 篇普查（2026-11-26）"})
    added += 1
json.dump(markers, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(P, "a", encoding="utf-8").write("\n")
print("added:", added, "| total:", len(markers),
      "| certain:", sum(1 for m in markers if m["certainty"] == "certain"),
      "| candidate:", sum(1 for m in markers if m["certainty"] == "candidate"))
