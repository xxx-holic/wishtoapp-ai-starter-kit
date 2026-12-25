# Launch one session. No user-level variables or Codex files are changed.
param(
    [string]$BaseUrl = 'https://sub2api.wishtoapp.com/v1',
    [string]$Model = 'gpt-6-astra'
)
& "$PSScriptRoot/launch-gateway.ps1" -Tool codex -BaseUrl $BaseUrl -Model $Model
