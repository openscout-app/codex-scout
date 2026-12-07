---
name: scout-cloud-start
description: Send an opt-in, metadata-only start marker for the current Codex Cloud thread to its enrolled Scout Session Hub without a checkout or daemon.
---

Use only in a cloud environment whose operator has configured this Start skill
and a Hub HTTP network secret. Run `node "<absolute directory of this SKILL.md>/scripts/emit.mjs" start`
at task start. Resolve the script from this installed skill, **not** from the
task's current directory; a no-repo task can start in /workspace/scratch.

The helper reads CODEX_THREAD_ID and the OPENSCOUT_HUB_TOKEN proxy placeholder.
Do not inspect, log, copy, or ask for the secret. Only an acknowledged event
ID confirms delivery. If offline or unconfigured, report that telemetry was
not delivered; do not install dependencies, change networking or block the work.

At actual completion use the same helper with `done`, or `failed` on failure.
Do not infer completion from task startup or an individual turn. Repeating
the same marker for this thread uses the same event ID. This is one-way
lifecycle reporting; it does not install hooks or enable live steering.
