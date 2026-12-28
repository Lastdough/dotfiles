<#
.SYNOPSIS
    Check that the live config files on this machine match the copies in this repo.

.DESCRIPTION
    Works in Windows PowerShell 5.1 and PowerShell 7 (Windows or Linux).
    The bash version is sync-check.sh. Both read the repo <-> live mapping from sync.tsv.
    Exit code: 0 = all in sync, 1 = something differs.

.EXAMPLE
    .\sync-check.ps1              # check this machine
    .\sync-check.ps1 -Diff        # ...and show a diff for each file that differs
    .\sync-check.ps1 -Update      # ...and write the result into SYNC.md
    .\sync-check.ps1 -Profile pve # use a profile instead of auto-detecting it
#>
[CmdletBinding()]
param(
    [Alias('p', 'Profile')] [string] $Machine = $env:DOTFILES_PROFILE,
    [Alias('d')] [switch] $Diff,
    [Alias('u')] [switch] $Update
)

$ErrorActionPreference = 'Stop'
$Repo       = $PSScriptRoot
$Manifest   = Join-Path $Repo 'sync.tsv'
$StatusFile = Join-Path $Repo 'SYNC.md'
$OnWindows  = $env:OS -eq 'Windows_NT'
$HomeDir    = if ($OnWindows) { $env:USERPROFILE } else { $env:HOME }

# --- which machine is this? -------------------------------------------------
function Get-Machine {
    if ($OnWindows) { return 'windows' }
    if ($env:TERMUX_VERSION -or (Test-Path /data/data/com.termux)) { return 'termux' }
    if (Test-Path /etc/pve) { return 'pve' }
    if (Test-Path /etc/os-release) {
        $id = (Get-Content /etc/os-release | Where-Object { $_ -match '^ID=' }) -replace '^ID=|"', ''
        if ($id -eq 'fedora') { return 'fedora' }
    }
    if ([System.Net.Dns]::GetHostName() -match '204') { return '204' }
    return $null
}

$Machines = 'fedora', 'pve', '204', 'termux', 'windows'
if (-not $Machine) { $Machine = Get-Machine }
if (-not $Machine) {
    Write-Host "Can't tell which machine this is. Run with -Profile <name> or set DOTFILES_PROFILE ($($Machines -join ', '))." -ForegroundColor Red
    exit 2
}
if ($Machines -notcontains $Machine) {
    Write-Host "Unknown profile '$Machine'. Profiles: $($Machines -join ', ')" -ForegroundColor Red
    exit 2
}

# --- helpers ----------------------------------------------------------------
function Expand-LivePath([string] $p) {
    $docs = [Environment]::GetFolderPath('MyDocuments')   # follows OneDrive redirection
    if (-not $docs) { $docs = Join-Path $HomeDir 'Documents' }
    $localApp = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HomeDir 'AppData/Local' }
    $roaming = if ($env:APPDATA) { $env:APPDATA } else { Join-Path $HomeDir '.config' }
    if ($p -match '^~') { $p = $HomeDir + $p.Substring(1) }
    $p = $p.Replace('{DOCUMENTS}', $docs).Replace('{LOCALAPPDATA}', $localApp).Replace('{APPDATA}', $roaming)
    if ($OnWindows) { $p = $p.Replace('/', '\') }
    return $p
}

# Compare ignoring CRLF vs LF and a UTF-8 BOM: Git may check files out with
# different line endings than the live copy, and that doesn't change the config.
function Get-Normalized([string] $path) {
    $text = [System.IO.File]::ReadAllText($path)   # strips the BOM
    return $text.Replace("`r`n", "`n")
}

function Show-Path([string] $p) {
    if ($p.StartsWith($HomeDir)) { return '~' + $p.Substring($HomeDir.Length).Replace('\', '/') }
    return $p
}

$script:ok = 0
$script:bad = 0
$rows = New-Object System.Collections.Generic.List[object]

function Test-Pair([string] $rel, [string] $r, [string] $l) {
    $hasR = Test-Path -LiteralPath $r -PathType Leaf
    $hasL = Test-Path -LiteralPath $l -PathType Leaf
    if (-not $hasR -and -not $hasL) { return }

    $note = ''
    if (-not $hasL)     { $status = 'missing live'; $note = 'not installed on this machine' }
    elseif (-not $hasR) { $status = 'missing repo'; $note = "live file isn't in the repo yet" }
    elseif ((Get-Normalized $r) -ceq (Get-Normalized $l)) { $status = 'ok' }
    else {
        $status = 'differs'
        $note = if ((Get-Item -LiteralPath $l).LastWriteTimeUtc -gt (Get-Item -LiteralPath $r).LastWriteTimeUtc) { 'live is newer' } else { 'repo is newer' }
    }

    switch ($status) {
        'ok'      { $script:ok++;  Write-Host '  ' -NoNewline; Write-Host ('{0,-12}' -f 'ok') -ForegroundColor Green -NoNewline; Write-Host " $rel" }
        'differs' { $script:bad++; Write-Host '  ' -NoNewline; Write-Host ('{0,-12}' -f 'differs') -ForegroundColor Yellow -NoNewline; Write-Host " $rel  " -NoNewline; Write-Host "($note)" -ForegroundColor DarkGray }
        default   { $script:bad++; Write-Host '  ' -NoNewline; Write-Host ('{0,-12}' -f $status) -ForegroundColor Red -NoNewline; Write-Host " $rel  " -NoNewline; Write-Host "($note)" -ForegroundColor DarkGray }
    }

    $label = if ($note) { "$status ($note)" } else { $status }
    $rows.Add([pscustomobject]@{ Status = $label; Repo = $rel; Live = (Show-Path $l) })

    if ($Diff -and $status -eq 'differs') {
        & git --no-pager diff --no-index --color=auto -- $r $l | ForEach-Object { "      $_" }
    }
}

function Get-RelativeFiles([string] $dir) {
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return @() }
    $full = (Resolve-Path -LiteralPath $dir).Path.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $full -Recurse -File -Force |
        ForEach-Object { $_.FullName.Substring($full.Length + 1).Replace('\', '/') }
}

# --- main -------------------------------------------------------------------
Write-Host "Profile: $Machine    Repo: $Repo"
Write-Host '(left = repo, right = live)' -ForegroundColor DarkGray

foreach ($line in Get-Content -LiteralPath $Manifest) {
    if ($line -match '^\s*(#|$)') { continue }
    $cols = $line.Split("`t")
    if ($cols.Count -lt 3) { continue }
    $profiles, $rel, $live = $cols[0].Trim(), $cols[1].Trim(), $cols[2].Trim()
    if (($profiles -split ',') -notcontains $Machine) { continue }

    $liveAbs = Expand-LivePath $live
    $repoAbs = Join-Path $Repo $rel
    if ($rel.EndsWith('/')) {
        # Folder: check every file found on either side.
        $files = @(Get-RelativeFiles $repoAbs) + @(Get-RelativeFiles $liveAbs) | Sort-Object -Unique
        foreach ($f in $files) {
            Test-Pair ($rel + $f) (Join-Path $repoAbs $f) (Join-Path $liveAbs $f)
        }
    } else {
        Test-Pair $rel $repoAbs $liveAbs
    }
}

Write-Host ''
if ($script:bad -eq 0) {
    Write-Host "All $($script:ok) files in sync." -ForegroundColor Green
} else {
    Write-Host "$($script:bad) of $($script:ok + $script:bad) files out of sync." -ForegroundColor Yellow -NoNewline
    Write-Host ' Run with -Diff to see the diffs.'
}

# --- write this machine's section in SYNC.md --------------------------------
if ($Update) {
    $start = "<!-- sync:$Machine`:start -->"
    $end   = "<!-- sync:$Machine`:end -->"
    $host_ = [System.Net.Dns]::GetHostName()
    $section = New-Object System.Collections.Generic.List[string]
    $section.Add($start)
    $section.Add("### $Machine")
    $section.Add('')
    $section.Add("Checked $(Get-Date -Format 'yyyy-MM-dd HH:mm') on ``$host_``: $($script:ok) in sync, $($script:bad) out of sync.")
    $section.Add('')
    $section.Add('| Status | Repo | Live |')
    $section.Add('| --- | --- | --- |')
    foreach ($row in $rows) {
        $s = $row.Status
        if ($s -eq 'ok') { $s = [char]0x2705 + ' in sync' }
        elseif ($s -like 'differs*') { $s = [char]0x26A0 + [char]0xFE0F + " $s" }
        else { $s = [char]0x274C + " $s" }
        $section.Add("| $s | ``$($row.Repo)`` | ``$($row.Live)`` |")
    }
    $section.Add($end)

    $lines = if (Test-Path -LiteralPath $StatusFile) { [System.IO.File]::ReadAllLines($StatusFile) } else { @() }
    $out = New-Object System.Collections.Generic.List[string]
    $replaced = $false; $skip = $false
    foreach ($l in $lines) {
        if ($l -eq $start) { $out.AddRange($section); $replaced = $true; $skip = $true; continue }
        if ($l -eq $end)   { $skip = $false; continue }
        if (-not $skip)    { $out.Add($l) }
    }
    if (-not $replaced) { $out.Add(''); $out.AddRange($section) }
    # Keep SYNC.md as UTF-8 without BOM and LF, so both scripts produce the same file.
    [System.IO.File]::WriteAllText($StatusFile, (($out -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding $false))
    Write-Host "Updated SYNC.md (section: $Machine)."
}

if ($script:bad -eq 0) { exit 0 } else { exit 1 }
