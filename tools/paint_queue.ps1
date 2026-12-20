# The paint queue: the next Gemini picture to paint, ready to copy, and every download filed under its right name.
#
#   powershell -NoProfile -STA -ExecutionPolicy Bypass -File tools\paint_queue.ps1
#   tools\paint_queue.ps1 -List          the whole queue in the console (no window)
#   tools\paint_queue.ps1 -Show sheet_a  the prompts whose file name has "sheet_a", as they will be copied
#   tools\paint_queue.ps1 -SelfTest      checks the reading and the filing on made-up files
#
# What it reads: art_source/gemini/paint_queue.txt names the prompt files, in painting order. In each:
#  - the figure sheets (written by figures_12_prompts.ps1) as they are: a line with **`path.png`** and "attach: `a`, then `b`",
#    the prompt in the blockquote under it; paths under art_source/gemini/figures/;
#  - any other picture by a marker line above its blockquote (paths from the repository's root):
#      <!-- paint: art_source/gemini/armor/sheet_a.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; ... | note: ... | prefix: ... -->
#    and a style it shares by <!-- paint-style: icon style --> above that style's blockquote: a prompt line that says
#    "[the icon style above]" is replaced by it.
# A picture is done once a file of its name exists (.png, .jpg, .jpeg or .webp, or a numbered try _2, _3...); it waits
# while one of its attachments does not exist yet (the mannequin Claude makes, an earlier sheet).
#
# Painting several at once: Copy prompt starts the text with the picture's name (Gemini is asked to write it as its reply's
# first line) and puts the picture on the "In Gemini now" list. A download goes to the only picture on that list; with
# several, a window shows the download and asks which picture it is; with none, it goes to the picture on show.
#
# Filing: a new picture in Downloads goes to the picture chosen as above, named by what it really is (PNG, JPEG, WebP). A second
# try of a hand-written sheet is numbered (sheet_a_2); a figure sheet is replaced (the bake reads one file), the old one
# kept in art_source/gemini/_replaced/ (not in git).

param(
    [switch]$List,
    [switch]$SelfTest,
    [string]$Show,
    [string]$Downloads = (Join-Path $env:USERPROFILE 'Downloads'),
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$ImageExts = @('.png', '.jpg', '.jpeg', '.webp')
$FiguresDir = 'art_source/gemini/figures'

# ---------------------------------------------------------------------------------------------------------------- reading

function Read-Blockquote([string[]]$Lines, [int]$Start, [bool]$SkipBold = $false) {
    # The blockquote that starts at or after $Start (blank lines skipped, and **bold** lines after a marker). Returns @(text, nextIndex).
    $i = $Start
    while ($i -lt $Lines.Count -and ($Lines[$i].Trim() -eq '' -or ($SkipBold -and $Lines[$i].StartsWith('**')))) { $i++ }
    $out = New-Object System.Collections.Generic.List[string]
    while ($i -lt $Lines.Count -and $Lines[$i].StartsWith('>')) {
        $out.Add(($Lines[$i] -replace '^> ?', ''))
        $i++
    }
    return @(($out -join "`n"), $i)
}

function Join-Wrapped([string]$Text) {
    # The prompt files wrap at 120 columns: join the lines of each paragraph, keeping list items and blank lines.
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($l in ($Text -split "`n")) {
        $t = $l.TrimEnd()
        $starts = ($t -match '^\s*(\d+\.|[-*]|\|)\s') -or $t -eq ''
        if ($out.Count -and -not $starts -and $out[$out.Count - 1] -ne '') { $out[$out.Count - 1] += ' ' + $t.TrimStart() }
        else { $out.Add($t) }
    }
    return ($out -join "`n")
}

function Expand-Styles([string]$Text, [hashtable]$Styles) {
    $lines = $Text -split "`n"
    $res = foreach ($l in $lines) {
        if ($l.Trim() -match '^\[the (.+) above\]$' -and $Styles.ContainsKey($Matches[1])) { $Styles[$Matches[1]] } else { $l }
    }
    return ($res -join "`n")
}

function Get-QueueFiles([string]$RootDir) {
    $qf = Join-Path $RootDir 'art_source/gemini/paint_queue.txt'
    $files = @(); $mode = ''
    if (-not (Test-Path $qf)) { return @{ Files = @(); Mode = '' } }
    foreach ($l in (Get-Content -LiteralPath $qf -Encoding UTF8)) {
        $t = $l.Trim()
        if ($t -eq '' -or $t.StartsWith('#')) { continue }
        if ($t -match '^mode:\s*(.+)$') { $mode = $Matches[1]; continue }
        $files += $t
    }
    return @{ Files = $files; Mode = $mode }
}

function Get-PaintItems([string]$RootDir) {
    $q = Get-QueueFiles $RootDir
    $items = New-Object System.Collections.Generic.List[object]
    foreach ($rel in $q.Files) {
        $md = Join-Path $RootDir ('art_source/gemini/' + $rel)
        if (-not (Test-Path -LiteralPath $md)) { Write-Warning "paint_queue.txt names $rel, which does not exist"; continue }
        $lines = @(Get-Content -LiteralPath $md -Encoding UTF8)
        $styles = @{}
        $heading = ''
        for ($i = 0; $i -lt $lines.Count; $i++) {
            $l = $lines[$i]
            if ($l -match '^#{1,4} (.+)$') { $heading = $Matches[1]; continue }
            if ($l -match '^<!--\s*paint-style:\s*(.+?)\s*-->') {
                $r = Read-Blockquote $lines ($i + 1); $styles[$Matches[1]] = $r[0]; continue
            }
            $item = $null
            if ($l -match '^<!--\s*paint:\s*(.+?)\s*-->') {
                $fields = $Matches[1] -split '\s*\|\s*'
                $item = [ordered]@{ Target = $fields[0].Trim(); Attach = @(); Note = ''; Prefix = ''; Tries = 'number'; Grid = ''; Repair = $false }
                foreach ($f in $fields[1..($fields.Count)]) {
                    if ($null -eq $f -or $f -notmatch '^(\w+):\s*(.*)$') { continue }
                    $k = $Matches[1].ToLower(); $v = $Matches[2].Trim()
                    switch ($k) {
                        'attach' { $item.Attach = @($v -split '\s*;\s*' | Where-Object { $_ -ne '' }) }
                        'note' { $item.Note = $v }
                        'prefix' { $item.Prefix = $v }
                        'tries' { $item.Tries = $v }
                        'grid' { $item.Grid = $v }
                    }
                }
            }
            elseif ($l.Contains('attach:') -and ($fm = [regex]::Match($l, '\*\*`([^`]+\.(?:png|jpe?g|webp))`\*\*')).Success) {
                $target = $fm.Groups[1].Value
                $after = $l.Substring($l.IndexOf('attach:'))
                $att = @([regex]::Matches($after, '`([^`]+\.(?:png|jpe?g|webp))`') | ForEach-Object { "$FiguresDir/" + $_.Groups[1].Value })
                $grid = if ($heading -match 'tall cells') { '6x2' } else { '6x4' }
                $item = [ordered]@{ Target = "$FiguresDir/$target"; Attach = $att; Note = ''; Prefix = ''; Tries = 'replace'; Grid = $grid
                    Repair = ($l -match '^\*\*Repair' -or $l -match 'Save over') }
            }
            if ($null -eq $item) { continue }
            $r = Read-Blockquote $lines ($i + 1) ($item.Tries -ne 'replace')
            if ($r[0] -eq '') { continue }
            $prompt = Join-Wrapped (Expand-Styles $r[0] $styles)
            if ($item.Prefix) { $prompt = $item.Prefix + "`n`n" + $prompt }
            $item.Prompt = $prompt
            $item.Source = $rel
            $item.Line = $i + 1
            $item.Heading = $heading
            $items.Add([pscustomobject]$item)
        }
    }
    return $items
}

function Get-ShortName($Item) {
    # The picture's name as the owner sees it and Gemini is asked to repeat: armor/sheet_a, elf_female/12/swords/head-hood.
    return (($Item.Target -replace '^art_source/gemini/', '') -replace '^figures/', '') -replace '\.\w+$', ''
}

function Get-CopyText($Item) {
    # The text copied for Gemini: the picture's name first, so the chat and its reply carry it, then the prompt.
    $name = Get-ShortName $Item
    $head = "Picture name: $name`n`n(The name above is only for keeping track of this chat: write it, alone, as the very " +
        'first line of your reply. Never draw it, or any other text, in the picture.)'
    return (($head + "`n`n" + $Item.Prompt) -replace "`n", "`r`n")
}

function Find-Picture([string]$RootDir, [string]$RelPath) {
    # The file saved for this name: any image extension, else the latest numbered try. $null if none.
    $full = Join-Path $RootDir $RelPath
    $dir = Split-Path -Parent $full
    $base = [IO.Path]::GetFileNameWithoutExtension($full)
    if (-not (Test-Path -LiteralPath $dir)) { return $null }
    foreach ($e in $ImageExts) { $p = Join-Path $dir ($base + $e); if (Test-Path -LiteralPath $p) { return $p } }
    $best = $null; $bestN = 1
    foreach ($f in (Get-ChildItem -LiteralPath $dir -File)) {
        if ($ImageExts -notcontains $f.Extension.ToLower()) { continue }
        $stem = [IO.Path]::GetFileNameWithoutExtension($f.Name)
        if ($stem -match ('^' + [regex]::Escape($base) + '_(\d+)$') -and [int]$Matches[1] -gt $bestN) { $bestN = [int]$Matches[1]; $best = $f.FullName }
    }
    return $best
}

function Get-ItemState([string]$RootDir, $Item) {
    $done = Find-Picture $RootDir $Item.Target
    $missing = @($Item.Attach | Where-Object { -not (Find-Picture $RootDir $_) })
    $state = if ($Item.Repair) { 'repair' } elseif ($done) { 'done' } elseif ($missing.Count) { 'waiting' } else { 'ready' }
    return [pscustomobject]@{ State = $state; Done = $done; Missing = $missing }
}

# ---------------------------------------------------------------------------------------------------------------- filing

function Get-ImageExt([string]$Path) {
    $fs = [IO.File]::OpenRead($Path)
    try { $b = New-Object byte[] 12; $n = $fs.Read($b, 0, 12) } finally { $fs.Close() }
    if ($n -ge 8 -and $b[0] -eq 0x89 -and $b[1] -eq 0x50 -and $b[2] -eq 0x4E -and $b[3] -eq 0x47) { return '.png' }
    if ($n -ge 3 -and $b[0] -eq 0xFF -and $b[1] -eq 0xD8 -and $b[2] -eq 0xFF) { return '.jpeg' }
    if ($n -ge 12 -and [Text.Encoding]::ASCII.GetString($b, 0, 4) -eq 'RIFF' -and [Text.Encoding]::ASCII.GetString($b, 8, 4) -eq 'WEBP') { return '.webp' }
    return $null
}

function Save-Picture([string]$RootDir, $Item, [string]$Download) {
    # Moves a downloaded picture to the item's name. Returns @{ Path; Replaced (old files kept, with where they were) }.
    $ext = Get-ImageExt $Download
    if (-not $ext) { throw "$Download is not a PNG, JPEG or WebP picture" }
    $full = Join-Path $RootDir $Item.Target
    $dir = Split-Path -Parent $full
    $base = [IO.Path]::GetFileNameWithoutExtension($full)
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $existing = @($ImageExts | ForEach-Object { Join-Path $dir ($base + $_) } | Where-Object { Test-Path -LiteralPath $_ })
    $replaced = @()
    if ($Item.Tries -eq 'replace' -or $existing.Count -eq 0) {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        foreach ($old in $existing) {
            $rel = $old.Substring($RootDir.Length).TrimStart('\', '/')
            $keep = Join-Path (Join-Path $RootDir 'art_source/gemini/_replaced') ($rel -replace '(\.\w+)$', "_$stamp`$1")
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $keep) | Out-Null
            Move-Item -LiteralPath $old -Destination $keep
            $replaced += [pscustomobject]@{ From = $old; KeptAt = $keep }
        }
        $dest = Join-Path $dir ($base + $ext)
    }
    else {
        $n = 2
        while (@($ImageExts | Where-Object { Test-Path -LiteralPath (Join-Path $dir ($base + "_$n" + $_)) }).Count) { $n++ }
        $dest = Join-Path $dir ($base + "_$n" + $ext)
    }
    Move-Item -LiteralPath $Download -Destination $dest
    return [pscustomobject]@{ Path = $dest; Download = $Download; Replaced = $replaced }
}

function Undo-Picture($Filed) {
    Move-Item -LiteralPath $Filed.Path -Destination $Filed.Download
    foreach ($r in $Filed.Replaced) { Move-Item -LiteralPath $r.KeptAt -Destination $r.From }
}

# ---------------------------------------------------------------------------------------------------------------- self-test

function Invoke-SelfTest {
    $script:fails = 0; $script:checks = 0
    function Check([bool]$ok, [string]$what) {
        $script:checks++
        if (-not $ok) { $script:fails++; Write-Host "FAILED: $what" -ForegroundColor Red }
    }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('paint_queue_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $g = Join-Path $tmp 'art_source/gemini'
    New-Item -ItemType Directory -Force -Path (Join-Path $g 'figures/elf/12/sw'), (Join-Path $g 'figures/refs'), (Join-Path $g 'icons'), (Join-Path $tmp 'dl') | Out-Null
    $png = [byte[]](0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0)
    $jpg = [byte[]](0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, 0x4A, 0x46, 0x49, 0x46, 0, 1)
    [IO.File]::WriteAllBytes((Join-Path $g 'figures/refs/elf_bare.png'), $png)
    [IO.File]::WriteAllBytes((Join-Path $g 'figures/refs/elf_hood.png'), $png)
    [IO.File]::WriteAllBytes((Join-Path $g 'icons/style.jpeg'), $jpg)
    Set-Content -LiteralPath (Join-Path $g 'paint_queue.txt') -Encoding UTF8 -Value @('# test', 'mode: a new chat, Helium, High', 'figs.md', 'icons.md')
    Set-Content -LiteralPath (Join-Path $g 'figs.md') -Encoding UTF8 -Value @(
        '## Sheet 1: the sword', '',
        '**The bare sheet (first)**: **`elf/12/sw/actions_bare.png`**  attach: `refs/elf_bare.png`', '',
        '> Paint her bare.', '> Second line.', '',
        'Save it as **`elf/12/sw/actions_bare.png`** (no attach here).', '',
        '**`elf/12/sw/head-hood.png`**  attach: `elf/12/sw/actions_bare.png`, then `refs/elf_hood.png`', '',
        '> Add the hood.', '',
        '## Sheet 2: the maul (one move, tall cells)', '',
        '**`elf/12/maul/actions_painted.png`**  attach: `refs/elf_bare.png`', '', '> Tall.')
    Set-Content -LiteralPath (Join-Path $g 'icons.md') -Encoding UTF8 -Value @(
        '<!-- paint-style: icon style -->', '> Dark icons, firelight.', '',
        '## Sheet A', '',
        '<!-- paint: art_source/gemini/icons/sheet_a.png | attach: art_source/gemini/icons/style.jpeg | note: ask for 5:3 | prefix: A wide 5:3 picture. | grid: 5x3 -->',
        '> [the icon style above]', '>', '> Fifteen amulets.', '',
        '<!-- paint: art_source/gemini/icons/sheet_b.png | attach: art_source/gemini/icons/style.jpeg; art_source/gemini/icons/sheet_a.png -->',
        '> [the icon style above]', '>', '> Gloves.')

    $items = @(Get-PaintItems $tmp)
    Check ($items.Count -eq 5) "five pictures read, got $($items.Count)"
    Check ($items[0].Target -eq 'art_source/gemini/figures/elf/12/sw/actions_bare.png') "figure target: $($items[0].Target)"
    Check ($items[0].Prompt -eq "Paint her bare. Second line.") "figure prompt, its lines joined: $($items[0].Prompt)"
    Check ($items[1].Attach.Count -eq 2 -and $items[1].Attach[1] -eq 'art_source/gemini/figures/refs/elf_hood.png') 'figure attachments, in order'
    Check ($items[0].Grid -eq '6x4' -and $items[2].Grid -eq '6x2') 'figure grids from the heading'
    Check ($items[3].Prompt -eq "A wide 5:3 picture.`n`nDark icons, firelight.`n`nFifteen amulets.") "style and prefix: $($items[3].Prompt)"
    Check ($items[3].Note -eq 'ask for 5:3' -and $items[3].Grid -eq '5x3' -and $items[3].Tries -eq 'number') 'marker fields'
    Check ((Get-ShortName $items[1]) -eq 'elf/12/sw/head-hood' -and (Get-ShortName $items[3]) -eq 'icons/sheet_a') 'short names'
    $ct = Get-CopyText $items[3]
    Check ($ct.StartsWith("Picture name: icons/sheet_a`r`n") -and $ct.EndsWith("Fifteen amulets.")) 'the copied text starts with the name'
    Check ((Get-ItemState $tmp $items[0]).State -eq 'ready') 'bare sheet ready'
    Check ((Get-ItemState $tmp $items[1]).State -eq 'waiting') 'hood waits for the bare sheet'
    Check ((Get-ItemState $tmp $items[4]).State -eq 'waiting') 'sheet B waits for sheet A'

    $dl = Join-Path $tmp 'dl/Gemini_Generated_Image_x.png'
    [IO.File]::WriteAllBytes($dl, $jpg)  # a JPEG named .png, as Gemini's downloads can be
    $f1 = Save-Picture $tmp $items[0] $dl
    Check ($f1.Path -like '*actions_bare.jpeg') "filed by what it is: $($f1.Path)"
    Check ((Get-ItemState $tmp $items[0]).State -eq 'done' -and (Get-ItemState $tmp $items[1]).State -eq 'ready') 'bare done, hood ready'
    [IO.File]::WriteAllBytes($dl, $png)
    $f2 = Save-Picture $tmp $items[0] $dl
    Check ($f2.Path -like '*actions_bare.png' -and -not (Test-Path ($f1.Path))) 'a figure sheet is replaced'
    Check ($f2.Replaced.Count -eq 1 -and (Test-Path $f2.Replaced[0].KeptAt)) 'the old sheet kept in _replaced'
    Undo-Picture $f2
    Check ((Test-Path $f1.Path) -and (Test-Path $dl) -and -not (Test-Path $f2.Path)) 'undo puts both back'

    [IO.File]::WriteAllBytes($dl, $png)
    $a1 = Save-Picture $tmp $items[3] $dl
    [IO.File]::WriteAllBytes($dl, $jpg)
    $a2 = Save-Picture $tmp $items[3] $dl
    [IO.File]::WriteAllBytes($dl, $png)
    $a3 = Save-Picture $tmp $items[3] $dl
    Check ($a1.Path -like '*sheet_a.png' -and $a2.Path -like '*sheet_a_2.jpeg' -and $a3.Path -like '*sheet_a_3.png') "tries numbered: $($a2.Path)"
    Remove-Item -LiteralPath $a1.Path
    Check ((Find-Picture $tmp 'art_source/gemini/icons/sheet_a.png') -like '*sheet_a_3.png') 'the latest try is attached when the first is gone'
    Check ((Get-ItemState $tmp $items[4]).State -eq 'ready') 'sheet B ready once A is in'
    $txt = Join-Path $tmp 'dl/notes.png'; Set-Content -LiteralPath $txt -Value 'not a picture'
    $threw = $false; try { Save-Picture $tmp $items[4] $txt | Out-Null } catch { $threw = $true }
    Check $threw 'a file that is not a picture is refused'

    $real = @(Get-PaintItems $Root)
    Check ($real.Count -gt 0) 'the real queue reads'
    Remove-Item -LiteralPath $tmp -Recurse -Force
    if ($script:fails) { Write-Host "PAINT QUEUE TEST: FAILED ($script:fails of $script:checks checks)" -ForegroundColor Red; exit 1 }
    Write-Host "PAINT QUEUE TEST: PASSED ($script:checks checks)"
    exit 0
}

if ($SelfTest) { Invoke-SelfTest }

if ($Show) {
    foreach ($it in @(Get-PaintItems $Root | Where-Object { $_.Target -like "*$Show*" })) {
        "== $($it.Target)  ($($it.Source), line $($it.Line))"
        '   attach: ' + ($it.Attach -join ', ')
        if ($it.Note) { '   note: ' + $it.Note }
        $it.Prompt
        ''
    }
    exit 0
}

if ($List) {
    $q = Get-QueueFiles $Root
    if ($q.Mode) { Write-Host "Gemini: $($q.Mode)" }
    foreach ($it in (Get-PaintItems $Root)) {
        $s = Get-ItemState $Root $it
        $extra = if ($s.State -eq 'waiting') { '  (waits for ' + (($s.Missing | ForEach-Object { Split-Path -Leaf $_ }) -join ', ') + ')' } else { '' }
        '{0,-8} {1}{2}' -f $s.State, $it.Target, $extra
    }
    exit 0
}

# ---------------------------------------------------------------------------------------------------------------- the window

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
# A mistake in a button's code shows in the status line instead of the big crash dialog.
[System.Windows.Forms.Application]::SetUnhandledExceptionMode([System.Windows.Forms.UnhandledExceptionMode]::CatchException)
[System.Windows.Forms.Application]::add_ThreadException({
    param($sender, $e)
    if ($lblStatus) { $lblStatus.Text = 'Something went wrong (tell Claude): ' + $e.Exception.Message }
})

$script:items = @()
$script:states = @{}
$script:current = $null
$script:lastFiled = $null
$script:seen = @{}
$script:pending = @{}
$script:startTime = Get-Date
$script:inGemini = New-Object System.Collections.Generic.List[string]   # keys of the pictures whose prompt was copied

function Update-Queue {
    $script:items = @(Get-PaintItems $Root)
    $script:states = @{}
    foreach ($it in $script:items) { $script:states[$it.Target + '|' + $it.Line] = Get-ItemState $Root $it }
}
function Find-Same($it) {
    # The same picture in the queue just read again (the objects are new after Update-Queue).
    if ($null -eq $it) { return $null }
    $m = @($script:items | Where-Object { $_.Target -eq $it.Target -and $_.Line -eq $it.Line })
    if ($m.Count) { return $m[0] } else { return $null }
}
function Get-Key($it) { return $it.Target + '|' + $it.Line }
function Find-ByKey([string]$key) { return @($script:items | Where-Object { (Get-Key $_) -eq $key })[0] }
function Get-State($it) { return $script:states[$it.Target + '|' + $it.Line] }
function Get-Ready { return @($script:items | Where-Object { (Get-State $_).State -eq 'ready' }) }

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Paint queue'
$form.Size = New-Object System.Drawing.Size(880, 790)
$form.TopMost = $false  # a normal window, so Alt+Tab works (the owner, 2026-12-19); "Always on top" sets it
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

$lblCount = New-Object System.Windows.Forms.Label
$lblCount.SetBounds(10, 8, 530, 18)
$lblMode = New-Object System.Windows.Forms.Label
$lblMode.SetBounds(10, 26, 530, 18); $lblMode.ForeColor = [System.Drawing.Color]::DimGray
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.SetBounds(10, 48, 530, 36); $lblTitle.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
$lblTarget = New-Object System.Windows.Forms.Label
$lblTarget.SetBounds(10, 86, 530, 18)
$lblAttach = New-Object System.Windows.Forms.Label
$lblAttach.SetBounds(10, 106, 530, 48)
$lblNote = New-Object System.Windows.Forms.Label
$lblNote.SetBounds(10, 156, 530, 34); $lblNote.ForeColor = [System.Drawing.Color]::DarkOrange
$txtPrompt = New-Object System.Windows.Forms.TextBox
$txtPrompt.Multiline = $true; $txtPrompt.ReadOnly = $true; $txtPrompt.ScrollBars = 'Vertical'
$txtPrompt.SetBounds(10, 192, 525, 200)

function New-Button([string]$text, [int]$x, [int]$y, [int]$w) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.SetBounds($x, $y, $w, 30); $form.Controls.Add($b); return $b
}
$btnFiles = New-Button '1. Copy files' 10 400 130
$btnPrompt = New-Button '2. Copy prompt' 145 400 130
$btnShow = New-Button 'Show files' 280 400 120
$btnSource = New-Button 'Open prompt file' 405 400 130
$btnBack = New-Button '< Back' 10 436 100
$btnSkip = New-Button 'Next >' 115 436 100
$btnAll = New-Button 'All pictures...' 220 436 130
$btnRefresh = New-Button 'Refresh' 355 436 90

$chkWatch = New-Object System.Windows.Forms.CheckBox
$chkWatch.Text = 'File new downloads here'; $chkWatch.Checked = $true; $chkWatch.SetBounds(10, 472, 200, 22)
$chkTop = New-Object System.Windows.Forms.CheckBox
$chkTop.Text = 'Always on top'; $chkTop.Checked = $false; $chkTop.SetBounds(215, 472, 130, 22)
$chkTop.Add_CheckedChanged({ $form.TopMost = $chkTop.Checked })

$lblFiled = New-Object System.Windows.Forms.Label
$lblFiled.SetBounds(10, 498, 530, 34)
$pic = New-Object System.Windows.Forms.PictureBox
$pic.SetBounds(10, 534, 360, 180); $pic.SizeMode = 'Zoom'; $pic.BorderStyle = 'FixedSingle'
$btnCompare = New-Button 'Compare' 380 534 155
$btnGrid = New-Button 'Show the grid' 380 570 155
$btnOpenPic = New-Button 'Open the picture' 380 606 155
$btnUndo = New-Button 'Undo the filing' 380 642 155
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.SetBounds(10, 716, 840, 18); $lblStatus.ForeColor = [System.Drawing.Color]::DimGray

# In Gemini now: every picture whose prompt was copied. A download goes to it when it is the only one; with several,
# the queue asks which one the picture is.
$lblGem = New-Object System.Windows.Forms.Label
$lblGem.SetBounds(555, 8, 300, 36)
$lblGem.Text = "In Gemini now (prompt copied). A download is asked about when there are several here."
$lstGem = New-Object System.Windows.Forms.ListBox
$lstGem.SetBounds(555, 48, 300, 344); $lstGem.HorizontalScrollbar = $true
$btnGemShow = New-Button 'Show it' 555 400 145
$btnGemDone = New-Button 'Finished with it' 710 400 145
$form.Controls.AddRange(@($lblGem, $lstGem))

$form.Controls.AddRange(@($lblCount, $lblMode, $lblTitle, $lblTarget, $lblAttach, $lblNote, $txtPrompt, $chkWatch, $chkTop, $lblFiled, $pic, $lblStatus))

function Get-Rel([string]$p) { return $p.Substring($Root.Length).TrimStart('\', '/') -replace '\\', '/' }

function Show-Item($it) {
    $script:current = $it
    $ready = @(Get-Ready)
    $counts = @{ ready = 0; waiting = 0; done = 0; repair = 0 }
    foreach ($x in $script:items) { $counts[(Get-State $x).State]++ }
    $lblCount.Text = "To paint now: $($counts.ready)    waiting on something: $($counts.waiting)    done: $($counts.done)"
    if ($null -eq $it) {
        $lblTitle.Text = 'Nothing ready to paint.'
        $lblTarget.Text = ''; $lblAttach.Text = ''; $lblNote.Text = ''; $txtPrompt.Text = ''
        if ($counts.waiting) { $lblNote.Text = 'The rest wait on something (a mannequin Claude makes, an earlier sheet): "All pictures..." says what.' }
        return
    }
    $s = Get-State $it
    $pos = [array]::IndexOf($ready, $it)
    $lblTitle.Text = $(if ($pos -ge 0) { "($($pos + 1) of $($ready.Count))  " } else { "($($s.State))  " }) + $it.Heading
    $lblTarget.Text = 'Saves as: ' + $it.Target + $(if ($it.Tries -eq 'replace') { '   (a redo replaces it)' } else { '   (a redo is numbered _2, _3...)' })
    $att = for ($k = 0; $k -lt $it.Attach.Count; $k++) {
        $f = Find-Picture $Root $it.Attach[$k]
        "$($k + 1). " + $(if ($f) { Get-Rel $f } else { $it.Attach[$k] + '  (NOT MADE YET)' })
    }
    $lblAttach.Text = if ($it.Attach.Count) { 'Attach, in this order:  ' + ($att -join '   ') } else { 'Attach nothing.' }
    $notes = @()
    if ($it.Note) { $notes += $it.Note }
    if ($s.State -eq 'done') { $notes += 'Already painted (' + (Get-Rel $s.Done) + '): a new download makes a redo.' }
    if ($s.State -eq 'waiting') { $notes += 'Waits for: ' + (($s.Missing | ForEach-Object { Split-Path -Leaf $_ }) -join ', ') }
    $lblNote.Text = $notes -join '  '
    $txtPrompt.Text = $it.Prompt -replace "`n", "`r`n"
    Update-GemList
}

function Update-GemList {
    $lstGem.Items.Clear()
    foreach ($k in @($script:inGemini)) {
        $it = Find-ByKey $k
        if ($null -eq $it) { [void]$script:inGemini.Remove($k); continue }
        $mark = if ((Get-State $it).State -eq 'done') { '   (filed)' } else { '' }
        [void]$lstGem.Items.Add((Get-ShortName $it) + $mark)
    }
}

function Select-Picture([string]$file, $candidates) {
    # Asks which picture a download is: the download shown large, a button for each picture in Gemini now.
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = 'Which picture is this? (the name is the first line of Gemini''s reply and the chat''s title)'
    $dlg.Size = New-Object System.Drawing.Size(1180, 640); $dlg.TopMost = $true; $dlg.StartPosition = 'CenterScreen'
    $pb = New-Object System.Windows.Forms.PictureBox
    $pb.SetBounds(10, 10, 800, 580); $pb.SizeMode = 'Zoom'; $pb.BorderStyle = 'FixedSingle'
    $pb.Image = Load-Image $file
    $dlg.Controls.Add($pb)
    $script:chosen = $null
    $y = 10
    foreach ($c in $candidates) {
        $b = New-Object System.Windows.Forms.Button
        $b.SetBounds(820, $y, 335, 52); $b.TextAlign = 'MiddleLeft'
        $b.Text = (Get-ShortName $c) + "`n" + $c.Heading
        $b.Tag = $c
        $b.Add_Click({ param($sender, $e) $script:chosen = $sender.Tag; $dlg.Close() })
        $dlg.Controls.Add($b)
        $y += 58
    }
    $none = New-Object System.Windows.Forms.Button
    $none.SetBounds(820, $y + 10, 335, 40); $none.Text = 'None of these: leave it in Downloads'
    $none.Add_Click({ $script:chosen = $null; $dlg.Close() })
    $dlg.Controls.Add($none)
    [void]$dlg.ShowDialog($form)
    return $script:chosen
}

function Show-Next {
    Update-Queue
    $ready = @(Get-Ready)
    Show-Item $(if ($ready.Count) { $ready[0] } else { $null })
}

function Move-InReady([int]$step) {
    $ready = @(Get-Ready)
    if (-not $ready.Count) { return }
    $pos = [array]::IndexOf($ready, $script:current)
    $pos = if ($pos -lt 0) { 0 } else { ($pos + $step + $ready.Count) % $ready.Count }
    Show-Item $ready[$pos]
}

$btnPrompt.Add_Click({
    # The text in a variable first: inside a method's brackets the comma of -replace would split it into two arguments.
    if (-not $script:current) { return }
    $text = Get-CopyText $script:current
    [System.Windows.Forms.Clipboard]::SetText($text)
    $k = Get-Key $script:current
    if (-not $script:inGemini.Contains($k)) { $script:inGemini.Add($k) }
    Update-GemList
    $lblStatus.Text = 'Prompt copied, its name first (' + (Get-ShortName $script:current) + '): paste it in Gemini (Ctrl+V).'
})
$btnFiles.Add_Click({
    if (-not $script:current) { return }
    $sc = New-Object System.Collections.Specialized.StringCollection
    foreach ($a in $script:current.Attach) { $f = Find-Picture $Root $a; if ($f) { [void]$sc.Add($f) } }
    if ($sc.Count) { [System.Windows.Forms.Clipboard]::SetFileDropList($sc); $lblStatus.Text = "$($sc.Count) file(s) copied: paste them in Gemini's box (Ctrl+V), or use Show files and drag them." }
    else { $lblStatus.Text = 'Nothing to attach.' }
})
$btnShow.Add_Click({
    if (-not $script:current) { return }
    $dir = Join-Path ([IO.Path]::GetTempPath()) 'paint_queue_attach'
    if (Test-Path $dir) { Get-ChildItem -LiteralPath $dir -File | Remove-Item -Force }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $k = 1
    foreach ($a in $script:current.Attach) {
        $f = Find-Picture $Root $a
        if ($f) { Copy-Item -LiteralPath $f -Destination (Join-Path $dir ("$k - " + (Split-Path -Leaf $f))); $k++ }
    }
    Start-Process explorer.exe $dir
})
$btnSource.Add_Click({
    if ($script:current) { Start-Process notepad.exe (Join-Path $Root ('art_source/gemini/' + $script:current.Source)) }
})
$btnSkip.Add_Click({ Move-InReady 1 })
$btnGemShow.Add_Click({ $i = $lstGem.SelectedIndex; if ($i -ge 0 -and $i -lt $script:inGemini.Count) { $it = Find-ByKey $script:inGemini[$i]; if ($it) { Show-Item $it } } })
$lstGem.Add_DoubleClick({ $i = $lstGem.SelectedIndex; if ($i -ge 0 -and $i -lt $script:inGemini.Count) { $it = Find-ByKey $script:inGemini[$i]; if ($it) { Show-Item $it } } })
$btnGemDone.Add_Click({ $i = $lstGem.SelectedIndex; if ($i -ge 0 -and $i -lt $script:inGemini.Count) { $script:inGemini.RemoveAt($i); Update-GemList } })
$btnBack.Add_Click({ Move-InReady -1 })
$btnRefresh.Add_Click({ $keep = $script:current; Update-Queue; $same = Find-Same $keep; if ($same) { Show-Item $same } else { Show-Next } })

$btnAll.Add_Click({
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = 'All pictures (double-click one to show it)'; $dlg.Size = New-Object System.Drawing.Size(900, 600); $dlg.TopMost = $form.TopMost
    $lv = New-Object System.Windows.Forms.ListView
    $lv.View = 'Details'; $lv.FullRowSelect = $true; $lv.Dock = 'Fill'
    [void]$lv.Columns.Add('State', 70); [void]$lv.Columns.Add('Saves as', 430); [void]$lv.Columns.Add('Section', 220); [void]$lv.Columns.Add('Waits for', 160)
    foreach ($it in $script:items) {
        $s = Get-State $it
        $row = New-Object System.Windows.Forms.ListViewItem($s.State)
        [void]$row.SubItems.Add(($it.Target -replace '^art_source/gemini/', ''))
        [void]$row.SubItems.Add($it.Heading)
        $waits = if ($s.State -eq 'waiting') { ($s.Missing | ForEach-Object { Split-Path -Leaf $_ }) -join ', ' } else { '' }
        [void]$row.SubItems.Add($waits)
        $row.Tag = $it
        if ($s.State -eq 'ready') { $row.ForeColor = [System.Drawing.Color]::DarkGreen } elseif ($s.State -eq 'done') { $row.ForeColor = [System.Drawing.Color]::Gray }
        [void]$lv.Items.Add($row)
    }
    $lv.Add_DoubleClick({ if ($lv.SelectedItems.Count) { Show-Item $lv.SelectedItems[0].Tag; $dlg.Close() } })
    $dlg.Controls.Add($lv)
    [void]$dlg.ShowDialog($form)
})

function Load-Image([string]$path) {
    # Loads without locking the file (Image.FromFile keeps it open). WebP is not drawn by WinForms: returns $null.
    try { $bytes = [IO.File]::ReadAllBytes($path); $ms = New-Object IO.MemoryStream(, $bytes); return [System.Drawing.Image]::FromStream($ms) } catch { return $null }
}

function New-GridImage($img, [string]$grid) {
    if ($null -eq $img -or $grid -notmatch '^(\d+)x(\d+)$') { return $img }
    $cols = [int]$Matches[1]; $rows = [int]$Matches[2]
    $bmp = New-Object System.Drawing.Bitmap($img)
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Magenta, [Math]::Max(3, [int]($bmp.Width / 200)))
    for ($c = 1; $c -lt $cols; $c++) { $x = [int]($bmp.Width * $c / $cols); $gfx.DrawLine($pen, $x, 0, $x, $bmp.Height) }
    for ($r = 1; $r -lt $rows; $r++) { $y = [int]($bmp.Height * $r / $rows); $gfx.DrawLine($pen, 0, $y, $bmp.Width, $y) }
    $gfx.Dispose(); return $bmp
}

$script:filedImage = $null
$script:filedItem = $null
$script:gridOn = $false

function Show-Filed {
    if ($null -eq $script:lastFiled) { $pic.Image = $null; $lblFiled.Text = ''; return }
    $img = Load-Image $script:lastFiled.Path
    $script:filedImage = $img
    $size = if ($img) { " ($($img.Width) x $($img.Height))" } else { ' (WebP: no preview here, use Open the picture)' }
    $lblFiled.Text = 'Filed: ' + (Get-Rel $script:lastFiled.Path) + $size
    $pic.Image = if ($script:gridOn) { New-GridImage $img $script:filedItem.Grid } else { $img }
}

$btnGrid.Add_Click({ $script:gridOn = -not $script:gridOn; $btnGrid.Text = $(if ($script:gridOn) { 'Hide the grid' } else { 'Show the grid' }); Show-Filed })
$btnOpenPic.Add_Click({ if ($script:lastFiled) { Start-Process $script:lastFiled.Path } })
$btnUndo.Add_Click({
    if (-not $script:lastFiled) { return }
    $pic.Image = $null
    Undo-Picture $script:lastFiled
    $script:seen[$script:lastFiled.Download] = $true
    $back = $script:filedItem
    $lblStatus.Text = 'Filing undone: the picture is back in Downloads as ' + (Split-Path -Leaf $script:lastFiled.Download)
    $script:lastFiled = $null; $script:gridOn = $false; $btnGrid.Text = 'Show the grid'; Show-Filed
    Update-Queue; Show-Item (Find-Same $back)
})
$btnCompare.Add_Click({
    # Flicks between the new picture and its first attachment (the bare sheet or the mannequin): the poses must not move.
    if (-not $script:lastFiled -or -not $script:filedItem.Attach.Count) { $lblStatus.Text = 'Nothing to compare with.'; return }
    $a = Find-Picture $Root $script:filedItem.Attach[0]
    $imgA = if ($a) { Load-Image $a } else { $null }
    $imgB = $script:filedImage
    if (-not $imgA -or -not $imgB) { $lblStatus.Text = 'Cannot draw one of the two (WebP?).'; return }
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = 'Compare: the new picture and ' + (Split-Path -Leaf $a) + ' (click to pause)'
    $dlg.Size = New-Object System.Drawing.Size(1300, 780); $dlg.TopMost = $form.TopMost
    $pb = New-Object System.Windows.Forms.PictureBox; $pb.Dock = 'Fill'; $pb.SizeMode = 'Zoom'; $pb.Image = $imgB
    $dlg.Controls.Add($pb)
    $t = New-Object System.Windows.Forms.Timer; $t.Interval = 700
    $script:flick = $false
    $t.Add_Tick({ $script:flick = -not $script:flick; $pb.Image = $(if ($script:flick) { $imgA } else { $imgB }) })
    $pb.Add_Click({ $t.Enabled = -not $t.Enabled })
    $dlg.Add_FormClosed({ $t.Stop(); $t.Dispose() })
    $t.Start()
    [void]$dlg.ShowDialog($form)
})

# Downloads: a new picture is filed once its size has stopped changing (Chrome writes .crdownload first, then renames).
foreach ($f in (Get-ChildItem -LiteralPath $Downloads -File -ErrorAction SilentlyContinue)) { $script:seen[$f.FullName] = $true }
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 1000
$timer.Add_Tick({
    if (-not $chkWatch.Checked -or -not (Test-Path -LiteralPath $Downloads)) { return }
    foreach ($f in (Get-ChildItem -LiteralPath $Downloads -File -ErrorAction SilentlyContinue)) {
        if ($script:seen.ContainsKey($f.FullName)) { continue }
        if ($ImageExts -notcontains $f.Extension.ToLower()) { continue }
        $prev = $script:pending[$f.FullName]
        if ($null -eq $prev -or $prev -ne $f.Length -or $f.Length -eq 0) { $script:pending[$f.FullName] = $f.Length; continue }
        $script:pending.Remove($f.FullName)
        if (-not (Get-ImageExt $f.FullName)) { $script:seen[$f.FullName] = $true; $lblStatus.Text = 'Not a picture, left in Downloads: ' + $f.Name; continue }
        $cands = @($script:inGemini | ForEach-Object { Find-ByKey $_ } | Where-Object { $_ })
        if ($cands.Count -gt 1) {
            $timer.Stop()
            try { $item = Select-Picture $f.FullName $cands } finally { $timer.Start() }
            if ($null -eq $item) { $script:seen[$f.FullName] = $true; $lblStatus.Text = 'Left in Downloads: ' + $f.Name; continue }
        }
        elseif ($cands.Count -eq 1) { $item = $cands[0] }
        elseif ($script:current) { $item = $script:current }
        else { $script:seen[$f.FullName] = $true; $lblStatus.Text = 'A new download, but no picture is on show: ' + $f.Name; continue }
        try {
            $script:lastFiled = Save-Picture $Root $item $f.FullName
            $script:seen[$f.FullName] = $true
            $script:filedItem = $item
            $script:gridOn = $false; $btnGrid.Text = 'Show the grid'
            Show-Filed
            # Stay on it: a retake downloaded now is filed as its redo. "Next >" moves on.
            Update-Queue
            $same = Find-Same $item
            if ($same) { Show-Item $same }
            Update-GemList
            $lblStatus.Text = 'Filed as ' + (Get-ShortName $item) + '. Not good? Ask Gemini again and download: it is filed as a redo. Finished with it? Take it off the list.'
            [System.Media.SystemSounds]::Asterisk.Play()
        }
        catch { $lblStatus.Text = 'Could not file ' + $f.Name + ' yet, trying again: ' + $_.Exception.Message }
    }
})

$q = Get-QueueFiles $Root
$lblMode.Text = if ($q.Mode) { 'Gemini: ' + $q.Mode } else { '' }
$lblStatus.Text = 'Watching ' + $Downloads
Show-Next
$timer.Start()
[void]$form.ShowDialog()
$timer.Stop()
