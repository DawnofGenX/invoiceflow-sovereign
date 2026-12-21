# CodeStorm live deployment — Serverpod Cloud

## Status: DEPLOYED ✅
- Web: https://invoiceflow-sovereign.serverpod.space/
- API: https://invoiceflow-sovereign.api.serverpod.space/
- Project: `invoiceflow-sovereign` (Starter, DB enabled, linked locally via `.scloud/scloud_server_dir`; latest deploy commit `e582353`; Flutter web bundled with local CanvasKit `--no-web-resources-cdn`).
- Last verified live: branded splash + judge path, 13 invoices / 90 seeded entries (93 after export checks), bank-drift diff card, Auditor Console chain + checkpoint PASS, offline-verifier PASS, tamper 1-char FAIL (`broken_entry_ref: seq=3`), truthful attestation incl. encrypted-at-rest private keys; mobile visual QA fixed (invoice cards, bank-diff header, KPI row); mobile roles above fold, short detail AppBar, approve confirmation, status icons, digital PDF text-layer ingestion, system audit actor, fingerprint copy + real `.json` bundle download. Proof: `docs/proof/live_status.txt`, `docs/proof/live_status.json`, `docs/screenshots/09`–`14`.
- **Remaining user action:** register + submit on Unstop with the live URL before **20 Jan 2027, 23:59 IST**.


## Your two account actions
1. **Register on Unstop** for the live CodeStorm listing: https://unstop.com/hackathons/codestorm-igdtuw-delhi-1854921
2. **Claim the Serverpod voucher/free trial**: https://serverpod.dev/to/codestorm-console → sign in to Serverpod Cloud and redeem `CODESTORM-DEC12-26-STARTER`.

## Deploy from this machine (after login)
```bash
export PATH="/home/hermes/flutter/bin:/home/hermes/.pub-cache/bin:/home/hermes/.local/state/Dart/install/bin:$PATH"
cd /home/hermes/codestorm/invoiceflow_sovereign/invoiceflow_sovereign_server
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY

# 1. Authenticate (interactive browser/device login; creates session)
scloud auth login

# 2. Create + link a free Starter project with a managed Postgres (choose a unique project id,
#    e.g. invoiceflow-sovereign-<yourname>; this becomes https://<project-id>.serverpod.space)
scloud project create invoiceflow-sovereign --enable-db
scloud project link invoiceflow-sovereign

# 3. Ensure scloud.yaml has the pre-deploy build (or let `scloud launch` create it):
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

# 4. Inspect package + dry-run, then deploy live
scloud deploy --wet-run --show-files
scloud deploy
# or the combined wizard: scloud launch --project invoiceflow-sovereign
```
After deploy:
- Web app: `https://<project-id>.serverpod.space/`
- API: `https://<project-id>.api.serverpod.space/`
- Verify: `scloud status live`, `scloud status deployment show`, `scloud log`.

The server seeds the demo state automatically on first boot (13 invoices, ledger chain, signed keys/checkpoints). Confirm `https://<project-id>.serverpod.space/` loads the login screen, click **Finance Manager**, and run the demo path.

## Submit on Unstop (before 20 Jan 2027, 23:59 IST — target 1–2 Jan)
Submit the live `https://<project-id>.serverpod.space/` URL, repo link/description, and demo video. Attach `docs/proof/` evidence and `docs/screenshots/` captures. Remember to include the mandatory Serverpod Cloud deployment link.
