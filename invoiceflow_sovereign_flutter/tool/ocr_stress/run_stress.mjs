import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const require = createRequire(import.meta.url);
const puppeteer = require('puppeteer-core');

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const flutterRoot = path.resolve(__dirname, '../..');
const ocrAssetsDir = path.join(flutterRoot, 'assets', 'ocr');

const workDir = process.argv[2] || '/tmp/ocr-stress';
const fixturesDir = path.join(workDir, 'fixtures');
const siteDir = path.join(workDir, 'site');
const outPath = path.join(workDir, 'ocr_results.json');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.gz': 'application/octet-stream',
  '.wasm': 'application/wasm',
  '.pdf': 'application/pdf',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.txt': 'text/plain; charset=utf-8',
  '.bcmap': 'application/octet-stream',
  '.pfb': 'application/octet-stream',
  '.ttf': 'font/ttf',
};

function buildIndexHtml() {
  return `<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>OCR Stress Harness</title>
  <script>
    window.__createdWorkers = 0;
    window.__terminatedWorkers = 0;
    window.__activeWorkers = 0;
    window.__tesseractCreated = 0;
    window.__tesseractTerminated = 0;
    window.__tesseractActive = 0;
    window.__pdfjsCreated = 0;
    window.__pdfjsTerminated = 0;
    window.__workerUrls = [];
    const NativeWorker = window.Worker;
    window.Worker = function(scriptURL, options) {
      const urlStr = String(scriptURL);
      const isTesseract = urlStr.includes('tesseract');
      const isPdfjs = urlStr.includes('pdf.worker');
      window.__createdWorkers++;
      window.__activeWorkers++;
      if (isTesseract) { window.__tesseractCreated++; window.__tesseractActive++; }
      if (isPdfjs) { window.__pdfjsCreated++; }
      window.__workerUrls.push(urlStr);
      const w = new NativeWorker(scriptURL, options);
      const origTerminate = w.terminate.bind(w);
      let done = false;
      w.terminate = function() {
        if (!done) {
          done = true;
          window.__terminatedWorkers++;
          window.__activeWorkers = Math.max(0, window.__activeWorkers - 1);
          if (isTesseract) { window.__tesseractTerminated++; window.__tesseractActive = Math.max(0, window.__tesseractActive - 1); }
          if (isPdfjs) { window.__pdfjsTerminated++; }
        }
        return origTerminate();
      };
      return w;
    };
    window.Worker.prototype = NativeWorker.prototype;
  </script>
</head>
<body>
  <script src="stress.js"></script>
</body>
</html>`;
}

function findChrome() {
  const browsersDir = path.join(process.env.HOME || '/home/pi', '.agent-browser', 'browsers');
  const candidate = fs
    .readdirSync(browsersDir)
    .map((d) => path.join(browsersDir, d, 'chrome'))
    .find((p) => fs.existsSync(p));
  if (!candidate) throw new Error(`Chrome binary not found under ${browsersDir}`);
  return candidate;
}

function percentile(values, p) {
  if (values.length === 0) return 0;
  const sorted = [...values].sort((a, b) => a - b);
  const idx = Math.min(sorted.length - 1, Math.ceil((p / 100) * sorted.length) - 1);
  return sorted[Math.max(0, idx)];
}

function startServer() {
  fs.mkdirSync(siteDir, { recursive: true });
  fs.writeFileSync(path.join(siteDir, 'index.html'), buildIndexHtml(), 'utf-8');

  const server = http.createServer((req, res) => {
    const reqPath = decodeURIComponent((req.url || '/').split('?')[0]);
    let filePath;
    if (reqPath === '/' || reqPath === '/index.html') {
      filePath = path.join(siteDir, 'index.html');
    } else if (reqPath === '/stress.js') {
      filePath = path.join(siteDir, 'stress.js');
    } else if (reqPath.startsWith('/assets/assets/ocr/')) {
      filePath = path.join(ocrAssetsDir, reqPath.slice('/assets/assets/ocr/'.length));
    } else if (reqPath.startsWith('/fixtures/')) {
      filePath = path.join(fixturesDir, reqPath.slice('/fixtures/'.length));
    } else {
      res.writeHead(404);
      res.end('Not found');
      return;
    }

    if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
      res.writeHead(404);
      res.end('Not found');
      return;
    }
    const ext = path.extname(filePath).toLowerCase();
    res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream' });
    fs.createReadStream(filePath).pipe(res);
  });

  return new Promise((resolve) => {
    server.listen(0, '127.0.0.1', () => {
      const addr = server.address();
      resolve({ server, port: addr.port, baseUrl: `http://127.0.0.1:${addr.port}` });
    });
  });
}

async function runWithTimeout(promise, ms, label) {
  let timer;
  try {
    return await Promise.race([
      promise,
      new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error(`Timeout after ${ms}ms for ${label}`)), ms);
      }),
    ]);
  } finally {
    clearTimeout(timer);
  }
}

async function main() {
  const manifest = JSON.parse(fs.readFileSync(path.join(fixturesDir, 'manifest.json'), 'utf-8'));
  const { server, baseUrl } = await startServer();
  const chrome = findChrome();
  let browser;
  try {
    browser = await puppeteer.launch({
      executablePath: chrome,
      headless: true,
      args: ['--no-sandbox', '--disable-dev-shm-usage', '--disable-gpu'],
    });

    const results = [];
    const allExternal = [];
    const allPageErrors = [];
    const allConsoleErrors = [];

    const page = await browser.newPage();
    page.on('request', (req) => {
      const u = req.url();
      if (!u.startsWith(`${baseUrl}/`) && !u.startsWith('blob:') && !u.startsWith('data:')) {
        allExternal.push({ fixture: currentFixture, url: u });
      }
    });
    page.on('pageerror', (err) => {
      allPageErrors.push({ fixture: currentFixture, error: String(err) });
    });
    page.on('console', (msg) => {
      if (msg.type() === 'error') {
        allConsoleErrors.push({ fixture: currentFixture, text: msg.text() });
      }
    });

    var currentFixture = '_init';
    await page.goto(`${baseUrl}/index.html`, { waitUntil: 'load' });
    await page.waitForFunction('typeof window.stressOcr === "function"', { timeout: 15000 });

    for (const f of manifest.fixtures) {
      if (!f.browserOcr) {
        results.push({
          file: f.file,
          family: f.family,
          pages: f.pages,
          bytes: f.bytes,
          skipped: true,
          reason: 'server-only maxRequestSize boundary check',
          extractedText: '',
          extractedChars: 0,
          ms: 0,
          msPerPage: 0,
          error: null,
          bytesIntact: true,
          tesseractActiveAfter: 0,
          pdfjsCreatedDelta: 0,
          pageErrors: [],
        });
        continue;
      }

      currentFixture = f.file;
      const errStart = allPageErrors.length;
      const extStart = allExternal.length;
      const beforeStats = await page.evaluate(() => ({
        tActive: window.__tesseractActive,
        tCreated: window.__tesseractCreated,
        tTerminated: window.__tesseractTerminated,
        pCreated: window.__pdfjsCreated,
      }));
      const t0 = Date.now();
      let outcome;
      try {
        outcome = await runWithTimeout(
          page.evaluate(async (fileName) => {
            const res = await fetch(`/fixtures/${fileName}`);
            if (!res.ok) throw new Error(`Fixture fetch failed: ${res.status}`);
            const bytes = new Uint8Array(await res.arrayBuffer());
            const len0 = bytes.byteLength;
            let sum0 = 0;
            for (let i = 0; i < len0; i++) sum0 = (sum0 * 31 + bytes[i]) >>> 0;
            let text = '';
            let error = null;
            try {
              text = await window.stressOcr(fileName, bytes);
            } catch (e) {
              error = String(e);
            }
            const len1 = bytes.byteLength;
            let sum1 = 0;
            for (let i = 0; i < len1; i++) sum1 = (sum1 * 31 + bytes[i]) >>> 0;
            return {
              text,
              error,
              bytesIntact: len0 === len1 && sum0 === sum1,
              tActive: window.__tesseractActive,
              tCreated: window.__tesseractCreated,
              tTerminated: window.__tesseractTerminated,
              pCreated: window.__pdfjsCreated,
            };
          }, f.file),
          60000,
          f.file,
        );
      } catch (e) {
        outcome = {
          text: '',
          error: String(e),
          bytesIntact: true,
          tActive: -1,
          tCreated: beforeStats.tCreated,
          tTerminated: beforeStats.tTerminated,
          pCreated: beforeStats.pCreated,
        };
      }
      const ms = Date.now() - t0;
      const msPerPage = f.pages > 0 ? Math.round(ms / f.pages) : ms;
      const entry = {
        file: f.file,
        family: f.family,
        pages: f.pages,
        bytes: f.bytes,
        skipped: false,
        ms,
        msPerPage,
        extractedChars: (outcome.text || '').length,
        extractedText: outcome.text || '',
        error: outcome.error,
        bytesIntact: outcome.bytesIntact,
        tesseractCreatedDelta: outcome.tCreated - beforeStats.tCreated,
        tesseractTerminatedDelta: outcome.tTerminated - beforeStats.tTerminated,
        tesseractActiveAfter: outcome.tActive,
        pdfjsCreatedDelta: outcome.pCreated - beforeStats.pCreated,
        externalRequests: allExternal.slice(extStart).map((x) => x.url),
        pageErrors: allPageErrors.slice(errStart).map((x) => x.error),
      };
      results.push(entry);
      const status = entry.error ? `ERR(${entry.error.slice(0, 60)})` : `OK(${entry.extractedChars}ch)`;
      console.log(`[${entry.file}] ${entry.ms}ms (${entry.msPerPage}ms/p) ${status} tActive=${entry.tesseractActiveAfter}`);
    }

    // Scenario 25: Missing OCR assets offline failure on a fresh page
    currentFixture = '25_missing_assets_offline';
    const offlinePage = await browser.newPage();
    const offlinePageErrors = [];
    const offlineExternal = [];
    await offlinePage.setRequestInterception(true);
    offlinePage.on('request', (req) => {
      const u = req.url();
      if (!u.startsWith(`${baseUrl}/`) && !u.startsWith('blob:') && !u.startsWith('data:')) {
        offlineExternal.push(u);
      }
      if (u.includes('/assets/assets/ocr/')) {
        req.abort('failed');
      } else {
        req.continue();
      }
    });
    offlinePage.on('pageerror', (err) => offlinePageErrors.push(String(err)));
    await offlinePage.goto(`${baseUrl}/index.html`, { waitUntil: 'load' });
    await offlinePage.waitForFunction('typeof window.stressOcr === "function"', { timeout: 15000 });
    const t25 = Date.now();
    const o25 = await runWithTimeout(
      offlinePage.evaluate(async () => {
        const res = await fetch('/fixtures/05_scan_clean.png');
        const bytes = new Uint8Array(await res.arrayBuffer());
        try {
          const text = await window.stressOcr('05_scan_clean.png', bytes);
          return { text, error: null, tActive: window.__tesseractActive };
        } catch (e) {
          return { text: '', error: String(e), tActive: window.__tesseractActive };
        }
      }),
      30000,
      '25_missing_assets_offline',
    );
    const ms25 = Date.now() - t25;
    results.push({
      file: '25_missing_assets_offline',
      family: 'missing_assets_offline',
      pages: 1,
      bytes: 0,
      skipped: false,
      ms: ms25,
      msPerPage: ms25,
      extractedChars: (o25.text || '').length,
      extractedText: o25.text || '',
      error: o25.error,
      bytesIntact: true,
      tesseractCreatedDelta: 0,
      tesseractTerminatedDelta: 0,
      tesseractActiveAfter: o25.tActive,
      pdfjsCreatedDelta: 0,
      externalRequests: offlineExternal,
      pageErrors: offlinePageErrors,
    });
    allExternal.push(...offlineExternal.map((url) => ({ fixture: '25_missing_assets_offline', url })));
    allPageErrors.push(...offlinePageErrors.map((error) => ({ fixture: '25_missing_assets_offline', error })));
    console.log(`[25_missing_assets_offline] ${ms25}ms ERR=${o25.error}`);
    await offlinePage.close();

    const workerSummary = await page.evaluate(() => ({
      createdWorkers: window.__createdWorkers,
      terminatedWorkers: window.__terminatedWorkers,
      activeWorkers: window.__activeWorkers,
      tesseractCreated: window.__tesseractCreated,
      tesseractTerminated: window.__tesseractTerminated,
      tesseractActive: window.__tesseractActive,
      pdfjsCreated: window.__pdfjsCreated,
      pdfjsTerminated: window.__pdfjsTerminated,
    }));

    const measuredMsPerPage = results
      .filter((r) => !r.skipped && r.tesseractCreatedDelta > 0)
      .map((r) => r.msPerPage);
    const allRunMsPerPage = results.filter((r) => !r.skipped).map((r) => r.msPerPage);

    const output = {
      timestamp: new Date().toISOString(),
      chromePath: chrome,
      baseUrl,
      workerSummary,
      latency: {
        ocrOnlyCount: measuredMsPerPage.length,
        ocrP50MsPerPage: percentile(measuredMsPerPage, 50),
        ocrP95MsPerPage: percentile(measuredMsPerPage, 95),
        ocrMaxMsPerPage: measuredMsPerPage.length ? Math.max(...measuredMsPerPage) : 0,
        allP50MsPerPage: percentile(allRunMsPerPage, 50),
        allP95MsPerPage: percentile(allRunMsPerPage, 95),
        allMaxMsPerPage: allRunMsPerPage.length ? Math.max(...allRunMsPerPage) : 0,
      },
      externalRequests: allExternal,
      pageErrors: allPageErrors,
      consoleErrors: allConsoleErrors,
      results,
    };
    fs.writeFileSync(outPath, JSON.stringify(output, null, 2), 'utf-8');
    console.log(`Wrote ${outPath}`);
    console.log('Summary:', JSON.stringify({ workerSummary, latency: output.latency, externalCount: allExternal.length, pageErrorCount: allPageErrors.length }));
  } finally {
    if (browser) await browser.close();
    server.close();
  }
}

main().catch((err) => {
  console.error('FATAL:', err);
  process.exit(1);
});
