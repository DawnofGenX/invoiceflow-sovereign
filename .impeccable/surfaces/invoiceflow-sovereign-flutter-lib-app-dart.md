---
version: 1
slug: "invoiceflow-sovereign-flutter-lib-app-dart"
primary_target: "invoiceflow_sovereign_flutter/lib/app.dart"
related_targets: []
---

# Surface brief — Evidence Custody console

- Scope: Flutter web operational console; primary surface is the signed-in dashboard / evidence register, with shared shell and states carried into invoice detail, manager queue, ingest, and Auditor console.
- Mode: Operate.
- Audience: project owner and CodeStorm evaluators using a seeded operator, manager, and auditor workflow.
- Job: read case state, identify holds and their rule tokens, inspect the local-model and chain evidence, then take or understand the next role-gated action.
- Proof: seeded bank-swap and paraphrased semantic-injection cases, a live chain head, local-model probability with threshold, and the offline-verifiable ledger narrative.
- Constraints: keep dark ground, high information density, visible technical detail, restrained state-only motion, existing backend/RBAC and honesty disclosures.
- Direction: Evidence Custody — every invoice enters as sealed evidence; tamper-seal bands, custody serials, and a chain-of-custody rail organize the console.
- Open decisions: exact Flutter font loading strategy; final responsive breakpoints; whether the canonical screens reuse the same evidence rail or tab adaptation at compact widths.

## Direction contract

THESIS: Invoice records behave like sealed evidence in a dark custody console, refusing the rounded neon-security dashboard category default.
OWN-WORLD: Vault-black steel surfaces, hairline blue-grey rules, evidence-white type, amber tamper-seal tape, teal verified marks, vermilion failure stamps, condensed industrial headings, monospaced seals and hashes; square-cornered panels, perforated seal bands, and a numbered fore-edge work-zone rail.
STORY: The visitor reads the evidence register, sees which invoice is held and by which rule, trusts the chain only through visible hashes and a pinned-key narrative, then moves to the next role-appropriate action without losing where they are.
FIRST VIEWPORT: A 226px numbered custody rail at left; a 56px status bar across the top; a 47px condensed "Evidence intake" heading with one amber ingest action at right; four dense summary stats; then a 1.55fr evidence register table with an active amber seal band and a 1fr right stack containing the local-model probability seal and chain-of-custody stream.
FORM: 3rd grounded direction — Evidence Custody · seed: c12f89d8a80ad40d
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Implementation update — 24 Dec 2026

- Expanded surface scope beyond the original seeded operator/manager/auditor dashboard: real email/password sign-in, 4-step sign-up (details → email code → password + confirm → create workspace or join invite), 3-step password reset, boot/session restore, workspace switcher + join-invite dialog, Manager-only Members & Settings, and file-picker/dropzone ingest with local OCR + paste fallback.
- Kept the Evidence Custody direction and dark default with optional cool evidence-paper light mode. Removed all role cards, judge/evaluator paths, “Switch role,” and sample-document buttons.
- Added product-grade polish from Impeccable audit/polish/operate guidance and Vercel Web Interface Guidelines: aligned panels, compact mobile status pills, manual keyboard-accessible register paging only when overflowing, visible focus/hover/selection states, labeled inputs with autofill/one-time-code hints, live-region errors, destructive confirmations, mobile drawer auto-close, and source-text/OCR diagnostics card.
- Live evidence captures: `.impeccable/review/live2/` (desktop/mobile, dark/light, OCR success/fail-closed, invite lifecycle, auditor verify/export/tamper).
