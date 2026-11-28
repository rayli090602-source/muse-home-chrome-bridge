# Security

This bridge gives an AI agent control of a real Chrome profile on your
PC. Treat it like remote desktop access, because that is what it is.

## What is in this repo

- Scripts and a test client only. No credentials, no cookies, no API
  keys, no personal IP addresses, no logs.
- Sign-ins live only in the dedicated Chrome profile on your own PC
  (`%LOCALAPPDATA%\MuseHomeChrome`). They are never copied into this
  repo. Do not commit that profile folder anywhere.

## Network exposure

- Playwright MCP binds only to the PC's Tailscale IP on port 8931, and
  its allowed-hosts list contains only that address.
- Chrome remote debugging (port 9222) listens on localhost only and is
  reached by the MCP server on the same machine.
- Never port-forward 8931 or 9222 on your router. Never change the bind
  host to `0.0.0.0`. If Windows Firewall prompts, allow Private network
  only.
- Anyone who joins your Tailscale network and can reach port 8931 can
  drive that Chrome. Keep your tailnet membership limited to your own
  devices, and review it in the Tailscale admin console.

## Blast radius

- Only sign into sites you are willing to let the agent use, in the
  dedicated profile. Do not reuse your daily Chrome profile.
- Closing the script window stops the MCP server. Shutting down or
  sleeping the PC takes the bridge offline.
- Review the `npx @playwright/mcp` package before first run, and expect
  it to update over time. Pin a version if you need reproducibility.

## Reporting

This is a personal open-source tool with no hosted service and no data
collection. If you find an exposure in the scripts, open an issue
describing the affected file and the network path it opens.
