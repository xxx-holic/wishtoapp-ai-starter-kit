# Configure Claude Code to use an Anthropic-compatible gateway (default: WishToApp).
# Writes user-level environment variables only. Your key never leaves this machine.
param(
  [string]$BaseUrl = "https://sub2api.wishtoapp.com"
)
$ErrorActionPreference = "Stop"
Write-Host "== Claude Code gateway setup ==" -ForegroundColor Cyan
Write-Host "Base URL: $BaseUrl"
$secure = Read-Host "Paste your API key (sk-...)" -AsSecureString
$key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
if (-not $key.StartsWith("sk-")) { Write-Warning "Key does not start with sk- ; continuing anyway." }

[Environment]::SetEnvironmentVariable("ANTHROPIC_BASE_URL", $BaseUrl, "User")
[Environment]::SetEnvironmentVariable("ANTHROPIC_AUTH_TOKEN", $key, "User")
$env:ANTHROPIC_BASE_URL = $BaseUrl
$env:ANTHROPIC_AUTH_TOKEN = $key

try {
  $r = Invoke-RestMethod -Uri "$BaseUrl/v1/models" -Headers @{ Authorization = "Bearer $key" } -TimeoutSec 20
  $ids = ($r.data | Select-Object -ExpandProperty id) -join ", "
  Write-Host "Key OK. Models available to this key: $ids" -ForegroundColor Green
} catch {
  Write-Warning "Could not list models: $($_.Exception.Message). See docs/TROUBLESHOOTING.md"
}
Write-Host "Done. Open a NEW terminal and run: claude" -ForegroundColor Cyan
