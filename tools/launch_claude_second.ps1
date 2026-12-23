# Starts another Claude desktop instance beside the first, signed in to another account:
#   launch_claude_second.ps1                the second account (Claude-Second)
#   launch_claude_second.ps1 -Name Third    the third account (Claude-Third), and so on
# Each name has its own profile (--user-data-dir) and its own LOCALAPPDATA, so the app's
# single-instance lock in %LOCALAPPDATA%\Claude-Data does not hand it off to an
# instance already open. It starts the app through its execution alias (claude-desktop.exe):
# running app\Claude.exe straight from WindowsApps is refused ("Access denied").
param([ValidatePattern('^[A-Za-z0-9]+$')][string]$Name = "Second")

# The real folder, not $env:LOCALAPPDATA: that one is redirected when this is run from inside another instance.
$alias = Join-Path ([Environment]::GetFolderPath("LocalApplicationData")) "Microsoft\WindowsApps\claude-desktop.exe"
$env:LOCALAPPDATA = "$env:USERPROFILE\.claude-$($Name.ToLower())-localappdata"
New-Item -ItemType Directory -Force $env:LOCALAPPDATA | Out-Null
Start-Process $alias -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-$Name`""
