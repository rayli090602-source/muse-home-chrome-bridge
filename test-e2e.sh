#!/bin/bash
# End-to-end test, run on the Muse VM once the PC script is running.
# Usage: ./test-e2e.sh <pc-tailnet-ip> [url]
# Routes the MCP HTTP call through the Tailscale tunnel proxy (port 3130).
set -e
PC_IP="${1:?usage: test-e2e.sh <pc-tailnet-ip> [url]}"
NAV_URL="${2:-https://example.com}"
TUNNEL_PROXY="${HTTPS_PROXY%:*}:3130"
echo "Via tunnel proxy: $TUNNEL_PROXY -> http://$PC_IP:8931/mcp"
http_proxy="$TUNNEL_PROXY" https_proxy="$TUNNEL_PROXY" HTTP_PROXY="$TUNNEL_PROXY" HTTPS_PROXY="$TUNNEL_PROXY" \
  python3 "$(dirname "$0")/mcp_client.py" "http://$PC_IP:8931/mcp" "$NAV_URL"
