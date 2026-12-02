<#
.SYNOPSIS
  Reboot once into Linux via the UEFI one-time boot sequence ({fwbootmgr} bootsequence).
  The permanent firmware display order (displayorder) is never modified.

.DESCRIPTION
  Finds the firmware boot entry whose text contains -Label (default: ubuntu), then runs
  bcdedit /set {fwbootmgr} bootsequence on its GUID and reboots. Requires Administrator.
  -DryRun prints the resolved target and the commands, then exits without changing anything.

.PARAMETER DryRun
  Print the target and the commands, change nothing, exit 0.

.PARAMETER Yes
  Skip the y/N confirmation (required when there is no terminal).

.PARAMETER Label
  Text that identifies the Linux firmware entry (case-insensitive). Default: ubuntu.

.PARAMETER Id
  Explicit firmware entry GUID, e.g. {xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx}. Overrides -Label.

.PARAMETER Method
  FwBootMgr (default, verified on real hardware): bcdedit /set '{fwbootmgr}' bootsequence '{guid}'.
  BootSequence: bcdedit /bootsequence '{guid}' (not verified for firmware entries).

.PARAMETER Help
  Print usage and exit.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1 -DryRun
#>
[CmdletBinding()]
param(
  [switch]$DryRun,
  [switch]$Yes,
  [string]$Label = 'ubuntu',
  [string]$Id = '',
  [ValidateSet('BootSequence', 'FwBootMgr')]
  [string]$Method = 'FwBootMgr',
  [switch]$Help
)

$ErrorActionPreference = 'Stop'

function Show-Usage {
  Write-Output 'Usage: reboot-to-linux.ps1 [-DryRun] [-Yes] [-Label <text>] [-Id <{guid}>] [-Method FwBootMgr|BootSequence]'
  Write-Output 'Reboot once into Linux via the firmware one-time boot sequence. Run as Administrator.'
}

function Fail([string]$Message) {
  [Console]::Error.WriteLine("error: $Message")
  exit 1
}

if ($Help) { Show-Usage; exit 0 }

# bcdedit refuses to run without elevation, including for /enum firmware.
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Fail 'must run as Administrator (open PowerShell with "Run as administrator" and retry)'
}

$guidPattern = '\{[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\}'

# Reading firmware entries needs no change to state. Output is parsed without relying on localized field names.
$enumText = & bcdedit /enum firmware /v | Out-String
if ($LASTEXITCODE -ne 0) {
  Fail "bcdedit /enum firmware /v failed (exit $LASTEXITCODE). Is this a UEFI system?"
}

if ($Id -ne '') {
  $bare = $Id.Trim('{', '}')
  $guid = '{' + $bare + '}'
  if ($guid -notmatch ('^' + $guidPattern + '$')) {
    Fail "-Id must be a GUID like {xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx} (got: $Id)"
  }
  if ($enumText.IndexOf($guid, [StringComparison]::OrdinalIgnoreCase) -lt 0) {
    Fail "no firmware entry $guid in bcdedit /enum firmware /v"
  }
  Write-Output "target (-Id): $guid"
}
else {
  # Blocks in bcdedit output are separated by blank lines. Each block's identifier line
  # holds the entry GUID; non-GUID identifiers such as {fwbootmgr} and {bootmgr} are skipped.
  $blocks = [regex]::Split($enumText, '\r?\n\s*\r?\n')
  $candidates = @()
  foreach ($block in $blocks) {
    if ($block.IndexOf($Label, [StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
    $idMatch = [regex]::Match($block, '(?m)^\s*\S+\s+(\{[^}]*\})\s*$')
    if (-not $idMatch.Success) { continue }
    if ($idMatch.Groups[1].Value -notmatch ('^' + $guidPattern + '$')) { continue }
    $candidates += $idMatch.Groups[1].Value
  }
  $candidates = @($candidates | Sort-Object -Unique)

  if ($candidates.Count -eq 0) {
    Fail "no firmware entry containing `"$Label`". Check 'bcdedit /enum firmware /v' and pass -Label <text> or -Id <{guid}>"
  }
  if ($candidates.Count -gt 1) {
    [Console]::Error.WriteLine("error: $($candidates.Count) firmware entries contain `"$Label`":")
    foreach ($c in $candidates) { [Console]::Error.WriteLine("  $c") }
    Fail 'ambiguous target. Pass -Id <{guid}> to choose one'
  }
  $guid = $candidates[0]
  Write-Output "target: $guid  (label: $Label)"
}

# Backup of the whole BCD store before any change. Timestamped so it never overwrites an older one.
$backup = Join-Path $env:USERPROFILE ('rbs-bcd-backup-{0}.bcd' -f (Get-Date -Format 'yyyyMMdd-HHmmss'))

if ($Method -eq 'BootSequence') {
  $setArgs = @('/bootsequence', $guid)
  $setText = "bcdedit /bootsequence '$guid'"
}
else {
  $setArgs = @('/set', '{fwbootmgr}', 'bootsequence', $guid)
  $setText = "bcdedit /set '{fwbootmgr}' bootsequence '$guid'"
}

Write-Output "will run: bcdedit /export '$backup'"
Write-Output "will run: $setText"
Write-Output 'then:     shutdown /r /t 0'

if ($DryRun) {
  Write-Output '[dry-run] nothing changed, nothing run'
  exit 0
}

if (-not $Yes) {
  if ([Console]::IsInputRedirected) {
    Fail 'no terminal for confirmation; pass -Yes to proceed non-interactively'
  }
  $reply = Read-Host "Reboot into $guid now? [y/N]"
  if ($reply -notmatch '^(y|Y|yes|YES)$') {
    Write-Output 'aborted'
    exit 1
  }
}

& bcdedit /export $backup | Out-Null
if ($LASTEXITCODE -ne 0) { Fail "bcdedit /export failed (exit $LASTEXITCODE); boot state not changed" }
Write-Output "backup written: $backup"

& bcdedit @setArgs
if ($LASTEXITCODE -ne 0) {
  Fail "bcdedit failed (exit $LASTEXITCODE); not rebooting. Backup: $backup"
}

Write-Output 'boot sequence set; rebooting now'
& shutdown /r /t 0
exit $LASTEXITCODE
