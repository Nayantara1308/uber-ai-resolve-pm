import { chromium } from "playwright-core";
import { spawn } from "node:child_process";
import assert from "node:assert/strict";
const hosted = process.argv.includes("--hosted");
const apiPort = "8116",
  webPort = "3116";
const apiUrl = "http://127.0.0.1:" + apiPort;
const journey = performance.now();
const api = spawn(
  "python",
  [
    "-B",
    "-m",
    "uvicorn",
    hosted ? "tests_live:app" : "backend.preview:app",
    "--app-dir",
    "tests",
    "--host",
    "127.0.0.1",
    "--port",
    apiPort,
  ],
  { cwd: "..", windowsHide: true, stdio: "inherit" },
);
const web = spawn(
  process.execPath,
  [
    "node_modules/next/dist/bin/next",
    "start",
    "-H",
    "127.0.0.1",
    "-p",
    webPort,
  ],
  {
    windowsHide: true,
    stdio: "inherit",
    env: {
      ...process.env,
      NEXT_TELEMETRY_DISABLED: "1",
      RESOLVE_API: apiUrl,
    },
  },
);
let browser;
try {
  browser = await chromium.launch({ channel: "msedge", headless: true });
  const p = await browser.newPage({ viewport: { width: 390, height: 844 } });
  p.setDefaultTimeout(hosted ? 85000 : 8000);
  if (hosted)
    p.on("response", (r) => {
      if (r.url().endsWith("/workspace"))
        console.log(
          "API status",
          r.status(),
          r.headers()["server-timing"] || "",
        );
    });
  const errors = [];
  p.on("request", (r) => {
    if (r.url().endsWith("/workspace")) console.log("API requested");
  });
  p.on("requestfailed", (r) => {
    if (r.url().endsWith("/workspace")) console.log("API request failed");
  });
  p.on("pageerror", (e) => errors.push(e.message));
  for (let n = 0; n < 40; n++) {
    if (api.exitCode !== null || web.exitCode !== null)
      throw Error("Preview failed to start");
    try {
      await fetch(apiUrl + "/");
      if (api.exitCode !== null) throw Error("API port occupied");
      const start = performance.now();
      await p.goto("http://127.0.0.1:" + webPort);
      await p.getByText("Continue to demo").waitFor();
      console.log("Initial ms", Math.round(performance.now() - start));
      break;
    } catch {
      await new Promise((r) => setTimeout(r, 250));
    }
  }
  let start = performance.now();
  const click = (name) => {
    start = performance.now();
    return p.getByRole("button", { name }).first().click();
  };
  const screen = async (name) => {
    await p.getByRole("heading", { name }).first().waitFor();
    await p.evaluate(() => document.fonts.ready);
    const elapsed = Math.round(performance.now() - start);
    const width = p.viewportSize().width;
    for (const size of new Set([width, 375, 1024, 1440])) {
      await p.setViewportSize({ width: size, height: 844 });
      assert.equal(await p.locator("main").count(), 1);
      assert.equal(await p.locator("h1").count(), 1);
      assert(
        await p.evaluate(() =>
          [...document.querySelectorAll("button,input,select,textarea")].every(
            (el) =>
              el.hasAttribute("aria-label") ||
              el.labels?.length ||
              el.textContent.trim(),
          ),
        ),
        "Unlabelled control",
      );
      assert(
        await p.evaluate(
          () => document.documentElement.scrollWidth <= innerWidth,
        ),
        name + " overflow at " + size,
      );
    }
    await p.setViewportSize({ width, height: 844 });
    assert(
      await p.evaluate(
        () => document.documentElement.scrollWidth <= innerWidth,
      ),
      name + " overflow",
    );
    console.log(name, "ms since button", elapsed);
  };
  await screen("Uber AI Resolve");
  await p.keyboard.press("Tab");
  assert(
    await p.evaluate(() => document.activeElement?.matches("input,button")),
  );
  let release;
  const hold = new Promise((resolve) => {
    release = resolve;
  });
  await p.route(
    "**/api/workspace",
    async (route) => {
      await hold;
      await route.fulfill({ status: 503, body: "" });
    },
    { times: 1 },
  );
  await click("Continue to demo");
  await p.getByText("Loading workspace…").waitFor();
  assert(
    await p.evaluate(
      () =>
        document.querySelector(".disclose").getBoundingClientRect().bottom <=
        document.querySelector(".progress").getBoundingClientRect().top,
    ),
  );
  release();
  await p.getByText(/Workspace unavailable/).waitFor();
  await click("Dismiss");
  await click("Continue to demo");
  await screen(/Good (morning|afternoon|evening)/);
  await click("Trips");
  await screen("Trip Details & Payments");
  await p.getByText("₹684", { exact: true }).waitFor();
  await click("Open support case");
  await screen("AI Support");
  if (hosted) {
    const geometry = await p.evaluate(() => {
      const action = [...document.querySelectorAll("button")].find((el) =>
        el.textContent.includes("Check this charge"),
      );
      return (
        action.getBoundingClientRect().bottom <=
        document.querySelector("form").getBoundingClientRect().top
      );
    });
    assert(geometry, "Composer overlaps action");
  }
  if (hosted) {
    assert.equal(
      await p.evaluate(() => document.cookie.includes("resolve_session")),
      false,
    );
    await click("Check this charge");
    await p.getByText("Proposed simulation").waitFor();
    console.log("AI ms", Math.round(performance.now() - start));
    await click("Confirm simulated refund");
    await p.getByText("Simulated refund completed").waitFor();
  } else await click("View case status");
  await screen("Resolution & Case Status");
  await click("Back to dashboard");
  await click("All cases");
  await p.getByText(/Case #UAR-84926/).click();
  await screen("Resolution & Case Status");
  await click("Back to dashboard");
  await click("Switch demo role");
  await p.getByText("Support Agent", { exact: true }).click();
  await click("Continue to demo");
  await screen("Support Operations Dashboard");
  await click(/UAR-84935/);
  await screen(/Case #UAR-84935/);
  await click("Back");
  await p.setViewportSize({ width: 1440, height: 900 });
  await click("Financial Queue");
  await p.getByRole("searchbox").fill("no-match");
  await p.getByText("No cases match this filter.").waitFor();
  await p.getByRole("searchbox").fill("84927");
  await click("Investigate");
  await screen(/Case #UAR-84927/);
  await click("Back");
  await click("Switch demo role");
  await p.getByText("Administrator", { exact: true }).click();
  await click("Continue to demo");
  await click("Product Analytics");
  await screen("Product Analytics Dashboard");
  if (hosted) {
    await p.getByLabel("History period").selectOption("7");
    await p.getByText(/No historical contacts/).waitFor();
    await p.getByLabel("History period").selectOption("30");
    await p.getByText(/70\/92/).waitFor();
  }
  await p.getByText("₹6,47,500", { exact: true }).waitFor();
  await p.getByText("4,550", { exact: true }).waitFor();
  await p.getByText("5,450", { exact: true }).waitFor();
  await p.getByLabel("AI cost per attempt (₹)").fill("150");
  await p.getByText("₹-3,67,500", { exact: true }).waitFor();
  await p.getByLabel("Monthly cases").fill("0");
  await p.getByText("₹0", { exact: true }).first().waitFor();
  await p.getByLabel("Eligibility (%)").fill("101");
  await p.getByRole("alert").filter({ hasText: "Enter nonnegative" }).waitFor();
  await p.setViewportSize({ width: 360, height: 800 });
  await screen("Product Analytics Dashboard");
  await click("AI Evaluation");
  await screen("AI Evaluation Dashboard");
  if (hosted) await p.getByText("Intent accuracy", { exact: true }).waitFor();
  if (!hosted)
    assert.equal(
      await p.getByText("Not yet evaluated", { exact: true }).count(),
      4,
    );
  console.log(
    "Walkthrough including startup ms",
    Math.round(performance.now() - journey),
  );
  if (hosted) {
    await click("Switch demo role");
    await click("End private session");
    await p
      .getByRole("button", { name: "End private session" })
      .waitFor({ state: "hidden" });
    assert(
      !(await p.context().cookies()).some((c) => c.name.startsWith("resolve_")),
    );
  }
  assert.deepEqual(errors, []);
  console.log("Preview checks passed");
} finally {
  await browser?.close();
  api.kill();
  web.kill();
}
