# Home Chrome MCP bridge - run on the home Windows PC
# Chain: phone -> Muse (cloud) -> Tailscale -> this PC's Playwright MCP (port 8931) -> local Chrome (CDP 9222)
# Requirements: Tailscale installed and signed in, Node.js LTS installed, Chrome installed.
# First run: a dedicated Chrome window opens with its own profile folder.
# Log into the sites you want Muse to use IN THAT WINDOW once; the profile persists.

$ErrorActionPreference = "Stop"

# 1) Tailscale check
$ts = Get-Command tailscale -ErrorAction SilentlyContinue
if (-not $ts) {
    Write-Host "Tailscale not found. Install it from https://tailscale.com/download/windows then run this script again." -ForegroundColor Red
    exit 1
}
$tsIp = (& tailscale ip -4 2>$null)
if (-not $tsIp) {
    Write-Host "Tailscale is installed but not signed in / not connected. Sign in first, then run again." -ForegroundColor Red
    exit 1
}
Write-Host "Tailscale IP of this PC: $tsIp"

# 2) Start Chrome with remote debugging on a DEDICATED profile
# (Chrome 136+ refuses remote debugging on the default profile, so we use our own folder.)
$chromePaths = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$chrome = $chromePaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { Write-Host "Chrome not found." -ForegroundColor Red; exit 1 }

$profileDir = "$env:LOCALAPPDATA\MuseHomeChrome"
$cdpReady = $false
try { $v = Invoke-RestMethod -Uri "http://127.0.0.1:9222/json/version" -TimeoutSec 2; $cdpReady = $true } catch {}
if (-not $cdpReady) {
    Start-Process $chrome -ArgumentList "--remote-debugging-port=9222", "--user-data-dir=`"$profileDir`"", "--no-first-run", "about:blank"
    Write-Host "Chrome started (dedicated profile: $profileDir). Waiting for CDP..."
    for ($i = 0; $i -lt 15; $i++) {
        Start-Sleep -Seconds 1
        try { $v = Invoke-RestMethod -Uri "http://127.0.0.1:9222/json/version" -TimeoutSec 2; $cdpReady = $true; break } catch {}
    }
}
if (-not $cdpReady) { Write-Host "Chrome CDP port 9222 did not come up." -ForegroundColor Red; exit 1 }
Write-Host "Chrome CDP ready: $($v.Browser)"

# 3) Start Playwright MCP in HTTP mode, attached to that Chrome, bound ONLY to this PC's Tailscale IP.
# It must not listen on LAN or public interfaces. Never port-forward 8931/9222 on the router.
Write-Host ""
Write-Host "Starting Playwright MCP on port 8931 (keep this window open). Muse connects to:"
Write-Host "  http://$tsIp`:8931/mcp"
Write-Host ""
npx -y @playwright/mcp@latest --port 8931 --host $tsIp --allowed-hosts "$tsIp`:8931" --cdp-endpoint http://127.0.0.1:9222
