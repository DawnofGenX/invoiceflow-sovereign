# InvoiceFlow Sovereign — Agent Guide

This project is **InvoiceFlow Sovereign**, a Serverpod 4.2 / Flutter web product for deterministic accounts-payable triage with zero application-level external AI egress: real email/password auth, isolated workspaces, local browser OCR, a local distilled CPU semantic screen, a per-workspace hash-chained audit ledger, and offline-verifiable post-quantum evidence bundles.

- **App repo:** `DawnofGenX/invoiceflow-sovereign` (branch `master`; this checkout)
- **Live:** https://invoiceflow-sovereign.serverpod.space/ · API https://invoiceflow-sovereign.api.serverpod.space/ (Serverpod Cloud, Starter, Frankfurt EU)
- **Workspace docs repo:** `/home/pi/codestorm` (branch `main`; contains `PRODUCT.md`, `DESIGN.md`, `SPEC.md`, and private gitignored `demo-handoff/`)
- Read `README.md`, `DEPLOY.md`, and `docs/SPEC.md` before larger changes; read `/home/pi/codestorm/PRODUCT.md` and `/home/pi/codestorm/DESIGN.md` before product or UI changes.

## Repo map

| Path | Purpose |
|---|---|
| `invoiceflow_sovereign_server/` | Serverpod server: endpoints, services, deterministic engine, local AI runtime, crypto/evidence, migrations, tests |
| `invoiceflow_sovereign_server/lib/server.dart` | Server bootstrap: auth services, routes, cloud storage, startup seed, `pod.start()` |
| `invoiceflow_sovereign_server/lib/src/models/*.spy.yaml` | Model source of truth; server/client generated code comes from these |
| `invoiceflow_sovereign_server/lib/src/endpoints/` | RPC endpoints (`AppAuthEndpoint`, `InvoiceEndpoint`, `AuditEndpoint`, `ExportEndpoint`, `AttestationEndpoint`) |
| `invoiceflow_sovereign_server/lib/src/services/` | Workspace-membership, auth sessions, invoice lifecycle, ledger, provisioning/seed, serialization |
| `invoiceflow_sovereign_server/lib/src/engine/` | Pure Dart parser, pipeline, validation rules, bank drift, approval routing, PDF text extraction |
| `invoiceflow_sovereign_server/lib/src/security/` | Canonical JSON, hash chain, hybrid signatures (Ed25519 + ML-DSA-65), KEM (X25519 + ML-KEM-768), AES-256-GCM, attestation, bundle verification |
| `invoiceflow_sovereign_server/lib/src/ai/` | Distilled SemanticGuard runtime (`semantic_guard.dart`, generated int8 weights) |
| `invoiceflow_sovereign_server/tools/verify_bundle.dart` | Standalone offline evidence-bundle verifier |
| `invoiceflow_sovereign_client/` | Generated Serverpod client protocol + manual tools (`tool/smoke.dart`, `tool/make_bundle.dart`) |
| `invoiceflow_sovereign_flutter/` | Flutter web app |
| `invoiceflow_sovereign_flutter/lib/app.dart` | Evidence Custody UI (theme palette, auth, workspace shell, dashboard, ingest, queue, detail, auditor console, members/settings) |
| `invoiceflow_sovereign_flutter/lib/state.dart` | `AppState` (`ChangeNotifier`): session, workspace data, actions, uploads, invite/member operations, theme mode |
| `invoiceflow_sovereign_flutter/lib/web_ocr.dart`, `lib/src/ocr/` | Local browser OCR entry and PDF.js/Tesseract.js interop |
| `invoiceflow_sovereign_flutter/assets/ocr/` | Vendored PDF.js 3.11.174 + Tesseract.js 5.1.1 + `@tesseract.js-data/eng` traineddata; no runtime CDN |
| `ai/distill/` | Offline teacher/student training pipeline for SemanticGuard (teacher Qwen2.5-1.5B used offline only) |
| `invoiceflow_sovereign_server/migrations/` | Serverpod migrations; latest relevant migration `20261224191240107` (workspaces, `workspaceId`, auth links) |
| `demo-handoff/` (at `/home/pi/codestorm/demo-handoff/`) | **Private, gitignored** credentials, demo script, sample PDF/JPG/PNG/JSON/TXT files |

## Product truth and invariants

- **Zero external AI egress is application-scope:** no third-party AI processor/API is called. Deterministic rules remain authoritative; the local distilled CPU model only adds a `semantic_injection_check` review hold. `external_ai_calls: 0` is an application measurement, not proof about host-level network activity.
- **Never claim the hosted service is air-gapped.** Serverpod Cloud (Frankfurt EU) hosts it; transport TLS is platform-controlled. A true air-gap is self-hosted only. Attestation text must preserve this honesty.
- **Payments are simulated:** `payment_scheduled` is a mock status; never represent it as real money movement.
- **Credentials are private:** seeded demo logins live only in `/home/pi/codestorm/demo-handoff/CREDENTIALS.md` (gitignored). Never show credentials in the app UI, README, docs, or public files. Do not add one-click role cards, demo login, judge/evaluator routes, “Switch role,” or in-app sample-document controls.
- **PQC boundary:** Ed25519 + ML-DSA-65 signatures and X25519 + ML-KEM-768 key wrapping + AES-256-GCM apply to evidence/artifacts, not passwords. Passwords use Serverpod's email IDP (Argon2-based defaults) with a product policy of 12–128 chars, no leading/trailing spaces, and common-password rejection.
- **Design direction:** Evidence Custody — dark default, optional cool evidence-paper light mode (never warm cream); high density, flat steel panels, square 2px geometry, mono evidence labels, restrained functional motion. See `/home/pi/codestorm/DESIGN.md`. Do not introduce rounded neon/glass styling or auto-rotating carousels.

## Current mode — CodeStorm hackathon stress sprint (from 24 Dec 2026)

This is a **hackathon project in submission-hardening mode**, not a validated commercial product. No design partner or AP team has been secured; do not claim product-market fit, real-user validation, adoption, or that AP teams will route real invoices to it. The live Serverpod Cloud deployment, honest demo, and submission package are the assets to protect. Hard deadline: **20 Jan 2027, 23:59 IST** — submit early.

### Freeze during this sprint
- Do **not** implement the seven architecture deepening candidates now. Their dossiers live under `/tmp/architecture-explorations/` (ephemeral, exploratory only); see `Known architectural risks` below.
- Do **not** add Gmail/Outlook OAuth, full-mailbox sync, or inbound-email infrastructure. Only revisit email after submission and only with a design partner who commits 20 real invoice emails/images or 30 days of mailbox forwarding.
- Do **not** start schema migrations, large wire-type changes, `AppState` splits, or theme migrations unless a demo-critical regression forces it. Do not destabilize the live URL with a big-bang refactor.
- Do **not** chase open-ended OCR accuracy, add external OCR/AI/CDN dependencies, weaken fail-closed checks, or auto-approve unreadable documents to make tests pass.
- Fix only **demo-critical blockers** or small, tested correctness/evidence-safety defects. Record larger issues in the risk list/deferred scope instead of turning the sprint into an open-ended refactor.

### Bounded 72-hour stress sprint (written pass/fail stop condition required)
Before testing, write down the concrete thresholds and stop time: fixture count, extracted fields, latency bound, review-rate expectation, and the date/time testing stops and submission proceeds. Suggested bound: ~20–30 OCR fixtures, p95 ≤20 s/page, zero unhandled crashes/hangs. If the matrix passes or the timebox expires, stop and submit; do not keep testing indefinitely.

1. **Freeze + define the demo-critical matrix.**
   - Auth/session: real login, wrong-password error, reload persistence, logout, signup/reset screens render.
   - Workspaces: seeded Meridian login, workspace switch, invite create/revoke (and expiry/revocation), last-manager guard, cross-workspace ID returns `NOT_FOUND` (no mutation).
   - Invoice flow: upload JSON/TXT, digital text-layer PDF, scanned PDF, JPG/PNG; OCR fail-closed; hold/approve/waive; audit entries and checkpoint.
   - Auditor: verify chain + checkpoint PASS, export invoice/register, offline verifier PASS, 1-character tamper FAIL with broken entry reference.
   - Resilience: cold start after idle, refresh during an action, double-submit, duplicate upload, unsupported file, blank/encrypted/corrupt PDF.
2. **OCR stress suite (bounded, committed or reproducible).**
   - Current implementation facts: English-only local browser OCR = vendored PDF.js 3.11.174 + Tesseract.js 5.1.1 (SIMD+LSTM WebAssembly, ~9.3 MB assets), PDF pages downscaled above 2400 px, fresh Tesseract worker per call, **no progress/cancel API**. Committed tests cover pure OCR helpers (`test/ocr_text_utils_test.dart`, 7 tests) and server parser/fail-closed tests; real browser OCR must be re-verified with a committed/reproducible harness and live browser smoke before submission.
   - Fixture families: clean digital PDF (1 page + multi-page); clean scanned English PDF; JPG/PNG scans; rotated 90°/180°; low-DPI/noisy/dark/cropped; mixed text + scanned pages; blank page; encrypted PDF; corrupt PDF/image; large/multi-page PDF; near-512 KiB request case; non-invoice receipt; non-English/unsupported language; missing-assets/offline failure.
   - Assertions: zero unhandled exceptions or infinite spinners; every document either parses or reaches a clear fail-closed result; blank/unreadable/unsupported/encrypted/corrupt docs route to `needs_review` (or explicit rejection), never auto-approve; OCR text and `ocr_diagnostics` are visible in the source-evidence card; clean docs are measured for exact invoice number, vendor, amount, PO, bank fields (record misses honestly); latency p95 recorded (suggested ≤20 s/page); worker terminates; zero external network/CDN requests; note lack of cancel/progress as a known limitation rather than hiding it.
3. **Fix only blockers, re-verify, submit.**
   - Known severe defects from exploration (do not lose them): `InvoiceService.approve` does not enforce `req.requiredRole`; `waive` re-routes with hard-coded default rules instead of workspace `ApprovalRule` rows; transitions are non-transactional with a process-global lock; workspace scoping is manual and `health` reads workspace 1's ledger; `workspaceId` defaults to 1 on 11 models. Fix only if small, tested, and demo-critical; otherwise document as known risk/deferred work.
   - Re-run: server `dart test test/unit` (39 tests), Flutter `flutter test test/ocr_text_utils_test.dart` (7 tests), `dart analyze`, `flutter analyze`, `flutter build web --base-href / --no-web-resources-cdn --no-wasm-dry-run`, live browser smoke, `scloud status live`.
   - Record final screenshots/demo video, keep credentials in private `demo-handoff/`, confirm Unstop submission fields, and submit early. Keep architecture dossiers parked; they are not hackathon blockers.

**Mode change trigger:** only a real design partner committing 20 real invoice emails/images or 30 days of forwarding (after submission), or an explicit user decision to resume product validation, reopens the deferred architecture/email work. Until then, stress-test reliability, protect honest claims, and ship the submission.

## Current architecture (what exists now)

- **Auth:** Serverpod built-in email IDP (`EmailIdpEndpoint` extends `EmailIdpBaseEndpoint`, not OTP). Flows: sign-in, sign-up with email verification code + password/confirm + workspace create/join, password reset. App-layer sessions: opaque 256-bit workspace-bound tokens stored hashed in `auth_session` (7-day expiry). Sign-in/sign-out only; no OTP/passwordless endpoints.
- **Workspaces & roles:** `Workspace`, `WorkspaceMember`, `WorkspaceInvite`; roles `operator`, `manager` (`financeManager`), `auditor`. Every workspace-owned record carries `workspaceId`; all queries/inserts must filter it. Sign-up creates an empty workspace (creator = Manager) or redeems a Manager-created, role-scoped, single-use, 7-day, revocable invite (hash stored, raw code returned once). Users can belong to multiple workspaces and switch active workspace. Manager-only Members & Settings; workspaces always retain at least one Manager.
- **Seeded workspace:** `SeedService.ensureSeeded` creates/updates the **Meridian Components** demo workspace plus 3 email-IDP users, rules, vendors, POs, 2 historical invoices, 12 demo fixtures. It is called at startup and currently also at the top of `bootstrap`, `completeSignup`, `uploadInvoice`, and `uploadOcrText`. New workspaces start empty (default rules only) and lazily get PQC keys via `LedgerService.ensureKeys/getKeys`.
- **Invoice ingestion:** Flutter file picker/dropzone for `.pdf`, `.json`, `.txt`, `.png`, `.jpg`/`.jpeg`; collapsed paste fallback. Browser uses `DocumentText` extraction (`web_ocr.dart`): HTML/PDF text layer via PDF.js, images/scanned PDF pages via Tesseract.js (English, local assets). JSON/TXT go through `InvoiceEndpoint.uploadInvoice` (base64); PDF/images go through browser OCR then `InvoiceEndpoint.uploadOcrText` with optional `ocrDiagnostics`. Server `uploadInvoice` can also decode base64 PDF/JSON/TXT and fails scanned images closed. OCR text is normalized and stored in `extracted_fields_json.ingest_diagnostics`; OCR failure/empty text fails closed to `needs_review` (`local_engine_unavailable`) with diagnostics visible in the invoice detail source-evidence card.
- **Pipeline:** parse (JSON/text/PDF text) → prompt-injection screen → local semantic screen → PO match → line-item compare → identity → duplicates → tax/arithmetic → vendor anomalies → bank-drift/baseline → approval routing → audit ledger append → signed checkpoint. `InvoiceParser.parse` is currently called twice on the normal path (`buildEngineInput` for vendor lookup, then `pipeline`).
- **Evidence:** per-workspace SHA-256 ledger chain (`seq`, canonical entry hash), checkpoints signed with Ed25519+ML-DSA-65, encrypted artifacts with X25519+ML-KEM-768/AES-256-GCM. Evidence bundle v1 is verified offline with pinned signing-key fingerprint. `AuditEndpoint` also exposes a live `Stream<AuditEntry>` over one channel filtered by workspace.
- **UI:** `SovereignApp` root in `app.dart` sets a mutable global `_palette` during build (dark/light); 56 widget classes read palette getters. Evidence Custody screens: auth, workspace switcher/join dialog, intake register (manual keyboard-accessible paging only when >12 rows), ingest, approval queue, invoice detail (source/OCR diagnostics, bank-drift diff, attestation, audit timeline), auditor console (verify/export/offline verifier/tamper), members & settings. Mobile uses drawer nav and stacked cards.

## Code conventions and guardrails

- **Never edit generated code:** `invoiceflow_sovereign_server/lib/src/generated/**`, `invoiceflow_sovereign_client/**`, and server test tooling are generated. Change `.spy.yaml` models or endpoints and regenerate.
- **Migrations:** `serverpod create-migration` (or MCP `create_migration` / `apply_migrations`). You may hand-edit only `migration.sql` for data transformations/non-destructive steps; never edit the other generated migration files; keep resulting schema identical to `definition.sql`.
- **Auth/RBAC:** enforce allowed roles server-side with `AuthService.require(session, token, allowedRoles: ...)`. Never trust role from client payloads. Workspace-scoped **not-found** (404) semantics are intentional for cross-workspace IDs; do not leak existence.
- **Workspace isolation:** every query/insert for `Vendor`, `PurchaseOrder`, `Invoice`, `ApprovalRule`, `ApprovalRequest`, `Waiver`, `AuditEntry`, `LedgerCheckpoint`, `Artifact`, `ExportBundle`, `KeyRegistry` must include `workspaceId`; workspace-scoped unique constraints are per-workspace. Cross-workspace access must never read or mutate data.
- **Errors:** throw typed `ApiException(code: ..., message: ...)` from server code; `AppState.cleanError` maps them and auth-IDP exceptions into user-readable messages. Do not return raw stack traces.
- **No demo/evaluator scaffolding in UI:** no seeded credentials, role cards, fixture buttons, “judge”/“evaluator” links, or “Switch role” controls. `uploadInvoice`/`uploadOcrText` and `SeedService` are server-side only.
- **OCR/fail-closed:** browser OCR assets must stay local under `assets/ocr/` (no CDN/API). Keep `pubspec.yaml` asset entries in sync. `extractDocumentText` handles PDF/PNG/JPG/JPEG only; unsupported types are rejected. OCR errors/diagnostics must not disappear; missing fields route to `needs_review`, never auto-approve.
- **Evidence/attestation honesty:** keep `external_ai_calls: 0`, `air_gapped_profile: false`, `transport_tls: platform-controlled`, local-model metadata, and per-workspace disclosures accurate. Do not claim hosted air-gap.
- **UI style:** drop new text/colors onto the existing `_Palette`/`AppCard`/`Tag`/`StatusChip` conventions; use `Theme.of`-dependent reads where needed so light-mode const widgets repaint; add Semantics labels/accessible tooltips; minimum touch targets; destructive confirmations; manual paging only.
- **Formatting/analysis:** run `dart format` on touched Dart files (do not mass-format legacy unrelated files); keep analyzer clean except pre-existing informational lints in `engine/pdf_text.dart`, `services/demo_fixtures.dart`, `services/invoice_service.dart` (check with `dart analyze lib`).
- **Model naming:** domain terms are `Workspace`, `WorkspaceMember`, `WorkspaceInvite`, `Invoice`, `Vendor`, `PurchaseOrder`, `ApprovalRule`, `ApprovalRequest`, `Waiver`, `AuditEntry`, `LedgerCheckpoint`, `KeyRegistry`, `Artifact`, `ExportBundle`, `AppUser`, `AuthSession`. `AppRole` currently has `apOperator`, `financeManager`, `auditor`; approval rules also mention `admin`/`dual` tiers (not yet membership roles).

## Tools, commands, and verification

Set PATH for Flutter/Serverpod tools:

```bash
export PATH="/home/pi/flutter/bin:/home/pi/flutter/bin/cache/dart-sdk/bin:/home/pi/.pub-cache/bin:/home/pi/.local/state/Dart/install/bin:$PATH"
```

### Server

```bash
cd invoiceflow_sovereign_server
dart analyze lib
dart test test/unit          # 39 unit tests, no DB required
serverpod generate           # regenerate server + client after model/endpoint changes (MCP preferred when runner active)
serverpod create-migration   # --force for destructive changes; inspect generated SQL
```

- `test/unit/`: engine acceptance, semantic guard Dart/Python parity, security/crypto/tamper/CLI, PDF extraction, password policy, OCR fail-closed/parsing. Keep new pure logic testable without DB.
- **Integration tests currently require Postgres and are not reliable here:** `config/test.yaml` points at `127.0.0.1:18093` database `invoiceflow_sovereign_test` (no `database.dataPath` set in this checkout, contrary to older notes), and no local Postgres server is running in this environment. `dart test` integration attempts hang/fail on connection; do not claim they passed. Do not run `dart test` expecting embedded PG unless you configure `database.dataPath` (first run downloads embedded binaries) or start external Postgres.
- `serverpod runner start` starts the local runner; use MCP tools when available. Local ports: API 18090, Insights 18091, web 18092, DB 18093 (configured in `config/development.yaml`; runner may choose other ports if busy).
- `client/tool/smoke.dart` and `make_bundle.dart` are manual checks requiring `INVOICE_TOKEN` (workspace app session token); health works without a token. They are not part of unit tests.

### Flutter web

```bash
cd invoiceflow_sovereign_flutter
flutter analyze
flutter test test/ocr_text_utils_test.dart   # 7 pure Dart OCR helper tests
flutter build web --base-href / --no-web-resources-cdn --no-wasm-dry-run --output /tmp/ui_build_check
```

- `flutter test test/widget_test.dart` is currently an empty template; no committed widget tests. If adding widget tests, use a fake gateway/state and pump under `MaterialApp` with the appropriate theme.
- Build must bundle local OCR assets: verify `assets/assets/ocr/tesseract/*`, `tessdata/eng.traineddata.gz`, `pdfjs/*` exist in the output.
- `lib/preview_main.dart` exists for preview/build tooling; `lib/main.dart` is the app entry.
- For headless browser testing (agent-browser), Chrome libs live under `/home/pi/.local/chromedeps/root/usr/lib/x86_64-linux-gnu:/home/pi/.local/chromedeps/root/lib/x86_64-linux-gnu` (set `LD_LIBRARY_PATH` when launching new browser sessions). Live app: https://invoiceflow-sovereign.serverpod.space/; Playwright/agent-browser can verify login, OCR upload, invites, ledger, export/tamper.

### Deploy (Serverpod Cloud)

```bash
cd invoiceflow_sovereign_server
scloud status live
scloud deploy                 # pre-deploy runs `serverpod generate` + serverpod flutter_build; migrations apply during deploy
scloud status deployment show
```

- Current live project: `invoiceflow-sovereign`; last deployed code commit `cf89364` (verified 24 Dec 2026). Deploy only after committing changes; `scloud deploy` warns if worktree is dirty. Do not run destructive DB wipes (`scloud db wipe`) without explicit user approval.
- `scloud.yaml` pre-deploy scripts: `serverpod generate` then `serverpod run flutter_build` (builds Flutter into `invoiceflow_sovereign_server/web/app`). Root `pubspec.lock` changes can be regenerated by Flutter builds; keep intentional dependency changes (`file_picker`, OCR assets) and avoid unrelated lock churn.

## Serverpod runner and MCP workflow

The server and Flutter app run under the Serverpod runner, a background process per server package. The user attaches to it with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then call `tail_runner_logs` to learn whether it is still starting or why it stopped. If nothing is running, start it with `serverpod runner start` in `invoiceflow_sovereign_server`, which returns once the server is up and leaves it running for the user to attach to. If it fails, fix the cause it reports (a build error, a port held by another process, Docker) instead of retrying; only a `serverpod runner start` your shell killed on a timeout is run again, since the runner keeps starting. Flutter apps declared with `auto_launch` launch once the user attaches; launch any app before that with the MCP tool `spawn_flutter_app`. Leave the runner running, and run `serverpod runner stop` only when asked.

While running, the runner watches for file changes to run incremental code generation and hot reload both the server and the Flutter app. `serverpod runner status` prints its state and the server addresses, which are not always the configured ports when another Serverpod runner on the machine holds them.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line for the tasks below. The `serverpod runner` commands are the exception: they manage the stack itself. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_runner_logs` to read the output of the runner itself (code generation, compilation, Docker, raw server output). The only tool that also works while the server is starting or after it stopped.
- `tail_flutter_logs` to read the raw stdout/stderr of the Flutter app.
- `hot_reload` / `hot_restart` to reload or restart the server and the Flutter app. ALWAYS call `hot_restart` after doing changes in the Flutter app that may not work with normal hot reload (which is automatically applied).
- `spawn_flutter_app` to start a Flutter app declared under `serverpod: flutter_apps:` in the server `pubspec.yaml`.
- `get_flutter_app_dtd` (Dart tooling daemon) for connecting to the app through the `dart` MCP.

Only when the MCP is not available or `serverpod runner start` cannot bring the server up, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for destructive changes). It only writes the migration; the runner applies pending migrations when it boots the server.

The Flutter driver (`invoiceflow_sovereign_flutter/lib/driver.dart`) starts the driver extension with text entry emulation off so the app stays usable by hand. If a test needs the driver to type, set `enableTextEntryEmulation: true` there and `hot_restart`.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (touched files only)
- `create_migration` and `apply_migrations` (MCP — only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically; also hot restarts Flutter)
- Run tests: `dart test test/unit` in server; `flutter analyze` + `flutter test test/ocr_text_utils_test.dart` in Flutter
- Check `serverpod` MCP `tail_server_logs` and `tail_flutter_logs` for issues
- For deploy: commit first, then `scloud deploy` from `invoiceflow_sovereign_server`, then verify live with `scloud status live` and browser smoke checks.

If the user asks you to test the live app with browser automation, use `/home/pi/.agents/skills/agent-browser/SKILL.md` tools; live UI is canvas-rendered Flutter web, so use accessibility snapshots and synthetic drop events/file input as needed (file picker hidden input may not exist until clicked; dropzone listens on `document` `drop` with `DataTransfer`).

## Testing map

| Area | Where | Notes |
|---|---|---|
| Deterministic engine | `server/test/unit/engine_test.dart` | Pure Dart; fixtures/PO/rules/injection/approval |
| Security/PQC/tamper/offline verifier | `server/test/unit/security_test.dart` | Includes CLI exit codes/tamper and honest attestation |
| Local semantic model | `server/test/unit/semantic_guard_test.dart` | Dart/Python parity + false positives |
| PDF text extraction | `server/test/unit/pdf_test.dart` | Pure Dart PDF decoder |
| Password policy | `server/test/unit/auth_policy_test.dart` | 12–128/common password rules |
| OCR fail-closed/parser | `server/test/unit/ocr_fail_closed_test.dart` | Empty OCR, partial OCR, JPG raw text parsing, role tokens |
| OCR helpers | `flutter/test/ocr_text_utils_test.dart` | Magic-byte detection, MIME, meaningful text, page join |
| Integration/DB | `server/test/integration/` | Only template greeting; requires working Postgres; not currently runnable here |
| Widget/browser OCR | `flutter/test/widget_test.dart` empty; external `/tmp/ocr-smoke` harness not tracked | Add fake-adapter/widget tests when touching state/OCR |

## Known architectural risks (be cautious; decisions pending)

The 24 Dec 2026 architecture review evaluated 7 deepening candidates and wrote dossiers under `/tmp/architecture-explorations/` (ephemeral, not in repo; synthesis at `/tmp/architecture-explorations/SYNTHESIS.md`). Until those refactors are implemented/decided:

- **Workspace isolation is manual:** 207 `workspaceId` filters across endpoints/services, duplicated `_requireInvoice`, no committed cross-workspace isolation test; `health` reads `ledgerHead(session, 1)` unauthenticated; live audit stream broadcasts tenant entries on one channel before client filtering. Every new query/insert must consciously scope by workspace.
- **Invoice transitions are not transactional:** `approve/reject/hold/waive/verifyBankBaseline` write approval/waiver, audit, invoice, and checkpoint separately; `LedgerService._lock` is a static process-wide mutex that does not cover checkpoints/keys; `waive` re-routes using hard-coded `defaultApprovalRules` instead of workspace `ApprovalRule` rows; `approve` does not enforce `requiredRole`; `_dbStatus`/`statusToken` have a legacy `approved` mismatch. Do not add `admin`/`dual` behavior until role taxonomy is decided.
- **Demo seeding runs in request paths:** `SeedService.ensureSeeded` is invoked in `bootstrap`, `completeSignup`, `uploadInvoice`, `uploadOcrText` and startup; migrations dropped global unique indexes without adding composite `(workspaceId, …)` uniqueness; provisioning is non-transactional. Do not assume idempotency under concurrency without constraints.
- **Workspace identity is split:** `AppUser.role`, `WorkspaceMember.role`, and mutable `AuthSession.workspaceId`; `switchWorkspace` reuses the token after changing its row; `_sessionPayload.expires_at` is `now + 7d` not stored expiry; `completeSignup` ignores an invite when any membership exists; last-manager check is triplicated/non-atomic. Tabs normally get separate sessions; open streams/in-flight calls can still drift on switch.
- **RPCs use untyped JSON strings:** most product endpoints return `Future<String>` of hand-built maps (`serialization.dart`), Flutter parses into `Map<String,dynamic>`, and actions call `_loadAll` (6–8 RPCs) after mutations. Keep evidence/bundle canonical JSON shapes stable regardless of future typed-view work.
- **UI palette is a mutable global:** `_palette` is swapped in `SovereignApp.build`; const widgets reading getters only repaint if they depend on `Theme.of`; `app.dart` is ~9k lines. Theme preference is browser `localStorage`. Verify both themes visually after UI changes.
- **OCR tests are partial:** browser PDF.js/Tesseract.js behavior was verified via an external headless harness, not a committed test; `assets/ocr` (~9.3 MB, English only, WebAssembly SIMD browsers) is loaded only on OCR demand. Keep OCR failures closed.
- **Test DB config is currently inconsistent:** `config/test.yaml` has external `127.0.0.1:18093`, no `dataPath`; `AGENTS.md` old claim was wrong. Unit tests are the reliable gate; plan DB/integration tests explicitly (embedded PG or external Postgres).

## Known deferred scope

- OCR is English-only, browser CPU, PDF/PNG/JPG/JPEG; complex layouts/forms/non-English docs may fail closed to `needs_review`; no cancel/progress hook; PDF pages >2400px downscaled.
- Auth is email/password via Serverpod email IDP (no SSO/OIDC/SAML/MFA, no passwordless OTP endpoints; dev logs verification codes to console).
- Payment execution is out of scope (simulated `payment_scheduled` only); dual-tier approval is routed but approvable by Manager in current MVP (not two signatures).
- Ingress transport TLS is platform-controlled on Serverpod Cloud; app-layer PQC covers stored/exported artifacts and evidence only. KEK derives from server-only secret, not external KMS/HSM.
- No accounting integrations, ERP sync, or commercial multi-org administration.

## When in doubt

- For product scope: `/home/pi/codestorm/PRODUCT.md`, `README.md`, `docs/SPEC.md`.
- For visual direction: `/home/pi/codestorm/DESIGN.md`, `.impeccable/surfaces/invoiceflow-sovereign-flutter-lib-app-dart.md`.
- For deployment/verification: `DEPLOY.md` and `.impeccable/review/live2/` final screenshots.
- Preserve honesty disclosures; do not invent capabilities; fail closed rather than silently guess.

Keep this file current when architecture, auth, commands, test setup, or deployment change. Keep the runner/MCP workflow and checklist sections intact.
