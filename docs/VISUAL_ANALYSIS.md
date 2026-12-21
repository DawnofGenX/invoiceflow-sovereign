# Visual analysis — live app (desktop 1440×950 + mobile 390×844)

Method: multimodal inspection of live Serverpod Cloud captures (`docs/screenshots/09`–`28`) plus Playwright geometry checks (`scrollWidth <= innerWidth`, console errors, element text).

## What already looked strong
- **Desktop login:** clear hierarchy, honest hosting disclosure callout, three role cards + judge-path strip; no clutter.
- **Desktop dashboard:** judge-path strip, 5 KPIs, Needs review / Awaiting approval queues, attestation card readable; good contrast and spacing.
- **Bank-drift detail:** side-by-side VERIFIED BASELINE vs OBSERVED ON THIS INVOICE is the strongest visual moment; remediation brief + live audit timeline read clearly.
- **Auditor console:** PASS/FAIL cards are unmistakable; tamper result exposes exact `Broken entry` + `entryHash mismatch at seq=…` + hybrid signature failure; public key fingerprints and attestation fit on one desktop screen.
- **Cold-start splash:** branded, dark, explains 10–20s Starter wake; no white flash.

## Visual issues found and fixed
1. **P1 — Mobile “Recent invoices” table collision** (`390×844`): fixed 5-column desktop table squeezed amount (`$300.0\n0`), status chips into two lines, and `AMOUNTSTATUS` header collision.
   - **Fix:** `_InvoiceTable` now switches below 620px to stacked invoice cards: title + amount on one row, vendor below, status chip on its own row, chevron right. Desktop table unchanged.
2. **P1 — Mobile bank-diff card header wrapping**: title broke into 4 lines beside the wide `OVERRIDES <$500 AUTO-APPROVAL` tag.
   - **Fix:** `_bankDriftDiffCard` header uses `LayoutBuilder`; below 520px the tag moves under the full-width title.
3. **P2 — Mobile KPI orphan**: 5 KPI cards rendered `2 + 2 + 1` with a lonely half-width Ledger entries card.
   - **Fix:** on 2-column layouts the last KPI spans full width.

## Remaining minor visual notes (non-blocking)
- Mobile login: Finance Manager card is visible at the fold, Auditor requires a short scroll; acceptable given the hero content, but could be tightened by moving Demo access above the disclosure box on phones.
- Mobile detail AppBar truncates long vendor title (`INV-4200 · Meridian Com...`); full title is shown immediately below in the header card.
- Desktop scrolled Auditor screenshots crop the top of the section above the fold by design; full flow fits one screen before scrolling.
- Automated audit entries still display `operator@demo.invoiceflow.local (operator)` for pipeline checks; cosmetic credibility polish to consider (`system (deterministic-engine)`).

## Live verification after visual fixes
- Deployed commit `7df0acf`; live URL https://invoiceflow-sovereign.serverpod.space/
- Mobile Playwright: login/dashboard/detail `scrollWidth <= innerWidth` all true; Recent invoices shows stacked cards (`INV-4200` present); bank-diff card present; **console errors = 0**.
- Captures: `docs/screenshots/25_live_mobile_login.png`, `26_live_mobile_dashboard.png`, `27_live_mobile_recent_invoices.png`, `28_live_mobile_bank_diff.png`.
