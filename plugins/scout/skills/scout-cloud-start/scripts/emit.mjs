// Portable Codex Cloud emitter. No SDK, checkout discovery, daemon, or filesystem state.
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";

function emit(phase) {
  const session = process.env.CODEX_THREAD_ID;
  const placeholder = process.env.OPENSCOUT_HUB_TOKEN;
  const status = new Map([["start", "running"], ["done", "ended"], ["failed", "ended"]]).get(phase);
  if (!status) throw new Error("Expected start, done, or failed.");
  if (!session || !/^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$/.test(session)) throw new Error("Missing or invalid CODEX_THREAD_ID.");
  if (!placeholder || /[\s\x00-\x1f\x7f]/.test(placeholder) || placeholder.length > 8192) {
    throw new Error("Configure OPENSCOUT_HUB_TOKEN as a destination-scoped HTTP network secret.");
  }
  let hub;
  try { hub = new URL(process.env.OPENSCOUT_HUB_URL ?? "https://hub.openscout.app"); } catch {}
  if (!hub || hub.protocol !== "https:" || hub.port || hub.username || hub.password || hub.search || hub.hash || hub.pathname !== "/") {
    throw new Error("OPENSCOUT_HUB_URL must be the approved HTTPS Hub origin on port 443.");
  }
  const eventId = "tier0-" + createHash("sha256").update(session + ":" + phase).digest("hex");
  const events = [{ eventId, kind: phase === "start" ? "session.upsert" : "session.status",
    ts: Date.now(), payload: { harness: "codex", host: "codex-cloud", source: "codex-cloud-tier0", status, phase } }];
  // Pass the proxy placeholder via stdin, not argv. Never echo peer response bodies.
  const { OPENSCOUT_HUB_TOKEN: unused, ...env } = process.env;
  const reply = spawnSync("curl", [
    "-q", "--silent", "--proto", "=https", "--connect-timeout", "3", "--max-time", "8", "--max-filesize", "16384",
    "--header", "@-", "--header", "Content-Type: application/json", "--data-binary", JSON.stringify({ events }),
    "--write-out", "\n%{http_code}", "--url", new URL("/v1/hub/sessions/" + encodeURIComponent(session) + "/events", hub).href,
  ], { env, input: "Authorization: Bearer " + placeholder + "\n", encoding: "utf8", timeout: 10000, maxBuffer: 32768 });
  if (reply.error || reply.status !== 0) throw new Error("Hub delivery not confirmed (curl, proxy, or network failure).");
  const end = reply.stdout.lastIndexOf("\n");
  const code = reply.stdout.slice(end + 1);
  if (!/^2[0-9]{2}$/.test(code)) throw new Error("Hub delivery not confirmed" + (/^[0-9]{3}$/.test(code) ? " (HTTP " + code + ")." : "."));
  let ack;
  try { ack = JSON.parse(reply.stdout.slice(0, end)); } catch {}
  if (!Array.isArray(ack?.eventIds) || !ack.eventIds.includes(eventId)) throw new Error("Hub did not acknowledge the event ID.");
  console.log("Session Hub acknowledged Tier 0 " + phase + ".");
}

try { emit(process.argv[2] ?? "start"); }
catch (error) { console.error(error.message); process.exitCode = 1; }
