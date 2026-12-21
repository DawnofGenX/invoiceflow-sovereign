# Adversarial review & hardening record

Three independent review agents (red-team security/crypto, hackathon judge scorecard, UI/UX) reviewed the app before submission; raw reports are archived at `/home/hermes/codestorm/reviews/` (outside the repo). A fourth QA agent timed out twice on full-repo inspection, so the assistant executed direct API/UI/CLI regression checks instead (results in `docs/proof/`).

## P0/P1 fixes verified

| Finding | Fix | Regression proof |
|---|---|---|
| P0 forged bundle key bypass | `verifyEvidenceBundle()` now requires a pinned trusted signing-key fingerprint; checks embedded key == attestation fingerprint == checkpoint key; validates encrypted artifact checksums; CLI requires `--expected-fp` or `--trusted-key`; API uses server trusted fingerprint | Unit test `forged self-embedded signing key is rejected by trusted fingerprint pin`; live API tamper `valid=false`; CLI tamper exit 1 |
| P0 one-time bank baseline overwrite | `verifyBankBaseline()` rejects already-`locked` vendors (`BASELINE_ALREADY_LOCKED`); fingerprint unchanged | Direct local API check: call returns error and vendor fingerprint identical before/after |
| P1 plaintext private keys in Postgres | Signing/KEM private keys encrypted at rest with AES-256-GCM; KEK derived via HKDF-SHA256 from server-only `serviceSecret`; legacy rows migrate on boot; attestation discloses storage | Local DB check shows `enc:v1:` prefixes; live attestation exposes `private_key_storage`; docs disclose no KMS/HSM |
| P1 fuzzy PO collision (`PO-1001`≈`PO-1002`) | Exact normalized PO match required | Unit test + direct local API upload `PO-1002` -> `po_mismatch` |
| P1 structured-field prompt injection bypass | Screen all structured string fields + raw text; soft hyphen, invisible CSS, homoglyph/NFKC normalization | Unit tests + direct API uploads (structured description, soft hyphen, zero-width) -> `prompt_injection_check` |
| P1 missing bank details skips drift on locked vendor | Fail closed with `bank_details_missing` | Unit test + direct API upload missing bank account -> `needs_review` |
| P1 waiver bypasses admin tier | Waiver re-runs `decideApproval()` routing | Direct API: $7,500 injection invoice waived -> `awaiting_approval` with `admin` request (not `payment_scheduled`) |
| P1 hold reverts paid/rejected | `hold()` only allowed from `awaiting_approval` / `needs_review` | Direct API hold on paid invoice -> error, status unchanged |
| P1 invalid arithmetic / empty line items / NaN / near-duplicates | Finite-number guards, negative tax/qty/unit-price checks, empty line-item validation, near-duplicate detection | Unit tests for each case |
| P1 generic HTTP 500 auth/RBAC errors | Typed `ApiException(code, message)` Serverpod exception; Flutter parses code+message | Smoke shows `ApiException(code: FORBIDDEN, ...)`; client `_cleanError` handles typed and string forms |

## UI/UX fixes verified

- Branded dark HTML/CSS cold-start splash + proper `<title>`, meta description, viewport meta (`web/index.html`); removed on `flutter-first-frame`.
- SnackBar text contrast fixed (`#E6EDF7` on dark teal/red).
- Offline verifier paste `onChanged`, disabled empty "Load last export", added one-click "Tamper 1 char (demo)" button.
- Initial load uses `Future.wait` + spinner ("Waking secure console…") + Retry; no false empty-state flash; attestation null-safe.
- Human-readable labels for failed-parse/scanned/non-invoice rows; no `· Unknown vendor` / `$0.00`; status labels (`SIMULATED PAYMENT`, `PAID (SEEDED HISTORY)`), approval routes, date-only display.
- Side-by-side bank baseline diff card on `bank_detail_drift` detail.
- Guided judge path strip on login + dashboard.
- Semantics enabled on web (`ensureSemantics`), explicit button/selected labels on role cards, nav, and clickable cards; mobile headline scaling and responsive section titles.

## Remaining disclosed simplifications

- Hosted demo is not air-gapped; transport TLS platform-controlled; private-key KEK from platform server secret rather than external KMS/HSM.
- No PDF text-layer parsing/OCR (binary PDFs and scans fail closed); no generative/multimodal runtime (seam only).
- Payment execution is simulated (`payment_scheduled`); dual-tier approval is routed but MVP single-signature.
- Public GitHub push and demo video recording remain user actions before Unstop submission.

## Second pass — remaining issues closed

| Issue | Fix | Proof |
|---|---|---|
| No PDF text-layer parsing (hackjudge weakness #6) | Pure-Dart `lib/src/engine/pdf_text.dart`: FlateDecode/uncompressed streams, `Tj`/`TJ`/`'`/`"`, literal + hex/UTF-16BE strings; parser now reads deterministic `Line Item: ... \| Qty: ... \| Unit Price: ... \| Total: ...` rows; upload endpoint routes `.pdf` through extractor, rejects encrypted PDFs, fails closed on image-only PDFs | `test/unit/pdf_test.dart` 4/4; `docs/proof/pdf_upload_local.txt`; `docs/proof/sample_digital_invoice.pdf` |
| Automated audit entries misattributed to uploader operator | `processInvoice` writes pipeline traces + mock payment schedule as `system@deterministic-engine (engine)` | Fresh local DB audit actors: `system@deterministic-engine\|engine\|90`; PDF upload detail actors all system |
| Approve executes with no confirmation/undo | Added `confirmApprove()` dialog with invoice/amount/route + simulated-payment warning on Queue and Detail screens | Local mobile Playwright: dialog shown with warning; Cancel path |
| Status color-only risk encoding | `StatusChip` now includes status-specific icon (check/warning/hourglass/block/error) | Desktop/mobile screenshots |
| Mobile login pushed roles below fold | Narrow layout: compact brand header → Demo access (all 3 roles) → hero/disclosure | `audit_visible_no_scroll=true`; screenshot |
| Mobile AppBar truncated long vendor title | Narrow AppBar shows invoice number only; full vendor in header card | Mobile detail screenshot |
| F10 Auditor keys/export UX | Added one-click copy buttons for signing/KEM fingerprints and a real browser `.json` bundle download (`download_web.dart` via `package:web`) | Local Playwright: downloaded `invoice_8_evidence.json` (101,062 bytes, valid format), copy buttons present, 0 console errors |
