<#
.SYNOPSIS
    Puts the negotiator's AI library (the NobodyWho plugin, step 28d) into the game, on this PC.

.DESCRIPTION
    The plugin (145 MB) is too big for git, so each PC gets it with this script: it downloads the plugin's Godot
    release (nobodywho-godot v14.0.0, 367 MB, every platform) from GitHub and copies the four files the game needs
    (the .gdextension, icon.svg, LICENSE and the Windows library) into addons/nobodywho/. If the speed test's copy is
    already on this PC (tools/llm_spike/addons/nobodywho), it uses that instead of downloading.

    The model itself (Gemma 3 4B, 2.5 GB) is downloaded from the game's Options (Negotiator's AI). Then open the
    project once in Godot (or run it with --import) so it picks the plugin up.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\get_negotiator_ai.ps1
#>
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $root "addons\nobodywho"
$files = @("nobodywho.gdextension", "icon.svg", "LICENSE", "libnobodywho-godot-x86_64-pc-windows-msvc-release.dll")
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$spike = Join-Path $root "tools\llm_spike\addons\nobodywho"
if (Test-Path (Join-Path $spike $files[3])) {
    Write-Host "Copying the plugin from the speed test's copy ($spike)"
    foreach ($f in $files) { Copy-Item (Join-Path $spike $f) $dest -Force }
} else {
    $url = "https://github.com/nobodywho-ooo/nobodywho/releases/download/nobodywho-godot-v14.0.0/nobodywho-godot-nobodywho-godot-v14.0.0.zip"
    $tmp = Join-Path $env:TEMP "nobodywho_dl"
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    Write-Host "Downloading the plugin (367 MB) from GitHub..."
    Invoke-WebRequest -Uri $url -OutFile (Join-Path $tmp "plugin.zip") -UseBasicParsing
    Expand-Archive (Join-Path $tmp "plugin.zip") -DestinationPath (Join-Path $tmp "x") -Force
    $src = Get-ChildItem (Join-Path $tmp "x") -Recurse -Directory | Where-Object { $_.FullName -match 'bin\\addons\\nobodywho$' } | Select-Object -First 1
    foreach ($f in $files) { Copy-Item (Join-Path $src.FullName $f) $dest -Force }
    Remove-Item $tmp -Recurse -Force
}
Get-ChildItem $dest | Select-Object Name, Length | Format-Table -AutoSize
Write-Host "Done. Open the project once in Godot (or run it with --import), then turn the AI on in Options."
