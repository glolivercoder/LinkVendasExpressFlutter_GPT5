import { chromium } from 'playwright';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const portsToTry = [5173, 5174, 3000, 8080];
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const outDir = path.join(__dirname, 'artifacts');

async function ensureDirs() {
  await fs.mkdir(outDir, { recursive: true });
  await fs.mkdir(path.join(outDir, 'screens'), { recursive: true });
  await fs.mkdir(path.join(outDir, 'logs'), { recursive: true });
}

async function ping(url, ms = 1500) {
  const controller = new AbortController();
  const id = setTimeout(() => controller.abort(), ms);
  try {
    const res = await fetch(url, { signal: controller.signal });
    return res.ok;
  } catch (_) {
    return false;
  } finally {
    clearTimeout(id);
  }
}

async function findBaseUrl() {
  const envUrl = process.env.BASE_URL;
  if (envUrl && (await ping(envUrl))) return envUrl.endsWith('/') ? envUrl : envUrl + '/';
  for (const port of portsToTry) {
    const url = `http://localhost:${port}/`;
    if (await ping(url)) return url;
  }
  throw new Error('Servidor de desenvolvimento não encontrado nas portas: ' + portsToTry.join(', '));
}

async function run() {
  await ensureDirs();
  const baseUrl = process.env.BASE_URL ? (process.env.BASE_URL.endsWith('/') ? process.env.BASE_URL : process.env.BASE_URL + '/') : await findBaseUrl();
  await fs.writeFile(path.join(outDir, 'base_url.txt'), baseUrl);

  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await context.newPage();

  const logStream = await fs.open(path.join(outDir, 'logs', 'console.log'), 'w');
  const netStream = await fs.open(path.join(outDir, 'logs', 'network.log'), 'w');
  page.on('console', async (msg) => {
    await logStream.write(`[${new Date().toISOString()}] ${msg.type()}: ${msg.text()}\n`);
  });
  page.on('request', async (req) => {
    await netStream.write(`REQ ${req.method()} ${req.url()}\n`);
  });
  page.on('response', async (res) => {
    await netStream.write(`RES ${res.status()} ${res.url()}\n`);
  });

  // Home/Dashboard
  await page.goto(baseUrl, { waitUntil: 'networkidle' });
  await page.screenshot({ path: path.join(outDir, 'screens', 'home.png'), fullPage: true });

  // Tenta login se existir formulário
  const user = process.env.E2E_USER || 'admin';
  const pass = process.env.E2E_PASS || 'admin123';
  try {
    const userSelectors = [
      'input[name="user"],input[name="username"],input[name="email"],input[type="email"]',
      'input[placeholder*="user" i],input[placeholder*="login" i],input[placeholder*="email" i]',
    ];
    const passSelectors = [
      'input[type="password"]',
      'input[name="password"]',
      'input[placeholder*="senha" i],input[placeholder*="password" i]'
    ];
    let filled = false;
    for (const us of userSelectors) {
      const u = await page.$(us);
      if (u) {
        await u.fill(user);
        for (const ps of passSelectors) {
          const p = await page.$(ps);
          if (p) {
            await p.fill(pass);
            filled = true;
            break;
          }
        }
        if (filled) break;
      }
    }
    if (filled) {
      const loginButtons = [
        'button:has-text("Entrar"),button:has-text("Login"),button:has-text("Acessar"),button:has-text("Sign in")',
        'input[type="submit"]',
      ];
      let clicked = false;
      for (const sel of loginButtons) {
        const btn = await page.$(sel);
        if (btn) { await btn.click(); clicked = true; break; }
      }
      if (!clicked) {
        // tenta submit via Enter
        await page.keyboard.press('Enter');
      }
      await page.waitForTimeout(700);
      await page.screenshot({ path: path.join(outDir, 'screens', 'after-login.png'), fullPage: true });
    }
  } catch (e) {
    await (await fs.open(path.join(outDir, 'logs', 'console.log'), 'a')).write(`LOGIN WARN ${e.toString()}\n`);
  }

  // Coleta todos os links internos da página inicial
  const hrefs = new Set();
  const anchors = await page.$$eval('a[href]', (as) => as.map((a) => a.getAttribute('href')));
  for (const href of anchors) {
    if (!href) continue;
    if (href.startsWith('http') && !href.startsWith(baseUrl)) continue;
    const norm = href.startsWith('http') ? href : (href.startsWith('/') ? new URL(href, baseUrl).href : new URL('/' + href, baseUrl).href);
    hrefs.add(norm);
  }

  // Rotas candidatas conhecidas (fallback)
  const known = ['/', '/inventory', '/estoque', '/sales', '/vendas', '/suppliers', '/fornecedores', '/market', '/marketplaces', '/config', '/dashboard'];
  for (const k of known) {
    hrefs.add(new URL(k, baseUrl).href);
  }

  // Visitar cada rota candidata e capturar screenshot
  let idx = 1;
  for (const url of Array.from(hrefs).slice(0, 40)) {
    try {
      await page.goto(url, { waitUntil: 'domcontentloaded' });
      await page.waitForTimeout(400);
      const safe = url.replace(baseUrl, '').replace(/[^a-z0-9]+/gi, '-').replace(/^-+|-+$/g, '') || 'root';
      await page.screenshot({ path: path.join(outDir, 'screens', `${String(idx).padStart(2, '0')}-${safe}.png`), fullPage: true });
      idx += 1;
    } catch (e) {
      await (await fs.open(path.join(outDir, 'logs', 'console.log'), 'a')).write(`NAV ERR ${url} ${e.toString()}\n`);
    }
  }

  // Tentar alternar tema se existir
  const themeBtns = [
    '[aria-label*="tema" i],[aria-label*="theme" i]',
    'button:has-text("Tema"),button:has-text("Theme"),button:has-text("Dark"),button:has-text("Light")'
  ];
  for (const sel of themeBtns) {
    const b = await page.$(sel);
    if (b) {
      try {
        await b.click();
        await page.waitForTimeout(300);
        await page.screenshot({ path: path.join(outDir, 'screens', 'theme-toggle.png'), fullPage: true });
        break;
      } catch {}
    }
  }

  // Clicar explicitamente nos itens de menu por texto
  const menus = ['Dashboard', 'Estoque', 'Vendas', 'Fornecedores', 'Market', 'Marketplaces', 'Config'];
  for (const m of menus) {
    try {
      const el = page.getByRole('link', { name: new RegExp(m, 'i') });
      await el.click({ timeout: 500 });
      await page.waitForTimeout(300);
    } catch {
      try {
        await page.getByText(new RegExp(m, 'i')).first().click({ timeout: 500 });
        await page.waitForTimeout(300);
      } catch {}
    }
    const safe = m.toLowerCase().replace(/[^a-z0-9]+/g, '-');
    await page.screenshot({ path: path.join(outDir, 'screens', `menu-${safe}.png`), fullPage: true });
  }

  // Tenta navegar por itens comuns do app: Estoque / Vendas
  const candidates = ['Estoque', 'Vendas', 'Fornecedores', 'Market', 'Config', 'Dashboard'];
  for (const label of candidates) {
    try {
      const el = page.getByText(label, { exact: false });
      await el.first().click({ timeout: 1000 });
      await page.waitForTimeout(400);
      const safe = label.toLowerCase().replace(/[^a-z0-9]+/g, '-');
      await page.screenshot({ path: path.join(outDir, 'screens', `${safe}.png`), fullPage: true });
    } catch (_) {
      // ignora se não existir
    }
  }

  await browser.close();
  await logStream.close();
  await netStream.close();
  console.log('E2E concluído. Artefatos em ./e2e/artifacts');
}

run().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});


