#!/usr/bin/env bash
# Call a Clea (Thermidor) MCP method over streamable HTTP without an MCP client.
# Usage: scripts/mcp-call.sh tools/list
#        scripts/mcp-call.sh tools/call '{"name":"get_realm_stats","arguments":{}}'
set -euo pipefail

cd "$(dirname "$0")/.."
set -a; . ./.env; set +a

URL="${CLEA_MCP_URL:-https://worklab.service.clea.cloud/api/mcp/cluster-worklab::viktorfarcic}"
METHOD="${1:?method}"
PARAMS="${2:-{\}}"
HDRS=$(mktemp)
trap 'rm -f "$HDRS"' EXIT

post() {
  curl -sS -m 30 -D "$HDRS" -X POST "$URL" \
    -H "Authorization: Bearer $CLEA_MCP_TOKEN" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    ${SESSION:+-H "Mcp-Session-Id: $SESSION"} \
    --data-raw "$1"
}

post '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"clea-demo","version":"0.1.0"}}}' >/dev/null
SESSION=$(grep -i '^mcp-session-id:' "$HDRS" | awk '{print $2}' | tr -d '\r' || true)
post '{"jsonrpc":"2.0","method":"notifications/initialized"}' >/dev/null || true
post "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$METHOD\",\"params\":$PARAMS}" | sed -n 's/^data: //p;/^{/p'
