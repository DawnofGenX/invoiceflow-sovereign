# InvoiceFlow Sovereign — CodeStorm (IGDTUW) submission

**Live demo:** https://invoiceflow-sovereign.serverpod.space/ · **Serverpod Cloud API:** https://invoiceflow-sovereign.api.serverpod.space/ · **Repo:** https://github.com/DawnofGenX/invoiceflow-sovereign

**Zero-external-AI-egress accounts-payable triage: deterministic controls, a local distilled CPU semantic screen, browser-local OCR, isolated workspaces, a hash-chained audit ledger, and post-quantum-signature evidence that verifies offline.**

CodeStorm: IGDTUW online solo hackathon on Unstop — submission deadline **20 Jan 2027, 23:59 IST**. This project is built Serverpod-native for the mandatory live deployment on **Serverpod Cloud**.

## Live deployment

- **Web app:** https://invoiceflow-sovereign.serverpod.space/
- **API:** https://invoiceflow-sovereign.api.serverpod.space/
- **Serverpod Cloud project:** `invoiceflow-sovereign` (Starter plan, Frankfurt EU)
- **Verified live 24 Dec 2026 (final build `cf89364`):** real email/password auth via Serverpod's email IDP (OTP endpoints removed); Meridian Components seeded workspace; browser-local OCR uploads from scanned PDF **and JPG** (`sample_scanned_invoice.pdf`/`.jpg` → `INV-DEMO-336`, `$333.00`, `PO-9106`) plus structured JSON upload (`INV-DEMO-334`); empty-OCR PNG fail-closed to `needs_review` with visible OCR diagnostics; Manager Members & Settings with single-use 7-day invite creation/revocation; session persistence across reload; Auditor chain verification PASS, evidence export, offline verifier PASS and 1-character tamper FAIL; dark/light desktop and mobile layouts (15 curated captures in `.impeccable/review/live2/`).

## Honest positioning

- **What is true:** no third-party AI processor or external AI API is called anywhere in the application. Classification/extraction/validation/approval/bank-drift detection run through pure-Dart deterministic rules (`engine_id: deterministic-rules-v1`). A **local distilled CPU model** (`invoiceflow-semantic-guard-distil-v1`) adds an assistive semantic prompt-injection screen; it runs in pure Dart with int8 weights and no network calls. PDF/image text extraction and OCR run **locally in the browser** with vendored PDF.js + Tesseract.js and the English traineddata model; runtime assets are served from the app's own bundle, with no CDN or external OCR API. Hosted service runs on Serverpod Cloud (Frankfurt, EU) as one project with **isolated workspaces**: each workspace has its own invoices, vendors, POs, rules, approvals, audit ledger, checkpoints, PQC key registry, artifacts, exports, and memberships.
- **What is NOT claimed:** the hosted service is **not air-gapped**, and transport TLS is platform-controlled (Serverpod Cloud terminates TLS). A true air-gap uses the self-hosted on-prem profile. The attestation displays this truthfully.
- **Evidence cryptography:** evidence bundles verify offline; ledger + checkpoints are hash-chained and signed with **Ed25519 + ML-DSA-65**. Archived artifacts/exports use **AES-256-GCM** with DEKs wrapped under **X25519 + ML-KEM-768**. Password hashing is handled by Serverpod's email IDP (Argon2-based defaults), not by the PQC evidence layer.
- **Key storage:** workspace signing/KEM private keys are stored **encrypted at rest** (AES-256-GCM) with a KEK derived from the server-only `serviceSecret` via HKDF-SHA256; legacy plaintext rows migrate transparently. This is a Starter-plan simplification, not a cloud KMS/HSM, and is disclosed in the attestation (`private_key_storage`).

## Architecture

- **Frontend:** Flutter web (Material 3, responsive Evidence Custody console) — `invoiceflow_sovereign_flutter/`
- **Backend:** Serverpod 4.2 (Dart) + Postgres — `invoiceflow_sovereign_server/`
- **Generated client:** `invoiceflow_sovereign_client/`
- **Auth:** Serverpod built-in email IDP (`serverpod_auth_idp_server` / `EmailIdpEndpoint`) with email verification, password reset, Argon2-based password hashing, persistent sessions via `serverpod_auth_idp_flutter`, and an app-layer workspace-scoped session token. Password policy: 12–128 characters, no leading/trailing whitespace, common passwords rejected.
- **Workspaces & RBAC:** `Workspace`, `WorkspaceMember`, `WorkspaceInvite`; roles Operator, Finance Manager, Auditor; Manager-only members/settings/invites; last-Manager safeguard. Sign-up creates a new empty workspace (creator = Manager) or redeems a Manager-issued invite. Invite codes are role-scoped, single-use, expire in 7 days, are stored only as SHA-256 hashes, and are revocable. Users can belong to multiple workspaces and switch the active workspace.
- **Engine:** pure Dart deterministic rules — `invoiceflow_sovereign_server/lib/src/engine/`
- **Local AI (offline training + pure-Dart runtime):** distilled SemanticGuard student (`ai/distill/`, `invoiceflow_sovereign_server/lib/src/ai/`) — int8 CPU inference, no FFI, no external calls; teacher Qwen2.5-1.5B used offline only. See [`ai/distill/README.md`](ai/distill/README.md).
- **Browser OCR:** vendored under `invoiceflow_sovereign_flutter/assets/ocr/` (tesseract.js 5.1.1 + SIMD LSTM core, `@tesseract.js-data/eng` 1.0.0, pdfjs-dist 3.11.174) and loaded only on demand by `lib/web_ocr.dart`. PDF text layers are extracted directly; scanned PDFs and PNG/JPG images are OCR'd page-by-page on CPU in a Web Worker, English only.
- **Crypto/evidence:** pure Dart PQC (`pqcrypto 0.5.0` ML-DSA-65/ML-KEM-768, `cipherlib 0.11.0` Ed25519/X25519/AES-GCM, `hashlib 4.2.4` HKDF) — `invoiceflow_sovereign_server/lib/src/security/`
- **Offline verifier CLI:** `invoiceflow_sovereign_server/tools/verify_bundle.dart`

### Pipeline

`local extraction (PDF.js text layer / browser Tesseract OCR / JSON / TXT) → parse (deterministic) → deterministic prompt-injection/hidden-content screen → local distilled semantic screen (CPU, no network) → PO match → line-item compare → identity → duplicate → tax/amount arithmetic → vendor anomalies (new_vendor / amount_3x_average) → bank-detail drift / legacy baseline → approval routing (auto / manager / admin / dual; new vendor forces manager verification) → workspace audit ledger append → signed workspace checkpoint`

The local semantic screen evaluates deduplicated raw/structured text segments (≥4 tokens) and adds a `semantic_injection_check` hold at high confidence (`≥0.70`); it never auto-approves and deterministic rules remain authoritative. See `ai/distill/README.md` for the synthetic evaluation and limitations.

Upload behavior:
- **JSON / TXT:** parsed deterministically server-side.
- **PDF:** extracted in the browser with PDF.js. Digital text-layer PDFs use the extracted text directly; scanned pages are rendered and OCR'd with bundled Tesseract.js.
- **PNG / JPG / JPEG:** OCR'd locally in the browser with bundled Tesseract.js (English).
- **OCR failure / missing fields:** the document is still recorded in the workspace and fails closed to `needs_review` with the OCR text (or “0 characters”) and diagnostics visible in the invoice detail source-evidence card, plus deterministic issues such as `local_engine_unavailable`. No external OCR/AI fallback exists.
- **Paste text:** collapsed secondary fallback for JSON/plain-text content.

### PQC evidence
- Per-workspace SHA-256 hash chain over canonical JSON payloads (`seq`, actor, action, reasoning, confidence, rule_fired, snapshots, duration, createdAt). Sequence numbers and hashes are unique per workspace, not globally.
- Hybrid signatures: **Ed25519 + ML-DSA-65**, both must verify.
- Hybrid KEM: ephemeral **X25519 + ML-KEM-768** combined via HKDF-SHA256 to wrap a random 32-byte DEK; artifacts encrypted **AES-256-GCM**.
- Evidence bundle contains full workspace chain snapshot, truthful attestation, invoice record, signed checkpoint, KEM-wrapped encrypted artifact and hybrid signature. `tools/verify_bundle.dart` verifies fully offline; any 1-character payload mutation fails deterministically naming the broken entry.
- **Trusted-key pinning (required):** verification refuses to trust a key embedded inside the untrusted bundle. Pass `--expected-fp <signing-key-fingerprint-hex>` or `--trusted-key <pubkey.json>` (shown in the Auditor Console / attestation). The API verifier uses the workspace's trusted fingerprint. Forged bundles with attacker-replaced keys fail with `keys:false` / `signature:false`.
  ```bash
  dart run tools/verify_bundle.dart bundle.json --expected-fp <fingerprint>
  # optional artifact decrypt: --decrypt <kem-private-key.json>
  ```
- **Security hardening:** strict one-time bank-baseline lock, exact normalized PO matching, prompt-injection screening across structured fields with hidden-character normalization, fail-closed missing bank details on locked vendors, tiered waiver re-routing, hold-state guards, negative-tax/quantity/non-finite guards, near-duplicate detection, private keys encrypted at rest, workspace-scoped queries on every endpoint, and typed `ApiException(code, message)` errors.

## Seeded demo state and accounts

The server idempotently seeds the **Meridian Components** workspace with its own PQC keys, ledger, default approval rules, vendors, POs, and 2 historical paid invoices + 12 demo fixtures (14 fresh invoices; earlier live revisions retain older fixtures). **New workspaces start empty** with default approval rules only — users add their own vendors/POs/invoices.

Seeded accounts use real Serverpod email-IDP accounts with email/password sign-in. **Credentials are not published in this README and are not shown in the app UI**; the project owner keeps them in a separate private handoff package. Seeded accounts are not granted access to any other workspace.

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
| Tax-inclusive \$300 | auto-approved |
| Scanned image / unreadable OCR | `needs_review` — `local_engine_unavailable` + OCR diagnostics |
| Non-invoice receipt | `rejected` — `not_an_invoice` |

Demo/sample document controls and role-picker buttons were removed from the product UI. Uploads use a real file picker/dropzone or the collapsed paste fallback.

## Product interface

- **Evidence Custody** direction: vault-black dark default with optional cool evidence-paper light theme (`DESIGN.md`). High density, aligned panels, reserved semantic colors, flat steel surfaces, square 2px geometry, condensed display headings, mono evidence labels, and functional motion only.
- Auth flows: sign in, create account (details → email code → password + confirm → create workspace or join with invite), forgot password (email → code → new password). Live-region errors, accessible field labels, autocomplete hints, one-time-code hints, visible focus states, Enter-to-submit, and minimum button targets.
- Workspace switcher + join invite dialog; Manager-only Members & Settings with rename, member role changes, remove/leave confirmations, single-use invite creation (shown once) and revocation; last-Manager errors surfaced.
- Intake register with manual keyboard-accessible paging only when the register overflows (`Previous`/`Next`, no auto-rotation), semantic-seal card, custody feed, mobile card rows (no horizontal table squeeze), and mobile drawer navigation.
- Invoice detail shows exact rule tokens/hashes/snapshots in evidence areas, human-readable primary labels, bank-drift diff, remediation brief, source text/OCR diagnostics card, and audit timeline.
- Auditor console supports chain + checkpoint verification, invoice/register export, clipboards for fingerprints, real `.json` download, and offline bundle verifier with 1-character tamper test.

## Run locally (WSL2)

Postgres 16 is used locally on `127.0.0.1:18093` (config in `invoiceflow_sovereign_server/config/development.yaml`, ports 18090 API / 18091 insights / 18092 web). See `DEPLOY.md` for Serverpod Cloud. In development, Serverpod logs email verification/reset codes to the server console; in production Serverpod Cloud sends them by email.

```bash
export PATH="/home/pi/flutter/bin:/home/pi/flutter/bin/cache/dart-sdk/bin:/home/pi/.pub-cache/bin:/home/pi/.local/state/Dart/install/bin:$PATH"
cd invoiceflow_sovereign/invoiceflow_sovereign_server
serverpod generate
dart test test/unit
```

Build the Flutter web app with bundled assets and local CanvasKit (no CDN):

```bash
cd invoiceflow_sovereign/invoiceflow_sovereign_flutter
flutter build web --base-href / --no-web-resources-cdn --no-wasm-dry-run
```

The browser OCR bundle is ~9.3 MB (required only on first OCR use, cached by the browser/IndexedDB); the main JS bundle remains normal size. OCR requires a browser with WebAssembly SIMD support (Chrome/Edge 91+, Firefox 89+, Safari 16.4+).

## Verification evidence

- **Unit tests:** `dart test test/unit` in `invoiceflow_sovereign_server/` — **39/39** passing (engine acceptance, local-model Dart/Python parity, semantic paraphrase hold, fixture false-positive checks, forged-key rejection, structured-field injection, hidden CSS/soft-hyphen, missing bank details, PO collision, invalid arithmetic, near-duplicates, PQC/tamper/chain/CLI tests, password policy, OCR fail-closed, and OCR-text-from-image parsing). `flutter test test/ocr_text_utils_test.dart` — **7/7** passing (PDF/image magic detection, MIME, meaningful text threshold, page joining).
- **Static analysis:** `dart analyze lib` (server + client) and `flutter analyze` — clean (only pre-existing informational lints in untouched engine files).
- **Web build:** `flutter build web --base-href / --no-web-resources-cdn --no-wasm-dry-run` succeeds with `assets/assets/ocr/**` included.
- **Browser OCR smoke (standalone):** text PDF, scanned PDF, mixed PDF, PNG, JPG, short-text PDF; assets fetched only from app origin; zero external requests; caller buffers intact.
- **Live browser verification:** `.impeccable/review/live2/` — 15 curated final captures: desktop login dark/light, dashboard dark/light, Members & Settings, Auditor console with chain/attestation/export, JPG-OCR detail, JSON detail, OCR-fail-closed diagnostics; mobile login light/dark/error, dashboard dark/light, mobile Auditor console. Historical captures remain in `docs/screenshots/`.
- `docs/proof/` — earlier unit/offline-verifier/PDF proof artifacts (historical).
- `invoiceflow_sovereign_client/tool/smoke.dart` — authenticated RPC smoke check (set `INVOICE_TOKEN`; health works without a token).
- `invoiceflow_sovereign_client/tool/make_bundle.dart` — fresh export + 1-character tamper check (requires `INVOICE_TOKEN`).

## Known deferred scope (documented seams)

- OCR is **English only**, local browser CPU, PDF/PNG/JPG/JPEG; tests use Tesseract.js/pdfs; complex layouts/forms/non-English documents may extract incompletely and fail closed to `needs_review` rather than guess. OCR has no cancel/progress stream; PDF pages larger than 2400 px are downscaled.
- Generative/multimodal local triage is not implemented; the shipped distilled model is a narrow semantic prompt-injection classifier. Template remediation briefs are deterministic.
- Auth is email/password via Serverpod's email IDP (no SSO/OIDC/SAML/MFA/TOTP or enterprise SCIM). Email delivery/verification codes are provided by Serverpod Cloud in production; development logs codes to the console.
- Ingress hybrid-PQ TLS is platform-controlled on Serverpod Cloud (only app-layer hybrid KEM for stored/exported artifacts is in our control).
- Payment execution is out of scope (mock `payment_scheduled` only). Dual-tier approval is routed and approvable by a Finance Manager in this MVP (single-signature simplification; dual two-signature flow deferred).
- Deep PDF hidden-object forensics beyond text/metadata hidden-character + HTML-comment signals deferred.
- Private-key KEK is derived from the platform-managed server secret rather than an external KMS/HSM (Starter-plan simplification; encrypted at rest, never plaintext in DB).

## References

- `ai/distill/README.md` — local model card, distillation pipeline, synthetic evaluation, limitations, reproduction.
- `docs/SPEC.md` — original build spec (historical decisions; expanded 24 Dec 2026 with auth, workspaces, and browser OCR).
- `docs/RESEARCH.md` — CodeStorm research and earlier design inputs.
- `DEPLOY.md` — Serverpod Cloud deployment and post-deploy verification.
- `docs/REVIEW_FIXES.md` — earlier adversarial review remediation record (historical).
