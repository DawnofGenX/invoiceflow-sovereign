# CodeStorm live deployment — Serverpod Cloud

## Status: DEPLOYED ✅
- Web: https://invoiceflow-sovereign.serverpod.space/
- API: https://invoiceflow-sovereign.api.serverpod.space/
- Project: `invoiceflow-sovereign` (Starter, DB enabled, linked locally via `.scloud/scloud_server_dir`; Flutter web bundled with local CanvasKit `--no-web-resources-cdn`).
- Deployed 24 Dec 2026 at commit `cf89364` with the auth/workspace/browser-OCR release. Serverpod Cloud ran migration `20261224191240107` (workspace tables, `workspaceId` defaults, workspace-scoped indexes, `authUserId`, `AuthSession.workspaceId`) during deploy.
- **Verified live:**
  - Health endpoint truthful: `external_ai_calls: 0`, `air_gapped_profile: false`, local distilled model metadata, platform TLS, per-workspace ledger head.
  - Real email/password sign-in through Serverpod's email IDP; session restored after full page reload; sign-out clears both the app session and the Serverpod device session; invalid password shows a clear error.
  - Meridian Components seeded workspace loads with scoped invoices, ledger, attestation, keys; new workspaces start empty.
  - Manager-only Members & Settings: member list, role controls, rename, leave/remove safeguards; single-use 7-day invite created (shown once), listed, and revocable.
  - Browser-local OCR upload: scanned PDF and JPG both parsed to `INV-DEMO-336` / `$333.00` / `PO-9106` with `LOCAL BROWSER OCR` source card and audit trace; structured JSON upload parsed `INV-DEMO-334`; blank PNG failed closed to `needs_review` with `ocr_diagnostics` and `local_engine_unavailable`; OTP passwordless endpoints removed.
  - Auditor Console: chain + latest checkpoint PASS; invoice bundle export; offline verifier PASS; 1-character tamper FAIL with broken entry reference; key fingerprints copy.
  - Dark default + optional light Evidence Custody on desktop/mobile; mobile drawer navigation and stacked evidence cards.
  - Captures: `.impeccable/review/live2/` (15 curated final desktop/mobile dark+light screenshots).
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
