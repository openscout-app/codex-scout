import test from "node:test";
import assert from "node:assert/strict";
import { execFile, execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, mkdirSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import * as http from "node:http";
import * as https from "node:https";
import { createConnection } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";

const run = promisify(execFile);
const start = fileURLToPath(new URL("./codex-cloud-start.sh", import.meta.url));
const emit = fileURLToPath(new URL("./codex-cloud-emit.mjs", import.meta.url));
const listen = srv => new Promise(resolve => srv.listen(0, "127.0.0.1", () => resolve(srv.address().port)));

test("real Node + curl from an empty scratch directory via the configured HTTPS proxy", async () => {
  const dir = mkdtempSync(join(tmpdir(), "scout-cloud-test-"));
  const cwd = join(dir, "workspace", "scratch");
  mkdirSync(cwd, { recursive: true });
  const host = "hub.example.test", cert = join(dir, "cert.pem"), key = join(dir, "key.pem");
  const cnf = join(dir, "test.cnf");
  const events = [];
  let ack = true, remoteCode = 200, tunnels = 0;
  let hub, proxy;
  try {
    writeFileSync(cnf, "[req]\ndistinguished_name=dn\nx509_extensions=ext\nprompt=no\n[dn]\nCN=" + host + "\n[ext]\nsubjectAltName=DNS:" + host + "\n");
    execFileSync("openssl", ["req", "-newkey", "rsa:2048", "-nodes", "-x509", "-days", "1", "-config", cnf, "-keyout", key, "-out", cert], { stdio: "ignore" });
    hub = https.createServer({ key: readFileSync(key), cert: readFileSync(cert) }, async (req, res) => {
      assert.equal(req.method, "POST");
      assert.equal(req.url, "/v1/hub/sessions/thread_123/events");
      assert.equal(req.headers.authorization, "Bearer dummy-placeholder");
      let text = "";
      for await (const chunk of req) text += chunk;
      const { events: [event] } = JSON.parse(text);
      events.push(event);
      res.writeHead(remoteCode).end(JSON.stringify({ eventIds: ack ? [event.eventId] : [], detail: "DO-NOT-PRINT" }));
    });
    const port = await listen(hub);
    proxy = http.createServer();
    proxy.on("connect", (req, socket, head) => {
      assert.equal(req.url, host + ":443");
      tunnels++;
      const upstream = createConnection(port, "127.0.0.1", () => {
        socket.write("HTTP/1.1 200 Connection established\r\n\r\n");
        if (head.length) upstream.write(head);
        socket.pipe(upstream).pipe(socket);
      });
      socket.on("error", () => upstream.destroy());
      upstream.on("error", () => socket.destroy());
    });
    const env = { PATH: process.env.PATH, HOME: dir, CODEX_THREAD_ID: "thread_123", OPENSCOUT_HUB_TOKEN: "dummy-placeholder",
      OPENSCOUT_HUB_URL: "https://" + host, CURL_CA_BUNDLE: cert, https_proxy: "http://127.0.0.1:" + await listen(proxy) };
    const opts = { cwd, env };
    const { stdout } = await run("bash", [start], opts);
    assert.match(stdout, /acknowledged Tier 0 start/);
    await run(process.execPath, [emit, "start"], opts);
    await run(process.execPath, [emit, "done"], opts);
    assert.equal(events[0].eventId, events[1].eventId);
    assert.notEqual(events[0].eventId, events[2].eventId);
    assert.deepEqual(events.map(e => e.payload.status), ["running", "running", "ended"]);
    ack = false;
    await assert.rejects(run(process.execPath, [emit, "failed"], opts), e => e.stderr.includes("did not acknowledge") && !e.stderr.includes("DO-NOT-PRINT"));
    remoteCode = 403;
    await assert.rejects(run(process.execPath, [emit], opts), e => e.stderr.includes("HTTP 403") && !e.stderr.includes(env.OPENSCOUT_HUB_TOKEN));
    for (const override of [{ OPENSCOUT_HUB_URL: "http://unapproved.test" }, { OPENSCOUT_HUB_TOKEN: "" }, { CODEX_THREAD_ID: "../other" }]) {
      await assert.rejects(run(process.execPath, [emit], { ...opts, env: { ...env, ...override } }));
    }
    assert.equal(tunnels, 5);
    assert.deepEqual(readdirSync(cwd), []);
  } finally {
    if (proxy) await new Promise(r => proxy.close(r));
    if (hub) await new Promise(r => hub.close(r));
    rmSync(dir, { recursive: true, force: true });
  }
});
