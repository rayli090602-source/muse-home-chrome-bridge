#!/usr/bin/env python3
"""Minimal MCP (streamable HTTP) client for the home-Chrome bridge test.
Usage: python3 mcp_client.py <mcp_url> [navigate_url]
When run from the Muse VM, route through the Tailscale proxy:
  the caller wraps HTTP via HTTPS_PROXY with port 3130 (see test script)."""
import json, sys, urllib.request

URL = sys.argv[1]
NAV = sys.argv[2] if len(sys.argv) > 2 else "https://example.com"

def post(payload, sid=None, notif=False):
    req = urllib.request.Request(URL, data=json.dumps(payload).encode(), method="POST")
    req.add_header("Content-Type", "application/json")
    req.add_header("Accept", "application/json, text/event-stream")
    if sid:
        req.add_header("Mcp-Session-Id", sid)
    with urllib.request.urlopen(req, timeout=60) as r:
        body = r.read().decode()
        sid2 = r.headers.get("mcp-session-id") or sid
        if notif or not body.strip():
            return None, sid2
        for line in body.splitlines():
            if line.startswith("data:"):
                return json.loads(line[5:]), sid2
        return json.loads(body), sid2

resp, sid = post({"jsonrpc": "2.0", "id": 1, "method": "initialize",
                  "params": {"protocolVersion": "2025-03-26", "capabilities": {},
                             "clientInfo": {"name": "muse-home-bridge", "version": "0.1"}}})
print("INIT server:", resp["result"]["serverInfo"])
post({"jsonrpc": "2.0", "method": "notifications/initialized"}, sid, notif=True)
tools, _ = post({"jsonrpc": "2.0", "id": 2, "method": "tools/list"}, sid)
print("TOOLS:", len(tools["result"]["tools"]))
nav, _ = post({"jsonrpc": "2.0", "id": 3, "method": "tools/call",
               "params": {"name": "browser_navigate", "arguments": {"url": NAV}}}, sid)
print("NAV result:", json.dumps(nav["result"])[:300])
snap, _ = post({"jsonrpc": "2.0", "id": 4, "method": "tools/call",
                "params": {"name": "browser_snapshot", "arguments": {}}}, sid)
print("SNAPSHOT (first 400 chars):", json.dumps(snap["result"])[:400])
