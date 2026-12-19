// Screenshots of every page of the ZMIS Flutter web build, driven through
// Flutter's accessibility tree against a running API seeded by backend/seed_demo.py.
// Usage: DEMO_PASSWORD=... node tool/screenshots.mjs http://localhost:8080 docs/screenshots
import { chromium } from "playwright";

const [base, out] = process.argv.slice(2);
const password = process.env.DEMO_PASSWORD || "DemoPass123";
const wait = (ms) => new Promise((r) => setTimeout(r, ms));

async function enableSemantics(page) {
  await page.evaluate(() => {
    const p = document.querySelector("flt-semantics-placeholder");
    if (p) p.click();
  });
  await wait(1200);
}

async function shot(page, name) {
  await wait(800);
  await page.screenshot({ path: `${out}/${name}.png` });
  console.log("saved", name);
}

// Scrolls the Flutter view (the canvas does not scroll with the DOM).
async function scrollDown(page, px = 900) {
  await page.mouse.move(206, 500);
  await page.mouse.wheel(0, px);
  await wait(1200);
}

async function tap(page, pattern) {
  const candidates = [
    page.getByRole("button", { name: pattern }),
    page.getByRole("tab", { name: pattern }),
    page.getByText(pattern),
    page.getByLabel(pattern),
  ];
  for (const c of candidates) {
    if ((await c.count()) > 0) {
      await c.first().click({ force: true });
      await wait(2000);
      return true;
    }
  }
  console.log("not found:", pattern);
  return false;
}

async function dumpInputs(page, tag) {
  const info = await page.evaluate(() =>
    [...document.querySelectorAll("input, textarea, [role=textbox]")].map((e) =>
      [e.tagName, e.getAttribute("aria-label"), e.getAttribute("placeholder"), e.type, e.closest("[aria-label]")?.getAttribute("aria-label")].join("|"),
    ),
  );
  console.log(`inputs at ${tag}:`, JSON.stringify(info));
  const labels = await page.evaluate(() =>
    [...document.querySelectorAll("flt-semantics [aria-label], flt-semantics span, flt-semantics [role]")]
      .slice(0, 60)
      .map((e) => `${e.getAttribute("role") || e.tagName}:${(e.getAttribute("aria-label") || e.textContent || "").slice(0, 40)}`),
  );
  console.log(`semantics at ${tag}:`, JSON.stringify(labels));
}

// Focuses the text field whose accessibility label is `label` (falls back to the
// n-th field on the page), then types `value` into it.
async function type(page, label, value, index) {
  let field = page.locator(`input[aria-label="${label}"], textarea[aria-label="${label}"]`);
  if ((await field.count()) === 0 && index !== undefined) field = page.locator("input, textarea").nth(index);
  if ((await field.count()) === 0) {
    console.log("field not found:", label);
    return false;
  }
  field = field.first();
  await field.click({ force: true });
  await wait(400);
  let focused = await field.evaluate((el) => document.activeElement === el);
  if (!focused) {
    await field.focus();
    await wait(400);
    focused = await field.evaluate((el) => document.activeElement === el);
  }
  await page.keyboard.press("Control+A");
  await page.keyboard.type(value, { delay: 20 });
  await wait(400);
  console.log(`typed into "${label}" focused=${focused}`);
  return true;
}

// Pushes a named route the same way a deep link would.
async function go(page, route) {
  await page.evaluate((r) => {
    window.location.hash = "#" + r;
  }, route);
  await wait(3500);
  await enableSemantics(page);
}

async function login(context, email, loginShot) {
  const page = await context.newPage();
  page.on("pageerror", (e) => console.log("page error:", e.message));
  await page.goto(base, { waitUntil: "networkidle" });
  await wait(5000);
  await enableSemantics(page);
  if (loginShot) {
    await shot(page, loginShot);
    await dumpInputs(page, "login");
  }
  await type(page, "Enter your email or username", email, 0);
  await type(page, "Enter your password", password, 1);
  await tap(page, /^Login$/);
  await wait(4000);
  await enableSemantics(page);
  console.log("after login url:", page.url());
  return page;
}

async function step(name, fn) {
  try {
    await fn();
  } catch (e) {
    console.log(`step ${name} failed:`, e.message);
  }
}

const browser = await chromium.launch();
const phone = () => browser.newContext({ viewport: { width: 412, height: 915 }, deviceScaleFactor: 2 });

// Register screen, before anyone signs in
await step("register", async () => {
  const ctx = await phone();
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: "networkidle" });
  await wait(5000);
  await enableSemantics(page);
  await tap(page, /Register|Sign up|Create account/i);
  await shot(page, "02_register");
  await ctx.close();
});

// Administrator: the full tour
const adminCtx = await phone();
const page = await login(adminCtx, "demo.admin@zmis.test", "01_login");

await step("admin dashboard", async () => shot(page, "03_admin_dashboard"));

await step("drawer", async () => {
  (await tap(page, /Open navigation menu/)) || (await page.mouse.click(28, 28), await wait(1500));
  await shot(page, "04_navigation_drawer");
  await page.keyboard.press("Escape");
  await wait(800);
});

await step("companies", async () => {
  await go(page, "/companies");
  await shot(page, "05_companies");
  await dumpInputs(page, "companies");
  await tap(page, /Copperbelt Ridge Mining/);
  await shot(page, "06_company_detail");
});

await step("create company", async () => {
  await go(page, "/companies/create");
  await shot(page, "07_register_company");
});

await step("reports", async () => {
  await go(page, "/reports");
  await shot(page, "08_production_reports");
  const opened =
    (await tap(page, /Kafue Valley Minerals/)) || (await tap(page, /Copperbelt Ridge Mining/));
  if (opened) await shot(page, "09_report_detail");
});

await step("create report", async () => {
  await go(page, "/reports/create");
  await shot(page, "10_submit_report");
});

await step("revenue prediction", async () => {
  await go(page, "/predictions/revenue");
  await dumpInputs(page, "revenue");
  await type(page, "e.g., Kansanshi Mining", "Copperbelt Ridge Mining Ltd", 0);
  await type(page, "e.g., 250.5", "450", 1);
  await type(page, "e.g., 8500", "9100", 2);
  await shot(page, "11_revenue_prediction_form");
  await scrollDown(page);
  await tap(page, /Run Prediction/);
  await wait(2500);
  await shot(page, "12_revenue_prediction_result");
});

await step("fraud detection", async () => {
  await go(page, "/predictions/fraud");
  await dumpInputs(page, "fraud");
  await type(page, "e.g., Kansanshi Mining", "Solwezi Cobalt Ltd", 0);
  await type(page, "e.g., 120.5", "180", 1);
  await type(page, "e.g., 8500", "36000", 2);
  await type(page, "Enter amount paid", "310000", 5);
  await wait(800);
  await shot(page, "13_fraud_detection_form");
  await scrollDown(page);
  await tap(page, /Analyze for Fraud/);
  await wait(2500);
  await shot(page, "14_fraud_detection_result");
});

await step("forecast", async () => {
  await go(page, "/forecast");
  await shot(page, "15_forecast_form");
  await tap(page, /Generate|Run|Forecast/);
  await wait(3000);
  await shot(page, "16_forecast_result");
});

await step("analytics", async () => {
  await go(page, "/analytics/reports");
  await wait(1500);
  await shot(page, "17_analytics_royalties");
  await tap(page, /^Revenue/);
  await shot(page, "18_analytics_revenue");
  await tap(page, /^Fraud Detection/);
  await shot(page, "19_analytics_fraud");
});

await step("users", async () => {
  await go(page, "/admin/users");
  await shot(page, "20_user_management");
});

await step("profile", async () => {
  await go(page, "/profile");
  await shot(page, "21_profile");
});

await step("settings", async () => {
  await go(page, "/settings");
  await shot(page, "22_settings");
});

await adminCtx.close();

// The other three roles each get their own dashboard
for (const [role, n] of [["regulator", 23], ["analyst", 24], ["inspector", 25]]) {
  await step(role, async () => {
    const ctx = await phone();
    const p = await login(ctx, `demo.${role}@zmis.test`);
    await shot(p, `${n}_${role}_dashboard`);
    await ctx.close();
  });
}

// Light theme: the same app with the Dark Mode switch turned off
await step("light theme", async () => {
  const ctx = await phone();
  await ctx.addInitScript(() => localStorage.setItem("flutter.dark_mode", "false"));
  const p = await login(ctx, "demo.admin@zmis.test", "26_light_login");
  await shot(p, "27_light_admin_dashboard");
  await go(p, "/companies");
  await shot(p, "28_light_companies");
  await go(p, "/analytics/reports");
  await wait(1500);
  await tap(p, /^Revenue/);
  await shot(p, "29_light_analytics");
  await go(p, "/settings");
  await shot(p, "30_light_settings");
  await ctx.close();
});

await browser.close();
