<#
.SYNOPSIS
    Builds a copy of the game that plays without Godot installed, packed as a .rar.

.DESCRIPTION
    Exports the game's files as a Godot pack (export_presets.cfg, preset "Windows Desktop", without the
    tests, docs, art sources and tools) and puts it next to a copy of the Godot runtime renamed to the
    game's name: Godot loads a .pck with the same name as its .exe by itself. This needs no export
    templates (and no download). Then packs the folder with WinRAR.

    Result: export\LaminasDeAluguel\ (the game folder) and export\LaminasDeAluguel.rar.
    To play: extract the .rar anywhere and double-click LaminasDeAluguel.exe. Saves and options go
    to %APPDATA%\Godot\app_userdata\Lâminas de Aluguel, as when playing from the project.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\build_release.ps1
#>
param(
    # WinRAR's command-line tool.
    [string]$Rar = "C:\Program Files\WinRAR\Rar.exe"
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
$runtime = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64.exe"
$name = "LaminasDeAluguel"
$out = Join-Path $root "export\$name"
$archive = Join-Path $root "export\$name.rar"

if (Test-Path $out) { Remove-Item -Recurse -Force $out }
New-Item -ItemType Directory -Force $out | Out-Null

# Step 40d: a built copy has no scripts to work its rules' version out from, and the captain of a shared campaign lets in only the
# same version: it carries the number of the sources it was made from.
$version = & $godot --headless --path . res://tests/coop_check.tscn -- --version 2>&1 | ForEach-Object { "$_" } |
    Where-Object { $_ -match "^RULES VERSION: (\w+)" } | ForEach-Object { $Matches[1] }
if (-not $version) { throw "The rules' version could not be worked out" }
Set-Content -Encoding ascii (Join-Path $root "rules_version.txt") $version

Write-Host "Exporting the game pack..."
& $godot --headless --path . --export-pack "Windows Desktop" "export/$name/$name.pck" 2>&1 | Out-Null
Remove-Item (Join-Path $root "rules_version.txt")
if (-not (Test-Path "$out\$name.pck")) { throw "The export failed: no $name.pck" }

Copy-Item $runtime "$out\$name.exe"
$commit = (git rev-parse --short HEAD).Trim()
$date = Get-Date -Format "yyyy-MM-dd"
@"
Lâminas de Aluguel ($date, $commit)

To play: double-click $name.exe (keep $name.pck next to it).
Nothing to install. Saves and options: %APPDATA%\Godot\app_userdata\Lâminas de Aluguel

Para jogar: clique duas vezes em $name.exe (deixe $name.pck ao lado dele).
Nada a instalar. Jogos salvos e opções: %APPDATA%\Godot\app_userdata\Lâminas de Aluguel
"@ | Set-Content -Encoding utf8 "$out\README.txt"

Write-Host "Packing $archive..."
if (Test-Path $archive) { Remove-Item -Force $archive }
Push-Location (Join-Path $root "export")
& $Rar a -r -m5 -idq "$name.rar" "$name\*" | Out-Null
Pop-Location
if (-not (Test-Path $archive)) { throw "WinRAR did not make $archive" }
$mb = [Math]::Round((Get-Item $archive).Length / 1MB, 1)
Write-Host "Done: $archive ($mb MB)"
