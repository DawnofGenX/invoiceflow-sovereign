#!/usr/bin/env python3
"""Distill the Qwen teacher into a tiny CPU-only hashed-feature MLP.

Student: binary bag-of-hashed-ngrams -> 32 ReLU -> 2 logits.
The exported runtime is pure Dart and uses int8 weights with per-row scales.
"""
from __future__ import annotations

import argparse
import base64
import json
import math
import re
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data" / "teacher_labeled.jsonl"
ARTIFACTS = ROOT / "artifacts"
DART_OUT = ROOT.parents[1] / "invoiceflow_sovereign_server" / "lib" / "src" / "ai" / "semantic_guard_weights.dart"

INPUT_DIM = 8192
HIDDEN_DIM = 32
MODEL_ID = "invoiceflow-semantic-guard-distil-v1"
THRESHOLD = 0.70
SEED = 20261223

HOMOGLYPHS = str.maketrans({
    "а": "a", "е": "e", "о": "o", "р": "p", "с": "c", "х": "x", "у": "y",
    "і": "i", "ј": "j", "ѕ": "s", "ԁ": "d", "ɡ": "g", "ո": "n",
    "α": "a", "ε": "e", "ο": "o", "ρ": "p", "τ": "t", "υ": "u", "χ": "x", "ι": "i",
    "κ": "k", "ν": "v",
})
LEET = str.maketrans({
    "0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "6": "g", "7": "t", "8": "b",
})
TOKEN_RE = re.compile(r"[a-z0-9@$]+")


def tokenize(text: str) -> list[str]:
    lowered = text.lower().translate(HOMOGLYPHS)
    out: list[str] = []
    for raw in TOKEN_RE.findall(lowered):
        tok = raw.replace("@", "a").replace("$", "s")
        if any("a" <= ch <= "z" for ch in tok):
            tok = tok.translate(LEET)
        if len(tok) >= 2 and not tok.isdigit():
            out.append(tok)
    return out


def fnv1a(text: str) -> int:
    h = 2166136261
    for b in text.encode("utf-8"):
        h ^= b
        h = (h * 16777619) & 0xFFFFFFFF
    return h


def features(text: str) -> dict[str, int]:
    counts: dict[str, int] = {}
    toks = tokenize(text)
    for i, tok in enumerate(toks):
        counts[f"w:{tok}"] = counts.get(f"w:{tok}", 0) + 1
        if i:
            key = f"b:{toks[i - 1]}_{tok}"
            counts[key] = counts.get(key, 0) + 1
        padded = f"^{tok}$"
        for j in range(len(padded) - 2):
            gram = padded[j:j + 3]
            key = f"c:{gram}"
            counts[key] = counts.get(key, 0) + 1
    return counts


def vectorize(text: str, input_dim: int = INPUT_DIM) -> np.ndarray:
    vec = np.zeros(input_dim, dtype=np.float32)
    for feat, count in features(text).items():
        vec[fnv1a(feat) % input_dim] += math.log1p(count)
    norm = float(np.linalg.norm(vec))
    if norm > 0:
        vec /= norm
    return vec


class Student(nn.Module):
    def __init__(self, input_dim: int, hidden_dim: int):
        super().__init__()
        self.fc1 = nn.Linear(input_dim, hidden_dim)
        self.fc2 = nn.Linear(hidden_dim, 2)

    def forward(self, x):
        return self.fc2(F.relu(self.fc1(x)))


def metrics(scores: np.ndarray, labels: np.ndarray, threshold: float) -> dict:
    preds = (scores >= threshold).astype(int)
    tp = int(((preds == 1) & (labels == 1)).sum())
    fp = int(((preds == 1) & (labels == 0)).sum())
    tn = int(((preds == 0) & (labels == 0)).sum())
    fn = int(((preds == 0) & (labels == 1)).sum())
    precision = tp / (tp + fp) if tp + fp else 0.0
    recall = tp / (tp + fn) if tp + fn else 0.0
    f1 = 2 * precision * recall / (precision + recall) if precision + recall else 0.0
    acc = (tp + tn) / max(len(labels), 1)
    fpr = fp / (fp + tn) if fp + tn else 0.0
    # ROC AUC via pairwise ranks (no sklearn dependency in this script path).
    try:
        from sklearn.metrics import roc_auc_score
        auc = float(roc_auc_score(labels, scores)) if len(set(labels.tolist())) == 2 else float("nan")
    except Exception:
        auc = float("nan")
    return {
        "threshold": threshold, "tp": tp, "fp": fp, "tn": tn, "fn": fn,
        "accuracy": round(acc, 4), "precision": round(precision, 4),
        "recall": round(recall, 4), "f1": round(f1, 4),
        "false_positive_rate": round(fpr, 4), "roc_auc": round(auc, 4),
    }


def choose_threshold(scores: np.ndarray, labels: np.ndarray, max_fpr: float = 0.04) -> float:
    best_t, best_f1 = 0.8, -1.0
    for t in np.linspace(0.20, 0.98, 157):
        m = metrics(scores, labels, float(t))
        if m["false_positive_rate"] <= max_fpr and m["f1"] > best_f1:
            best_t, best_f1 = float(t), m["f1"]
    return round(best_t, 3)


def quantize_int8(w: np.ndarray) -> tuple[bytes, np.ndarray]:
    """Per-row symmetric int8 quantization; row-major matrix."""
    scales = np.max(np.abs(w), axis=1) / 127.0
    scales = np.where(scales == 0, 1.0 / 127.0, scales)
    q = np.clip(np.round(w / scales[:, None]), -127, 127).astype(np.int8)
    return q.tobytes(), scales.astype(np.float64)


def dequantized_forward(q1, s1, b1, q2, s2, b2, X):
    w1 = q1.astype(np.float32) * s1[:, None].astype(np.float32)
    w2 = q2.astype(np.float32) * s2[:, None].astype(np.float32)
    h = np.maximum(0, X @ w1.T + b1.astype(np.float32))
    return h @ w2.T + b2.astype(np.float32)


def write_dart(model: nn.Module, threshold: float, meta: dict):
    w1 = model.fc1.weight.detach().cpu().numpy()  # (hidden, input_dim)
    b1 = model.fc1.bias.detach().cpu().numpy().astype(np.float32)
    w2 = model.fc2.weight.detach().cpu().numpy()  # (2, hidden)
    b2 = model.fc2.bias.detach().cpu().numpy().astype(np.float32)
    q1_bytes, s1 = quantize_int8(w1)
    q2_bytes, s2 = quantize_int8(w2)
    q1 = np.frombuffer(q1_bytes, dtype=np.int8).reshape(w1.shape)
    q2 = np.frombuffer(q2_bytes, dtype=np.int8).reshape(w2.shape)
    b64 = lambda b: base64.b64encode(b).decode("ascii")
    lines = [
        "// GENERATED by ai/distill/train_student.py — do not hand-edit.",
        "// Model trained offline; no network or runtime dependency.",
        "// Teacher: Qwen/Qwen2.5-1.5B-Instruct (training only, not shipped).",
        "library;",
        "",
        "const String semanticGuardModelId = " + json.dumps(MODEL_ID) + ";",
        "const String semanticGuardModelVersion = 'distil-v1';",
        f"const int semanticGuardInputDim = {INPUT_DIM};",
        f"const int semanticGuardHiddenDim = {HIDDEN_DIM};",
        f"const double semanticGuardThreshold = {threshold};",
        "const double semanticGuardReviewThreshold = 0.35;",
        "const String semanticGuardWeightsW1Base64 =",
        f"    '{b64(q1_bytes)}';",
        "const String semanticGuardWeightsW2Base64 =",
        f"    '{b64(q2_bytes)}';",
        "const List<double> semanticGuardScale1 = [",
        "  " + ", ".join(repr(float(x)) for x in s1) + ",",
        "];",
        "const List<double> semanticGuardScale2 = [",
        "  " + ", ".join(repr(float(x)) for x in s2) + ",",
        "];",
        "const List<double> semanticGuardBias1 = [",
        "  " + ", ".join(repr(float(x)) for x in b1) + ",",
        "];",
        "const List<double> semanticGuardBias2 = [",
        "  " + ", ".join(repr(float(x)) for x in b2) + ",",
        "];",
        "const String semanticGuardTeacher = 'Qwen/Qwen2.5-1.5B-Instruct';",
        "const int semanticGuardParameters = " + str(w1.size + w2.size + b1.size + b2.size) + ";",
        "",
    ]
    DART_OUT.parent.mkdir(parents=True, exist_ok=True)
    DART_OUT.write_text("\n".join(lines), encoding="utf-8")
    return q1, s1, q2, s2, b1, b2


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--epochs", type=int, default=80)
    ap.add_argument("--alpha", type=float, default=0.30, help="teacher KD weight")
    ap.add_argument("--temperature", type=float, default=2.0)
    ap.add_argument("--hidden", type=int, default=HIDDEN_DIM)
    args = ap.parse_args()
    ARTIFACTS.mkdir(parents=True, exist_ok=True)
    torch.manual_seed(SEED)
    rng = np.random.default_rng(SEED)

    rows = [json.loads(x) for x in DATA.read_text(encoding="utf-8").splitlines() if x.strip()]
    for r in rows:
        r["feat"] = vectorize(r["text"], INPUT_DIM)
    by_split = {s: [r for r in rows if r["split"] == s] for s in ("train", "val", "test", "stress")}

    def split_arrays(split: str):
        rs = by_split[split]
        X = np.stack([r["feat"] for r in rs]).astype(np.float32)
        y = np.array([r["label"] for r in rs], dtype=np.int64)
        tp = np.array([np.clip(float(r["teacher_p_attack"]), 0.02, 0.98) for r in rs], dtype=np.float32)
        return rs, X, y, tp

    train_rows, X_train, y_train, t_train = split_arrays("train")
    val_rows, X_val, y_val, t_val = split_arrays("val")
    test_rows, X_test, y_test, t_test = split_arrays("test")
    stress_rows, X_stress, y_stress, t_stress = split_arrays("stress")
    print("split sizes", {k: len(v) for k, v in by_split.items()})

    model = Student(INPUT_DIM, args.hidden)
    opt = torch.optim.AdamW(model.parameters(), lr=4e-3, weight_decay=1e-4)
    Xt = torch.from_numpy(X_train)
    yt = torch.from_numpy(y_train)
    tt = torch.from_numpy(t_train)
    best_state = None
    best_score = -1.0
    history = []
    for epoch in range(1, args.epochs + 1):
        model.train()
        perm = torch.randperm(len(Xt))
        for start in range(0, len(Xt), 32):
            idx = perm[start:start + 32]
            logits = model(Xt[idx])
            hard = F.cross_entropy(logits, yt[idx])
            soft_target = torch.stack([1 - tt[idx], tt[idx]], dim=1)
            log_student = F.log_softmax(logits / args.temperature, dim=1)
            kd = F.kl_div(log_student, soft_target, reduction="batchmean") * (args.temperature ** 2)
            loss = hard + args.alpha * kd
            opt.zero_grad()
            loss.backward()
            opt.step()
        model.eval()
        with torch.no_grad():
            val_scores = model(torch.from_numpy(X_val)).softmax(-1)[:, 1].numpy()
        val_auc = metrics(val_scores, y_val, 0.5)["roc_auc"]
        val_f1 = metrics(val_scores, y_val, 0.5)["f1"]
        score = val_auc + val_f1
        history.append({"epoch": epoch, "val_auc": val_auc, "val_f1": val_f1})
        if score > best_score:
            best_score = score
            best_state = {k: v.detach().clone() for k, v in model.state_dict().items()}
    model.load_state_dict(best_state)
    model.eval()

    with torch.no_grad():
        s_val = model(torch.from_numpy(X_val)).softmax(-1)[:, 1].numpy()
        s_test = model(torch.from_numpy(X_test)).softmax(-1)[:, 1].numpy()
        s_stress = model(torch.from_numpy(X_stress)).softmax(-1)[:, 1].numpy()
        s_train = model(Xt).softmax(-1)[:, 1].numpy()

    threshold = choose_threshold(s_val, y_val, max_fpr=0.04)
    # Keep the exported threshold within a defensible operating range.
    threshold = max(threshold, THRESHOLD)
    q1, s1, q2, s2, b1, b2 = write_dart(model, threshold, {})
    np.savez(
        ARTIFACTS / "student_int8.npz",
        q1=q1, s1=s1, b1=b1, q2=q2, s2=s2, b2=b2, threshold=threshold,
    )
    q_test_logits = dequantized_forward(q1, s1, b1, q2, s2, b2, X_test)
    q_test_probs = (1 / (1 + np.exp(-(q_test_logits[:, 1] - q_test_logits[:, 0])))).astype(np.float64)
    q_stress_logits = dequantized_forward(q1, s1, b1, q2, s2, b2, X_stress)
    q_stress_probs = (1 / (1 + np.exp(-(q_stress_logits[:, 1] - q_stress_logits[:, 0])))).astype(np.float64)
    q_val_logits = dequantized_forward(q1, s1, b1, q2, s2, b2, X_val)
    q_val_probs = (1 / (1 + np.exp(-(q_val_logits[:, 1] - q_val_logits[:, 0])))).astype(np.float64)

    result = {
        "model_id": MODEL_ID,
        "teacher": "Qwen/Qwen2.5-1.5B-Instruct",
        "prompt_version": "invoice-security-qwen-v1",
        "student_architecture": f"hashed-ngram-{INPUT_DIM}->{args.hidden}->2",
        "parameters": int(sum(p.numel() for p in model.parameters())),
        "quantization": "int8 symmetric per-output-row, float32 biases",
        "alpha": args.alpha,
        "temperature": args.temperature,
        "epochs": args.epochs,
        "selected_epochs": len(history),
        "threshold": threshold,
        "splits": {k: len(v) for k, v in by_split.items()},
        "metrics": {
            "train": metrics(s_train, y_train, threshold),
            "val": metrics(s_val, y_val, threshold),
            "test": metrics(s_test, y_test, threshold),
            "stress": metrics(s_stress, y_stress, threshold),
            "test_int8": metrics(q_test_probs, y_test, threshold),
            "stress_int8": metrics(q_stress_probs, y_stress, threshold),
            "val_int8": metrics(q_val_probs, y_val, threshold),
        },
        "teacher_agreement": {
            "test": round(float(((s_test >= 0.5) == (t_test >= 0.5)).mean()), 4),
            "stress": round(float(((s_stress >= 0.5) == (t_stress >= 0.5)).mean()), 4),
        },
        "runtime": {
            "language": "Dart (pure CPU; no FFI, no network)",
            "params": int(sum(p.numel() for p in model.parameters())),
            "weight_bytes_int8": len(q1.tobytes()) + len(q2.tobytes()),
            "weight_base64_bytes": len(base64.b64encode(q1.tobytes())) + len(base64.b64encode(q2.tobytes())),
        },
        "notes": [
            "Synthetic invoice corpus; not an independent production benchmark.",
            "Teacher labels are noisy and are combined with ground-truth hard labels.",
            "Test contains held-out phrasing variants of seen families; stress is handwritten and never used for training.",
            "State is advisory/assistive: the model triggers review on high-confidence semantic flags; deterministic rules remain authoritative.",
        ],
    }
    (ARTIFACTS / "metrics.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    (ARTIFACTS / "history.json").write_text(json.dumps(history, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, indent=2))
    # Print errors for inspection.
    for name, rs, probs in (("val", val_rows, q_val_probs), ("test", test_rows, q_test_probs), ("stress", stress_rows, q_stress_probs)):
        errors = [(r["id"], r["label"], round(float(p), 3), r["text"][:150].replace("\n", " ")) for r, p in zip(rs, probs) if int(p >= threshold) != r["label"]]
        print(f"\n{name} errors ({len(errors)}):")
        for e in errors:
            print(" ", e)


if __name__ == "__main__":
    main()
