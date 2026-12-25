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

const benchDir = process.argv[2] || '/tmp/real-invoice-bench';
const siteDir = process.argv[3] || '/tmp/ocr-stress/site';
const outPath = path.join(benchDir, 'ocr_raw.json');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.gz': 'application/octet-stream',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.pdf': 'application/pdf',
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
  const server = http.createServer((req, res) => {
    const reqPath = decodeURIComponent((req.url || '/').split('?')[0]);
    let filePath;
    if (reqPath === '/' || reqPath === '/index.html') {
      filePath = path.join(siteDir, 'index.html');
    } else if (reqPath === '/stress.js') {
      filePath = path.join(siteDir, 'stress.js');
    } else if (reqPath.startsWith('/assets/assets/ocr/')) {
      filePath = path.join(ocrAssetsDir, reqPath.slice('/assets/assets/ocr/'.length));
    } else if (reqPath.startsWith('/bench/')) {
      filePath = path.join(benchDir, reqPath.slice('/bench/'.length));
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
      resolve({ server, baseUrl: `http://127.0.0.1:${addr.port}` });
    });
  });
}

async function main() {
  const gt = JSON.parse(fs.readFileSync(path.join(benchDir, 'ground_truth.json'), 'utf-8'));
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

    for (const rec of gt.records) {
      const t0 = Date.now();
      const res = await page.evaluate(async (fileName) => {
        const r = await fetch(`/bench/${fileName}`);
        const bytes = new Uint8Array(await r.arrayBuffer());
        try {
          const text = await window.stressOcr(fileName, bytes);
          return { text, error: null };
        } catch (e) {
          return { text: '', error: String(e) };
        }
      }, rec.file);
      const ms = Date.now() - t0;
      results.push({ file: rec.file, ms, extractedChars: res.text.length, extractedText: res.text, error: res.error });
      console.log(`[${rec.file}] ${ms}ms ${res.error ? 'ERR' : res.text.length + 'ch'}`);
    }
    fs.writeFileSync(
      outPath,
      JSON.stringify({ dataset: gt.dataset, timestamp: new Date().toISOString(), externalRequests, pageErrors, results }, null, 2),
      'utf-8',
    );
    console.log(`Wrote ${outPath} (external=${externalRequests.length}, pageErrors=${pageErrors.length})`);
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((e) => {
  console.error('FATAL:', e);
  process.exit(1);
});
