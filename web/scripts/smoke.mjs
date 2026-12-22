import {chromium} from "playwright";
import {serve} from "./serve.mjs";
import assert from "node:assert/strict";


const server = process.env.DEMO_URL ? null : await serve(0);
const url = process.env.DEMO_URL || "http://127.0.0.1:" + server.address().port + "/app-mm-uom-explorer/";
let browser, page;
try {
  browser = await chromium.launch();
  page = await browser.newPage({viewport: {width: 1600, height: 1000}});
  const failures = [];
  page.on("pageerror", error => failures.push(error.message));
  page.on("console", msg => {
    if (msg.type() === "error") console.error(msg.text().slice(0, 400));
  });
  page.on("request", req => {
    if (req.method() === "POST") failures.push("Unexpected network POST " + req.url());
  });
  const click = name => page.getByRole("button", {name, exact: true}).first().click();
  const visible = text => page.getByText(text, {exact: false}).first().waitFor({timeout: 90000});
  await page.goto(url, {waitUntil: "domcontentloaded"});
  await visible("Converted: 2.080 BOX");
  const first = page.getByRole("textbox").first();
  await first.fill("36");
  await click("Convert");
  await visible("Converted: 3.000 BOX");
  await first.fill("invalid");
  await click("Convert");
  await visible("No results");
  await click("Example");
  await visible("Converted: 2.080 BOX");
  assert.deepEqual(failures, []);
  console.log(url, "sample, edit, invalid input and reset passed");
} catch (error) {
  console.error(await page?.locator("body").innerText({timeout: 3000}).catch(() => ""));
  throw error;
} finally {
  await browser?.close();
  server?.close();
}
