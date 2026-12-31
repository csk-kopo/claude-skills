# Creates a new .hwpx from a JSON description, using the installed Hancom Hangul.
# Keep this file ASCII-only: Windows PowerShell 5.1 misreads UTF-8 scripts without a BOM.
param(
    [Parameter(Mandatory = $true)][string]$Spec,
    [Parameter(Mandatory = $true)][string]$Out
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
if ([IO.Path]::GetExtension($Out) -ne '.hwpx') { Write-Output 'ERROR: -Out must end in .hwpx'; exit 1 }
if (Test-Path -LiteralPath $Out) { Write-Output "ERROR: file already exists: $Out"; exit 1 }
if (-not (Test-Path -LiteralPath (Split-Path $Out))) { Write-Output 'ERROR: output folder does not exist'; exit 1 }

$json = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Spec).ProviderPath, [Text.Encoding]::UTF8)
$blocks = @(($json | ConvertFrom-Json).blocks)
if ($blocks.Count -eq 0) { Write-Output 'ERROR: no blocks in the spec'; exit 1 }
$known = 'title', 'heading', 'para', 'bullets', 'table', 'pagebreak'
foreach ($b in $blocks) {
    if ($b.type -notin $known) { Write-Output "ERROR: unknown block type '$($b.type)'"; exit 1 }
}

function Invoke-Action([string]$Name, [hashtable]$Items) {
    $action = $script:hwp.CreateAction($Name)
    $set = $action.CreateSet()
    [void]$action.GetDefault($set)
    foreach ($key in $Items.Keys) { $set.SetItem($key, $Items[$key]) }
    if (-not $action.Execute($set)) { throw "Hangul action failed: $Name" }
}
function Invoke-Run([string]$Name) { [void]$script:hwp.HAction.Run($Name) }
function Add-Text([string]$Text) { if ($Text) { Invoke-Action 'InsertText' @{ Text = $Text } } }
function Set-Style([int]$Points, [int]$Bold) { Invoke-Action 'CharShape' @{ Height = $Points * 100; Bold = $Bold } }
function Add-Line([string]$Text, [int]$Points, [int]$Bold) {
    Set-Style $Points $Bold
    Add-Text $Text
    Invoke-Run 'BreakPara'
}
function Add-Table($Block) {
    $rows = @($Block.rows)
    $cols = ($rows | ForEach-Object { @($_).Count } | Measure-Object -Maximum).Maximum
    Set-Style 10 0
    Invoke-Action 'TableCreate' @{ Rows = $rows.Count; Cols = [int]$cols }
    for ($r = 0; $r -lt $rows.Count; $r++) {
        $cells = @($rows[$r])
        for ($c = 0; $c -lt $cols; $c++) {
            if ($r + $c -gt 0) { Invoke-Run 'TableRightCell' }
            if ($c -lt $cells.Count) {
                Set-Style 10 ([int]($r -eq 0 -and [bool]$Block.header))
                Add-Text ([string]$cells[$c])
            }
        }
    }
    Invoke-Run 'MoveDocEnd'
    Invoke-Run 'BreakPara'
}

$hwp = $null
$failure = $null
try {
    Write-Output 'Starting Hangul...'
    $hwp = New-Object -ComObject HWPFrame.HwpObject
    foreach ($b in $blocks) {
        switch ($b.type) {
            'title' {
                Invoke-Run 'ParagraphShapeAlignCenter'
                Add-Line $b.text 18 1
                Invoke-Run 'ParagraphShapeAlignJustify'
                Add-Line '' 10 0
            }
            'heading' { Add-Line $b.text 13 1 }
            'para' { Add-Line $b.text 10 0 }
            'bullets' { foreach ($i in @($b.items)) { Add-Line ("  " + [char]0x2022 + " $i") 10 0 } }
            'table' { Add-Table $b }
            'pagebreak' { Invoke-Run 'BreakPage' }
        }
    }
    Write-Output 'Saving. If Hangul asks for file access, the user must answer its window.'
    if (-not $hwp.SaveAs($Out, 'HWPX', '')) { throw 'Hangul did not save the file (access may have been denied)' }
}
catch { $failure = $_.Exception.Message }
finally {
    if ($hwp) { try { [void]$hwp.Clear(1); $hwp.Quit() } catch { } }
}
if (-not $failure -and -not (Test-Path -LiteralPath $Out)) { $failure = 'the saved file was not found' }
if ($failure) { Write-Output "ERROR: $failure"; exit 1 }

# Read the saved file back, so that success is reported from the file itself.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($Out)
try {
    $tables = 0
    $text = New-Object Collections.Generic.List[string]
    foreach ($entry in @($zip.Entries | Where-Object { $_.FullName -match '^Contents/section\d+\.xml$' })) {
        $reader = New-Object IO.StreamReader($entry.Open(), [Text.Encoding]::UTF8)
        $xml = $reader.ReadToEnd()
        $reader.Close()
        $tables += [regex]::Matches($xml, '<hp:tbl ').Count
        foreach ($m in [regex]::Matches($xml, '<hp:t>([^<]+)</hp:t>')) { $text.Add([Net.WebUtility]::HtmlDecode($m.Groups[1].Value)) }
    }
}
finally { $zip.Dispose() }
Write-Output "Tables: $tables"
Write-Output $text
Write-Output "OK $Out"
