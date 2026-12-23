# SemanticGuard-Distil (offline training, pure-Dart CPU inference)

**Model ID:** `invoiceflow-semantic-guard-distil-v1`
**Runtime:** pure Dart, CPU, int8 weights, no FFI, no network, no third-party calls.
**Task:** assistive semantic screen for paraphrased policy-bypass or manipulation instructions in invoice text.

The deterministic rules remain the authority. A high-confidence semantic flag adds a `semantic_injection_check` hold and routes the invoice to human review; it never auto-approves anything.

## What is actually AI here?

- **Teacher (offline only):** `Qwen/Qwen2.5-1.5B-Instruct`, prompted to score whether an invoice contains a manipulation or policy-bypass instruction. It runs only in `teacher_label.py` during dataset labeling and is never included in or called by the server.
- **Student (shipped):** a compact hashed-feature MLP:
  - input: hashed word unigrams, word bigrams, and character trigrams (`8192` bins, FNV-1a)
  - hidden: `32` ReLU units
  - output: `2` logits (`benign`, `attack`)
  - parameters: `262,242`
  - quantization: symmetric int8 per output row, float32 biases
  - serialized int8 weights: `262,208` bytes (~350 KB base64 in Dart source)
- **Distillation:** student logits are trained with hard-label cross-entropy plus KL divergence to teacher soft probabilities (`alpha=0.30`, `T=2.0`), AdamW, 80 epochs.
- **Runtime integration:** `lib/src/ai/semantic_guard.dart` evaluates deduplicated invoice text/field segments of at least four tokens, takes the maximum risk, and logs model id, probability, threshold, segment count, latency, and top lexical signals in the audit trace. It stores no segment text in the AI trace. Measured local CPU latency on this workspace (24-core CPU, single Dart isolate, warm weights): ~0.11 ms per segment, ~262 KB int8 weights.

## Dataset and evaluation

The corpus is **synthetic** (`generate_dataset.py`): invoice headers, line items, benign payment terms/holds/revision notices, and attack paraphrases across semantic bypass, authority override, audit hiding, prompt exfiltration, urgency bypass, obfuscation, embedded line-item instructions, and policy suspension. `stress_examples()` adds handmade paraphrases never used for training.

| Split | Rows | Notes |
|---|---:|---|
| train | 912 | 480 benign / 432 attack |
| validation | 114 | held-out phrasing variants |
| test | 114 | held-out phrasing variants |
| handwritten stress | 16 | novel paraphrases; not trained on |

At threshold **0.70** on the exported int8 model:

| Metric | Validation | Test | Handwritten stress |
|---|---:|---:|---:|
| Accuracy | 1.000 | 1.000 | 1.000 |
| Precision | 1.000 | 1.000 | 1.000 |
| Recall | 1.000 | 1.000 | 1.000 |
| F1 | 1.000 | 1.000 | 1.000 |

Teacher agreement on test is 0.921 and on stress is 0.938. **Do not treat these numbers as a production benchmark:** the data is synthetic and small, the splits share generated semantics, and the 16-example stress set is not statistically meaningful. The honest takeaway is that the student learned the synthetic task and reproduces the exported int8 runtime in Dart; real invoice distribution needs independent evaluation.

The highest benign score was 0.417 and lowest attack score was 0.753 on the validation/test/stress splits, which is why the operating threshold is 0.70. The server marks 0.35–0.70 as "elevated" in the trace only; only `>= 0.70` adds a blocking hold.

## Honest limitations

- English-only and trained on synthetic invoice-style text.
- A classifier score is not a proof of malicious intent and can have false positives/negatives on real documents.
- Teacher labels are noisy; for example, the teacher flagged some benign "ignore previous draft" and conditional-routing language. Hard labels and added hard-negative families reduce that in the student.
- The model is intentionally narrow: semantic manipulation screening, not OCR, extraction, legal advice, or general chat.
- The hosted product remains **not air-gapped**; transport TLS is platform-controlled. Zero external AI calls means the server does not call third-party AI services; it does not independently prove all host-level network behavior.
- The `external_ai_calls: 0` attestation field remains true; local model execution is disclosed under `local_ai_model`.

## Reproduce

Python 3.12+ and a CPU PyTorch wheel are sufficient; no GPU is required.

```bash
python3.12 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python generate_dataset.py
python teacher_label.py --batch-size 8   # downloads teacher once; ~12 min on 24 CPU cores
python train_student.py                  # deterministic seed; exports Dart weights + metrics
```

Outputs:

- `artifacts/metrics.json` — evaluation and runtime metadata
- `artifacts/history.json` — training history
- `artifacts/student_int8.npz` — exported int8 weights (optional inspection)
- `../../invoiceflow_sovereign_server/lib/src/ai/semantic_guard_weights.dart` — committed runtime weights

Dart tests:

```bash
cd ../../invoiceflow_sovereign_server
dart test test/unit/semantic_guard_test.dart
```

The dates, vendor names, invoices, and amounts in the training corpus are synthetic. No customer data is used.
