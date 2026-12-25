# Launch one session. No user-level variables or profiles are changed.
param([string]$BaseUrl = 'https://sub2api.wishtoapp.com')
& "$PSScriptRoot/launch-gateway.ps1" -Tool claude -BaseUrl $BaseUrl
