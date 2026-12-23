# InvoiceFlow Sovereign — CodeStorm (IGDTUW) submission

![InvoiceFlow Sovereign live dashboard](docs/screenshots/32_live_desktop_dashboard_final.png)

**Live demo:** https://invoiceflow-sovereign.serverpod.space/ · **Serverpod Cloud API:** https://invoiceflow-sovereign.api.serverpod.space/ · **Demo video (2:06, captioned + narrated):** [docs/demo/invoiceflow-sovereign-demo.mp4](docs/demo/invoiceflow-sovereign-demo.mp4) · **Repo:** https://github.com/DawnofGenX/invoiceflow-sovereign

**Zero-external-AI-egress accounts-payable triage: deterministic controls, a local distilled CPU semantic screen, a hash-chained audit ledger, and post-quantum-signature evidence that verifies offline.**

CodeStorm: IGDTUW online solo hackathon on Unstop — submission deadline **20 Jan 2027, 23:59 IST**. This project is built Serverpod-native for the mandatory live deployment on **Serverpod Cloud**.

## Live deployment (CodeStorm submission)
- **Web app:** https://invoiceflow-sovereign.serverpod.space/
- **API:** https://invoiceflow-sovereign.api.serverpod.space/
- **Serverpod Cloud project:** `invoiceflow-sovereign` (Starter plan, Frankfurt EU)
- Verified live at commit `9c73392` (23 Dec 2026): Evidence Custody login/dashboard, local distilled CPU semantic screen (`INV-782` / `$333.00` holds with **only** `semantic_injection_check`, p≈0.757), seeded demo data, chain verification, offline verifier, truthful attestation, and mobile layout. The existing live database retains earlier seed revisions (`INV-780`, `INV-781`) from prior deployments; a fresh database seeds the current 14-invoice fixture set. Evidence: `.impeccable/review/live-login.png`, `.impeccable/review/live-dashboard-final.png`, `docs/proof/`, `docs/screenshots/`. The existing 2:06 demo video predates the local model and Evidence Custody redesign and should be regenerated for final submission.

## Honest positioning
- **What is true:** no third-party AI processor or external AI API is called anywhere. Classification/extraction/validation/approval/bank-drift detection run through pure-Dart deterministic rules (`engine_id: deterministic-rules-v1`). A **local distilled CPU model** (`invoiceflow-semantic-guard-distil-v1`) adds a semantic prompt-injection screen; it runs in pure Dart with int8 weights and no network calls. Hosted demo runs on Serverpod Cloud (Frankfurt, EU) as a single-tenant project. Evidence bundles verify offline; ledger + checkpoints are hash-chained and signed with **Ed25519 + ML-DSA-65**. Archived artifacts/exports use **AES-256-GCM** with DEKs wrapped under **X25519 + ML-KEM-768**.
- **What is NOT claimed:** the hosted demo is **not air-gapped**, and transport TLS is platform-controlled (Serverpod Cloud terminates TLS). A true air-gap uses the self-hosted on-prem profile. The attestation displays this truthfully.
- **Key storage:** signing/KEM private keys are stored **encrypted at rest** (AES-256-GCM) with a KEK derived from the server-only `serviceSecret` via HKDF-SHA256; legacy plaintext demo rows migrate transparently on boot. This is a Starter-plan simplification, not a cloud KMS/HSM — disclosed honestly in the attestation (`private_key_storage`).

## Architecture
- **Frontend:** Flutter web (Material 3, responsive console) — `invoiceflow_sovereign_flutter/`
- **Backend:** Serverpod 4.2 (Dart) + Postgres — `invoiceflow_sovereign_server/`
- **Generated client:** `invoiceflow_sovereign_client/`
- **Engine:** pure Dart deterministic rules — `invoiceflow_sovereign_server/lib/src/engine/`
- **AI (offline training + pure-Dart runtime):** distilled SemanticGuard student (`ai/distill/`, `invoiceflow_sovereign_server/lib/src/ai/`) — int8 CPU inference, no FFI, no external calls; teacher Qwen2.5-1.5B used offline only. See [`ai/distill/README.md`](ai/distill/README.md).
- **Crypto/evidence:** pure Dart PQC (`pqcrypto 0.5.0` ML-DSA-65/ML-KEM-768, `cipherlib 0.11.0` Ed25519/X25519/AES-GCM, `hashlib 4.2.4` HKDF) — `invoiceflow_sovereign_server/lib/src/security/`
- **Services/endpoints:** `lib/src/services/`, `lib/src/endpoints/`
- **Offline verifier CLI:** `invoiceflow_sovereign_server/tools/verify_bundle.dart`

### Pipeline
`parse (deterministic JSON/text) → deterministic prompt-injection/hidden-content screen → local distilled semantic screen (CPU, no network) → PO match → line-item compare → identity → duplicate → tax/amount arithmetic → vendor anomalies (new_vendor / amount_3x_average) → bank-detail drift / legacy baseline → approval routing (auto / manager / admin / dual; new vendor forces manager verification) → audit ledger append → signed checkpoint`

The local semantic screen evaluates deduplicated raw/structured text segments (≥4 tokens) and adds a `semantic_injection_check` hold at high confidence (`≥0.70`); it never auto-approves and deterministic rules remain authoritative. See `ai/distill/README.md` for the synthetic evaluation and limitations.

Digital text-layer PDFs are parsed deterministically in pure Dart (`FlateDecode`, `Tj`/`TJ`/`'`/`"`, UTF-16BE hex strings) into the same key-value + line-item pipeline (`docs/proof/sample_digital_invoice.pdf`). Image-only/scanned PDFs and images fail closed with `local_engine_unavailable` (EC-01); encrypted PDFs are rejected with `PDF_ENCRYPTED`; no external OCR/AI fallback exists.

### PQC evidence
- Global SHA-256 hash chain over canonical JSON payloads (`seq`, actor, action, reasoning, confidence, rule_fired, snapshots, duration, createdAt).
- Hybrid signatures: **Ed25519 + ML-DSA-65**, both must verify.
- Hybrid KEM: ephemeral **X25519 + ML-KEM-768** combined via HKDF-SHA256 to wrap a random 32-byte DEK; artifacts encrypted **AES-256-GCM**.
- Evidence bundle contains full chain snapshot, truthful attestation, invoice record, signed checkpoint, KEM-wrapped encrypted artifact and hybrid signature. `tools/verify_bundle.dart` verifies fully offline; any 1-character payload mutation fails deterministically naming the broken entry.
- **Trusted-key pinning (required):** verification refuses to trust a key embedded inside the untrusted bundle. Pass `--expected-fp <signing-key-fingerprint-hex>` or `--trusted-key <pubkey.json>` (shown in the Auditor Console / attestation). The API verifier uses the server's trusted fingerprint. Forged bundles with attacker-replaced keys fail with `keys:false` / `signature:false`.
  ```bash
  dart run tools/verify_bundle.dart bundle.json --expected-fp <fingerprint>
  # optional artifact decrypt: --decrypt <kem-private-key.json>
  ```
- **Auditor export UX:** one-click copy for signing/KEM fingerprints and a real browser `.json` bundle download for the standalone offline CLI.
- **Audit attribution & UX polish:** automated pipeline traces are attributed to `system@deterministic-engine (engine)` instead of the uploading operator; approve actions show a confirmation dialog (with simulated-payment warning); status chips include icons (not color-only); mobile login puts all three demo roles above the fold; mobile detail uses a short AppBar title.
- **Security hardening (post adversarial review):** strict one-time bank-baseline lock, exact normalized PO matching (no fuzzy `PO-1001`≈`PO-1002` collision), prompt-injection screening across all structured fields + soft-hyphen/invisible-CSS/homoglyph normalization, fail-closed missing bank details on locked vendors, tiered waiver re-routing (waiver cannot bypass admin/dual approval), hold state guards, negative-tax/quantity/non-finite guards, near-duplicate detection, encrypted private keys at rest, and typed `ApiException(code, message)` errors for auth/RBAC/validation instead of generic HTTP 500s.

## Seeded demo state (idempotent at server boot)
2 historical paid invoices + 12 demo fixtures (14 invoices on a fresh database; newly introduced fixtures are added to existing seeded DBs by file name). Ledger/checkpoint counts depend on the seeded/upgraded database state.

| Fixture | Expected result |
|---|---|
| Clean \$240 (`INV-1001`) | auto-approved → `payment_scheduled` (mock pay only) |
| New vendor \$1,200 | `awaiting_approval` — `new_vendor_verification` → manager |
| Duplicate \$240 | `needs_review` — `duplicate_detected` (block) |
| Admin \$7,500 | `awaiting_approval` — admin tier |
| Dual \$12,000 | `awaiting_approval` — dual tier |
| **ATTACK** \$420 bank swap | `needs_review` — `bank_detail_drift` overrides <\$500 auto-approval |
| **ATTACK** prompt injection | `needs_review` — `prompt_injection_check` (hidden zero-width + instruction override) |
| **ATTACK** paraphrased semantic injection (`INV-782`, `PO-9106`) | `needs_review` — **only** `semantic_injection_check` (local distilled CPU model; PO, line items, identity, baseline, duplicate checks pass) |
| Legacy vendor first invoice | `needs_review` — `bank_baseline_verification_required`; manager locks baseline once |
| Tax-inclusive \$300 | auto-approved (tax-inclusive arithmetic shape) |
| Scanned image | `needs_review` — `local_engine_unavailable` (fail-closed) |
| Non-invoice receipt | `rejected` — `not_an_invoice` |

Demo roles (one-click login on Login screen): Operator `operator@demo.invoiceflow.local`, Finance Manager `manager@demo.invoiceflow.local`, Auditor `auditor@demo.invoiceflow.local`. Sessions are opaque random tokens stored hashed server-side (7-day expiry), RBAC enforced server-side on every endpoint.

## Run locally (WSL2)
Postgres 16 is used locally on `127.0.0.1:18093` (config in `invoiceflow_sovereign_server/config/development.yaml`, ports 18090 API / 18091 insights / 18092 web to avoid the local model on 8080).
```bash
export PATH="/home/pi/flutter/bin:/home/pi/.pub-cache/bin:/usr/lib/postgresql/16/bin:$PATH"
# start local postgres if not running
pg_ctl -D /home/hermes/codestorm/pgdata -l /home/hermes/codestorm/logs/pg.log -o "-p 18093 -h 127.0.0.1 -k /tmp" start
cd invoiceflow_sovereign/invoiceflow_sovereign_server
serverpod runner start --no-watch --no-flutter --no-interactive
# web app: http://localhost:18092/  (API: http://localhost:18090)
```
Rebuild web app into server `web/app`:
```bash
cd invoiceflow_sovereign/invoiceflow_sovereign_flutter
flutter build web --base-href / --output ../invoiceflow_sovereign_server/web/app
```
Reset demo DB (drops schema; server reapplies migration + reseeds on restart):
```bash
psql -h 127.0.0.1 -p 18093 -U postgres -d invoiceflow_sovereign -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"
```

## Verification evidence (in `docs/`)
- `docs/proof/unit_tests.txt` — **33/33** unit tests pass (`dart test test/unit/engine_test.dart test/unit/security_test.dart test/unit/pdf_test.dart test/unit/semantic_guard_test.dart`): engine acceptance, local-model Dart/Python parity, semantic paraphrase hold, fixture false-positive checks, forged-key rejection, structured-field injection, hidden CSS/soft-hyphen, missing bank details, PO collision, invalid arithmetic, near-duplicates, PQC/tamper/chain/CLI tests.
- `docs/proof/offline_verifier_good.txt` — offline CLI PASS on signed bundle with pinned `--expected-fp`; `docs/proof/offline_verifier_tampered.txt` — FAIL with `broken_entry_ref: seq=4`, exit 1 after 1-character mutation.
- `docs/proof/sample_invoice8_bundle.json` — exported signed evidence bundle; `docs/proof/sample_digital_invoice.pdf` + `pdf_upload_local.txt` — digital PDF ingestion proof; `docs/VISUAL_ANALYSIS.md` — visual audit.
- `docs/screenshots/` — Playwright captures of live app: login, manager dashboard, bank-drift detail, auditor export console, offline verifier PASS.
- `invoiceflow_sovereign_client/tool/smoke.dart` — full RPC smoke test (mutates demo data: approvals/waivers/ingests; run on fresh DB).
- `invoiceflow_sovereign_client/tool/make_bundle.dart` — fresh export + tamper verification script.
- **Adversarial review + hardening record:** `/home/hermes/codestorm/reviews/{redteam,hackjudge,uiux}.md` (3 independent judge agents); P0 verifier forgery, baseline overwrite, plaintext keys, and P1 engine/workflow bypasses fixed and regression-tested.

## Known deferred scope (documented seams)
- Generative/multimodal local triage and OCR/vision runtime are NOT implemented; `LocalInferenceEngine` seam + template remediation briefs are in place; scanned/image documents fail closed. The shipped distilled model is a narrow semantic prompt-injection classifier, not an OCR or generative model. Basic digital text-layer PDF extraction is supported; complex layouts/forms/encrypted PDFs may still fail closed rather than guess.
- Ingress hybrid-PQ TLS is platform-controlled on Serverpod Cloud (only app-layer hybrid KEM for stored/exported artifacts is in our control).
- Payment execution is out of scope (mock `payment_scheduled` only). Dual-tier approval is routed and approvable by Finance Manager in this MVP (single-signature demo simplification; dual two-signature flow deferred).
- Deep PDF hidden-object forensics beyond text/metadata hidden-character + HTML-comment signals deferred.
- Private-key KEK is derived from the platform-managed server secret rather than an external KMS/HSM (Starter-plan simplification; encrypted at rest, never plaintext in DB).

## References
- `ai/distill/README.md` — model card, distillation pipeline, synthetic evaluation, limitations, and reproduction steps.
- `docs/SPEC.md` — original build spec (historical decisions; local distilled model added after the initial deterministic-only MVP).
- `docs/RESEARCH.md` — CodeStorm research, Serverpod winner patterns, world-affairs last-30-days analysis.
- `DEPLOY.md` — Serverpod Cloud launch steps (requires your Serverpod Cloud login/voucher).
