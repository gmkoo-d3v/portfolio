// usage: node measure.mjs <label> <runs>   (cwd = Front 워크트리, playwright는 그 node_modules에서 로드)
// 측정: (1) 캐시 비활성 하드 로드 → 대시보드 데이터 표시까지 ms, /api 요청 수
//       (2) SPA 탭 이동(다른 메뉴 → 홈 복귀) → 표시까지 ms, '불러오는 중' 노출 여부, /api 요청 수
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(process.cwd() + '/package.json');
const { chromium } = require('playwright');
const [label, runsArg] = process.argv.slice(2);
const RUNS = Number(runsArg || 7);
const BASE = 'http://localhost:5173';
const env = Object.fromEntries(fs.readFileSync(new URL('./account.env', import.meta.url), 'utf8')
  .split('\n').filter(l => /^[A-Z_]+=/.test(l)).map(l => l.split(/=(.*)/s).slice(0, 2)));
const READY = () => { const t = document.body.innerText; return t.includes('dash-med') && !t.includes('불러오는 중'); };

const browser = await chromium.launch({ channel: 'chrome', headless: true });
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 } });
const login = await ctx.newPage();
await login.goto(BASE + '/login');
await login.getByLabel('이메일').fill(env.TEST_EMAIL);
await login.getByLabel('비밀번호').fill(env.TEST_PASSWORD);
await login.locator('button[type=submit]').click();
await login.waitForURL(/\/dashboard/, { timeout: 30000 });
await login.waitForFunction(READY, null, { timeout: 30000 });
// 인증 상태가 탭(sessionStorage)에 묶일 수 있어 같은 탭에서 하드 내비게이션으로 반복 측정
const page = login;
const cdp = await ctx.newCDPSession(page);
await cdp.send('Network.enable'); await cdp.send('Network.setCacheDisabled', { cacheDisabled: true });
// LATENCY_MS 환경변수: 요청당 왕복 지연 에뮬레이션(원격 배포 환경 근사)
const LAT = Number(process.env.LATENCY_MS || 0);
if (LAT) await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: LAT, downloadThroughput: -1, uploadThroughput: -1 });
const api = []; page.on('request', r => { if (r.url().includes('/api/')) api.push(new URL(r.url()).pathname); });

const results = [];
for (let i = 1; i <= RUNS; i++) {
  api.length = 0;
  await page.goto(BASE + '/medication', { waitUntil: 'load' }); await page.waitForTimeout(1500); api.length = 0;
  await page.goto(BASE + '/dashboard', { waitUntil: 'commit' });
  await page.waitForFunction(READY, null, { timeout: 30000, polling: 16 });
  const loadMs = await page.evaluate(() => Math.round(performance.now()));
  await page.waitForTimeout(2000); // SSE가 열려 있어 networkidle 대신 고정 대기
  const loadApi = [...api];

  // SPA 탭 전환: 다른 메뉴로 이동 후 홈 복귀 (React Router popstate)
  const go = p => page.evaluate(p => { history.pushState({}, '', p); dispatchEvent(new PopStateEvent('popstate')); }, p);
  await go('/medication'); await page.waitForTimeout(1500);
  api.length = 0;
  const t0 = await page.evaluate(() => performance.now());
  await page.evaluate(() => { window.__sawSpinner = false; const mo = new MutationObserver(() => { if (document.body.innerText.includes('불러오는 중')) window.__sawSpinner = true; }); mo.observe(document.body, { childList: true, subtree: true, characterData: true }); window.__mo = mo; });
  await go('/dashboard');
  await page.waitForFunction(READY, null, { timeout: 30000, polling: 'raf' });
  const tabMs = Math.round(await page.evaluate(() => performance.now()) - t0);
  await page.waitForTimeout(1500);
  const sawSpinner = await page.evaluate(() => window.__sawSpinner);
  results.push({ run: i, loadMs, loadApiCount: loadApi.length, tabReturnMs: tabMs, tabReturnSpinner: sawSpinner, tabReturnApiCount: api.length, tabReturnApi: [...api], loadApi });
  console.log(JSON.stringify({ run: i, loadMs, loadApi: loadApi.length, tabReturnMs: tabMs, spinner: sawSpinner, tabApi: api.length }));
}
fs.writeFileSync(new URL(`./${label}.json`, import.meta.url), JSON.stringify(results, null, 2));
const med = a => { const s = [...a].sort((x, y) => x - y); return s[Math.floor(s.length / 2)]; };
console.log(`== ${label} median loadMs=${med(results.map(r => r.loadMs))} tabReturnMs=${med(results.map(r => r.tabReturnMs))}`);
await browser.close();
