param(
    [Parameter(Mandatory)][ValidateSet('claude','codex')][string]$Tool,
    [Parameter(Mandatory)][string]$BaseUrl,
    [string]$Model = 'gpt-6-astra'
)
$ErrorActionPreference = 'Stop'
$suffix = if ($Tool -eq 'codex') { '/v1' } else { '' }
$default = "https://sub2api.wishtoapp.com$suffix"
$label = '[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
$pattern = "\Ahttps://$label([.]$label)*(:[1-9][0-9]{0,4})?$suffix/?\z"
if ($BaseUrl.Length -gt 270 -or $BaseUrl -cnotmatch $pattern) {
    throw "Expected https://host[:port]$suffix."
}
$BaseUrl = $BaseUrl.TrimEnd('/')
if ($BaseUrl -cmatch ':([0-9]+)(/v1)?\z' -and [int]$Matches[1] -gt 65535) {
    throw 'Invalid port.'
}
if ($Tool -eq 'codex' -and $Model -cnotmatch '\A[A-Za-z0-9][A-Za-z0-9._:/-]{0,127}\z') {
    throw 'Invalid model identifier.'
}
$binary = Get-Command $Tool -CommandType Application,ExternalScript | Select-Object -First 1
Write-Host "Gateway: $BaseUrl"
if ($BaseUrl -cne $default -and (Read-Host 'Use this custom gateway for this session? Type YES') -cne 'YES') {
    throw 'Cancelled.'
}
$secret = Read-Host 'API key (hidden, one session only)' -AsSecureString
$old = @{}
try {
    $key = [System.Net.NetworkCredential]::new('', $secret).Password
    if ($key -cnotmatch '\A[A-Za-z0-9._~+/=-]{1,512}\z') { throw 'Invalid API key format.' }
    # Scope changes to this process and restore its original environment on return.
    if ($Tool -eq 'claude') {
        $old['ANTHROPIC_API_KEY'] = $env:ANTHROPIC_API_KEY
        $old['ANTHROPIC_BASE_URL'] = $env:ANTHROPIC_BASE_URL
        $old['ANTHROPIC_AUTH_TOKEN'] = $env:ANTHROPIC_AUTH_TOKEN
        $env:ANTHROPIC_API_KEY = $null
        $env:ANTHROPIC_BASE_URL = $BaseUrl
        $env:ANTHROPIC_AUTH_TOKEN = $key
        & $binary.Source
    } else {
        $old['WISHTOAPP_API_KEY'] = $env:WISHTOAPP_API_KEY
        $env:WISHTOAPP_API_KEY = $key
        & $binary.Source -m $Model `
            -c "model_provider='wishtoapp'" `
            -c "model_providers.wishtoapp.name='WishToApp'" `
            -c "model_providers.wishtoapp.base_url='$BaseUrl'" `
            -c "model_providers.wishtoapp.env_key='WISHTOAPP_API_KEY'" `
            -c "model_providers.wishtoapp.wire_api='responses'"
    }
} finally {
    foreach ($name in $old.Keys) {
        [Environment]::SetEnvironmentVariable($name, $old[$name], 'Process')
    }
    $key = $null
    if ($null -ne $secret) { $secret.Dispose() }
}
