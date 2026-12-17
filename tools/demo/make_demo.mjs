// node tools/demo/make_demo.mjs [demo|merge|split|sweep]: draws scene.html state by state in headless Edge and makes
// public/img/<name>*.webp (moving pictures, wide and narrow, with a still of each). Needs Python with Pillow.
import { createServer } from "node:http";
import { readFile, mkdtemp, rm, writeFile, mkdir } from "node:fs/promises";
import { spawn, spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join, extname } from "node:path";
import { fileURLToPath } from "node:url";

const [, self, scene, size] = process.argv, SIZES = { wide: [1120, 560], narrow: [560, 700] };
if (!size) { // each picture gets a browser of its own: a second tab in the same one isn't always redrawn
  for (const s of scene ? [scene] : ["demo", "merge", "split", "sweep"])
    for (const w of Object.keys(SIZES)) if (spawnSync(process.execPath, [self, s, w], { stdio: "inherit" }).status) process.exit(1);
  process.exit(0);
}
const [width, height] = SIZES[size], name = scene + (size === "narrow" ? "-narrow" : "");

const root = new URL("../../", import.meta.url), work = await mkdtemp(join(tmpdir(), "dsdemo-"));
const types = { ".html": "text/html; charset=utf-8", ".js": "text/javascript", ".webp": "image/webp", ".woff2": "font/woff2" };
const server = createServer(async (q, r) => {
  try {
    const p = new URL(q.url, "http://x").pathname.slice(1), body = await readFile(new URL(p, root));
    r.writeHead(200, { "Content-Type": types[extname(p)] || "text/plain" }).end(body);
  } catch { r.writeHead(404).end(); }
}).listen(0, "127.0.0.1");
await new Promise((ok) => server.on("listening", ok));
const edge = spawn("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
  ["--headless=new", "--remote-debugging-port=0", "--no-first-run", "--user-data-dir=" + join(work, "profile"), "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
const address = await new Promise((ok) => { let s = ""; edge.stderr.on("data", (d) => { const m = /ws:\S+/.exec(s += d); if (m) ok(m[0]); }); });
process.on("uncaughtException", (e) => { console.error(e); edge.kill(); process.exit(1); });
const ws = new WebSocket(address);
await new Promise((ok) => ws.addEventListener("open", ok));
let id = 0, session;
const waiting = new Map();
ws.addEventListener("message", (e) => {
  const m = JSON.parse(e.data), w = waiting.get(m.id);
  if (w) { waiting.delete(m.id); m.error ? w[1](new Error(m.error.message)) : w[0](m.result); }
});
const send = (method, params = {}) => new Promise((ok, no) => { waiting.set(++id, [ok, no]); setTimeout(() => no(new Error(method + " got no answer")), 30000).unref(); ws.send(JSON.stringify({ id, method, params, sessionId: session })); });
const run = async (expression) => {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text);
  return r.result.value;
};

const { targetId } = await send("Target.createTarget", { url: "about:blank" });
session = (await send("Target.attachToTarget", { targetId, flatten: true })).sessionId;
await send("Page.enable");
await send("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: 1.25, mobile: false });
await send("Page.navigate", { url: `http://127.0.0.1:${server.address().port}/tools/demo/scene.html?${scene}` });
await new Promise((ok) => setTimeout(ok, 900));
await run("document.fonts.ready.then(() => 1)");
const dir = join(work, name), times = [];
await mkdir(dir);
const total = await run("frames.length");
let last = "";
for (let i = 0; i < total; i++) {
  times.push(await run(`show(${i}).catch(() => new Promise((ok) => setTimeout(ok, 500)).then(() => show(${i})))`)); // a picture sometimes fails to load once
  let data = last;
  for (let t = 0; t < 10 && data === last; t++) { // the browser can still be showing the state before
    if (t) await new Promise((ok) => setTimeout(ok, 150));
    data = (await send("Page.captureScreenshot", { format: "png" })).data;
  }
  last = data;
  await writeFile(join(dir, String(i).padStart(4, "0") + ".png"), Buffer.from(data, "base64"));
}
await writeFile(join(dir, "times.json"), JSON.stringify({ times, still: await run("stillAt") }));
const out = spawnSync("python", ["-I", fileURLToPath(new URL("to_webp.py", import.meta.url)), dir, fileURLToPath(new URL("public/img/" + name, root))], { encoding: "utf8" });
console.log(name + ":", (out.stdout + out.stderr).trim());
if (out.status) process.exitCode = 1;
session = undefined;
send("Browser.close").catch(() => {});
await new Promise((ok) => edge.on("exit", ok));
server.close();
await rm(work, { recursive: true, force: true, maxRetries: 5, retryDelay: 300 }).catch(() => {});
