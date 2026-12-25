# Local Browser OCR Stress Suite

Reproducible stress suite verifying InvoiceFlow Sovereign's local browser OCR engine (`web_ocr.dart` + vendored PDF.js 3.11.174 + Tesseract.js 5.1.1) and deterministic server pipeline fail-closed guarantees.

Generated binary fixtures are written to `/tmp/ocr-stress/fixtures` so git stays clean.

## Reproduction

```bash
# 1. Generate 24 deterministic fixtures + manifest.json
python3 tool/ocr_stress/generate_fixtures.py /tmp/ocr-stress/fixtures

# 2. Compile web_ocr.dart harness to JS
dart compile js --packages=../.dart_tool/package_config.json -O2 \
  -o /tmp/ocr-stress/site/stress.js tool/ocr_stress/entry.dart

# 3. Run headless Chrome stress suite (includes scenario #25 missing assets)
export LD_LIBRARY_PATH="/home/pi/.local/chromedeps/root/usr/lib/x86_64-linux-gnu:/home/pi/.local/chromedeps/root/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH"
export NODE_PATH=/tmp/ocr-smoke/node_modules
node tool/ocr_stress/run_stress.mjs /tmp/ocr-stress

# 4. Evaluate extracted texts through the pure-Dart deterministic pipeline
cd ../invoiceflow_sovereign_server
dart --packages=../.dart_tool/package_config.json tool/eval_ocr_stress.dart \
  /tmp/ocr-stress/ocr_results.json \
  /tmp/ocr-stress/fixtures/manifest.json \
  ../docs/proof/ocr_stress_results.json
```

## Notes

- Zero external network requests are allowed during execution.
- Scenarios `12`, `14`, `15`, `16`, `17`, `18`, `23`, `24`, and `25` must fail closed (`needs_review` or explicit error) and never auto-approve.
- Fixture `22_over_512k_invoice.txt` tests the server's `maxRequestSize: 524288` limit and is skipped by the browser PDF/image OCR harness.
