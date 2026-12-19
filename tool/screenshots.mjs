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

async function type(page, label, value) {
  const candidates = [page.getByRole("textbox", { name: label }), page.getByLabel(label)];
  for (const c of candidates) {
    if ((await c.count()) > 0) {
      await c.first().click({ force: true });
      await wait(300);
      await page.keyboard.press("Control+A");
      await page.keyboard.type(value, { delay: 15 });
      await wait(300);
      return true;
    }
  }
  console.log("field not found:", label);
  return false;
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
  if (loginShot) await shot(page, loginShot);
  await type(page, /Email or Username/, email);
  await type(page, /Password/, password);
  await tap(page, /^Login$/);
  await wait(4000);
  await enableSemantics(page);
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
  await tap(page, /Open navigation menu/);
  await shot(page, "04_navigation_drawer");
  await page.keyboard.press("Escape");
  await wait(800);
});

await step("companies", async () => {
  await go(page, "/companies");
  await shot(page, "05_companies");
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
  await type(page, /Company Name/, "Copperbelt Ridge Mining Ltd");
  await type(page, /Quantity Produced/, "3200");
  await type(page, /Market Price/, "9100");
  await shot(page, "11_revenue_prediction_form");
  await tap(page, /Run Prediction/);
  await wait(2500);
  await shot(page, "12_revenue_prediction_result");
});

await step("fraud detection", async () => {
  await go(page, "/predictions/fraud");
  await type(page, /Company Name/, "Solwezi Cobalt Ltd");
  await type(page, /Quantity Produced/, "180");
  await type(page, /Market Price/, "36000");
  await type(page, /Total Value/, "6480000");
  await type(page, /Expected Royalty/, "518400");
  await type(page, /Actual Royalty/, "310000");
  await tap(page, /Analyze for Fraud/);
  await wait(2500);
  await shot(page, "13_fraud_detection_result");
});

await step("forecast", async () => {
  await go(page, "/forecast");
  await shot(page, "14_forecast_form");
  await tap(page, /Generate|Run|Forecast/);
  await wait(3000);
  await shot(page, "15_forecast_result");
});

await step("analytics", async () => {
  await go(page, "/analytics/reports");
  await wait(1500);
  await shot(page, "16_analytics_royalties");
  await tap(page, /^Revenue/);
  await shot(page, "17_analytics_revenue");
  await tap(page, /^Fraud Detection/);
  await shot(page, "18_analytics_fraud");
});

await step("users", async () => {
  await go(page, "/admin/users");
  await shot(page, "19_user_management");
});

await step("profile", async () => {
  await go(page, "/profile");
  await shot(page, "20_profile");
});

await step("settings", async () => {
  await go(page, "/settings");
  await shot(page, "21_settings");
});

await adminCtx.close();

// The other three roles each get their own dashboard
for (const [role, n] of [["regulator", 22], ["analyst", 23], ["inspector", 24]]) {
  await step(role, async () => {
    const ctx = await phone();
    const p = await login(ctx, `demo.${role}@zmis.test`);
    await shot(p, `${n}_${role}_dashboard`);
    await ctx.close();
  });
}

await browser.close();
