# Starts a second Claude desktop instance signed in to the second account.
# Its own profile (--user-data-dir) and its own LOCALAPPDATA, so the app's
# single-instance lock in %LOCALAPPDATA%\Claude-Data does not hand it off to the
# first instance. It starts the app through its execution alias (claude-desktop.exe):
# running app\Claude.exe straight from WindowsApps is refused ("Access denied").
$alias = "$env:LOCALAPPDATA\Microsoft\WindowsApps\claude-desktop.exe"
$env:LOCALAPPDATA = "$env:USERPROFILE\.claude-second-localappdata"
New-Item -ItemType Directory -Force $env:LOCALAPPDATA | Out-Null
Start-Process $alias -ArgumentList "--user-data-dir=`"$env:APPDATA\Claude-Second`""
