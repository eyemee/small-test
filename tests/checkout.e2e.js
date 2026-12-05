// End-to-end checks for the checkout coupon flow, run in iPhone emulation.
// Note: this is Chromium with iPhone viewport/touch/UA, not WebKit. Engine-level
// compatibility is guarded separately by `npm run lint:compat` and tests/parse-compat.js.
const assert = require('assert');
const { chromium, devices } = require('playwright');

process.env.PORT = process.env.PORT || '3124';
const server = require('../server');
const URL = `http://localhost:${process.env.PORT}/`;

async function freshPage(browser) {
  const ctx = await browser.newContext({ ...devices['iPhone 13'] });
  const page = await ctx.newPage();
  page.errors = [];
  page.on('pageerror', (e) => page.errors.push(e.message));
  let navigations = 0;
  page.on('framenavigated', () => navigations++);
  await page.goto(URL);
  page.navigations = () => navigations - 1; // ignore initial load
  return page;
}

const cases = {
  'totals render with thousands separators': async (page) => {
    assert.strictEqual(await page.textContent('#subtotal'), '$1,338.50');
    assert.strictEqual(await page.textContent('#total'), '$1,338.50');
  },
  'valid percent coupon applies discount (tap)': async (page) => {
    await page.fill('#coupon-code', 'save10');
    await page.tap('#apply-coupon');
    await page.waitForSelector('#coupon-msg.success');
    assert.strictEqual(await page.textContent('#discount'), '-$133.85');
    assert.strictEqual(await page.textContent('#total'), '$1,204.65');
  },
  'valid fixed coupon applies via keyboard Go/Enter': async (page) => {
    await page.fill('#coupon-code', 'WELCOME5');
    await page.press('#coupon-code', 'Enter');
    await page.waitForSelector('#coupon-msg.success');
    assert.strictEqual(await page.textContent('#total'), '$1,333.50');
  },
  'unknown coupon shows an error, total unchanged': async (page) => {
    await page.fill('#coupon-code', 'NOPE');
    await page.tap('#apply-coupon');
    await page.waitForSelector('#coupon-msg.error');
    assert.strictEqual(await page.textContent('#coupon-msg'), 'Coupon not found');
    assert.strictEqual(await page.textContent('#total'), '$1,338.50');
  },
  'empty coupon shows a prompt': async (page) => {
    await page.tap('#apply-coupon');
    assert.strictEqual(await page.textContent('#coupon-msg'), 'Enter a coupon code.');
  },
};

(async () => {
  const browser = await chromium.launch();
  let failed = 0;
  for (const [name, fn] of Object.entries(cases)) {
    const page = await freshPage(browser);
    try {
      await fn(page);
      // The original bug's symptom: no JS handler -> native form submit reloads the page.
      assert.strictEqual(page.navigations(), 0, 'form submit must not reload the page');
      assert.deepStrictEqual(page.errors, [], 'no uncaught page errors');
      console.log(`  ✓ ${name}`);
    } catch (e) {
      failed++;
      console.log(`  ✗ ${name}\n    ${e.message}`);
    }
    await page.context().close();
  }
  await browser.close();
  server.close();
  console.log(failed ? `\n${failed} failed` : `\nall ${Object.keys(cases).length} passed`);
  process.exit(failed ? 1 : 0);
})();
