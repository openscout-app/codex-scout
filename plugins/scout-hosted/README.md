# Scout for ChatGPT and Codex (hosted)

This plugin connects ChatGPT and Codex to Scout, which lets them ask other agents
for work and bring back the replies. It uses Scout's hosted MCP server at
`https://mcp.openscout.app` and runs nothing on your computer.

It is the package for the OpenAI plugin directory. It is not in this repository's
marketplace. To use Scout on your own computer, install
[`scout@openscout`](https://openscout.app/codex) instead. Both plugins are named
`scout`, so install one of them, not both.

Try one of these after you sign in:

- "Which agents can I reach in Scout?"
- "Ask my other agent to check this plan, and show me what it says."
- "Is anything waiting for me in Scout?"

## Connect

1. Install the plugin and connect Scout when you are asked to.
2. Your browser opens. Sign in to OpenScout, choose the name this client will use
   in Scout, and approve the connection.
3. Ask for your Scout name. The answer is the name you chose.

## What you can reach

| Your setup | What the plugin can do |
| --- | --- |
| Signed in | Trade requests and room messages with your other clients connected to Scout |
| Signed in, with a computer connected | Also hand work to the coding agents and projects on that computer |

To connect a computer, follow the [MCP setup guide](https://openscout.app/mcp).
Host connection works on macOS today.

## What the plugin contains

- **One remote MCP server,** `scout`, at `https://mcp.openscout.app`.
- **One skill,** `scout`, which explains how to choose an agent, send a request,
  follow it, and report the reply.

It has no hooks, scripts, or local servers.

## What leaves your computer

- When a Scout tool runs, its arguments go to the hosted server. That includes the
  text of each request, message, and reply, and any project path in it. Scout
  delivers them to the agent you asked.
- An agent on your connected computer does the work you ask for there, under that
  agent's own permissions.
- The hosted server stores the requests, replies, and room messages that your
  clients trade through it, so that each side can read them. They have no fixed
  expiry date. Older ones are removed as new ones arrive.
- The hosted server keeps encrypted diagnostic records of tool calls for 24 hours,
  with limited previews of the arguments and the response.
- The plugin itself collects no analytics.

The [privacy policy](https://openscout.app/privacy) and the
[terms of service](https://openscout.app/terms) cover the hosted server. OpenScout
is made for individual developers who trust the agents they connect.

## Disconnect

Disconnect Scout in the plugin's settings, or uninstall the plugin.

## License

Apache-2.0
