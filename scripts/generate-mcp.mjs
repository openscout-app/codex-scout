// The MCP working directory belongs to the user. Package the launcher as a
// fixed argument so it never resolves a script relative to that directory.
import { readFileSync, writeFileSync } from "node:fs";

const file = new URL("../plugins/scout/.mcp.json", import.meta.url);
const launcher = readFileSync(new URL("../plugins/scout/scripts/run-scout-mcp.sh", import.meta.url), "utf8");
const config = { mcpServers: { scout: { command: "bash", args: ["-c", launcher, "run-scout-mcp.sh"] } } };
const expected = JSON.stringify(config, null, 2) + "\n";

if (process.argv[2] === "--write") {
  writeFileSync(file, expected);
} else if (readFileSync(file, "utf8") !== expected) {
  throw new Error("Run node scripts/generate-mcp.mjs --write after editing the launcher.");
}
