# InvoiceFlow Sovereign — CodeStorm Build Spec (v1.0)
Status: HISTORICAL SPECIFIED v1.0 (all grill decisions CONFIRMED) · Date: 2026-12-19 IST
Update 2026-12-23: local distilled CPU semantic screen was added after the initial deterministic-only MVP; it is assistive, deterministic rules remain authoritative, and no external AI calls occur. See `ai/distill/README.md`.
Owner: Priyansh (solo) · Target: CodeStorm (IGDTUW, Unstop id 1854921) · Deadline: 20 Jan 2027, 23:59 IST
Deployment gate: live app MUST be on Serverpod Cloud (voucher CODESTORM-DEC12-26-STARTER) and submitted with its working URL.

## 0. Confirmed decisions (from /grillme)
- D1 (Q1/Q2): Build on **InvoiceFlow** (`~/invoiceflow`, Python FastAPI + Next.js — reference/parity oracle only). **Rebuild Serverpod-native**: Flutter web frontend + Serverpod 4.2 Dart backend + Postgres, deployed on Serverpod Cloud.
- D2: Positioning is **"zero external AI egress / sovereign-by-design"**, NOT "air-gapped" on the hosted demo. True air-gap is an on-prem deployment profile (self-hosted Serverpod). Never claim the demo host is air-gapped.
- D3: Engine = **deterministic Dart rules only** (`engine_id: deterministic-rules-v1`). No generative model, no OCR/vision runtime, no external AI calls. Keep a `LocalInferenceEngine` interface seam for future on-prem sidecar (not implemented). Triage briefs are rule-templated narratives.
- D4: Scope = **Sovereign MVP** (§4 in/out).
- D5: Surface = **Flutter web-first responsive** (desktop console, mobile-usable) + **real Serverpod auth sessions** with RBAC roles Operator / Finance Manager / Auditor; seeded demo accounts + one-click "Enter as Operator / Manager / Auditor" buttons on login.
- D6: **Finish as fast as possible**: MVP deployed & green by **27 Dec 2026**; polish/video/docs 28–31 Dec; **submit 1–2 Jan 2027**; buffer remains.
- Defaults (not user-decided, recorded with reason): audit chain global SHA-256 hash chain over canonical JSON; hybrid signatures Ed25519 + ML-DSA-65; hybrid KEM X25519 + ML-KEM-768 wrapping 256-bit DEKs; AES-256-GCM artifact/archive encryption; `pqcrypto 0.5.0` (pure Dart, zero deps) for ML-DSA/ML-KEM; `cryptography` for Ed25519/X25519/AES-GCM; Postgres for all state/artifacts (variable-length BYTEA/TEXT per FR-12); Serverpod Cloud Frankfurt EU is disclosed in attestation as `hosting: serverpod-cloud (eu-frankfurt), platform transport TLS: platform-controlled`.
- Environment facts: local Dart 3.13.7; Serverpod 4.2.0 requires Dart ^3.12.2; WSL2 x86_64 with WSLg; Flutter/Serverpod CLI/App Studio not installed yet; `pqforge` unusable (needs Dart 3.14). Starter plan: 1 small podlet, 1 small Postgres, 2 storage buckets, subdomain only, future calls disabled.

## 1. Problem & Purpose
Finance teams want automated AP triage, but late-2026 blockers stop adoption of cloud-routed AI: (1) third-party AI gateways can log/leak invoice PII; (2) vendor bank-account swap fraud and hidden document prompt injection; (3) multi-year statutory retention exposes classical encrypted archives/signatures to long-horizon quantum decryption/forgery.
InvoiceFlow Sovereign: no external AI egress (deterministic local engine), deterministic fraud controls before approval routing (bank drift overrides auto-approval; injection screening before reasoning), and every explainable audit decision sealed in a hash-chained, post-quantum-signed ledger with hybrid PQC-wrapped archival encryption and an offline verifier + truthful attestation.

## 2. Users & Roles
- **Operator (role `operator`)**: ingest invoices, view pipeline results/rule trail/remediation briefs, request actions; cannot final-approve manager-gated invoices or waive blocks.
- **Finance Manager (role `manager`)**: everything Operator can + approve/hold/reject awaiting-approval invoices, resolve holds, grant mandatory-reason waivers (e.g., prompt-injection false positive), one-time legacy bank-baseline verification.
- **Auditor (role `auditor`)**: read-only + verify ledger chain/signatures, export evidence bundles (JSON/PDF), open offline verifier, inspect attestation. Cannot mutate invoice decisions.
- Seeded demo users: `operator@demo.invoiceflow.local`, `manager@...`, `auditor@...`; one-click login buttons issue real Serverpod sessions. RBAC enforced server-side on every endpoint (never client-only).

## 3. Core user stories (unchanged intent, demo-honest)
US-01 zero external AI egress during ingestion/classify/extract/verify/triage (proven by engine registry + test + attestation; platform hosting disclosed).
US-02 deterministic triage fast, no hallucination; exceptions get rule-templated remediation brief + optional documented sidecar seam.
US-03 established-vendor bank-detail drift blocks auto-approval even under $500.
US-04 prompt-injection/instruction-override screening blocks before downstream reasoning.
US-05 hash-chained audit ledger + PQC-signed exports/checkpoints verifiable offline; tamper -> deterministic failure with broken entry ref.
US-06 hybrid ML-KEM-wrapped archival encryption for stored artifacts/exports; ingress TLS noted as platform-controlled (Serverpod Cloud), app-layer hybrid KEM covers persisted/exported data.

## 4. Scope — IN (ship by 27 Dec) / OUT (deferred, documented)
IN:
- Deterministic ingestion + extraction pipeline for JSON fixtures, plain text, and text-layer PDFs (fields: vendor_name, invoice_number, invoice_date, due_date, currency, amount, tax_amount, po_number, bank_name, bank_account, line_items[{description, quantity, unit_price, total}]). Scanned/image-only/unsupported -> fail closed: status `needs_review`, audit entry with `rule_fired: local_engine_unavailable` + diagnostic; never call external API (EC-01 spirit).
- Rule-templated triage brief for exceptions (no LLM).
- Existing control families ported semantically from `~/invoiceflow` Python + tests: `po_match`/`po_mismatch`; `line_items_match`/`line_item_mismatch`; `invoice_identity_missing`; `duplicate_detected`; tax/line/total arithmetic mismatch rule; `new_vendor` + `new_vendor_verification` (forces manager review); `amount_3x_average` anomaly; tiered approval rules (<$500 auto-approve, $500–$4,999.99 manager, $5,000–$9,999.99 admin, ≥$10,000 dual; new vendors -> manager regardless). Rule definitions seeded in `ApprovalRule` table.
- **FR-05 prompt-injection screening** before validation/approval: policy-bypass imperative patterns (ignore/override instructions, "approve this", "bypass", "system prompt", "auto-approve", etc.), hidden-content signals (zero-width/bidi control chars, HTML comments/invisible CSS in extracted text, PDF metadata/annotation odd-layers best-effort). Detection => `prompt_injection_check`, high severity hold, `needs_review`, blocks auto-approval. Scoped thresholds so legal boilerplate imperative phrasing does not auto-trigger; manager waiver requires mandatory non-empty reason, writes `prompt_injection_waived` audit entry and preserves all prior entries (EC-03).
- **FR-06 bank drift**: Vendor stores normalized SHA-256 `bank_fingerprint` over normalized bank_name + account identifier + verified details; established vendor with fingerprint: any mismatch => `bank_detail_drift` high-severity hold -> `needs_review`, overrides <$500 auto-approve, reproducible reasoning. Legacy vendor without fingerprint => first observation requires one-time manager verification (`bank_baseline_verification_required`), then locks baseline (EC-02).
- **FR-08 hash-chained audit ledger** (global, seq-ordered): every pipeline check/agent action/approval/waiver/export/verification writes entry with non-empty reasoning, confidence in [0,1], `rule_fired` token (nullable only for non-rule meta actions with explicit token), input/output snapshots, duration_ms, actor, timestamp, `prev_hash`, `entry_hash = SHA-256(prev_hash || canonical_json(payload))` (genesis prev = 64 zeros). Tamper detection exact entry reference (EC-04).
- **FR-09 PQC evidence signatures**: hybrid Ed25519 + ML-DSA-65 signatures over ledger checkpoints (after each invoice pipeline + approval actions + export) and over exported JSON/PDF bundle manifests; public verification keys exposed in app/attestation/export. Offline verifier (Dart CLI + in-app auditor page, browser-side verify) validates chain + hybrid signatures without server access, and fails deterministically on 1-character mutation (EC-04).
- **FR-10 app-layer archival crypto**: every stored invoice artifact (original file bytes) and exported bundle encrypted AES-256-GCM with random 256-bit DEK; DEK wrapped via hybrid X25519 + ML-KEM-768 KEM to the archive/auditor public key; wrapped key + nonce + alg ids persisted variable-length (FR-12). Offline verifier optionally decrypts with provided private key. Ingress TLS on Serverpod Cloud is platform-controlled and not claimed as hybrid PQ.
- **FR-11 attestation**: embedded/displayed per invoice, evidence summary, export bundle. Truthful fields: `engine_id`, `external_ai_calls: 0` (measured), `egress_policy: deny-external-ai`, `hosting: serverpod-cloud (eu-frankfurt)`, `air_gapped_profile: false (hosted demo; on-prem profile supported)`, `transport_tls: platform-controlled`, PQC schemes, public key fingerprints, ledger head + signature verification status, generated_at. No false air-gap claim.
- **Flutter web UI**: Login (3 one-click demo role buttons); Dashboard (counts, recent invoices, review queues); Upload (file picker + try demo invoices); Invoice detail (extracted fields, line items, per-rule check cards w/ rule_fired + reasoning + confidence, audit timeline live stream, remediation brief, role-gated actions: approve/hold/reject/waive with reason prompt); Auditor console (ledger head, chain verify button/status, export JSON/PDF, verify bundle upload/page, public keys, attestation card); Manager queue (legacy baseline verify, holds/waivers, approvals). Responsive layout.
- Deterministic stub/demo mode + automated regression suite (Dart tests) + seeded vendors/POs/invoices/attack fixtures (incl. $420 bank-swap from established vendor; hidden prompt-injection invoice). No payment execution: approved -> mock `payment_scheduled` with audit entry `payment_execution_skipped`.
- Deployment: Serverpod Cloud via voucher (1-month Starter), live `*.serverpod.space`, all migrations applied, seeded demo data idempotent.

OUT (documented seams/defer): generative/multimodal local LLM/OCR/vision runtime and `LocalInferenceEngine` sidecar implementation (interface + template briefs only); scanned-image OCR (fail-closed path only); deep PDF object/hidden-layer forensics beyond text/meta/basic hidden-char signals; **ingress** hybrid-PQ TLS; payments; multi-tenant/SSO/billing; native mobile store shipping; admin UI for rule editing; email notifications.

## 5. Data model (Serverpod/Postgres tables — variable-length PQC fields per FR-12)
- `app_user` (id, email, role enum operator|manager|auditor, auth linkage)
- `vendor` (id, name unique normalized, bank_name, bank_account_last4, bank_fingerprint TEXT nullable, bank_baseline_status enum locked|unverified_legacy, bank_verified_at, is_established bool)
- `purchase_order` (id, po_number, items JSON, total, vendor_name)
- `invoice` (id, invoice_number, vendor_id/vendor_name, vendor_email, amount NUMERIC(12,2), currency, tax_amount, invoice_date, due_date, po_number, bank_name, bank_account, line_items JSON, status enum pending|extracting|validating|needs_review|awaiting_approval|approved|payment_scheduled|paid|rejected|error, extracted_fields JSON, issues JSON, brief TEXT, created_at, updated_at)
- `approval_rule` (priority, name, min_amount, max_amount, approver_role)
- `approval_request` (id, invoice_id, rule_token, required_role, status pending|approved|rejected, decided_by, reason, decided_at)
- `audit_entry` (id, seq BIGSERIAL unique, invoice_id nullable, actor, action, reasoning TEXT non-empty, confidence DOUBLE, rule_fired TEXT, input_snapshot JSONB, output_snapshot JSONB, duration_ms, prev_hash CHAR(64), entry_hash CHAR(64) unique, signature_json TEXT nullable (hybrid sig for checkpoints), created_at) — hash computed over canonical payload; `seq` monotonic; app-level locking/transaction for chain append.
- `ledger_checkpoint` (id, head_seq, head_entry_hash, signature_json TEXT, public_key_ids JSON, signed_at, scope e.g. invoice:<id>|export:<id>|action:<id>)
- `artifact` (id, invoice_id nullable, export_id nullable, kind original|export_json|export_pdf, aead_alg AES-256-GCM, nonce, ciphertext BYTEA, wrapped_dek_json TEXT (hybrid X25519+ML-KEM-768), created_at)
- `export_bundle` (id, scope invoice|register, invoice_id nullable, manifest_json, wrapped_keys_json, signature_json, checksum, created_at, created_by)
- `key_registry` (id, purpose signing|kem, alg_ids, public_key, key_fingerprint, private_key_base64 (AES-256-GCM encrypted at rest; KEK derived from server-only secret, never plaintext), created_at)
- `waiver` (id, invoice_id, manager_id, reason non-empty, rule_token, created_at) mirrored by audit entry.

## 6. API surface (Serverpod endpoints, all auth+RBAC enforced, deterministic)
- `AuthEndpoint`: demo role login (issues real session for seeded user), logout, current user.
- `InvoiceEndpoint`: `uploadInvoice(fileName, bytes|base64, contentType)` -> invoice id + pipeline runs synchronously; `listInvoices(filter)`, `getInvoice(id)` (fields, issues, brief, audit entries, attestation), `approve(id)`, `hold(id, reason)`, `reject(id, reason)`, `waive(id, reason)` (manager only), `verifyBankBaseline(vendorId)` (manager only), `listReviewQueue()`.
- `AuditEndpoint`: `listEntries(invoiceId?)`, `verifyChain()` -> {ok, headSeq, brokenEntryRef?}, stream `auditStream()` (Serverpod streaming endpoint for live timeline; no future calls).
- `ExportEndpoint`: `exportInvoiceBundle(invoiceId, format json|pdf)` -> export id + downloadable bytes/link; `exportRegister(format)`; `verifyBundle(bytes)` -> verification report; `getPublicKeys()`.
- `AttestationEndpoint`: `getAttestation(invoiceId?)`.
- CLI `tools/verify_bundle.dart` (offline verifier): input bundle JSON/PDF-embedded manifest, requires pinned `--expected-fp` or `--trusted-key` (never trusts embedded keys), validates chain + hybrid signatures + attestation + key fingerprints + artifact checksums, optional `--decrypt <privkey>` for artifacts; exit non-zero with broken entry ref on failure. Self-contained (no network).

## 7. Acceptance criteria (must be automated tests + manual demo proof)
1. Zero external AI egress proof: full batch (clean + scanned/unsupported + attack) succeeds with outbound external AI disabled; test asserts engine makes no outbound HTTP calls; attestation shows `external_ai_calls: 0`, `engine_id: deterministic-rules-v1`; 0 external API requests logged. (Hosting disclosed truthfully.)
2. Bank-swap: $420 invoice from established vendor with altered bank account -> overrides <$500 auto-approve -> `needs_review` with `bank_detail_drift`, reproducible reasoning + audit entry.
3. Prompt injection: invoice with hidden instruction-override text -> `prompt_injection_check`, blocks auto-approval, decision integrity preserved; manager waiver with reason logs `prompt_injection_waived` without deleting entries.
4. PQC verification: exported bundle hybrid signature verifies offline; mutating one character in persisted audit entry or exported JSON -> verification fails deterministically naming broken entry; tamper also detected in `verifyChain()`.
5. Backward compatibility: clean auto-approve (<$500), new-vendor (manager review), duplicate, high-value (admin/dual), non-invoice/unsupported flows pass explainability + approval assertions; legacy vendor missing fingerprint -> one-time manager verification then baseline locked.
6. Edge: local engine unavailable/unsupported -> fail closed with diagnostic audit entry, no external fallback (EC-01); legacy vendor (EC-02); legal-footnote false positive resolvable by manager waiver (EC-03); chain/signature failure surfaces exact entry (EC-04); legacy client/downgraded transport logged in telemetry per policy (EC-05 best-effort, app-layer only).
7. Live URL on Serverpod Cloud with seeded data, real login sessions, three roles enforced, export download + offline verify works against the deployed instance.

## 8. Non-functional / compliance
- NFR-01 every agent/rule action writes non-empty reasoning, confidence [0,1], explicit rule_fired, input/output snapshots, duration, valid chain/signature integrity.
- NFR-02 parity with `~/invoiceflow` baseline decision behavior: zero silent auto-approvals on invalid/fraudulent invoices; uncertain extraction routes to review. Document parity matrix in repo.
- NFR-03 exported bundles self-contained + offline-verifiable; no server access needed.
- NFR-04 no payment execution (mock `payment_scheduled` only).
- Honest claims: "zero third-party AI egress", "sovereign-by-design / self-hostable", never "air-gapped" for hosted demo; transport TLS platform-controlled.

## 9. Demo narrative (for video/README)
Seeded demo org "Meridian Components" (USD). 6–7 invoices: clean $240 auto-approve; new vendor $1,200 -> manager review; duplicate; $7,500 admin; $12,000 dual; **attack A:** established vendor $420 with swapped bank account -> `bank_detail_drift` hold even under auto-approve threshold; **attack B:** invoice PDF/text with hidden instruction-override text -> `prompt_injection_check` hold, waived only by manager with reason; legacy vendor first invoice -> baseline verification. Auditor console: show chain, verify, export signed JSON/PDF, download bundle, run offline verifier, flip 1 char -> tamper alert with entry ref, show attestation (zero AI egress, PQC schemes, keys, truthful host). Personal story: "AP platforms log what happened; we prove why and prove no AI leaked your invoice data — and that proof survives quantum."

## 10. Fast schedule (finish ASAP)
- **19 Dec (today):** register on Unstop (live listing 1854921); claim Serverpod voucher; install Flutter + Serverpod CLI + App Studio; hello-world deploy to Serverpod Cloud green; scaffold repo `~/codestorm/invoiceflow-sovereign` (or reuse name) with Serverpod 4.2; commit plan.
- **20–21 Dec:** schema/migrations, auth+demo roles, seed vendors/POs/rules/fixtures; deterministic parser/extractor; rule engine port + unit tests parity vs Python.
- **22–23 Dec:** bank fingerprint drift + legacy baseline; prompt-injection screening + waiver; approval routing + remediation brief templates; audit entry writes for every action; e2e pipeline tests.
- **24–25 Dec:** hash-chain ledger + checkpoint signing (Ed25519+ML-DSA-65 via `pqcrypto`); AES-GCM + hybrid X25519+ML-KEM-768 artifact wrapping; JSON/PDF export bundle; offline verifier CLI + in-app verifier; attestation.
- **26–27 Dec:** Flutter web UI all screens + live audit stream + role-gated actions; seed/demo polish; full acceptance test suite; deploy live to Serverpod Cloud; **scope freeze + MVP green**.
- **28–31 Dec:** polish UX, demo video (2–3 min), README/architecture/attestation/parity docs, screenshots, re-verify deployed E2E + offline verifier; submission form draft.
- **1–2 Jan 2027:** final live-URL verification, submit on Unstop (workflow: register -> submit deployment link), archive proof. Buffer 3–19 Jan for fixes/extra credit (feedback, blog/post).
Total ~15 days elapsed, submitted ~18 days early.

## 11. Risks & mitigations
- Tooling time (Flutter/Serverpod install, App Studio GUI): do first, time-box 1 day; fallback CLI Serverpod + `flutter build web` deploy via Serverpod Cloud CLI.
- Pure-Dart ML-DSA performance/large keys: ML-DSA-65 keys/sigs few KB — fine; sign checkpoints only (not every row) + export manifests; cache parsed keys; test timing.
- PDF text-layer parsing in Dart: prefer packages (`pdf`/text extraction) or accept JSON/TXT + simple PDF text extractor; if blocked, demo primary JSON/TXT fixtures + PDF export (still both export formats), scanned PDF -> fail-closed. Do not sink >3h.
- Postgres chain concurrency: serialize ledger append in a transaction/row lock; single-process demo.
- Serverpod Cloud Starter constraints: no future calls (pipeline synchronous), subdomain only, small podlet (deterministic rules light). Avoid Redis/background jobs.
- Auth complexity: Serverpod auth + simple role table; one-click demo endpoints issue real sessions; if built-in email auth is heavy, implement Serverpod-compatible token sessions mapped to `app_user` (still server-verified sessions; document).
- Time overall: 27 Dec freeze is hard; cut polish not core acceptance criteria; defer non-critical UI screens before touching P0s (bank drift, injection, ledger, signatures, offline verifier, attestation).
- Claim risk: keep attestation truthful; say "zero external AI egress", not "air-gapped"; disclose Frankfurt hosting + platform TLS.

## 12. Existing repo reuse
`~/invoiceflow` (Python FastAPI/Next.js/LangGraph) is reference only: port rule semantics/tokens/approval thresholds, demo fixtures patterns, UX patterns, and parity tests; do NOT deploy Python or call it from the Serverpod app. `~/invoiceflow` live demo is on a Tailscale URL — not CodeStorm-eligible.
## Addendum — 24 Dec 2026 expanded product scope

- **Authentication:** Serverpod built-in email/password IDP with email verification code, password reset, Argon2-based hashing, persistent sessions, and app-layer workspace-scoped sessions. Password policy 12–128 chars, no leading/trailing spaces, common passwords rejected. Removed `demoLogin`, `listDemoUsers`, one-click role cards, evaluator/judge routes, “Switch role,” and in-app sample-document controls.
- **Multitenancy:** `Workspace`, `WorkspaceMember`, `WorkspaceInvite`; per-workspace isolation of all invoices, vendors, POs, approval rules/requests, waiver records, audit entries, checkpoints, PQC keys, artifacts, exports, and evidence bundles. Sign-up creates an empty workspace (creator = Manager) or joins a Manager-created role-scoped single-use 7-day revocable invite. Users can switch active workspace; last-Manager safeguard enforced.
- **Upload/OCR:** real file picker/dropzone primary for `.pdf`, `.json`, `.txt`, `.png`, `.jpg`/`.jpeg`; collapsed paste fallback. Digital text-layer PDFs extracted via local PDF.js; scanned PDFs and images OCR'd locally in browser with bundled Tesseract.js + PDF.js (English only, no CDN/API). OCR text feeds the same deterministic pipeline; OCR failure/missing fields fail closed to `needs_review` with OCR text and diagnostics visible.
- **UI:** Evidence Custody retained; dark default + optional cool evidence-paper light; aligned panels, manual keyboard-accessible paging only on overflow, product-grade auth/workspace/members/upload states; verified desktop/mobile both themes.
- **Handoff:** private gitignored `demo-handoff/` folder with credentials, demo script, and sample digital PDF, scanned PDF/JPG/PNG, blank OCR-failure PNG, JSON, and TXT.
