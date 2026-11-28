# muse-home-chrome-bridge

**Unlock your Muse: control your home PC's Chrome from your phone.**

Muse's cloud browser uses a shared, rotating datacenter IP pool — sites
with strict bot checks reject it, and it carries none of your signed-in
sessions. The official device browser only works while you are sitting at
your computer and messaging from there.

This bridge removes both limits. Your Muse VM joins your own
[Tailscale](https://tailscale.com) network, and a Playwright MCP server on
your Windows PC exposes your home Chrome to Muse over that private
network. Result: you send a message from your phone, anywhere, and Muse
works in the Chrome on your PC at home — your home network exit, your
signed-in sessions, no datacenter pool.

Verified end to end on 2026-11-28: a phone message drove the home Chrome
through the bridge, navigated a page, and returned its snapshot, with the
site seeing the PC's own network exit.

## Architecture

```
phone / any Muse chat
        |
   Muse (cloud VM, Tailscale member)
        |  Tailscale tunnel (private, TCP only)
        v
Windows PC at home
  Playwright MCP (port 8931, tailnet only)
        |  CDP http://127.0.0.1:9222
        v
  Chrome, dedicated profile %LOCALAPPDATA%\MuseHomeChrome
```

## Requirements

- A Muse account with the VM joined to your Tailscale network
- Windows PC with Chrome, Node.js LTS, and Tailscale installed
- Both devices signed into the **same** Tailscale account

## Setup

1. Create a free Tailscale network and join the Muse VM to it
   (the VM's device name is `muse`).
2. On the PC, install Tailscale and sign in with the same account.
   Verify in PowerShell: `tailscale ip -4` prints a `100.x.x.x` address.
3. Run the bridge script and keep its window open:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\start-home-chrome-mcp.ps1
   ```

   It starts Chrome with remote debugging on a dedicated profile
   (Chrome 136+ refuses remote debugging on the default profile), then
   starts Playwright MCP on port 8931 attached to that Chrome. It prints
   a line like `http://100.x.x.x:8931/mcp` — that is your bridge address.
4. Sign into the sites you want Muse to use, once, in that dedicated
   Chrome window. The profile persists between runs.
5. From the Muse VM, test end to end (routes through the Tailscale
   tunnel proxy on port 3130):

   ```bash
   ./test-e2e.sh <pc-tailnet-ip> https://example.com
   ```

   Success prints the MCP server info, a tool count of 25, a navigation
   result, and the start of the page snapshot taken by your home Chrome.

## Security rules

- Never expose ports 9222 or 8931 to the public internet. No router
  port forwarding, ever. Tailscale network only.
- The dedicated Chrome profile is the blast radius: only sign into sites
  you want Muse to use.
- No credentials live in this repo or in the scripts. Sign-ins happen in
  the browser profile on your own PC.
- Closing the script window or shutting down the PC takes the bridge
  offline. Nothing keeps running in the background.

## Files

- `start-home-chrome-mcp.ps1` — PC side: checks Tailscale, starts the
  dedicated Chrome, starts Playwright MCP
- `mcp_client.py` — minimal streamable-HTTP MCP client used by the test
- `test-e2e.sh` — VM side end-to-end test through the tunnel proxy

## License

MIT
