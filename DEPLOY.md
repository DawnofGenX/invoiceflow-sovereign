# CodeStorm live deployment — Serverpod Cloud

## Status: DEPLOYED ✅
- Web: https://invoiceflow-sovereign.serverpod.space/
- API: https://invoiceflow-sovereign.api.serverpod.space/
- Project: `invoiceflow-sovereign` (Starter, DB enabled, linked locally via `.scloud/scloud_server_dir`; Flutter web bundled with local CanvasKit `--no-web-resources-cdn`).
- Deployed 26 Dec 2026 at commit `383b7b2` (previous live release `cf89364` tagged `live-2026-12-24` as schema-safe rollback anchor; zero new Postgres migrations since `20261224191240107`).
- Self-hosted bundle budget verified via `scloud deploy --wet-run --show-files`: `web/app/assets/assets/ocr/` = `9.0 MB` (≤ 10 MB), compressed deploy zip = `22 MB` (≤ 30 MB), `0` forbidden files (`.scratch/`, server `tool/`, `passwords.yaml`, `CREDENTIALS.md`).
- **Verified live (`383b7b2`):**
  - Health endpoint truthful: `ok: true`, `external_ai_calls: 0`, `air_gapped_profile: false`, local distilled model metadata, platform TLS, per-workspace ledger head.
  - Zero external boot or runtime requests (`externalCount = 0`, `pageErrors = 0`) — removed `accounts.google.com/gsi/client` and `fonts.gstatic.com` fetches; self-hosted fonts and `PDF.js + Tesseract.js` assets under `assets/`.
  - Demo credential rotation active: all 3 `@demo.invoiceflow.local` passwords rotated via `scloud password set` + boot-only `SeedService` sync (`syncDemoPasswords: true` in `server.dart`, keeping per-request `ensureSeeded` fast and eliminating cold-login timeouts). Old git-history password rejected (`HTTP 400`) with accessible `_InlineError` (`"Invalid email or password."`); rotated Operator & Auditor sign-ins work and persist across full reload; private credentials updated in `/home/pi/codestorm/demo-handoff/CREDENTIALS.md`.
  - Browser-local `PDF.js 3.11.174 + Tesseract.js 5.1.1 PSM 11` with 2D spatial layout wire contract (`ocrLayoutJson`) + pure-Dart 2D spatial extractor:
    - Real digital PDF (`track_c_L0_108_pdf.pdf`): `200`, `ocrLayoutJson = 2,493 B`, extracted `INV-2026-1756` / `Canyon Ridge Packaging Co` / `$174.84`, `field_provenance` on 5 fields.
    - Scanned JPG (`sample_scanned_invoice.jpg`): `200`, `ocrLayoutJson = 1,206 B`, extracted `INV-DEMO-336` / `Meridian Components` / `$333.00` / `PO-9106`, `field_provenance` on all 6 fields.
    - Blank PNG (`sample_blank_ocr.png`): failed closed to `needs_review` with `ocr_diagnostics` and `0` page errors.
  - Auditor Console: `audit/verifyLedger` PASS (`head_seq = 280`, `checkpoint_ok = true`), invoice bundle export (`249,631 B`), `export/verifyBundle` clean PASS (all 7 checks `true`), and 1-char tamper FAIL (`broken_entry_ref = 1`, `chain = false`, `signature = false`).
  - Prior release captures: `.impeccable/review/live2/` (15 curated final desktop/mobile dark+light screenshots from `cf89364`).
- **Rollback plan:** If a live regression occurs, create a clean worktree at tag `live-2026-12-24` (`cf89364`), link `.scloud/`, and run `scloud deploy` (100% schema-safe, preserves rotated demo passwords since `cf89364` skips `authUserId != null` rows).
- **⚠️ Trial-longevity warning:** `scloud project show` reports **Starter trial ends `2027-01-21 00:00:00` (UTC)** — only ~5.5 hours after the **20 Jan 2027, 23:59 IST** submission deadline. Confirm or extend the plan in Serverpod Cloud Console through at least **25 Jan 2027** to cover the judging window, and repeat the live liveness check on **18 Jan 2027**.
- **Demo handoff note:** `/home/pi/codestorm/demo-handoff/sample_digital_invoice.pdf` is a 444-byte invalid PDF stub (missing `/Pages`, `xref`, and `trailer`); PDF.js correctly rejects it and fails closed to `needs_review`. Replace it with a spec-compliant digital PDF before demoing to judges.
- **Remaining user action:** register + submit on Unstop with the live URL before **20 Jan 2027, 23:59 IST**.

## Your two account actions
1. **Register on Unstop** for the live CodeStorm listing: https://unstop.com/hackathons/codestorm-igdtuw-delhi-1854921
2. **Claim the Serverpod voucher/free trial**: https://serverpod.dev/to/codestorm-console → sign in to Serverpod Cloud and redeem `CODESTORM-DEC12-26-STARTER`.

## Deploy from this machine (after login)
```bash
export PATH="/home/pi/flutter/bin:/home/pi/flutter/bin/cache/dart-sdk/bin:/home/pi/.pub-cache/bin:/home/pi/.local/state/Dart/install/bin:$PATH"
cd /home/pi/codestorm/invoiceflow_sovereign/invoiceflow_sovereign_server
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY

# 1. Authenticate (interactive browser/device login; creates session)
scloud auth login

# 2. Create + link a free Starter project with a managed Postgres
scloud project create invoiceflow-sovereign --enable-db
scloud project link invoiceflow-sovereign

# 3. Ensure scloud.yaml has the pre-deploy build:
cat > scloud.yaml <<'YAML'
project:
  projectId: "invoiceflow-sovereign"
  dartSdk: "^3.12.2"
  scripts:
    pre_deploy:
      - "serverpod generate"
      - "serverpod run flutter_build"
    post_deploy: []
YAML

# 4. Inspect package + dry-run, then deploy live (migrations apply automatically)
scloud deploy --wet-run --show-files
scloud deploy
```
After deploy:
- Web app: `https://<project-id>.serverpod.space/`
- API: `https://<project-id>.api.serverpod.space/`
- Verify: `scloud status live`, `scloud status deployment show`, `scloud log`.

On first boot (and idempotently on later boots), the server ensures the Meridian Components demo workspace, its ledger/keys/default rules/fixtures, and the seeded email-IDP accounts. **Demo credentials are kept only in the private handoff package; they are not shown on the site or published in README.** Sign up with a real email address to receive a Serverpod Cloud verification code and create a new workspace or join with an invite code. In local development, verification/reset codes are logged to the server console instead of emailed.

## Submit on Unstop (before 20 Jan 2027, 23:59 IST — target 1–2 Jan)
Submit the live `https://<project-id>.serverpod.space/` URL, repo link/description, and demo video. Attach the private handoff credentials/sample files, `docs/proof/` artifacts, and `.impeccable/review/live2/` captures. Remember to include the mandatory Serverpod Cloud deployment link.
