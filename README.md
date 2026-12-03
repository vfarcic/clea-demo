# clea-demo

Claude Code driving a SECO Clea 2.0 fleet through Clea's MCP server.

## Setup

1. In the Clea console, open **Admin → Token & API**, choose the **Thermidor Agentic MCP** scope and generate a token.
2. Put it in `.env` (git-ignored):

   ```sh
   echo "CLEA_MCP_TOKEN=<token>" > .env
   ```

   Set `CLEA_MCP_URL` in `.env` too if your instance isn't `cluster-worklab::viktorfarcic`. The console shows the URL under **Agentic AI → Integrations & MCP**.

3. Start Claude Code with the token in the environment:

   ```sh
   set -a; source .env; set +a

   claude
   ```

   Approve the project's `clea` MCP server when asked.

`scripts/mcp-call.sh` calls the same server without an MCP client, which helps when debugging:

```sh
scripts/mcp-call.sh tools/list

scripts/mcp-call.sh tools/call '{"name":"get_realm_stats","arguments":{}}'
```

## Limits found so far

- None of the 45 MCP tools registers or provisions a device. Registration exists only in the console (**Provisioning → One-Click**).
- OAuth for MCP is not available: the discovery document points at an internal host, so the server only takes a bearer token.
