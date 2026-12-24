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
# Sending: with the window open, F9 (F8 or F7 if another program holds it) pressed in Gemini's box pastes the picture's attachments, then
# its prompt, puts it on the "In Gemini now" list and shows the next one; the owner looks and presses Enter. The text starts with the
# picture's name (Gemini is asked to write it as its reply's first line). The two Copy buttons do the same by hand.
#
# Filing: a new picture in Downloads goes to the only picture on that list by itself; with several (or none) the downloads wait, and
# "Sort the downloads" shows them all side by side, each with the picture it probably is: by the chats that were open in the last
# seconds before it came (Get-ChatGuess), else by its shape, its background and the order they were sent. Nothing is filed there before the owner says so. Files are named by what they really
# are (PNG, JPEG, WebP). A second try of a hand-written sheet is numbered (sheet_a_2); a figure sheet is replaced (the bake reads one
# file), the old one kept in art_source/gemini/_replaced/ (not in git).
#
# Checks: each picture's shape, size (when a large one was asked) and flat background against what its prompt asks, told in red while
# the chat is still open. Remembered between openings, on this PC only: art_source/gemini/_paint_queue_state.json (not in git), with
# what is in Gemini and what waits to be sorted; Gemini's pictures downloaded while the window was closed are offered too.

param(
    [switch]$List,
    [switch]$SelfTest,
    [string]$Show,
    [string]$Downloads = (Join-Path $env:USERPROFILE 'Downloads'),
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$WindowTest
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

$script:readFiles = @{}   # prompt file -> its stamp and its pictures: a file is read again only when it has changed

function Get-PaintItems([string]$RootDir) {
    $q = Get-QueueFiles $RootDir
    $items = New-Object System.Collections.Generic.List[object]
    foreach ($rel in $q.Files) {
        $md = Join-Path $RootDir ('art_source/gemini/' + $rel)
        if (-not (Test-Path -LiteralPath $md)) { Write-Warning "paint_queue.txt names $rel, which does not exist"; continue }
        $info = Get-Item -LiteralPath $md
        $stamp = "$($info.LastWriteTimeUtc.Ticks) $($info.Length)"
        $known = $script:readFiles[$md]
        if (-not $known -or $known.Stamp -ne $stamp) {
            $known = [pscustomobject]@{ Stamp = $stamp; Items = @(Read-PromptFile $md $rel) }
            $script:readFiles[$md] = $known
        }
        foreach ($it in $known.Items) { $items.Add($it) }
    }
    return $items
}

function Read-PromptFile([string]$md, [string]$rel) {
    # The pictures of one prompt file, in its order.
    $items = New-Object System.Collections.Generic.List[object]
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

$script:folders = $null   # while the whole queue is looked at: folder -> its pictures, so each folder is listed once,
$script:found = $null     # and each picture looked for once: its path from the root -> its file

function Get-FolderPictures([string]$dir) {
    # name without extension (lower case) -> @(paths), of the pictures in a folder; $null if there is no such folder.
    if ($script:folders -and $script:folders.ContainsKey($dir)) { return $script:folders[$dir] }
    $map = $null
    if ([IO.Directory]::Exists($dir)) {
        $map = @{}
        foreach ($p in [IO.Directory]::GetFiles($dir)) {
            if ($ImageExts -notcontains [IO.Path]::GetExtension($p).ToLower()) { continue }
            $stem = [IO.Path]::GetFileNameWithoutExtension($p)
            if ($map.ContainsKey($stem)) { $map[$stem] += $p } else { $map[$stem] = @($p) }
        }
    }
    if ($script:folders) { $script:folders[$dir] = $map }
    return $map
}

function Get-States([string]$RootDir, $Items) {
    # The state of every picture: "target|line" -> Get-ItemState. Each folder is listed once.
    $script:folders = @{ '' = $null }; $script:found = @{ '' = $null }
    try { $out = @{}; foreach ($it in $Items) { $out[$it.Target + '|' + $it.Line] = Get-ItemState $RootDir $it } } finally { $script:folders = $null; $script:found = $null }
    return $out
}

function Find-Picture([string]$RootDir, [string]$RelPath) {
    # The file saved for this name: any image extension, else the latest numbered try. $null if none.
    if ($script:found -and $script:found.ContainsKey($RelPath)) { return $script:found[$RelPath] }
    $p = Search-Picture ([IO.Path]::GetFullPath([IO.Path]::Combine($RootDir, $RelPath)))
    if ($script:found) { $script:found[$RelPath] = $p }
    return $p
}

function Search-Picture([string]$full) {
    $dir = [IO.Path]::GetDirectoryName($full)
    $base = [IO.Path]::GetFileNameWithoutExtension($full)
    $map = Get-FolderPictures $dir
    if ($null -eq $map) { return $null }
    if ($map.ContainsKey($base)) {
        foreach ($e in $ImageExts) { foreach ($p in $map[$base]) { if ([IO.Path]::GetExtension($p) -eq $e) { return $p } } }
    }
    $best = $null; $bestN = 1
    foreach ($stem in $map.Keys) {
        if ($stem.StartsWith($base, 'OrdinalIgnoreCase') -and $stem -match ('^' + [regex]::Escape($base) + '_(\d+)$') -and [int]$Matches[1] -gt $bestN) { $bestN = [int]$Matches[1]; $best = $map[$stem][0] }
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

# ---------------------------------------------------------------------------------------------------------------- checking

function Test-Large($Item) { return $Item.Prompt -match '(?i)large, high-resolution' }   # the prompt asks for a large picture

function Get-Expected($Item) {
    # What the prompt asks for: Ratio (width / height, 0 if it does not say), Shape (its words), Key (the flat background's
    # colour: magenta, green, white or none) and Large (it asks for a large, high-resolution picture).
    $t = $Item.Note + "`n" + $Item.Prompt
    $m = [regex]::Match($t, '\b(16:9|9:16|1:1|4:3|3:4|3:2|2:3|5:3|2:1)\b')
    $shape = if ($m.Success) { $m.Groups[1].Value } elseif ($Item.Target -like "$FiguresDir/*") { '16:9' } else { '' }
    $ratio = 0.0
    if ($shape) { $p = $shape -split ':'; $ratio = [double]$p[0] / [double]$p[1] }
    $key = ''
    $b = [regex]::Match($Item.Prompt, '(?i)background pure (white)|pure (magenta|chroma green|white)(?: background| \(#)')
    if ($b.Success) { $key = ($b.Groups[1].Value + $b.Groups[2].Value).ToLower() -replace 'chroma ', '' }
    return [pscustomobject]@{ Ratio = $ratio; Shape = $shape; Key = $key; Large = (Test-Large $Item) }
}

function Get-PictureFacts([string]$Path) {
    # Width, height, and Edge: the share of the picture's edge that is flat white, magenta and green. $null: cannot be read (WebP).
    $img = Load-Image $Path
    if ($null -eq $img) { return $null }
    $facts = Get-ImageFacts $img
    $img.Dispose()
    return $facts
}

function Get-ImageFacts($img) {
    $n = 0; $white = 0; $magenta = 0; $green = 0
    $inX = [int]($img.Width * 0.006); $inY = [int]($img.Height * 0.006)
    for ($i = 1; $i -lt 60; $i++) {
        $x = [int]($img.Width * $i / 60); $y = [int]($img.Height * $i / 60)
        foreach ($c in @($img.GetPixel($x, $inY), $img.GetPixel($x, $img.Height - 1 - $inY), $img.GetPixel($inX, $y), $img.GetPixel($img.Width - 1 - $inX, $y))) {
            $n++; $r = $c.R; $g = $c.G; $b = $c.B
            if ($r -gt 232 -and $g -gt 232 -and $b -gt 232) { $white++ }
            elseif ($r -gt 170 -and $b -gt 170 -and $g -lt 110) { $magenta++ }
            elseif ($g -gt 150 -and $r -lt 130 -and $b -lt 130) { $green++ }
        }
    }
    return [pscustomobject]@{ Width = $img.Width; Height = $img.Height; Ratio = $img.Width / $img.Height; Edge = @{ white = $white / $n; magenta = $magenta / $n; green = $green / $n } }
}

function Test-Ground($Edge, [string]$Key) {
    # Whether a picture's edge is the flat background its prompt asks for; with none asked, it must not be a flat magenta or green one.
    if ($null -eq $Edge) { return $true }
    if ($Key) { return $Edge[$Key] -ge 0.6 }
    return $Edge['magenta'] -lt 0.9 -and $Edge['green'] -lt 0.9
}

function Get-Warnings($Facts, $Expected) {
    # What is wrong with a picture that can be told without looking at it, one short line each.
    $w = @()
    if ($null -eq $Facts) { return $w }
    if ($Expected.Ratio -gt 0 -and [Math]::Abs($Facts.Ratio / $Expected.Ratio - 1) -gt 0.06) { $w += "Shape: the prompt asks for $($Expected.Shape), this is $($Facts.Width) x $($Facts.Height)." }
    if ($Expected.Large -and $Facts.Width * $Facts.Height -lt 2000000) { $w += "Small: a large picture was asked for, this is $($Facts.Width) x $($Facts.Height)." }
    if (-not (Test-Ground $Facts.Edge $Expected.Key)) { $w += $(if ($Expected.Key) { "Background: it should be plain $($Expected.Key) to the edges." } else { 'Background: the prompt asks for no flat magenta or green one. Another picture?' }) }
    return $w
}

function Get-Suggestions($Arrivals, $Candidates) {
    # Which picture each download probably is. Arrivals: Ratio, Edge (Get-ImageFacts) and Chat (Get-ChatGuess, or ''), in the order they
    # came. Candidates: Name, Ratio, Key, Filed, in the order they were sent. Returns one index (or -1) per arrival: first by the chat,
    # unless the shape or the background says no; then those still to come by shape and background, then by background, then the rest
    # of them, then the filed ones (a redo).
    $a = @($Arrivals); $c = @($Candidates)
    $res = New-Object 'int[]' $a.Count
    for ($i = 0; $i -lt $a.Count; $i++) { $res[$i] = -1 }
    $used = @{}
    foreach ($pass in 'chat', 'shape', 'ground', 'order', 'redo') {
        for ($i = 0; $i -lt $a.Count; $i++) {
            if ($res[$i] -ge 0) { continue }
            for ($j = 0; $j -lt $c.Count; $j++) {
                if ($used[$j]) { continue }
                $known = $a[$i].Ratio -gt 0 -and $c[$j].Ratio -gt 0
                $same = $known -and [Math]::Abs($a[$i].Ratio / $c[$j].Ratio - 1) -le 0.06
                $ground = Test-Ground $a[$i].Edge $c[$j].Key
                $ok = switch ($pass) {
                    'chat' { $a[$i].Chat -and $a[$i].Chat -eq $c[$j].Name -and $ground -and ($same -or -not $known) }
                    'shape' { -not $c[$j].Filed -and $same -and $ground }
                    'ground' { -not $c[$j].Filed -and $ground }
                    'order' { -not $c[$j].Filed }
                    'redo' { $true }
                }
                if ($ok) { $res[$i] = $j; $used[$j] = $true; break }
            }
        }
    }
    return , $res
}

function Get-ChatGuess($Visits, [string[]]$Taken, [long]$Now, [double]$Seconds = 25) {
    # Whose download has just come. A download takes a few seconds and the owner is often in the next chat by then (2026-12-24: eleven
    # pictures took the name of the one after them). So of the chats open in the last seconds, the earliest that has not given its
    # picture yet. Visits: Name, From, To (ticks), in order. Returns Chat ('' if it cannot be told) and Sure (no other could be it).
    $since = $Now - [long]($Seconds * 10000000)
    $recent = @($Visits | Where-Object { $_.To -ge $since } | ForEach-Object { $_.Name } | Select-Object -Unique)
    $left = @($recent | Where-Object { $Taken -notcontains $_ })
    if ($left.Count) { return [pscustomobject]@{ Chat = $left[0]; Sure = ($recent.Count -eq 1) } }
    return [pscustomobject]@{ Chat = $(if ($recent.Count -eq 1) { $recent[0] } else { '' }); Sure = $false }   # one chat only, again: a redo
}

function Find-ChatName([string]$PageText, [string[]]$Names) {
    # The picture a chat is about, from its page's text: the last "Picture name: ..." of the prompts in it, else the only one of the
    # names that stands in it. '' if it cannot be told.
    $m = [regex]::Matches($PageText, 'Picture name:\s*([\w./-]+)')
    if ($m.Count) { $n = $m[$m.Count - 1].Groups[1].Value; if ($Names -contains $n) { return $n } }
    $in = @($Names | Where-Object { $PageText -match ('(?<![\w/-])' + [regex]::Escape($_) + '(?![\w/-])') } | Select-Object -Unique)
    if ($in.Count -eq 1) { return $in[0] }
    return ''
}

function Load-Image([string]$path) {
    # Loads without locking the file (Image.FromFile keeps it open). WebP is not drawn by WinForms: returns $null.
    try { $bytes = [IO.File]::ReadAllBytes($path); $ms = New-Object IO.MemoryStream(, $bytes); return [System.Drawing.Image]::FromStream($ms) } catch { return $null }
}

# ---------------------------------------------------------------------------------------------------------------- remembering

function Get-StatePath([string]$RootDir) { return Join-Path $RootDir 'art_source/gemini/_paint_queue_state.json' }

function Read-State([string]$RootDir) {
    # What the window knew when it was last open (this PC only, not in git): the pictures in Gemini, the downloads still to sort and
    # those told to be left alone, and when it last looked. An unreadable file is a fresh start.
    $s = [pscustomobject]@{ InGemini = @(); Tray = @(); Ignored = @(); LastSeen = $null; Pause = 900; LargeFirst = $true }
    $p = Get-StatePath $RootDir
    if (-not (Test-Path -LiteralPath $p)) { return $s }
    try {
        $j = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
        $s.InGemini = @($j.InGemini | Where-Object { $_ -and $_.Target } | ForEach-Object { [pscustomobject]@{ Target = [string]$_.Target; Line = [int]$_.Line; Filed = [bool]$_.Filed } })
        $s.Tray = @($j.Tray | Where-Object { $_ -and $_.Path } | ForEach-Object { [pscustomobject]@{ Path = [string]$_.Path; Chat = [string]$_.Chat; Sure = [bool]$_.Sure } })
        $s.Ignored = @($j.Ignored | Where-Object { $_ } | ForEach-Object { [string]$_ })
        if ($j.LastSeen) { $s.LastSeen = [long]$j.LastSeen }
        if ($j.Pause) { $s.Pause = [int]$j.Pause }
        if ($null -ne $j.LargeFirst) { $s.LargeFirst = [bool]$j.LargeFirst }
    }
    catch { Write-Warning "The paint queue's memory could not be read, starting fresh: $($_.Exception.Message)" }
    return $s
}

function Write-State([string]$RootDir, $State) {
    # Written beside and then put in place, so a crash halfway does not lose the old one.
    $p = Get-StatePath $RootDir
    $json = [pscustomobject]@{ InGemini = @($State.InGemini); Tray = @($State.Tray); Ignored = @($State.Ignored); LastSeen = $State.LastSeen; Pause = $State.Pause; LargeFirst = $State.LargeFirst } | ConvertTo-Json -Depth 4
    [IO.File]::WriteAllText("$p.new", $json, (New-Object Text.UTF8Encoding $false))
    Move-Item -LiteralPath "$p.new" -Destination $p -Force
}

function Get-MissedDownloads([string]$Folder, $State) {
    # Gemini's pictures that came while the window was closed: newer than its last look, not left alone, not already waiting.
    if ($null -eq $State.LastSeen) { return @() }
    $have = @($State.Tray | ForEach-Object { $_.Path }) + @($State.Ignored)
    return @(Get-ChildItem -LiteralPath $Folder -File -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -like 'Gemini_*' -and $ImageExts -contains $_.Extension.ToLower() -and $_.CreationTimeUtc.Ticks -gt $State.LastSeen -and $have -notcontains $_.FullName
        } | Sort-Object CreationTimeUtc | ForEach-Object { $_.FullName })
}

function Get-SendOrder($Items, [bool]$LargeFirst) {
    # The order the pictures are offered in: the queue's own, or those whose prompt asks for a large picture first (Gemini gives large
    # ones for a while and then only small ones), each half in the queue's order.
    $all = @($Items)
    if (-not $LargeFirst) { return $all }
    $large = New-Object System.Collections.Generic.List[object]; $rest = New-Object System.Collections.Generic.List[object]
    foreach ($it in $all) { if (Test-Large $it) { $large.Add($it) } else { $rest.Add($it) } }
    return $large.ToArray() + $rest.ToArray()
}

function Find-Listed($Items, $Entry) {
    # The queue's picture for a remembered one. Its line moves when the prompt file is edited: then the nearest of the same name.
    $same = @($Items | Where-Object { $_.Target -eq $Entry.Target })
    if (-not $same.Count) { return $null }
    return @($same | Sort-Object { [Math]::Abs($_.Line - $Entry.Line) })[0]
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

    # What the prompt asks for, and what is wrong with a picture.
    function Make([int]$w, [int]$h, $color, [string]$name) {
        $b = New-Object System.Drawing.Bitmap($w, $h); $g2 = [System.Drawing.Graphics]::FromImage($b); $g2.Clear($color)
        $g2.FillEllipse([System.Drawing.Brushes]::SaddleBrown, [int]($w * 0.3), [int]($h * 0.3), [int]($w * 0.4), [int]($h * 0.4)); $g2.Dispose()
        $p = Join-Path $tmp "dl/$name"; $b.Save($p, [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose(); return $p
    }
    $ask = [pscustomobject]@{ Target = 'art_source/gemini/x/a.png'; Note = ''; Prompt = 'Create a large, high-resolution image, 16:9, on a flat pure magenta background (#FF00FF).' }
    $e = Get-Expected $ask
    Check ($e.Shape -eq '16:9' -and $e.Key -eq 'magenta' -and $e.Large) "asked for: $($e.Shape), $($e.Key), $($e.Large)"
    Check ((Get-Expected $items[0]).Shape -eq '16:9') 'a figure sheet is 16:9 without saying so'
    Check ((Get-Expected ([pscustomobject]@{ Target = 'a'; Note = ''; Prompt = 'Weapons 22:1, keep the background pure white' })).Shape -eq '') '22:1 is not 2:1'
    Check ((Get-Expected ([pscustomobject]@{ Target = 'a'; Note = ''; Prompt = 'keep the background pure white' })).Key -eq 'white') 'a white background'
    Check ((Get-Expected ([pscustomobject]@{ Target = 'a'; Note = ''; Prompt = 'between them, is **one flat, pure magenta (#FF00FF)** and nothing else' })).Key -eq 'magenta') 'the map''s way of saying it'
    Check ((Get-Expected ([pscustomobject]@{ Target = 'a'; Note = ''; Prompt = 'draw nothing that is in it, and no magenta' })).Key -eq '') 'no magenta is no background'
    $good = Make 2688 1512 ([System.Drawing.Color]::Magenta) 'good.png'
    Check (@(Get-Warnings (Get-PictureFacts $good) $e).Count -eq 0) 'nothing wrong with a good picture'
    $bad = Make 800 800 ([System.Drawing.Color]::White) 'bad.png'
    $w = @(Get-Warnings (Get-PictureFacts $bad) $e)
    Check ($w.Count -eq 3 -and $w[0] -like 'Shape*' -and $w[1] -like 'Small*' -and $w[2] -like 'Background*') "shape, size and background told: $($w -join ' ')"
    Check ($null -eq (Get-PictureFacts $txt)) 'a file that cannot be drawn has no facts'

    # Which download is which.
    $cs = @([pscustomobject]@{ Name = 'a'; Ratio = 1.0; Filed = $false }, [pscustomobject]@{ Name = 'b'; Ratio = 1.7778; Filed = $false }, [pscustomobject]@{ Name = 'c'; Ratio = 1.0; Filed = $false }, [pscustomobject]@{ Name = 'd'; Ratio = 1.0; Filed = $true })
    function Arr([double]$r, [string]$chat = '') { return [pscustomobject]@{ Ratio = $r; Chat = $chat } }
    Check (((Get-Suggestions @((Arr 1.778), (Arr 1.0), (Arr 1.0)) $cs) -join ',') -eq '1,0,2') 'suggested by shape, then order'
    Check (((Get-Suggestions @((Arr 1.0), (Arr 1.0 'a')) $cs) -join ',') -eq '2,0') 'the open chat comes before the order'
    Check (((Get-Suggestions @((Arr 1.0 'd')) $cs) -join ',') -eq '3') 'a redo known by its chat'
    Check (((Get-Suggestions @((Arr 1.0), (Arr 1.0), (Arr 1.0), (Arr 1.0), (Arr 1.0)) $cs) -join ',') -eq '0,2,1,3,-1') 'none twice, then a redo, then unknown'
    Check ((Find-ChatName "Picture name: x/a`n... Picture name: x/b`nx/b" @('x/a', 'x/b')) -eq 'x/b') 'the chat''s last prompt names it'
    Check ((Find-ChatName 'x/sheet_a2 and x/sheet_a' @('x/sheet_a', 'x/sheet_b')) -eq 'x/sheet_a') 'a name alone in the page'
    Check ((Find-ChatName 'x/a or x/b' @('x/a', 'x/b')) -eq '' -and (Find-ChatName 'Hello' @('x/a')) -eq '') 'an unclear page names nothing'

    # A download by its shape and its background: what the queue got wrong on 2026-12-24.
    $flat = { param($m, $w) @{ magenta = $m; white = $w; green = 0.0 } }
    $c3 = @([pscustomobject]@{ Name = 'marks'; Ratio = 1.0; Key = 'magenta'; Filed = $false }, [pscustomobject]@{ Name = 'mail'; Ratio = 1.7778; Key = 'white'; Filed = $false }, [pscustomobject]@{ Name = 'cracked'; Ratio = 1.0; Key = ''; Filed = $false })
    $a3 = @([pscustomobject]@{ Ratio = 1.0; Edge = (& $flat 0.0 0.0); Chat = 'marks' }, [pscustomobject]@{ Ratio = 1.0; Edge = (& $flat 1.0 0.0); Chat = 'mail' }, [pscustomobject]@{ Ratio = 1.778; Edge = (& $flat 0.0 1.0); Chat = 'cracked' })
    Check (((Get-Suggestions $a3 $c3) -join ',') -eq '2,0,1') 'a chat the shape or the background contradicts is not believed'
    # ...and the chats themselves: every file comes when the owner is already in the next chat.
    $sec = 10000000; $names = 'ice', 'swamp', 'crags', 'ranges', 'giants', 'dunes'
    $vis = @(); $taken = @(); $got = @()
    for ($k = 0; $k -lt $names.Count; $k++) {
        $vis += [pscustomobject]@{ Name = $names[$k]; From = ($k * 6 * $sec); To = ($k * 6 + 6) * $sec }
        if ($k -gt 0) { $r = Get-ChatGuess $vis $taken (($k * 6 + 1) * $sec); $got += $r.Chat; $taken += $r.Chat; Check (-not $r.Sure) 'two chats open lately: not sure' }
    }
    $r = Get-ChatGuess $vis $taken (37 * $sec); $got += $r.Chat
    Check (($got -join ' ') -eq ($names -join ' ')) "each download goes to its own chat, not the next: $($got -join ' ')"
    $r = Get-ChatGuess $vis @() (58 * $sec); Check ($r.Chat -eq 'dunes' -and $r.Sure) 'one chat open for long: known'
    $r = Get-ChatGuess $vis @('dunes') (58 * $sec); Check ($r.Chat -eq 'dunes' -and -not $r.Sure) 'the same chat again: perhaps a redo'
    Check ((Get-ChatGuess @() @() (5 * $sec)).Chat -eq '') 'no chat read, no guess'

    # Remembering.
    $fresh = Read-State $tmp
    Check ($fresh.InGemini.Count -eq 0 -and $null -eq $fresh.LastSeen -and @(Get-MissedDownloads (Join-Path $tmp 'dl') $fresh).Count -eq 0) 'the first opening takes no old downloads'
    $late = Join-Path $tmp 'dl/Gemini_Generated_Image_late.png'; Copy-Item -LiteralPath $bad -Destination $late
    $fresh.InGemini = @([pscustomobject]@{ Target = $items[4].Target; Line = $items[4].Line + 3; Filed = $false }); $fresh.Ignored = @('C:\one.png')
    $fresh.LastSeen = (Get-Date).ToUniversalTime().AddMinutes(-1).Ticks
    Write-State $tmp $fresh; $back = Read-State $tmp
    Check ($back.InGemini.Count -eq 1 -and $back.Ignored.Count -eq 1 -and $back.LastSeen -eq $fresh.LastSeen) 'the memory is read back'
    Check ((Find-Listed $items $back.InGemini[0]).Target -eq $items[4].Target) 'found again after the prompt file was edited'
    Check (@(Get-MissedDownloads (Join-Path $tmp 'dl') $back) -contains $late) 'a picture that came while closed'
    $back.Ignored = @($late)
    Check (@(Get-MissedDownloads (Join-Path $tmp 'dl') $back) -notcontains $late) 'one left alone stays left alone'
    Set-Content -LiteralPath (Get-StatePath $tmp) -Value '{ broken'
    Check ((Read-State $tmp 3>$null).InGemini.Count -eq 0) 'a broken memory is a fresh start'

    $real = @(Get-PaintItems $Root)
    Check ($real.Count -gt 0) 'the real queue reads'
    Remove-Item -LiteralPath $tmp -Recurse -Force
    if ($script:fails) { Write-Host "PAINT QUEUE TEST: FAILED ($script:fails of $script:checks checks)" -ForegroundColor Red; exit 1 }
    Write-Host "PAINT QUEUE TEST: PASSED ($script:checks checks)"
    exit 0
}

if ($SelfTest) { Add-Type -AssemblyName System.Drawing; Invoke-SelfTest }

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
    $all = @(Get-PaintItems $Root); $states = Get-States $Root $all
    foreach ($it in $all) {
        $s = $states[$it.Target + '|' + $it.Line]
        $extra = if ($s.State -eq 'waiting') { '  (waits for ' + (($s.Missing | ForEach-Object { Split-Path -Leaf $_ }) -join ', ') + ')' } else { '' }
        '{0,-8} {1}{2}' -f $s.State, $it.Target, $extra
    }
    exit 0
}

# ---------------------------------------------------------------------------------------------------------------- the window

Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes
# Windows' own calls: the key that works while Gemini is in front, the paste it presses, and which window is in front.
Add-Type -ReferencedAssemblies System.Windows.Forms @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Windows.Forms;
public class PasteKey : NativeWindow {
    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mods, uint vk);
    [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr h, int id);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    public event EventHandler Pressed;
    public PasteKey() { CreateHandle(new CreateParams()); }
    public bool Register(int vk) { return RegisterHotKey(Handle, 1, 0x4000, (uint)vk); }
    public void Release() { UnregisterHotKey(Handle, 1); DestroyHandle(); }
    protected override void WndProc(ref Message m) {
        if (m.Msg == 0x0312 && Pressed != null) Pressed(this, EventArgs.Empty);
        base.WndProc(ref m);
    }
    public static IntPtr Front() { return GetForegroundWindow(); }
    public static string FrontProgram() {
        uint pid; GetWindowThreadProcessId(GetForegroundWindow(), out pid);
        try { return Process.GetProcessById((int)pid).ProcessName.ToLowerInvariant(); } catch { return ""; }
    }
    public static void CtrlV() {
        keybd_event(0x11, 0, 0, UIntPtr.Zero); keybd_event(0x56, 0, 0, UIntPtr.Zero);
        keybd_event(0x56, 0, 2, UIntPtr.Zero); keybd_event(0x11, 0, 2, UIntPtr.Zero);
    }
}
'@
$Browsers = @('chrome', 'brave', 'msedge', 'firefox', 'opera', 'vivaldi')

[System.Windows.Forms.Application]::EnableVisualStyles()
# A mistake in a button's code shows in the status line instead of the big crash dialog.
[System.Windows.Forms.Application]::SetUnhandledExceptionMode([System.Windows.Forms.UnhandledExceptionMode]::CatchException)
[System.Windows.Forms.Application]::add_ThreadException({
    param($sender, $e)
    if ($lblStatus) { $lblStatus.Text = 'Something went wrong (tell Claude): ' + $e.Exception.Message }
})

$script:items = @()
$script:order = @()   # the items in the order they are offered (Get-SendOrder)
$script:states = @{}
$script:current = $null
$script:filedStack = New-Object System.Collections.Generic.List[object]   # what was filed, the last at the end: Undo goes back one by one
$script:seen = @{}
$script:pending = @{}
$script:memory = Read-State $Root
$script:inGemini = New-Object System.Collections.Generic.List[object]   # { Target, Line, Filed }: the pictures sent to Gemini
$script:tray = New-Object System.Collections.Generic.List[object]       # { Path, Chat, Sure }: downloads waiting to be sorted
$script:sorting = $false

function Update-Queue {
    $script:items = @(Get-PaintItems $Root)
    $script:states = Get-States $Root $script:items
    $script:order = @(Get-SendOrder $script:items $chkLarge.Checked)
}
function Find-Same($it) {
    # The same picture in the queue just read again (the objects are new after Update-Queue).
    if ($null -eq $it) { return $null }
    return Find-Listed $script:items $it
}
function Get-State($it) { return $script:states[$it.Target + '|' + $it.Line] }
function Get-Ready { return @($script:items | Where-Object { (Get-State $_).State -eq 'ready' }) }
function Get-Entry($it) { return @($script:inGemini | Where-Object { $_.Target -eq $it.Target -and $_.Line -eq $it.Line })[0] }
function Get-ToSend {
    # Ready, and not in Gemini already: what Next and the paste key go through.
    return @($script:order | Where-Object { (Get-State $_).State -eq 'ready' -and -not (Get-Entry $_) })
}
function Save-Memory {
    $script:memory.InGemini = $script:inGemini.ToArray()
    $script:memory.Tray = $script:tray.ToArray()
    $script:memory.Ignored = @($script:memory.Ignored | Where-Object { Test-Path -LiteralPath $_ })
    $script:memory.LastSeen = (Get-Date).ToUniversalTime().Ticks
    $script:memory.Pause = [int]$numPause.Value
    $script:memory.LargeFirst = $chkLarge.Checked
    try { Write-State $Root $script:memory } catch { $lblStatus.Text = 'Could not write what is in Gemini: ' + $_.Exception.Message }
}
function Get-Sound([bool]$good) { if ($good) { [System.Media.SystemSounds]::Asterisk.Play() } else { [System.Media.SystemSounds]::Hand.Play() } }

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Paint queue'
$form.ClientSize = New-Object System.Drawing.Size(864, 752)
$form.TopMost = $false  # a normal window, so Alt+Tab works (the owner, 2026-12-19); "Always on top" sets it
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$tips = New-Object System.Windows.Forms.ToolTip
$tips.AutoPopDelay = 20000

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
$txtPrompt.SetBounds(10, 192, 525, 160)
$lblKey = New-Object System.Windows.Forms.Label
$lblKey.SetBounds(10, 360, 530, 34); $lblKey.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
$lblKey.ForeColor = [System.Drawing.Color]::DarkGreen

function New-Button([string]$text, [int]$x, [int]$y, [int]$w, [string]$tip = '') {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text; $b.SetBounds($x, $y, $w, 30); $form.Controls.Add($b)
    if ($tip) { $tips.SetToolTip($b, $tip) }
    return $b
}
$btnFiles = New-Button 'Copy files' 10 400 130 'By hand, without the key: the attachments, to paste in Gemini.'
$btnPrompt = New-Button 'Copy prompt' 145 400 130 'By hand, without the key: the prompt, to paste in Gemini. The picture goes on the "In Gemini now" list.'
$btnShow = New-Button 'Show files' 280 400 120 'The attachments in a folder, numbered, to drag into Gemini.'
$btnSource = New-Button 'Open prompt file' 405 400 130
$btnBack = New-Button '< Back' 10 436 100
$btnSkip = New-Button 'Next >' 115 436 100 'The next picture not sent to Gemini yet.'
$btnAll = New-Button 'All pictures...' 220 436 130
$btnRefresh = New-Button 'Refresh' 355 436 90 'Reads the prompt files and the pictures again.'

$chkWatch = New-Object System.Windows.Forms.CheckBox
$chkWatch.Text = 'Watch the downloads'; $chkWatch.Checked = $true; $chkWatch.SetBounds(10, 472, 190, 22)
$chkTop = New-Object System.Windows.Forms.CheckBox
$chkTop.Text = 'Always on top'; $chkTop.Checked = $false; $chkTop.SetBounds(425, 472, 115, 22)
$chkTop.Add_CheckedChanged({ $form.TopMost = $chkTop.Checked })
$chkLarge = New-Object System.Windows.Forms.CheckBox
$chkLarge.Text = 'Those that need to be large first'; $chkLarge.Checked = $script:memory.LargeFirst; $chkLarge.SetBounds(205, 472, 215, 22)
$tips.SetToolTip($chkLarge, 'Gemini gives large pictures for a while, then only small ones: the pictures whose prompt asks for a large one are offered first. Untick it for the order of paint_queue.txt, once they come small.')
$chkLarge.Add_CheckedChanged({ $script:order = @(Get-SendOrder $script:items $chkLarge.Checked); Save-Memory; Show-Item (Get-NextToSend $null) })

$lblFiled = New-Object System.Windows.Forms.Label
$lblFiled.SetBounds(10, 500, 840, 30)
$pic = New-Object System.Windows.Forms.PictureBox
$pic.SetBounds(10, 534, 360, 190); $pic.SizeMode = 'Zoom'; $pic.BorderStyle = 'FixedSingle'
$btnCompare = New-Button 'Compare' 380 534 155 'Flicks between the new picture and its first attachment: the poses must not move.'
$btnGrid = New-Button 'Show the grid' 380 570 155
$btnOpenPic = New-Button 'Open the picture' 380 606 155
$btnUndo = New-Button 'Undo the filing' 380 642 155 'The last picture filed goes back to Downloads and waits to be sorted. Again: the one before it.'
$lblChecks = New-Object System.Windows.Forms.Label
$lblChecks.SetBounds(555, 534, 300, 190)
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.SetBounds(10, 730, 844, 18); $lblStatus.ForeColor = [System.Drawing.Color]::DimGray

# In Gemini now: every picture sent. A download goes to it by itself when it is the only one; with several, the downloads wait
# to be sorted all together. A filed one stays, for a redo, until the next batch begins.
$lblGem = New-Object System.Windows.Forms.Label
$lblGem.SetBounds(555, 8, 300, 36)
$lblGem.Text = 'In Gemini now. A filed one stays for a redo until the next batch begins.'
$lstGem = New-Object System.Windows.Forms.ListBox
$lstGem.SetBounds(555, 48, 300, 304); $lstGem.HorizontalScrollbar = $true; $lstGem.IntegralHeight = $false
$btnSort = New-Button 'No downloads to sort' 555 358 300 'The downloads that came, side by side, each with the picture it probably is: look, correct, and file them all at once.'
$btnSort.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
$btnGemShow = New-Button 'Show it' 555 400 145 'Shows the marked picture on the left, to send it again or look at its prompt.'
$btnGemDone = New-Button 'Take it off' 710 400 145 'The marked picture is not in Gemini after all: it is to be sent again.'
$btnGemClear = New-Button 'Take off the filed ones' 555 436 300
$lblPause = New-Object System.Windows.Forms.Label
$lblPause.Text = 'Pause between the two pastes (ms)'; $lblPause.SetBounds(555, 474, 215, 20)
$numPause = New-Object System.Windows.Forms.NumericUpDown
$numPause.Minimum = 200; $numPause.Maximum = 6000; $numPause.Increment = 100; $numPause.SetBounds(775, 471, 80, 24)
$numPause.Value = [Math]::Max(200, [Math]::Min(6000, $script:memory.Pause))
$tips.SetToolTip($numPause, 'The paste key pastes the files, waits this long, then pastes the prompt. Longer if Gemini misses the prompt.')

$form.Controls.AddRange(@($lblCount, $lblMode, $lblTitle, $lblTarget, $lblAttach, $lblNote, $txtPrompt, $lblKey, $chkWatch, $chkTop, $chkLarge, $lblFiled, $pic,
        $lblChecks, $lblStatus, $lblGem, $lstGem, $lblPause, $numPause))

function Get-Rel([string]$p) { return $p.Substring($Root.Length).TrimStart('\', '/') -replace '\\', '/' }

function Show-Item($it) {
    $script:current = $it
    $toSend = @(Get-ToSend)
    $counts = @{ ready = 0; waiting = 0; done = 0; repair = 0 }
    foreach ($x in $script:items) { $counts[(Get-State $x).State]++ }
    $inG = @($script:inGemini | Where-Object { -not $_.Filed }).Count
    $big = @($toSend | Where-Object { Test-Large $_ }).Count
    $lblCount.Text = "To send: $($toSend.Count)$(if ($big) { " ($big large)" })    in Gemini: $inG    waiting on something: $($counts.waiting)    done: $($counts.done)"
    Update-GemList
    if ($null -eq $it) {
        $lblTitle.Text = 'Nothing left to send.'
        $lblTarget.Text = ''; $lblAttach.Text = ''; $lblNote.Text = ''; $txtPrompt.Text = ''
        if ($counts.waiting) { $lblNote.Text = 'The rest wait on something (a mannequin Claude makes, an earlier sheet): "All pictures..." says what.' }
        return
    }
    $s = Get-State $it
    $pos = [array]::IndexOf($toSend, $it)
    $where = if ($pos -ge 0) { "($($pos + 1) of $($toSend.Count))  " } elseif ($s.State -eq 'ready') { '(in Gemini)  ' } else { "($($s.State))  " }
    $lblTitle.Text = $where + $it.Heading
    $lblTarget.Text = $(if (Test-Large $it) { 'LARGE.  ' } else { '' }) + 'Saves as: ' + $it.Target + $(if ($it.Tries -eq 'replace') { '   (a redo replaces it)' } else { '   (a redo is numbered _2, _3...)' })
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
}

function Update-GemList {
    $mark = $lstGem.SelectedIndex
    $lstGem.Items.Clear()
    foreach ($e in $script:inGemini.ToArray()) {
        $it = Find-Listed $script:items $e
        if ($null -eq $it) { [void]$script:inGemini.Remove($e); continue }   # its prompt file left the queue
        $e.Line = $it.Line
        [void]$lstGem.Items.Add((Get-ShortName $it) + $(if ($e.Filed) { '   (filed)' } else { '' }))
    }
    if ($mark -ge 0 -and $mark -lt $lstGem.Items.Count) { $lstGem.SelectedIndex = $mark }
    $n = $script:tray.Count
    $btnSort.Text = if ($n) { "Sort the downloads ($n)" } else { 'No downloads to sort' }
    $btnSort.BackColor = if ($n) { [System.Drawing.Color]::PaleGreen } else { [System.Drawing.SystemColors]::Control }
}

function Get-MarkedItem {
    $i = $lstGem.SelectedIndex
    if ($i -lt 0 -or $i -ge $script:inGemini.Count) { $lblStatus.Text = 'Mark a picture in the list first.'; return $null }
    return Find-Listed $script:items $script:inGemini[$i]
}

function Get-NextToSend($after) {
    # The first picture to send that comes after this one in the queue, else the first of all.
    $toSend = @(Get-ToSend)
    if (-not $toSend.Count) { return $null }
    $from = [array]::IndexOf($script:order, $after)
    foreach ($x in $toSend) { if ([array]::IndexOf($script:order, $x) -gt $from) { return $x } }
    return $toSend[0]
}

function Show-Next {
    Update-Queue
    Show-Item (Get-NextToSend $null)
}

function Move-Shown([int]$step) {
    if ($step -gt 0) { Show-Item (Get-NextToSend $script:current); return }
    $toSend = @(Get-ToSend)
    if (-not $toSend.Count) { Show-Item $null; return }
    $from = [array]::IndexOf($script:order, $script:current)
    $before = @($toSend | Where-Object { [array]::IndexOf($script:order, $_) -lt $from })
    Show-Item $(if ($before.Count) { $before[-1] } else { $toSend[-1] })
}

# --- sending: by the paste key, or by hand with the two Copy buttons

function Set-Clip($data) {
    # Several tries: the browser may be reading the clipboard at that moment.
    [System.Windows.Forms.Clipboard]::SetDataObject($data, $true, 10, 50)
}
function Send-CtrlV { [PasteKey]::CtrlV() }   # these three on their own so the window's test can stand in for them
function Get-Front { return [PasteKey]::Front() }
function Get-FrontProgram { return [PasteKey]::FrontProgram() }
function Set-ClipText($it) {
    $d = New-Object System.Windows.Forms.DataObject
    $d.SetText((Get-CopyText $it), [System.Windows.Forms.TextDataFormat]::UnicodeText)
    Set-Clip $d
}
function Set-ClipFiles($it) {
    # The attachments that exist, on the clipboard; returns how many.
    $sc = New-Object System.Collections.Specialized.StringCollection
    foreach ($a in $it.Attach) { $f = Find-Picture $Root $a; if ($f) { [void]$sc.Add($f) } }
    if ($sc.Count) { $d = New-Object System.Windows.Forms.DataObject; $d.SetFileDropList($sc); Set-Clip $d }
    return $sc.Count
}
function Add-Sent($it) {
    # On the "In Gemini now" list. When every picture there is filed, a new batch begins and they leave it.
    if (-not @($script:inGemini | Where-Object { -not $_.Filed }).Count) { $script:inGemini.Clear() }
    $e = Get-Entry $it
    if ($e) { $e.Filed = $false } else { $script:inGemini.Add([pscustomobject]@{ Target = $it.Target; Line = $it.Line; Filed = $false }) }
    Save-Memory
}

$script:paste = $null   # what the paste key is doing: { Item, Window, Step }
$pasteTimer = New-Object System.Windows.Forms.Timer
function Stop-Paste([string]$why) { $pasteTimer.Stop(); $script:paste = $null; $lblStatus.Text = $why; Get-Sound $false }

function Start-Paste {
    if ($script:paste) { return }
    $it = $script:current
    if ($null -eq $it) { Stop-Paste 'Nothing left to send.'; return }
    if ($Browsers -notcontains (Get-FrontProgram)) { Stop-Paste 'Click in Gemini''s box first, then press the key there: the browser was not in front.'; return }
    $lost = @($it.Attach | Where-Object { -not (Find-Picture $Root $_) })
    if ($lost.Count) { Stop-Paste ('Not sent: it waits for ' + (Split-Path -Leaf $lost[0])); return }
    $script:paste = [pscustomobject]@{ Item = $it; Window = (Get-Front); Step = 'prompt' }
    try {
        if (Set-ClipFiles $it) { Send-CtrlV; $pasteTimer.Interval = [int]$numPause.Value } else { $pasteTimer.Interval = 50 }
        $lblStatus.Text = 'Pasting ' + (Get-ShortName $it) + '...'
        $pasteTimer.Start()
    }
    catch { Stop-Paste ('Could not paste the files: ' + $_.Exception.Message) }
}

$pasteTimer.Add_Tick({
    $pasteTimer.Stop()
    $p = $script:paste
    if ($null -eq $p) { return }
    try {
        if ($p.Step -eq 'prompt') {
            if ((Get-Front) -ne $p.Window) { Stop-Paste 'Another window came in front before the prompt was pasted: empty Gemini''s box and press the key again.'; return }
            Set-ClipText $p.Item
            Send-CtrlV
            $p.Step = 'next'; $pasteTimer.Interval = 300; $pasteTimer.Start()
            return
        }
        $script:paste = $null
        Add-Sent $p.Item
        Show-Item (Get-NextToSend $p.Item)
        $lblStatus.Text = 'Pasted ' + (Get-ShortName $p.Item) + ': look that its ' + $p.Item.Attach.Count + ' file(s) and its prompt are there, and press Enter. The next one is ready for the key.'
        Get-Sound $true
    }
    catch { Stop-Paste ('Could not paste the prompt: ' + $_.Exception.Message) }
})

$btnPrompt.Add_Click({
    if (-not $script:current) { return }
    Set-ClipText $script:current
    Add-Sent $script:current
    Show-Item $script:current
    $lblStatus.Text = 'Prompt copied, its name first (' + (Get-ShortName $script:current) + '): paste it in Gemini (Ctrl+V).'
})
$btnFiles.Add_Click({
    if (-not $script:current) { return }
    $n = Set-ClipFiles $script:current
    $lblStatus.Text = if ($n) { "$n file(s) copied: paste them in Gemini's box (Ctrl+V), or use Show files and drag them." } else { 'Nothing to attach.' }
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
$btnSkip.Add_Click({ Move-Shown 1 })
$btnBack.Add_Click({ Move-Shown -1 })
$btnGemShow.Add_Click({ $it = Get-MarkedItem; if ($it) { Show-Item $it } })
$lstGem.Add_DoubleClick({ $it = Get-MarkedItem; if ($it) { Show-Item $it } })
$btnGemDone.Add_Click({
    if (-not (Get-MarkedItem)) { return }
    $script:inGemini.RemoveAt($lstGem.SelectedIndex); Save-Memory; Show-Item $script:current
})
$btnGemClear.Add_Click({ [void]$script:inGemini.RemoveAll([Predicate[object]] { param($e) $e.Filed }); Save-Memory; Show-Item $script:current })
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
    $dlg.Dispose()
})

# --- filing: what came, checked, shown and put in its place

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
$script:gridOn = $false

function Get-LastFiled { if ($script:filedStack.Count) { return $script:filedStack[$script:filedStack.Count - 1] } else { return $null } }

function Show-Filed {
    $last = Get-LastFiled
    if ($null -eq $last) { $pic.Image = $null; $lblFiled.Text = ''; $lblChecks.Text = ''; $script:filedImage = $null; return }
    $img = Load-Image $last.Filed.Path
    $script:filedImage = $img
    $size = if ($img) { " ($($img.Width) x $($img.Height))" } else { ' (WebP: no preview here, use Open the picture)' }
    $lblFiled.Text = 'Filed: ' + (Get-Rel $last.Filed.Path) + $size
    $pic.Image = if ($script:gridOn) { New-GridImage $img $last.Item.Grid } else { $img }
    $want = Get-Expected $last.Item
    $wrong = @(Get-Warnings (Get-PictureFacts $last.Filed.Path) $want)
    if ($wrong.Count) { $lblChecks.ForeColor = [System.Drawing.Color]::Firebrick; $lblChecks.Text = "Worth asking Gemini again while the chat is open?`n`n" + ($wrong -join "`n`n") }
    elseif ($img) { $lblChecks.ForeColor = [System.Drawing.Color]::DarkGreen; $lblChecks.Text = 'Shape, size and background as asked. The rest is for your eyes.' }
    else { $lblChecks.Text = '' }
}

function Save-Arrival($it, [string]$path) {
    # Files one download as this picture. Its entry in Gemini, if any, is marked filed.
    $filed = Save-Picture $Root $it $path
    $e = Get-Entry $it
    if ($e) { $e.Filed = $true }
    $script:filedStack.Add([pscustomobject]@{ Filed = $filed; Item = $it })
}

function Update-AfterFiling {
    $script:gridOn = $false; $btnGrid.Text = 'Show the grid'
    $keep = $script:current
    $had = @(Get-Ready | ForEach-Object { $_.Target })
    Update-Queue
    $same = Find-Same $keep
    # A filed picture may open others (a second sheet attaches the first): large ones go before the small ones, not after them all.
    if ($chkLarge.Checked -and (-not $same -or -not (Test-Large $same))) {
        $new = @(Get-ToSend | Where-Object { (Test-Large $_) -and $had -notcontains $_.Target })
        if ($new.Count) { $same = $new[0] }
    }
    # What was on show is painted now: on to the next. Otherwise it stays, the owner may be about to send it.
    if ($same -and (Get-State $same).State -ne 'done') { Show-Item $same } else { Show-Item (Get-NextToSend $same) }
    Show-Filed
    Save-Memory
}

$btnGrid.Add_Click({ $script:gridOn = -not $script:gridOn; $btnGrid.Text = $(if ($script:gridOn) { 'Hide the grid' } else { 'Show the grid' }); Show-Filed })
$btnOpenPic.Add_Click({ $l = Get-LastFiled; if ($l) { Start-Process $l.Filed.Path } })
$btnUndo.Add_Click({
    $last = Get-LastFiled
    if (-not $last) { return }
    $pic.Image = $null
    Undo-Picture $last.Filed
    $script:filedStack.RemoveAt($script:filedStack.Count - 1)
    $script:seen[$last.Filed.Download] = $true
    $script:tray.Add([pscustomobject]@{ Path = $last.Filed.Download; Chat = ''; Sure = $false })
    $e = Get-Entry $last.Item
    if ($e) { $e.Filed = $false }
    Update-AfterFiling
    $lblStatus.Text = 'Filing undone: ' + (Get-ShortName $last.Item) + ' is back in Downloads, waiting to be sorted.'
})
$btnCompare.Add_Click({
    # Flicks between the new picture and its first attachment (the bare sheet or the mannequin): the poses must not move.
    $last = Get-LastFiled
    if (-not $last -or -not $last.Item.Attach.Count) { $lblStatus.Text = 'Nothing to compare with.'; return }
    $a = Find-Picture $Root $last.Item.Attach[0]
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
    $dlg.Dispose()
})

# --- sorting: every download that waits, side by side, each with the picture it probably is

$script:cards = @()
$script:options = @()
$script:swapping = $false
$LaterText = '(later: leave it here)'
$AloneText = '(not from the queue: leave it in Downloads)'

function Get-SortOptions {
    # The pictures a download may be, the likely ones first: in Gemini, filed (a redo), the one on show, the rest to send.
    $out = New-Object System.Collections.Generic.List[object]
    $add = {
        param($it, [bool]$filed, [bool]$guess)
        if ($null -eq $it -or @($out | Where-Object { $_.Item -eq $it }).Count) { return }
        $e = Get-Expected $it
        $out.Add([pscustomobject]@{ Item = $it; Name = (Get-ShortName $it); Ratio = $e.Ratio; Key = $e.Key; Filed = $filed; Guess = $guess })
    }
    foreach ($e in $script:inGemini) { if (-not $e.Filed) { & $add (Find-Listed $script:items $e) $false $true } }
    for ($i = $script:inGemini.Count - 1; $i -ge 0; $i--) { if ($script:inGemini[$i].Filed) { & $add (Find-Listed $script:items $script:inGemini[$i]) $true $true } }
    if (-not $script:inGemini.Count) { & $add $script:current $false $true }
    foreach ($it in (Get-Ready)) { & $add $it $false $false }
    return $out.ToArray()
}

function Get-CardOption($card) { $i = $card.Box.SelectedIndex; if ($i -ge 0 -and $i -lt $script:options.Count) { return $script:options[$i] } else { return $null } }

function Update-Card($card) {
    # Its warnings for the picture chosen, and the button's count.
    $o = Get-CardOption $card
    $text = ''; $color = [System.Drawing.Color]::DarkGreen
    if ($o) {
        $want = Get-Expected $o.Item
        $wrong = @(Get-Warnings $card.Facts $want)
        if ($wrong.Count) { $text = $wrong -join ' '; $color = [System.Drawing.Color]::Firebrick }
        elseif ($card.Chat -and $card.Chat -eq $o.Name -and $card.Sure) { $text = 'Known: its chat was the only one open.' }
        elseif ($card.Chat -and $card.Chat -eq $o.Name) { $text = 'Probably, by the chats you went through: look at it.'; $color = [System.Drawing.Color]::DimGray }
        elseif ($o.Filed) { $text = 'Filed already: this is a redo.' }
        else { $text = 'A guess, by its shape and the order: look at it.'; $color = [System.Drawing.Color]::DimGray }
    }
    if ($o) { $text = $o.Item.Heading + "`n" + $text }   # what the picture should show, to hold against the one above
    $card.Note.Text = $text; $card.Note.ForeColor = $color
    $card.Was = $card.Box.SelectedIndex
    $n = @($script:cards | Where-Object { Get-CardOption $_ }).Count
    $script:sortFile.Text = if ($n -eq 1) { 'File this 1 picture' } else { "File these $n pictures" }
    $script:sortFile.Enabled = $n -gt 0
}

function Show-Card($card) {
    # Large on the right, with the prompt of the picture chosen for it.
    $script:sortBig.Image = $card.Thumb.Image
    $o = Get-CardOption $card
    $script:sortText.Text = if ($o) { $o.Name + "`r`n" + $o.Item.Heading + "`r`n`r`n" + ($o.Item.Prompt -replace "`n", "`r`n") } else { '' }
    foreach ($c in $script:cards) { $c.Panel.BackColor = if ($c -eq $card) { [System.Drawing.Color]::LightSteelBlue } else { [System.Drawing.SystemColors]::Control } }
}

function New-SortWindow {
    $script:options = @(Get-SortOptions)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = 'Sort the downloads: is each picture named rightly? (choosing a name another one has swaps the two)'
    $area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $dlg.ClientSize = New-Object System.Drawing.Size([Math]::Min(1500, $area.Width - 60), [Math]::Min(860, $area.Height - 80))
    $dlg.StartPosition = 'CenterScreen'; $dlg.Font = $form.Font; $dlg.TopMost = $form.TopMost
    $wide = 440; $w = $dlg.ClientSize.Width; $h = $dlg.ClientSize.Height
    $flow = New-Object System.Windows.Forms.FlowLayoutPanel
    $flow.SetBounds(0, 0, $w - $wide - 10, $h - 50); $flow.AutoScroll = $true; $flow.Anchor = 'Top,Bottom,Left,Right'
    $script:sortBig = New-Object System.Windows.Forms.PictureBox
    $script:sortBig.SetBounds($w - $wide, 8, $wide - 10, 400); $script:sortBig.SizeMode = 'Zoom'; $script:sortBig.BorderStyle = 'FixedSingle'; $script:sortBig.Anchor = 'Top,Right'
    $script:sortText = New-Object System.Windows.Forms.TextBox
    $script:sortText.Multiline = $true; $script:sortText.ReadOnly = $true; $script:sortText.ScrollBars = 'Vertical'
    $script:sortText.SetBounds($w - $wide, 416, $wide - 10, $h - 466); $script:sortText.Anchor = 'Top,Bottom,Right'
    $script:sortFile = New-Object System.Windows.Forms.Button
    $script:sortFile.SetBounds($w - $wide, $h - 42, 270, 34); $script:sortFile.Anchor = 'Bottom,Right'; $script:sortFile.BackColor = [System.Drawing.Color]::PaleGreen
    $script:sortFile.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $script:sortFile.DialogResult = 'OK'
    $cancel = New-Object System.Windows.Forms.Button
    $cancel.Text = 'Not now'; $cancel.SetBounds($w - 160, $h - 42, 150, 34); $cancel.Anchor = 'Bottom,Right'; $cancel.DialogResult = 'Cancel'
    $dlg.CancelButton = $cancel
    $dlg.Controls.AddRange(@($flow, $script:sortBig, $script:sortText, $script:sortFile, $cancel))

    $names = @($script:options | ForEach-Object { $_.Name + $(if ($_.Filed) { '   (a redo)' } else { '' }) }) + @($LaterText, $AloneText)
    $script:cards = @(foreach ($t in $script:tray) {
            $img = Load-Image $t.Path
            $facts = if ($img) { Get-ImageFacts $img } else { $null }
            $panel = New-Object System.Windows.Forms.Panel
            $panel.Size = New-Object System.Drawing.Size(316, 282)
            $thumb = New-Object System.Windows.Forms.PictureBox
            $thumb.SetBounds(6, 6, 304, 174); $thumb.SizeMode = 'Zoom'; $thumb.Image = $img; $thumb.Cursor = 'Hand'
            $box = New-Object System.Windows.Forms.ComboBox
            $box.DropDownStyle = 'DropDownList'; $box.SetBounds(6, 184, 304, 24); $box.DropDownWidth = 420; $box.MaxDropDownItems = 25
            $box.Items.AddRange($names)
            $note = New-Object System.Windows.Forms.Label
            $note.SetBounds(6, 212, 304, 66)
            $panel.Controls.AddRange(@($thumb, $box, $note)); $flow.Controls.Add($panel)
            $card = [pscustomobject]@{ Path = $t.Path; Chat = $t.Chat; Sure = $t.Sure; Facts = $facts; Panel = $panel; Thumb = $thumb; Box = $box; Note = $note; Was = -1 }
            $thumb.Tag = $card; $box.Tag = $card
            $card
        })
    $likely = @($script:options | Where-Object { $_.Guess })
    $guess = Get-Suggestions @($script:cards | ForEach-Object { [pscustomobject]@{ Ratio = $(if ($_.Facts) { $_.Facts.Ratio } else { 0.0 }); Edge = $(if ($_.Facts) { $_.Facts.Edge } else { $null }); Chat = $_.Chat } }) $likely
    $later = $script:options.Count
    for ($i = 0; $i -lt $script:cards.Count; $i++) { $script:cards[$i].Box.SelectedIndex = $(if ($guess[$i] -ge 0) { $guess[$i] } else { $later }) }
    foreach ($c in $script:cards) {
        Update-Card $c
        $c.Thumb.Add_Click({ param($sender, $e) Show-Card $sender.Tag })
        $c.Box.Add_SelectedIndexChanged({
                param($sender, $e)
                if ($script:swapping) { return }
                $me = $sender.Tag
                if (Get-CardOption $me) {
                    $other = @($script:cards | Where-Object { $_ -ne $me -and $_.Box.SelectedIndex -eq $me.Box.SelectedIndex })[0]
                    if ($other) { $script:swapping = $true; try { $other.Box.SelectedIndex = $me.Was; Update-Card $other } finally { $script:swapping = $false } }
                }
                Update-Card $me; Show-Card $me
            })
    }
    if ($script:cards.Count) { Show-Card $script:cards[0] }
    return $dlg
}

function Complete-Sort {
    # Files what the sorting window says. A file that fails stays in the tray, and the rest go on.
    $done = 0; $failed = @()
    foreach ($c in $script:cards) {
        $entry = @($script:tray | Where-Object { $_.Path -eq $c.Path })[0]
        $o = Get-CardOption $c
        if ($o) {
            try { Save-Arrival $o.Item $c.Path; [void]$script:tray.Remove($entry); $done++ } catch { $failed += (Split-Path -Leaf $c.Path) + ': ' + $_.Exception.Message }
        }
        elseif ([string]$c.Box.SelectedItem -eq $AloneText) { [void]$script:tray.Remove($entry); $script:memory.Ignored = @($script:memory.Ignored) + $c.Path }
    }
    if ($done) { Update-AfterFiling } else { Save-Memory; Show-Item $script:current }
    $lblStatus.Text = "$done picture(s) filed." + $(if ($failed.Count) { '  NOT filed: ' + ($failed -join '; ') } else { '' })
}

$btnSort.Add_Click({
    foreach ($t in $script:tray.ToArray()) { if (-not (Test-Path -LiteralPath $t.Path)) { [void]$script:tray.Remove($t) } }   # moved or deleted by hand
    if (-not $script:tray.Count) { Save-Memory; Show-Item $script:current; $lblStatus.Text = 'No downloads to sort.'; return }
    $keep = $script:current; Update-Queue; $script:current = Find-Same $keep   # the prompt files may have changed since
    $dlg = New-SortWindow
    $script:sorting = $true
    try { $ok = $dlg.ShowDialog($form) -eq 'OK' } finally { $script:sorting = $false }
    if ($ok) { Complete-Sort } else { Show-Item $script:current }
    foreach ($c in $script:cards) { if ($c.Thumb.Image) { $c.Thumb.Image.Dispose() } }
    $script:cards = @(); $dlg.Dispose()
})

# --- the downloads

function Read-OpenChat {
    # The picture named in the Gemini chat open in the browser at this moment, read from the page's text as a screen reader does;
    # '' if it cannot be told. Only the names of the pictures in Gemini are looked for; nothing of the page is kept.
    $names = @($script:inGemini | ForEach-Object { Find-Listed $script:items $_ } | Where-Object { $_ } | ForEach-Object { Get-ShortName $_ })
    if (-not $names.Count) { return '' }
    try {
        $A = [System.Windows.Automation.AutomationElement]
        $tops = $A::RootElement.FindAll('Children', (New-Object System.Windows.Automation.PropertyCondition($A::ClassNameProperty, 'Chrome_WidgetWin_1')))
        $found = @()
        foreach ($top in $tops) {
            if ($top.Current.Name -notmatch 'Gemini') { continue }
            $doc = $top.FindFirst('Descendants', (New-Object System.Windows.Automation.PropertyCondition($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::Document)))
            $p = $null
            if ($doc -and $doc.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$p)) { $found += Find-ChatName $p.DocumentRange.GetText(400000) $names }
        }
        $found = @($found | Where-Object { $_ } | Select-Object -Unique)
        if ($found.Count -eq 1) { return $found[0] }   # two windows with two chats: not told
    }
    catch { }
    return ''
}

$script:visits = New-Object System.Collections.Generic.List[object]   # { Name, From, To }: the chats the owner went through, newest last

function Watch-Chats {
    # Which chat is open, noted at every look while several pictures are in Gemini and a browser is in front.
    if ($script:inGemini.Count -lt 2 -or $Browsers -notcontains (Get-FrontProgram)) { return }
    $name = Read-OpenChat
    if (-not $name) { return }
    $now = (Get-Date).ToUniversalTime().Ticks
    $last = if ($script:visits.Count) { $script:visits[$script:visits.Count - 1] } else { $null }
    if ($last -and $last.Name -eq $name) { $last.To = $now } else { $script:visits.Add([pscustomobject]@{ Name = $name; From = $now; To = $now }) }
    while ($script:visits.Count -gt 60) { $script:visits.RemoveAt(0) }
}

function Get-ArrivalChat {
    # Get-ChatGuess for a download that begins to show now: the chats already spoken for are those waiting to be sorted and the filed.
    $taken = @($script:tray | ForEach-Object { $_.Chat }) + @($script:pending.Values | ForEach-Object { $_.Chat.Chat }) +
        @($script:inGemini | Where-Object { $_.Filed } | ForEach-Object { Find-Listed $script:items $_ } | Where-Object { $_ } | ForEach-Object { Get-ShortName $_ })
    return Get-ChatGuess $script:visits.ToArray() @($taken | Where-Object { $_ }) (Get-Date).ToUniversalTime().Ticks
}

function Add-Arrival([string]$path, $chat) {
    # A finished download: filed at once when only one picture is in Gemini, else it waits to be sorted with the others.
    $script:seen[$path] = $true
    if (-not (Get-ImageExt $path)) { $lblStatus.Text = 'Not a picture, left in Downloads: ' + (Split-Path -Leaf $path); return }
    if ($script:inGemini.Count -eq 1 -and -not $script:tray.Count -and -not $script:sorting) {
        $it = Find-Listed $script:items $script:inGemini[0]
        if ($it) {
            Save-Arrival $it $path
            Update-AfterFiling
            $lblStatus.Text = 'Filed as ' + (Get-ShortName $it) + '. Not good? Ask Gemini again and download: it is filed as a redo.'
            Get-Sound $true
            return
        }
    }
    $script:tray.Add([pscustomobject]@{ Path = $path; Chat = $chat.Chat; Sure = $chat.Sure })
    Save-Memory
    if (-not $script:sorting) { Update-GemList }
    $lblStatus.Text = "$($script:tray.Count) download(s) wait to be sorted: go on downloading, and press Sort when they are all in."
}

function Watch-Downloads {
    # A new picture is taken once its size has stopped changing (Chrome writes .crdownload first, then renames).
    if (-not (Test-Path -LiteralPath $Downloads)) { return }
    Watch-Chats
    foreach ($f in @(Get-ChildItem -LiteralPath $Downloads -File -ErrorAction SilentlyContinue | Sort-Object CreationTimeUtc)) {
        if ($script:seen.ContainsKey($f.FullName) -or $ImageExts -notcontains $f.Extension.ToLower()) { continue }
        $was = $script:pending[$f.FullName]
        if ($null -eq $was) { $script:pending[$f.FullName] = [pscustomobject]@{ Length = $f.Length; Chat = (Get-ArrivalChat) }; continue }
        if ($was.Length -ne $f.Length -or $f.Length -eq 0) { $was.Length = $f.Length; continue }
        try { Add-Arrival $f.FullName $was.Chat; $script:pending.Remove($f.FullName) }
        catch { $script:seen.Remove($f.FullName); $lblStatus.Text = 'Could not take ' + $f.Name + ' yet, trying again: ' + $_.Exception.Message }
    }
}

# --- opening

foreach ($e in $script:memory.InGemini) { $script:inGemini.Add($e) }
foreach ($t in $script:memory.Tray) { if (Test-Path -LiteralPath $t.Path) { $script:tray.Add($t) } }
$missed = @(Get-MissedDownloads $Downloads $script:memory)
foreach ($m in $missed) { $script:tray.Add([pscustomobject]@{ Path = $m; Chat = ''; Sure = $false }) }
foreach ($f in (Get-ChildItem -LiteralPath $Downloads -File -ErrorAction SilentlyContinue)) { $script:seen[$f.FullName] = $true }
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 500
$timer.Add_Tick({ if ($chkWatch.Checked) { Watch-Downloads } })

$q = Get-QueueFiles $Root
$lblMode.Text = if ($q.Mode) { 'Gemini: ' + $q.Mode } else { '' }
Show-Next
$lblStatus.Text = 'Watching ' + $Downloads + $(if ($missed.Count) { "  $($missed.Count) picture(s) came while the window was closed: they wait to be sorted." } else { '' })

if ($WindowTest) { . $WindowTest; exit 0 }   # a script of checks run inside the window's own scope, without showing it

$key = New-Object PasteKey
$keyName = ''
foreach ($k in 'F9', 'F8', 'F7') { if ($key.Register([int][System.Windows.Forms.Keys]::$k)) { $keyName = $k; break } }   # another program may hold one
$key.add_Pressed({ Start-Paste })
if ($keyName) { $lblKey.Text = "In Gemini, click in its box and press $keyName`: the files, then the prompt, are pasted. Look, press Enter, and on to the next chat." }
else { $lblKey.Text = 'The paste key is taken by another program (F7 to F9): use the two Copy buttons.' }
$form.Add_FormClosing({ Save-Memory })
$timer.Start()
[void]$form.ShowDialog()
$timer.Stop(); $pasteTimer.Stop(); $key.Release()
