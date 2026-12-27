<#
.SYNOPSIS
  Link the shared factory-skills into your user-level Cursor skills folder (~/.cursor/skills).

.DESCRIPTION
  For every skill folder under plugins/factory-skills/skills/ in this repo, creates a directory
  junction at ~/.cursor/skills/<skill-name> that points to the skill folder in this repo.
  Junctions need no admin rights. Nothing is copied, so a "git pull" in team-skills updates
  the installed skills.

  Safe by default:
  - If the correct junction (or symlink) already exists, it says so and does nothing.
  - If a real folder, or a link to somewhere else, already exists at that name, it warns and
    skips it. Pass -Force to replace it.

.PARAMETER Uninstall
  Remove the links in ~/.cursor/skills that point into factory-skills. Real folders and links to
  other places are left alone.

.PARAMETER Force
  Replace an existing real folder or a link to somewhere else. A real folder is deleted.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\install-factory-skills.ps1

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\install-factory-skills.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [switch]$Uninstall,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $PSScriptRoot
$SkillsSource = Join-Path $RepoRoot 'plugins\factory-skills\skills'
$TargetRoot = Join-Path (Join-Path $HOME '.cursor') 'skills'

function Get-FullPath([string]$Path) {
    return [System.IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
}

function Test-PathEntry([string]$Path) {
    # True if anything exists at Path, including a broken junction or symlink.
    return $null -ne (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue)
}

function Get-LinkTarget([System.IO.FileSystemInfo]$Item) {
    if (-not ($Item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) { return $null }
    $target = $Item.Target
    if ($target -is [array]) { $target = $target[0] }
    if ([string]::IsNullOrEmpty($target)) { return $null }
    if ($target.StartsWith('\??\')) { $target = $target.Substring(4) }
    if (-not [System.IO.Path]::IsPathRooted($target)) {
        $target = Join-Path $Item.Parent.FullName $target
    }
    return Get-FullPath $target
}

function Test-InsidePlugin([string]$Path) {
    if ([string]::IsNullOrEmpty($Path)) { return $false }
    $plugin = (Get-FullPath $SkillsSource) + [System.IO.Path]::DirectorySeparatorChar
    return ($Path + [System.IO.Path]::DirectorySeparatorChar).StartsWith($plugin, [System.StringComparison]::OrdinalIgnoreCase)
}

function Remove-LinkOnly([string]$Path) {
    # Removes a junction or directory symlink without touching what it points to.
    [System.IO.Directory]::Delete($Path, $false)
}

function Remove-Entry([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        Remove-LinkOnly $Path
    } elseif ($item.PSIsContainer) {
        Remove-Item -LiteralPath $Path -Recurse -Force
    } else {
        Remove-Item -LiteralPath $Path -Force
    }
}

Write-Host "team-skills repo: $RepoRoot"
Write-Host "Cursor user skills folder: $TargetRoot"
Write-Host ""

if ($Uninstall) {
    if (-not (Test-Path -LiteralPath $TargetRoot)) {
        Write-Host "Nothing to remove: $TargetRoot does not exist."
        exit 0
    }
    $removed = 0
    foreach ($entry in Get-ChildItem -LiteralPath $TargetRoot -Force) {
        $linkTarget = Get-LinkTarget $entry
        if ($null -eq $linkTarget) {
            continue
        }
        if (Test-InsidePlugin $linkTarget) {
            Remove-LinkOnly $entry.FullName
            Write-Host "Removed link: $($entry.FullName) -> $linkTarget"
            $removed++
        } else {
            Write-Host "Left alone (link not pointing into factory-skills): $($entry.FullName) -> $linkTarget"
        }
    }
    Write-Host ""
    Write-Host "Uninstall done: $removed link(s) removed."
    exit 0
}

if (-not (Test-Path -LiteralPath $SkillsSource -PathType Container)) {
    Write-Error "Skills folder not found: $SkillsSource"
    exit 1
}

if (-not (Test-Path -LiteralPath $TargetRoot)) {
    New-Item -ItemType Directory -Path $TargetRoot -Force | Out-Null
    Write-Host "Created $TargetRoot"
}

$linked = 0; $already = 0; $skipped = 0; $replaced = 0
$skills = Get-ChildItem -LiteralPath $SkillsSource -Directory | Sort-Object Name
foreach ($skill in $skills) {
    if (-not (Test-Path -LiteralPath (Join-Path $skill.FullName 'SKILL.md'))) {
        Write-Host "Skipped $($skill.Name): no SKILL.md in $($skill.FullName)"
        continue
    }
    $source = Get-FullPath $skill.FullName
    $link = Join-Path $TargetRoot $skill.Name

    if (Test-PathEntry $link) {
        $item = Get-Item -LiteralPath $link -Force
        $linkTarget = Get-LinkTarget $item
        if ($null -ne $linkTarget -and $linkTarget.Equals($source, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "Already linked: $link -> $source"
            $already++
            continue
        }
        if ($null -ne $linkTarget) {
            $what = "a link to $linkTarget"
        } elseif ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            $what = "a link or cloud placeholder of another kind"
        } elseif ($item.PSIsContainer) {
            $what = "a real folder"
        } else {
            $what = "a file"
        }
        if (-not $Force) {
            Write-Warning "Skipped $($skill.Name): $link is $what. Nothing was deleted. Re-run with -Force to replace it."
            $skipped++
            continue
        }
        Remove-Entry $link
        Write-Host "Replaced ($what): $link"
        $replaced++
    }

    New-Item -ItemType Junction -Path $link -Target $source | Out-Null
    Write-Host "Linked: $link -> $source"
    $linked++
}

Write-Host ""
Write-Host "Done: $linked linked, $already already linked, $replaced replaced, $skipped skipped."
Write-Host "To update later: run 'git pull' in $RepoRoot."
if ($skipped -gt 0) { exit 2 }
exit 0
