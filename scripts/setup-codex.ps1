# Configure OpenAI Codex CLI with a custom OpenAI-compatible provider (default: WishToApp).
param(
  [string]$BaseUrl = "https://sub2api.wishtoapp.com/v1",
  [string]$Model = "gpt-6-astra"
)
$ErrorActionPreference = "Stop"
$secure = Read-Host "Paste your API key (sk-...)" -AsSecureString
$key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
[Environment]::SetEnvironmentVariable("OPENAI_API_KEY", $key, "User")

$dir = Join-Path $HOME ".codex"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$cfg = Join-Path $dir "config.toml"
if (Test-Path $cfg) { Copy-Item $cfg "$cfg.bak-$(Get-Date -Format yyyyMMddHHmmss)" }
@"
model = "$Model"
model_provider = "wishtoapp"

[model_providers.wishtoapp]
name = "WishToApp Relay"
base_url = "$BaseUrl"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
"@ | Set-Content -Encoding UTF8 $cfg
Write-Host "Wrote $cfg (previous config backed up if it existed). Open a NEW terminal and run: codex" -ForegroundColor Green
