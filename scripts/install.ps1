<#
.SYNOPSIS
Install the Arabic Content Master skill for OpenAI Codex or Claude Code (Windows PowerShell 5.1+ or PowerShell 7+).

.DESCRIPTION
Copies the canonical skill folder (SKILL.md, references/, examples/) into the agent's skill directory:
  codex  + user    -> ~\.agents\skills\arabic-content-master
  codex  + project -> <ProjectDir>\.agents\skills\arabic-content-master
  claude + user    -> ~\.claude\skills\arabic-content-master
  claude + project -> <ProjectDir>\.claude\skills\arabic-content-master
Run it from a clone of the repository, or from GitHub (it then clones the repository with git into a
temporary folder). It never replaces an installed copy that differs from the new one unless you pass
-Force, and with -Force it keeps the old folder as a timestamped backup.

.EXAMPLE
.\scripts\install.ps1 -Agent codex -Scope project -ProjectDir C:\code\my-app
#>
param(
    [ValidateSet('codex', 'claude')][string]$Agent = 'codex',
    [ValidateSet('user', 'project')][string]$Scope = 'user',
    [string]$ProjectDir = (Get-Location).Path,
    [string]$Ref = '',
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
$Name = 'arabic-content-master'
$RepoUrl = if ($env:ARABIC_CONTENT_MASTER_REPO) { $env:ARABIC_CONTENT_MASTER_REPO } else { 'https://github.com/mmouahidi/arabic-content-master.git' }  # override for forks

function Stop-Install([string]$Message) {
    Write-Host "error: $Message" -ForegroundColor Red
    exit 1
}

function Get-TreeHashes([string]$Dir) {
    $root = (Resolve-Path -LiteralPath $Dir).Path.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | Sort-Object FullName | ForEach-Object {
        $_.FullName.Substring($root.Length) + '|' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
}

$dot = if ($Agent -eq 'codex') { '.agents' } else { '.claude' }
if ($Scope -eq 'user') {
    $base = $HOME
} else {
    if (-not (Test-Path -LiteralPath $ProjectDir -PathType Container)) { Stop-Install "project directory not found: $ProjectDir" }
    $base = (Resolve-Path -LiteralPath $ProjectDir).Path
}
$target = Join-Path (Join-Path (Join-Path $base $dot) 'skills') $Name

# Source: the canonical skill next to this script, or a fresh clone.
$tmp = $null
$src = $null
if ($PSScriptRoot -and -not $Ref) {
    $local = Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'skills') $Name
    if (Test-Path -LiteralPath (Join-Path $local 'SKILL.md')) { $src = (Resolve-Path -LiteralPath $local).Path }
}
try {
    if (-not $src) {
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            Stop-Install "git is not installed. Install Git for Windows (https://git-scm.com/download/win), or download the repository ZIP from $RepoUrl and run scripts\install.ps1 from the extracted folder."
        }
        $tmp = Join-Path ([IO.Path]::GetTempPath()) ("$Name-" + [Guid]::NewGuid().ToString('N'))
        Write-Host "Downloading $RepoUrl $(if ($Ref) { "(ref $Ref)" })..."
        $cloneArgs = @('clone', '--quiet', '--depth', '1')
        if ($Ref) { $cloneArgs += @('--branch', $Ref) }
        & git @cloneArgs $RepoUrl (Join-Path $tmp 'repo')
        if ($LASTEXITCODE -ne 0) { Stop-Install 'git clone failed; check the network connection and the -Ref value' }
        $src = Join-Path (Join-Path (Join-Path $tmp 'repo') 'skills') $Name
    }
    if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) { Stop-Install "skill source not found at $src" }

    Write-Host "Installing the $Name skill (SKILL.md, references/, examples/) for $Agent ($Scope scope)"
    Write-Host "  from: $src"
    Write-Host "  to:   $target"

    $existing = Get-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
    if ($existing) {
        $isLink = [bool]($existing.Attributes -band [IO.FileAttributes]::ReparsePoint)
        if (-not $isLink -and $existing.PSIsContainer -and
            ((Get-TreeHashes $src) -join "`n") -eq ((Get-TreeHashes $target) -join "`n")) {
            Write-Host 'Already installed and identical. Nothing to do.'
            exit 0
        }
        if (-not $Force) {
            Stop-Install "$target already exists and differs from this version (local edits, an older version, or a link). Nothing was changed. Re-run with -Force to replace it; the current folder will be kept as a backup."
        }
        # Keep backups outside skills\ so the agent does not load two copies of the skill.
        $backupDir = Join-Path (Join-Path $base $dot) 'skill-backups'
        New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
        $backup = Join-Path $backupDir "$Name-$(Get-Date -Format yyyyMMddHHmmss)"
        Move-Item -LiteralPath $target -Destination $backup
        Write-Host "Backed up the existing install to $backup"
    }

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Copy-Item -LiteralPath $src -Destination $target -Recurse
    $prefix = if ($Agent -eq 'codex') { '$' } else { '/' }
    Write-Host "Done. Restart $Agent if the skill does not appear. Invoke it with $prefix$Name."
} catch {
    Stop-Install $_.Exception.Message
} finally {
    if ($tmp -and (Test-Path -LiteralPath $tmp)) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
