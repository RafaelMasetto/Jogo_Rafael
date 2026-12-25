# Checks of the paint queue's window, run inside its own scope and without showing it to the owner:
#   powershell -NoProfile -STA -ExecutionPolicy Bypass -File tools\paint_queue_window_test.ps1 [-Pictures FOLDER]
# It makes a small repository and a Downloads folder of its own in Temp; the real clipboard, keys and pictures are not touched.
# -Pictures writes main.png and sort.png, the two windows as they are drawn.
param([string]$Pictures = '')

if (-not (Get-Command Get-ToSend -ErrorAction SilentlyContinue)) {
    # Started by hand: make the folders and open the queue on them, with this file as its checks.
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('paint_queue_window_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $g = Join-Path $tmp 'art_source/gemini'
    New-Item -ItemType Directory -Force -Path (Join-Path $g 'icons'), (Join-Path $tmp 'dl') | Out-Null
    Add-Type -AssemblyName System.Drawing
    function New-Pic([string]$path, [int]$w, [int]$h, $color, [string]$word) {
        $b = New-Object System.Drawing.Bitmap($w, $h); $q = [System.Drawing.Graphics]::FromImage($b); $q.Clear($color)
        $q.DrawString($word, (New-Object System.Drawing.Font('Segoe UI', [int]($h / 5))), [System.Drawing.Brushes]::Black, [int]($w * 0.2), [int]($h * 0.3)); $q.Dispose()
        $b.Save($path, [System.Drawing.Imaging.ImageFormat]::Png); $b.Dispose()
    }
    New-Pic (Join-Path $g 'icons/style.png') 400 400 ([System.Drawing.Color]::Tan) 'style'
    Set-Content -LiteralPath (Join-Path $g 'paint_queue.txt') -Encoding UTF8 -Value @('mode: test', 'icons.md')
    $md = foreach ($n in 'a', 'b', 'c', 'd', 'e') {
        $shape = if ($n -eq 'b') { 'a large, high-resolution image, 16:9, on a flat pure magenta background' } else { 'an image, square 1:1' }
        "## Sheet $n", '', "<!-- paint: art_source/gemini/icons/sheet_$n.png | attach: art_source/gemini/icons/style.png | prefix: Create $shape. -->", "> Icons of set $n.", ''
    }
    Set-Content -LiteralPath (Join-Path $g 'icons.md') -Encoding UTF8 -Value $md
    $magenta = [System.Drawing.Color]::Magenta; $grey = [System.Drawing.Color]::Gainsboro
    New-Pic (Join-Path $tmp '1.png') 1024 1024 $grey 'one'; New-Pic (Join-Path $tmp '2.png') 1344 756 $magenta 'two'; New-Pic (Join-Path $tmp '3.png') 1024 1024 $grey 'three'
    $env:PAINT_QUEUE_TEST_PICTURES = $Pictures
    powershell -NoProfile -STA -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'paint_queue.ps1') -Root $tmp -Downloads (Join-Path $tmp 'dl') -WindowTest $PSCommandPath
    $code = $LASTEXITCODE
    Remove-Item -LiteralPath $tmp -Recurse -Force
    exit $code
}

$script:fails = 0; $script:checks = 0
function Check([bool]$ok, [string]$what) { $script:checks++; if (-not $ok) { $script:fails++; Write-Host "FAILED: $what" -ForegroundColor Red } }
function Get-Names($list) { return (@($list | ForEach-Object { (Split-Path -Leaf $_.Target) -replace 'sheet_|\.png', '' }) -join '') }
function Press($button) { [System.Windows.Forms.Control].GetMethod('OnClick', [Reflection.BindingFlags]'Instance,NonPublic').Invoke($button, @([EventArgs]::Empty)) }
function Wait-Paste { $end = (Get-Date).AddSeconds(5); while ($script:paste -and (Get-Date) -lt $end) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 10 } }
function Drop([string]$n, [string]$as) { Copy-Item -LiteralPath (Join-Path $Root "$n.png") -Destination (Join-Path $Downloads $as); Watch-Downloads; Watch-Downloads }
$script:log = @(); $script:frontProgram = 'chrome'; $script:front = [IntPtr]5
function Set-Clip($data) { $script:log += $(if ($data.ContainsFileDropList()) { 'files' + $data.GetFileDropList().Count } else { 'text:' + ($data.GetText() -split "`r`n")[0] }) }
function Send-CtrlV { $script:log += 'V' }
function Get-Front { return $script:front }
function Get-FrontProgram { return $script:frontProgram }
function Get-Sound([bool]$good) {}
foreach ($n in 'a', 'b', 'c', 'd', 'e') { $script:watch.Names["0:$n"] = "icons/sheet_$n" }
function Click([string]$chat, [bool]$download = $true, [double]$ago = 1) {
    # A click seen by the watcher (it is not started here) so many seconds ago.
    $c = New-Object ChatClick; $c.Time = (Get-Date).ToUniversalTime().AddSeconds(-$ago).Ticks; $c.Chat = $chat; $c.InPage = $true; $c.Download = $download
    $script:watch.Clicks.Enqueue($c)
}
$numPause.Value = 200

# The large ones first.
Check ($chkLarge.Checked -and (Get-Names (Get-ToSend)) -eq 'bacde' -and (Get-Names @($script:current)) -eq 'b') 'the large one is offered first'
Check ($lblCount.Text -like 'To send: 5 (1 large)*' -and $lblTarget.Text -like 'LARGE.*') "and said to be large: $($lblCount.Text)"
$chkLarge.Checked = $false
Check ((Get-Names @($script:current)) -eq 'a' -and -not (Read-State $Root).LargeFirst) 'unticked: the order of the queue, and remembered'

# The paste key.
Check ((Get-Names (Get-ToSend)) -eq 'abcde') "five to send: $(Get-Names (Get-ToSend))"
$script:frontProgram = 'notepad'; Start-Paste
Check (-not $script:paste -and -not $script:log.Count -and $script:inGemini.Count -eq 0) 'nothing is pasted outside a browser'
$script:frontProgram = 'chrome'; Start-Paste; Wait-Paste
Check (($script:log -join '|') -eq 'files1|V|text:Picture name: icons/sheet_a|V') "files, then prompt: $($script:log -join '|')"
Check ((Get-Names $script:inGemini) -eq 'a' -and (Get-Names @($script:current)) -eq 'b') 'sent, and the next one on show'
Start-Paste; $script:front = [IntPtr]6; Wait-Paste; $script:front = [IntPtr]5
Check ((Get-Names $script:inGemini) -eq 'a' -and (Get-Names @($script:current)) -eq 'b') 'another window in front stops the paste, and it is not counted as sent'
Start-Paste; Wait-Paste; Start-Paste; Wait-Paste
Check ((Get-Names $script:inGemini) -eq 'abc' -and (Get-Names (Get-ToSend)) -eq 'de') "three in Gemini: $(Get-Names $script:inGemini)"
Move-Shown 1; Check ((Get-Names @($script:current)) -eq 'e') 'Next skips what is in Gemini'
Move-Shown -1; Check ((Get-Names @($script:current)) -eq 'd') 'Back too'

# The downloads wait, and are sorted together.
$script:sorting = $true   # (as if the sorting window were open: nothing files itself meanwhile)
Drop '2' 'Gemini_1.png'; Click '0:c'; Drop '3' 'Gemini_2.png'; Drop '1' 'Gemini_3.png'; Update-GemList
Check ($script:tray.Count -eq 3 -and $btnSort.Text -eq 'Sort the downloads (3)') "three wait: $($btnSort.Text)"
$dlg = New-SortWindow
Check ((@($script:cards | ForEach-Object { (Get-CardOption $_).Name -replace 'icons/sheet_', '' }) -join '') -eq 'bca') 'suggested by shape and by the click'
Check ($script:cards[0].Note.Text -like 'Sheet b*Small*' -and $script:cards[1].Note.Text -like '*Known: Download*' -and $script:cards[2].Note.Text -like '*A guess*') "notes: $($script:cards[0].Note.Text)"
$script:cards[2].Box.SelectedIndex = 2
Check ((@($script:cards | ForEach-Object { (Get-CardOption $_).Name -replace 'icons/sheet_', '' }) -join '') -eq 'bac') 'choosing another one''s name swaps the two'
$script:cards[2].Box.SelectedIndex = 0
if ($env:PAINT_QUEUE_TEST_PICTURES) {
    Add-Type 'using System; using System.Runtime.InteropServices; public static class Quiet { [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c); }'
    foreach ($w in @(@($dlg, 'sort'), @($form, 'main'))) {
        $w[0].StartPosition = 'Manual'; $w[0].ShowInTaskbar = $false; $w[0].Location = New-Object System.Drawing.Point(-8000, -8000)
        [void][Quiet]::ShowWindow($w[0].Handle, 4); $w[0].Location = New-Object System.Drawing.Point(-8000, -8000)   # shown without taking the focus
        $w[0].Refresh(); [System.Windows.Forms.Application]::DoEvents()
        $b = New-Object System.Drawing.Bitmap($w[0].Width, $w[0].Height); $w[0].DrawToBitmap($b, (New-Object System.Drawing.Rectangle(0, 0, $b.Width, $b.Height)))
        $b.Save((Join-Path $env:PAINT_QUEUE_TEST_PICTURES ($w[1] + '.png')))
        [void][Quiet]::ShowWindow($w[0].Handle, 0)
    }
}
Complete-Sort; $dlg.Dispose(); $script:sorting = $false
$at = { param($n) Join-Path $Root "art_source/gemini/icons/$n" }
Check ((Test-Path (& $at 'sheet_a.png')) -and (Test-Path (& $at 'sheet_b.png')) -and (Test-Path (& $at 'sheet_c.png')) -and -not $script:tray.Count) 'all three filed'
Check ((Get-FileHash (& $at 'sheet_c.png')).Hash -eq (Get-FileHash (Join-Path $Root '3.png')).Hash) 'each under its own name'
Check (-not @($script:inGemini | Where-Object { -not $_.Filed }).Count -and (Get-Names @($script:current)) -eq 'd') 'marked filed; the one to send stays on show'

# Undo, the memory, a new batch, one alone.
Press $btnUndo
Check ($script:tray.Count -eq 1 -and @($script:inGemini | Where-Object { $_.Filed }).Count -eq 2) 'undo puts the last one back to be sorted'
$m = Read-State $Root
Check ($m.InGemini.Count -eq 3 -and $m.Tray.Count -eq 1) 'remembered on the disk'
$dlg = New-SortWindow; Complete-Sort; $dlg.Dispose()
Start-Paste; Wait-Paste
Check ((Get-Names $script:inGemini) -eq 'd') "a new batch clears the filed ones: $(Get-Names $script:inGemini)"
Drop '1' 'Gemini_4.png'
Check ((Test-Path (& $at 'sheet_d.png')) -and -not $script:tray.Count) 'one alone in Gemini is filed by itself'
Drop '3' 'Gemini_5.png'
Check (Test-Path (& $at 'sheet_d_2.png')) 'and its redo is numbered'
$script:inGemini.Clear(); Drop '1' 'Gemini_6.png'
Check ($script:tray.Count -eq 1 -and -not (Test-Path (& $at 'sheet_e.png'))) 'with nothing in Gemini a download waits instead of taking a name'
$dlg = New-SortWindow; $script:cards[0].Box.SelectedItem = $AloneText; Complete-Sort; $dlg.Dispose()
Check (-not $script:tray.Count -and (Test-Path (Join-Path $Downloads 'Gemini_6.png')) -and @((Read-State $Root).Ignored).Count -eq 1) 'told to leave it, it stays in Downloads'
Start-Paste; Wait-Paste; Start-Paste
Check ($null -eq $script:current -and $lblTitle.Text -eq 'Nothing left to send.') 'the end of the queue'

$script:inGemini.Clear(); $script:inGemini.Add([pscustomobject]@{ Target = $script:items[0].Target; Line = $script:items[0].Line; Filed = $true }); $script:inGemini.Add([pscustomobject]@{ Target = $script:items[1].Target; Line = $script:items[1].Line; Filed = $false })
Press $btnGemClear
Check ((Get-Names $script:inGemini) -eq 'b') 'only the filed ones are taken off'

# A large picture opened by a filing comes before the small ones left.
$opened = $script:items[2]; $opened.Prompt = 'Create a large, high-resolution image.'; $opened.Attach = @('art_source/gemini/icons/sheet_x.png')
Get-ChildItem -LiteralPath (Join-Path $Root 'art_source/gemini/icons') -Filter 'sheet_*' | Remove-Item
$script:inGemini.Clear(); $chkLarge.Checked = $true; Update-Queue; Show-Item $script:items[3]
Check ((Get-Names (Get-ToSend)) -eq 'bade') "it waits at first: $(Get-Names (Get-ToSend))"
Copy-Item -LiteralPath (Join-Path $Root '1.png') -Destination (& $at 'sheet_x.png'); Update-AfterFiling
Check ((Get-Names @($script:current)) -eq 'c' -and (Get-Names (Get-ToSend)) -eq 'bcade') 'then it is the next one'

# Downloads that come when the next chat is already open.
Get-ChildItem -LiteralPath (Join-Path $Root 'art_source/gemini/icons') -Filter 'sheet_*' | Remove-Item
$script:inGemini.Clear(); $script:tray.Clear(); $script:clicks.Clear(); Update-Queue
foreach ($n in 0, 3, 4) { $script:inGemini.Add([pscustomobject]@{ Target = $script:items[$n].Target; Line = $script:items[$n].Line; Filed = $false }) }
$script:sorting = $true
Click '0:e' $true 14; Click '0:a' $true 8; Drop '1' 'Gemini_7.png'; Click '0:d' $true 2; Drop '3' 'Gemini_8.png'; Drop '1' 'Gemini_9.png'
Check ((@($script:tray | ForEach-Object { $_.Chat -replace '0:', '' }) -join '') -eq 'ead') "each to its own chat, not the next: $(@($script:tray | ForEach-Object { $_.Chat }) -join ' ')"
$dlg = New-SortWindow
Check ((@($script:cards | ForEach-Object { (Get-CardOption $_).Name -replace 'icons/sheet_', '' }) -join '') -eq 'ead' -and $dlg.Text -like '*3 known*0 to look at*') "and all known: $($dlg.Text)"
Check ($script:sortAsked.Controls.Count -eq 1) 'the attached picture is shown beside it'
$dlg.Dispose(); $script:sorting = $false

# The same three file themselves: each is known by its click.
$script:held.Clear(); Watch-Downloads
Check (-not $script:tray.Count -and (Test-Path (& $at 'sheet_a.png')) -and (Test-Path (& $at 'sheet_d.png')) -and (Test-Path (& $at 'sheet_e.png'))) "the known ones are filed by themselves: $($lblStatus.Text)"
Check ((Get-FileHash (& $at 'sheet_a.png')).Hash -eq (Get-FileHash (Join-Path $Root '3.png')).Hash) 'each under its own name'
$lstGem.SelectedIndex = 0; Show-Marked
Check ($lblFiled.Text -like '*sheet_a.png*') "an earlier one can be shown again: $($lblFiled.Text)"
Press $btnUndo
Check (-not (Test-Path (& $at 'sheet_a.png')) -and (Test-Path (& $at 'sheet_e.png')) -and $script:tray.Count -eq 1) 'and undone, it alone'
Watch-Downloads
Check ($script:tray.Count -eq 1) 'what was undone does not file itself again'
$script:clicks.Clear(); Click '0:a'; Drop '2' 'Gemini_10.png'
Check ($script:tray.Count -eq 2 -and -not (Test-Path (& $at 'sheet_a.png')) -and $lblStatus.Text -like 'icons/sheet_a waits to be looked at. Shape*') "one with something wrong waits: $($lblStatus.Text)"
$script:clicks.Clear(); Click '0:z'; Drop '1' 'Gemini_11.png'
Check ($script:tray.Count -eq 3) 'a chat whose picture is not known yet: it waits'
$script:watch.Names['0:z'] = 'icons/sheet_a'; Watch-Downloads
Check ($script:tray.Count -eq 2 -and (Test-Path (& $at 'sheet_a.png'))) 'until the page is read'
$script:tray.Clear(); $script:clicks.Clear(); $script:inGemini.RemoveAt(0); Click '0:a'; Drop '3' 'Gemini_12.png'
Check ($script:tray.Count -eq 1) 'a picture no longer on the list waits for the owner'
$dlg = New-SortWindow
Check ((Get-CardOption $script:cards[0]).Name -eq 'icons/sheet_a') 'its own name is offered for it'
$dlg.Dispose(); $script:cards = @()

# Those that others wait for come first, and the mannequin's button.
Get-ChildItem -LiteralPath (Join-Path $Root 'art_source/gemini/icons') -Filter 'sheet_*' | Remove-Item
$script:inGemini.Clear(); $script:tray.Clear(); $opened.Prompt = 'x'; $chkLarge.Checked = $false
$opened.Attach = @('art_source/gemini/icons/sheet_e.png'); $script:items[0].Attach = @('art_source/gemini/icons/actions_mannequin.png'); Update-Queue; Show-Next
Check ((Get-Names (Get-ToSend)) -eq 'ebd' -and $lblNote.Text -like '1 other picture waits for it.*') "what another waits for is first: $(Get-Names (Get-ToSend)), $($lblNote.Text)"
$chkOpen.Checked = $false
Check ((Get-Names (Get-ToSend)) -eq 'bde' -and -not (Read-State $Root).OpenFirst) 'unticked: the order of the queue, and remembered'
$chkOpen.Checked = $true
Check ($null -eq $script:bare) 'no button before the bare sheet is in'
Copy-Item -LiteralPath (Join-Path $Root '1.png') -Destination (& $at 'actions_bare.png'); Update-Queue; Show-Next
Check ($script:bare.Count -eq 1 -and $btnBare.Text -eq 'Make the mannequin: icons (1 wait)') "the button offers it: $($btnBare.Text)"
$script:answer = $false; $script:madeBy = { param($out) }
function Confirm-Bare($sheet) { return $script:answer }
function Start-Mannequin($sheet, [string]$out) { & $script:madeBy $out; return [pscustomobject]@{ HasExited = $true; ExitCode = 0 } }
Press $btnBare
Check (-not $script:making) 'a sheet that is not right makes none'
$script:answer = $true; Press $btnBare
Check ($script:making -and -not $btnBare.Enabled) 'one at a time'
Complete-Mannequin
Check (-not $script:making -and -not (Test-Path (& $at 'actions_mannequin.png')) -and $lblStatus.Text -like '*was not made*' -and $btnBare.Enabled) "nothing came of it: said, and offered again: $($lblStatus.Text)"
$script:madeBy = { param($out) Copy-Item -LiteralPath (Join-Path $Root '3.png') -Destination $out }
Press $btnBare; Complete-Mannequin
Check ((Test-Path (& $at 'actions_mannequin.png')) -and $null -eq $script:bare -and (Get-Names (Get-ToSend)) -like '*a*') "made, and what waited is to be sent: $(Get-Names (Get-ToSend))"

# The key itself: Windows' message for it reaches the queue (posted to the queue's own window, no key is pressed).
Add-Type 'using System; using System.Runtime.InteropServices; public static class Poster { [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l); }'
$testKey = New-Object PasteKey; $script:heard = 0; $testKey.add_Pressed({ $script:heard++ })
[void][Poster]::PostMessage($testKey.Handle, 0x0312, [IntPtr]1, [IntPtr]0); [System.Windows.Forms.Application]::DoEvents()
Check ($script:heard -eq 1) 'the paste key is heard'
$testKey.Release()

if ($script:fails) { Write-Host "PAINT QUEUE WINDOW TEST: FAILED ($script:fails of $script:checks checks)" -ForegroundColor Red; exit 1 }
Write-Host "PAINT QUEUE WINDOW TEST: PASSED ($script:checks checks)"
