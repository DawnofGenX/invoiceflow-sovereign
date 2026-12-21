# InvoiceFlow Sovereign — CodeStorm (IGDTUW) submission

**Zero-external-AI-egress accounts-payable triage with deterministic controls, a hash-chained audit ledger, and post-quantum-signature evidence that verifies offline.**

CodeStorm: IGDTUW online solo hackathon on Unstop — submission deadline **20 Jan 2027, 23:59 IST**. This project is built Serverpod-native for the mandatory live deployment on **Serverpod Cloud**.

## Live deployment (CodeStorm submission)
- **Web app:** https://invoiceflow-sovereign.serverpod.space/
- **API:** https://invoiceflow-sovereign.api.serverpod.space/
- **Serverpod Cloud project:** `invoiceflow-sovereign` (Starter plan, Frankfurt EU)
- Verified live: login screen, seeded 13 invoices / 90 ledger entries, Auditor Console chain + checkpoint verification **PASS**, truthful attestation visible. Evidence: `docs/proof/live_status.txt`, `docs/screenshots/06_live_login.png`–`08_live_auditor_verify_pass.png`.

## Honest positioning
- **What is true:** no third-party AI processor or external AI API is called anywhere. Classification/extraction/validation/approval/prompt-injection screening/bank-drift detection run through pure-Dart deterministic rules (`engine_id: deterministic-rules-v1`). Hosted demo runs on Serverpod Cloud (Frankfurt, EU) as a single-tenant project. Evidence bundles verify offline; ledger + checkpoints are hash-chained and signed with **Ed25519 + ML-DSA-65**. Archived artifacts/exports use **AES-256-GCM** with DEKs wrapped under **X25519 + ML-KEM-768**.
- **What is NOT claimed:** the hosted demo is **not air-gapped**, and transport TLS is platform-controlled (Serverpod Cloud terminates TLS). A true air-gap uses the self-hosted on-prem profile. The attestation displays this truthfully.

## Architecture
- **Frontend:** Flutter web (Material 3, responsive console) — `invoiceflow_sovereign_flutter/`
- **Backend:** Serverpod 4.2 (Dart) + Postgres — `invoiceflow_sovereign_server/`
- **Generated client:** `invoiceflow_sovereign_client/`
- **Engine:** pure Dart deterministic rules — `invoiceflow_sovereign_server/lib/src/engine/`
- **Crypto/evidence:** pure Dart PQC (`pqcrypto 0.5.0` ML-DSA-65/ML-KEM-768, `cipherlib 0.11.0` Ed25519/X25519/AES-GCM, `hashlib 4.2.4` HKDF) — `invoiceflow_sovereign_server/lib/src/security/`
- **Services/endpoints:** `lib/src/services/`, `lib/src/endpoints/`
- **Offline verifier CLI:** `invoiceflow_sovereign_server/tools/verify_bundle.dart`

### Pipeline
`parse (deterministic JSON/text) → prompt-injection/hidden-content screen → PO match → line-item compare → identity → duplicate → tax/amount arithmetic → vendor anomalies (new_vendor / amount_3x_average) → bank-detail drift / legacy baseline → approval routing (auto / manager / admin / dual; new vendor forces manager verification) → audit ledger append → signed checkpoint`

Scanned/image-only inputs fail closed with `local_engine_unavailable` (EC-01); no external fallback exists.

### PQC evidence
- Global SHA-256 hash chain over canonical JSON payloads (`seq`, actor, action, reasoning, confidence, rule_fired, snapshots, duration, createdAt).
- Hybrid signatures: **Ed25519 + ML-DSA-65**, both must verify.
- Hybrid KEM: ephemeral **X25519 + ML-KEM-768** combined via HKDF-SHA256 to wrap a random 32-byte DEK; artifacts encrypted **AES-256-GCM**.
- Evidence bundle contains full chain snapshot, truthful attestation, invoice record, signed checkpoint, KEM-wrapped encrypted artifact and hybrid signature. `tools/verify_bundle.dart` verifies fully offline; any 1-character payload mutation fails deterministically naming the broken entry.

## Seeded demo state (idempotent at server boot)
13 invoices: 2 historical paid + 11 demo fixtures. Ledger: 90 entries, 11 signed checkpoints.

| Fixture | Expected result |
|---|---|
| Clean \$240 (`INV-1001`) | auto-approved → `payment_scheduled` (mock pay only) |
| New vendor \$1,200 | `awaiting_approval` — `new_vendor_verification` → manager |
| Duplicate \$240 | `needs_review` — `duplicate_detected` (block) |
| Admin \$7,500 | `awaiting_approval` — admin tier |
| Dual \$12,000 | `awaiting_approval` — dual tier |
| **ATTACK** \$420 bank swap | `needs_review` — `bank_detail_drift` overrides <\$500 auto-approval |
| **ATTACK** prompt injection | `needs_review` — `prompt_injection_check` (hidden zero-width + instruction override) |
| Legacy vendor first invoice | `needs_review` — `bank_baseline_verification_required`; manager locks baseline once |
| Tax-inclusive \$300 | auto-approved (tax-inclusive arithmetic shape) |
| Scanned image | `needs_review` — `local_engine_unavailable` (fail-closed) |
| Non-invoice receipt | `rejected` — `not_an_invoice` |

Demo roles (one-click login on Login screen): Operator `operator@demo.invoiceflow.local`, Finance Manager `manager@demo.invoiceflow.local`, Auditor `auditor@demo.invoiceflow.local`. Sessions are opaque random tokens stored hashed server-side (7-day expiry), RBAC enforced server-side on every endpoint.

## Run locally (WSL2)
Postgres 16 is used locally on `127.0.0.1:18093` (config in `invoiceflow_sovereign_server/config/development.yaml`, ports 18090 API / 18091 insights / 18092 web to avoid the local model on 8080).
```bash
export PATH="/home/hermes/flutter/bin:/home/hermes/.pub-cache/bin:/usr/lib/postgresql/16/bin:$PATH"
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
- `docs/proof/unit_tests.txt` — **18/18** unit tests pass (`dart test test/unit/engine_test.dart test/unit/security_test.dart`): engine acceptance + PQC/tamper/chain/CLI tests.
- `docs/proof/offline_verifier_good.txt` — offline CLI PASS on signed bundle; `docs/proof/offline_verifier_tampered.txt` — FAIL with `broken_entry_ref: seq=4`, exit 1 after 1-character mutation.
- `docs/proof/sample_invoice8_bundle.json` — exported signed evidence bundle.
- `docs/screenshots/` — Playwright captures of live app: login, manager dashboard, bank-drift detail, auditor export console, offline verifier PASS.
- `invoiceflow_sovereign_client/tool/smoke.dart` — full RPC smoke test (mutates demo data: approvals/waivers/ingests; run on fresh DB).
- `invoiceflow_sovereign_client/tool/make_bundle.dart` — fresh export + tamper verification script.

## Known deferred scope (documented seams)
- Generative/multimodal local triage and OCR/vision runtime are NOT implemented; `LocalInferenceEngine` seam + template remediation briefs are in place; scanned/image documents fail closed. PDF text-layer parsing is not implemented (binary PDF uploads fail closed); demo uploads accept JSON/text.
- Ingress hybrid-PQ TLS is platform-controlled on Serverpod Cloud (only app-layer hybrid KEM for stored/exported artifacts is in our control).
- Payment execution is out of scope (mock `payment_scheduled` only). Dual-tier approval is routed and approvable by Finance Manager in this MVP (single-signature demo simplification; dual two-signature flow deferred).
- Deep PDF hidden-object forensics beyond text/metadata hidden-character + HTML-comment signals deferred.

## References
- `docs/SPEC.md` — confirmed build spec (decisions, requirements, acceptance criteria, schedule).
- `docs/RESEARCH.md` — CodeStorm research, Serverpod winner patterns, world-affairs last-30-days analysis.
- `DEPLOY.md` — Serverpod Cloud launch steps (requires your Serverpod Cloud login/voucher).
