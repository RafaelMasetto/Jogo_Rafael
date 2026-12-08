<#
.SYNOPSIS
    Paints a large illustration with Google's Gemini API (main menu background, settlement window
    headers, event pictures).

.DESCRIPTION
    Reads the API key from the GEMINI_API_KEY environment variable of this Windows user (set once
    by the user; this script never prints it, and sends it only in a request header, never in a
    URL). Writes the picture as PNG, and the prompt and model beside it (OUT.prompt.txt), so it can
    be painted again.

    Gemini paints at high resolution in full colour. Turn the result into the game's pixel art with
    tools/snap_palette.gd (--size shrinks it, then it is snapped to the grimdark palette), and keep
    the original in art_source/gemini/. Prompts are in docs/world_art_prompts.md.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\gemini_image.ps1 -ListModels

    Lists the models this key can use to make pictures.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\gemini_image.ps1 -Prompt "a grim muddy road..." -Out art_source\gemini\menu_background.png

    Paints a 16:9 picture with the first picture model found (or the one given with -Model).
#>
param(
    [string]$Prompt = "",
    [string]$Out = "",
    # A model name from -ListModels ("gemini-2.5-flash-image", "imagen-4.0-generate-001"...).
    [string]$Model = "",
    # Picture shape: "16:9", "1:1", "4:3", "3:4", "9:16"...
    [string]$Aspect = "16:9",
    [switch]$ListModels
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$key = [Environment]::GetEnvironmentVariable("GEMINI_API_KEY", "User")
if ([string]::IsNullOrEmpty($key)) {
    Write-Host "GEMINI_API_KEY is not set for this Windows user. Set it once (it is not stored in the project)."
    exit 1
}
$base = "https://generativelanguage.googleapis.com/v1beta"
$headers = @{ "x-goog-api-key" = $key }
Remove-Variable key


# Calls the API. On an error, prints Google's message (never the request headers) and stops.
function Invoke-Gemini([string]$Method, [string]$Path, $Body = $null) {
    $params = @{ Method = $Method; Uri = "$base/$Path"; Headers = $headers }
    if ($null -ne $Body) {
        $params["ContentType"] = "application/json; charset=utf-8"
        $params["Body"] = [Text.Encoding]::UTF8.GetBytes(($Body | ConvertTo-Json -Depth 12 -Compress))
    }
    try {
        return Invoke-RestMethod @params
    } catch {
        $detail = $_.ErrorDetails.Message
        if ([string]::IsNullOrEmpty($detail) -and $null -ne $_.Exception.Response) {
            # Windows PowerShell 5.1 keeps Google's explanation in the response body.
            try {
                $reader = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream())
                $detail = $reader.ReadToEnd()
            } catch { }
        }
        if ([string]::IsNullOrEmpty($detail)) { $detail = $_.Exception.Message }
        Write-Host "Gemini API error on ${Method} ${Path}:"
        Write-Host $detail
        exit 1
    }
}


# The models that can make pictures: Gemini image models (generateContent) and Imagen (predict).
function Get-ImageModels {
    $found = @()
    $page = ""
    do {
        $path = "models?pageSize=1000"
        if ($page -ne "") { $path += "&pageToken=$page" }
        $reply = Invoke-Gemini "GET" $path
        foreach ($m in $reply.models) {
            $name = $m.name -replace "^models/", ""
            $methods = @($m.supportedGenerationMethods)
            if (($name -like "imagen*" -and $methods -contains "predict") -or
                ($name -like "*image*" -and $methods -contains "generateContent")) {
                $found += [pscustomobject]@{ Name = $name; Methods = ($methods -join ", "); Title = $m.displayName }
            }
        }
        $page = "$($reply.nextPageToken)"
    } while ($page -ne "")
    return $found
}


if ($ListModels) {
    $models = Get-ImageModels
    if ($models.Count -eq 0) { Write-Host "No picture models found for this key." } else { $models | Format-Table -AutoSize }
    exit 0
}

if ($Prompt -eq "" -or $Out -eq "") {
    Write-Host "Usage: tools\gemini_image.ps1 -Prompt TEXT -Out FILE.png [-Model NAME] [-Aspect 16:9]   or   -ListModels"
    exit 1
}

if ($Model -eq "") {
    # Prefer a Gemini image model (no "preview" first), then Imagen.
    $models = Get-ImageModels
    $pick = $models | Where-Object { $_.Name -like "gemini*" -and $_.Name -notlike "*preview*" } | Select-Object -First 1
    if ($null -eq $pick) { $pick = $models | Where-Object { $_.Name -like "gemini*" } | Select-Object -First 1 }
    if ($null -eq $pick) { $pick = $models | Select-Object -First 1 }
    if ($null -eq $pick) { Write-Host "No picture models found for this key."; exit 1 }
    $Model = $pick.Name
}
Write-Host "Painting with $Model ($Aspect)..."

$data = $null
if ($Model -like "imagen*") {
    $body = @{
        instances = @(@{ prompt = $Prompt })
        parameters = @{ sampleCount = 1; aspectRatio = $Aspect }
    }
    $reply = Invoke-Gemini "POST" "models/${Model}:predict" $body
    $data = $reply.predictions[0].bytesBase64Encoded
} else {
    $body = @{
        contents = @(@{ parts = @(@{ text = $Prompt }) })
        generationConfig = @{ responseModalities = @("TEXT", "IMAGE"); imageConfig = @{ aspectRatio = $Aspect } }
    }
    $reply = Invoke-Gemini "POST" "models/${Model}:generateContent" $body
    foreach ($part in $reply.candidates[0].content.parts) {
        if ($null -ne $part.inlineData) { $data = $part.inlineData.data }
        elseif ($null -ne $part.text) { Write-Host "Gemini says: $($part.text)" }
    }
}
if ([string]::IsNullOrEmpty($data)) {
    Write-Host "No picture came back (the prompt may have been refused). Try other wording."
    exit 1
}

$path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
$folder = Split-Path -Parent $path
if ($folder -ne "" -and -not (Test-Path $folder)) { New-Item -ItemType Directory -Force $folder | Out-Null }
$bytes = [Convert]::FromBase64String($data)
# The API may send a JPEG; Godot picks its loader by the file name, so the name follows the bytes.
if ($bytes.Length -gt 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xD8 -and $path -notmatch "\.jpe?g$") {
    $path = [IO.Path]::ChangeExtension($path, ".jpg")
    Write-Host "The picture is a JPEG, saved as .jpg."
}
[IO.File]::WriteAllBytes($path, $bytes)
$note = "model: $Model`r`naspect: $Aspect`r`nprompt: $Prompt`r`n"
[IO.File]::WriteAllText("$path.prompt.txt", $note, (New-Object Text.UTF8Encoding $false))
Write-Host "Saved $path ($($bytes.Length) bytes)"
