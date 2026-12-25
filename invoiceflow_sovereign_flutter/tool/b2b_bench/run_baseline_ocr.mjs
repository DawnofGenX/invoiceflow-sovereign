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

const benchDir = process.argv[2] || '/tmp/b2b-bench';
const siteDir = process.argv[3] || '/tmp/ocr-stress/site';
const outPath = process.argv[4] || path.join(benchDir, 'baseline_ocr.json');
const corruptCheckPath = process.argv[5] || '';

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
  '.bcmap': 'application/octet-stream',
  '.pfb': 'application/octet-stream',
  '.ttf': 'font/ttf',
};

function findChrome() {
  const browsersDir = path.join(process.env.HOME || '/home/pi', '.agent-browser', 'browsers');
  const candidate = fs
    .readdirSync(browsersDir)
    .map((d) => path.join(browsersDir, d, 'chrome'))
    .find((p) => fs.existsSync(p));
  if (!candidate) throw new Error(`Chrome binary not found under ${browsersDir}`);
  return candidate;
}

function startServer() {
  const evalDir = path.join(benchDir, 'eval_slice');
  const server = http.createServer((req, res) => {
    const reqPath = decodeURIComponent((req.url || '/').split('?')[0]);
    let filePath;
    if (reqPath === '/' || reqPath === '/index.html') {
      filePath = path.join(siteDir, 'index.html');
    } else if (reqPath === '/stress.js') {
      filePath = path.join(siteDir, 'stress.js');
    } else if (reqPath.startsWith('/assets/assets/ocr/')) {
      filePath = path.join(ocrAssetsDir, reqPath.slice('/assets/assets/ocr/'.length));
    } else if (reqPath.startsWith('/eval/')) {
      filePath = path.join(evalDir, reqPath.slice('/eval/'.length));
    } else if (reqPath === '/corrupt-check' && corruptCheckPath) {
      filePath = corruptCheckPath;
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
      resolve({ server, baseUrl: `http://127.0.0.1:${server.address().port}` });
    });
  });
}

async function main() {
  const sliceMeta = JSON.parse(fs.readFileSync(path.join(benchDir, 'eval_slice', 'slice_index.json'), 'utf-8'));
  const items = [
    ...sliceMeta.track_a_dev.map((r) => ({ track: 'track_a_dev', ...r })),
    ...sliceMeta.track_b_val.map((r) => ({ track: 'track_b_val', ...r })),
  ];
  const { server, baseUrl } = await startServer();
  const browser = await puppeteer.launch({
    executablePath: findChrome(),
    headless: true,
    args: ['--no-sandbox', '--disable-dev-shm-usage', '--disable-gpu'],
  });
  const externalRequests = [];
  const pageErrors = [];
  const results = [];
  try {
    const page = await browser.newPage();
    page.on('request', (req) => {
      const u = req.url();
      if (!u.startsWith(`${baseUrl}/`) && !u.startsWith('blob:') && !u.startsWith('data:')) {
        externalRequests.push(u);
      }
    });
    page.on('pageerror', (e) => pageErrors.push(String(e)));
    await page.goto(`${baseUrl}/index.html`, { waitUntil: 'load' });
    await page.waitForFunction('typeof window.stressOcr === "function"', { timeout: 15000 });
    const hasLayoutApi = await page.evaluate('typeof window.stressOcrWithLayout === "function"');

    for (let i = 0; i < items.length; i++) {
      const it = items[i];
      const relUrl = `/eval/${it.sliceFile}`;
      const t0 = Date.now();
      const res = await page.evaluate(async ({ url, fileName, useLayout }) => {
        const r = await fetch(url);
        if (!r.ok) throw new Error(`HTTP ${r.status} for ${url}`);
        const bytes = new Uint8Array(await r.arrayBuffer());
        try {
          if (useLayout) {
            const obj = await window.stressOcrWithLayout(fileName, bytes);
            return {
              text: obj.text || '',
              engine: obj.engine || null,
              layoutJson: obj.layoutJson || null,
              layoutOmittedForSize: Boolean(obj.layoutOmittedForSize),
              error: null,
            };
          }
          const text = await window.stressOcr(fileName, bytes);
          return { text, engine: null, layoutJson: null, layoutOmittedForSize: false, error: null };
        } catch (e) {
          return { text: '', engine: null, layoutJson: null, layoutOmittedForSize: false, error: String(e) };
        }
      }, { url: relUrl, fileName: path.basename(it.sliceFile), useLayout: hasLayoutApi });
      const ms = Date.now() - t0;
      const layoutBytes = res.layoutJson ? Buffer.byteLength(res.layoutJson, 'utf-8') : 0;
      results.push({
        track: it.track,
        id: it.id,
        sliceFile: it.sliceFile,
        templateGroup: it.templateGroup,
        ms,
        extractedChars: res.text.length,
        extractedText: res.text,
        engine: res.engine,
        layoutBytes,
        layoutOmittedForSize: res.layoutOmittedForSize,
        layoutJson: res.layoutJson,
        error: res.error,
      });
      if ((i + 1) % 10 === 0 || i === items.length - 1) {
        console.log(`[ocr] ${i + 1}/${items.length} (${it.track}: ${it.id}) ${ms}ms ${res.error ? 'ERR' : res.text.length + 'ch'} layout=${layoutBytes}B`);
      }
    }

    let corruptCheck = null;
    if (corruptCheckPath && fs.existsSync(corruptCheckPath)) {
      corruptCheck = await page.evaluate(async ({ fileName, useLayout }) => {
        const r = await fetch('/corrupt-check');
        const bytes = new Uint8Array(await r.arrayBuffer());
        try {
          if (useLayout) {
            await window.stressOcrWithLayout(fileName, bytes);
          } else {
            await window.stressOcr(fileName, bytes);
          }
          return { rejected: false, error: null };
        } catch (e) {
          return { rejected: true, error: String(e) };
        }
      }, { fileName: path.basename(corruptCheckPath), useLayout: hasLayoutApi });
      console.log(`[corrupt-check] rejected=${corruptCheck.rejected} error=${corruptCheck.error}`);
    }

    const maxLayoutBytes = results.reduce((m, r) => Math.max(m, r.layoutBytes || 0), 0);
    const omittedCount = results.filter((r) => r.layoutOmittedForSize).length;
    fs.writeFileSync(
      outPath,
      JSON.stringify({
        timestamp: new Date().toISOString(),
        count: results.length,
        maxLayoutBytes,
        omittedCount,
        corruptCheck,
        externalRequests,
        pageErrors,
        results,
      }, null, 2),
      'utf-8',
    );
    console.log(`Wrote ${outPath} (maxLayout=${maxLayoutBytes}B, omitted=${omittedCount}, external=${externalRequests.length}, pageErrors=${pageErrors.length})`);
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((e) => {
  console.error('FATAL:', e);
  process.exit(1);
});
