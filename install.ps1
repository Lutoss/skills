# Install a skill pack (claude or codex) globally or into a project.
# PowerShell 5.1 compatible.
param(
    [Parameter(Position = 0)][string]$Pack,
    [Parameter(Position = 1)][string]$Scope = "global",
    [Parameter(Position = 2)][string]$TargetDir = ".",
    [switch]$Force,
    [switch]$Help
)

$ErrorActionPreference = "Stop"

function Show-Usage {
    Write-Host @"
Usage: install.ps1 <pack> [scope] [target-dir] [-Force]

  pack        claude | codex
  scope       global (default) | project
  target-dir  project scope only: target directory (default: current dir)
  -Force      replace skills that already exist at the destination
              (default: skip them and keep your version)

Destinations:
  claude global    `$HOME\.claude\skills
  claude project   <target-dir>\.claude\skills
  codex  global    `$HOME\.agents\skills
  codex  project   <target-dir>\.agents\skills

Examples:
  .\install.ps1 claude project C:\path\to\repo
  .\install.ps1 claude
  .\install.ps1 codex -Force
"@
}

# '--help' / '-h' typed in a PowerShell session arrive as the pack argument.
if ($Help -or $Pack -in @('--help', '-h', '/?')) {
    Show-Usage
    exit 0
}

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path

switch ($Pack) {
    "claude" { $SubDir = Join-Path ".claude" "skills" }
    "codex"  { $SubDir = Join-Path ".agents" "skills" }
    default {
        Write-Host "Error: pack must be 'claude' or 'codex'."
        Write-Host ""
        Show-Usage
        exit 1
    }
}

switch ($Scope) {
    "global" {
        $Dest = Join-Path $HOME $SubDir
    }
    "project" {
        if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
            Write-Host "Error: target directory '$TargetDir' does not exist."
            exit 1
        }
        $Dest = Join-Path (Resolve-Path -LiteralPath $TargetDir).Path $SubDir
    }
    default {
        Write-Host "Error: scope must be 'global' or 'project'."
        Write-Host ""
        Show-Usage
        exit 1
    }
}

if (-not (Test-Path -LiteralPath $Dest)) {
    New-Item -ItemType Directory -Path $Dest -Force | Out-Null
}

$Installed = @()
$Skipped = @()
$Replaced = 0

$PackDir = Join-Path $RepoDir $Pack
# Skill directories only: loose files (README, ...) and folders without a
# SKILL.md (e.g. a leftover folder) are skipped.
$SkillDirs = @(Get-ChildItem -LiteralPath $PackDir | Where-Object {
    $_.PSIsContainer -and (Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf)
})
foreach ($SkillDir in $SkillDirs) {
    $Name = $SkillDir.Name
    $Target = Join-Path $Dest $Name
    if (Test-Path -LiteralPath $Target) {
        if (-not $Force) {
            Write-Host "Skipping existing skill: $Name"
            $Skipped += $Name
            continue
        }
        Write-Host "Replacing existing skill: $Name"
        Remove-Item -LiteralPath $Target -Recurse -Force
        $Replaced++
    }
    Copy-Item -LiteralPath $SkillDir.FullName -Destination $Target -Recurse
    $Installed += $Name
}

Write-Host ""
Write-Host "Installed $($Installed.Count) skill(s) to $Dest ($Replaced replaced, $($Skipped.Count) skipped):"
foreach ($Name in $Installed) {
    Write-Host "  - $Name"
}
if ($Skipped.Count -gt 0) {
    Write-Host ""
    Write-Host "Skipped because they already exist (your versions were kept): $($Skipped -join ', ')"
    Write-Host "Run again with -Force to replace them with the pack versions."
}
Write-Host ""
Write-Host "Optional companion: the skills reference mattpocock/skills (code-review, tdd, handoff, ...)."
Write-Host "Install them separately from https://github.com/mattpocock/skills for the full flow."
