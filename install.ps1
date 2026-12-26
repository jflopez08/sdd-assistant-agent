# install.ps1 — Install or upgrade sdd-assistant-agent skills, agents, rules, and mode on Windows
#
# Usage:
#   .\install.ps1 [-Version <tag>] [-Workspace <path>] [-Uninstall] [-DryRun] [-Clean] [-Help]
#
# Flags:
#   -Version <tag>     Install a specific release tag (e.g. v1.30.0).
#                      Without this flag the installer copies from the local working tree.
#   -Workspace <path>  Install into or uninstall from <path>\.bob\{custom_modes.yaml,skills,agents,rules-sdd-assistant}
#                      instead of $HOME\.bob.
#   -Uninstall, -u     Surgically remove installed sdd-assistant skills, agents, rules, and mode entry
#                      (leaves unrelated user skills, agents, rules, and custom modes intact).
#                      Works offline/piped without downloading a tarball; pair with -Workspace, -DryRun, or -Clean.
#   -DryRun            Print all intended actions without modifying any files.
#   -Clean             Remove stale/retired rules, retired skills, retired personas, and legacy v1.30.0 artifacts; warn about other orphaned skills.
#   -Help              Print usage text and exit.
#
# Environment variables (set before running):
#   GH_TOKEN     — personal access token (optional for public GitHub; required for private repos/GHE or to avoid rate limits)
#   SKILLS_DIR   — override skills install directory (default: $HOME\.bob\skills, or <workspace>\.bob\skills with -Workspace)
#   AGENTS_DIR   — override agents install directory (default: $HOME\.bob\agents, or <workspace>\.bob\agents with -Workspace)
#   RULES_DIR    — override rules install directory (default: $HOME\.bob\rules-sdd-assistant, or <workspace>\.bob\rules-sdd-assistant with -Workspace)
#   MODES_DIR    — override custom modes directory (default: $HOME\.bob\settings, or <workspace>\.bob with -Workspace)
#   GH_HOST      — GitHub host (default: github.com; override for GHE)
#   REPO         — repository path (default: jflopez08/sdd-assistant-agent)
#
# Offline / local-clone usage:
#   Run without -Version to install directly from the local working tree.
#   The -Version flag downloads the specified release tarball from GitHub Releases.
#   With -Uninstall (or -u), no tarball is ever downloaded — works offline and when piped/iex'd
#   using the embedded managed manifest (merged with any local checkout if present).
#
# Requirements: PowerShell 5.1+

#Requires -Version 5.1
[CmdletBinding()]
param(
    [string] $Version   = "",
    [string] $Workspace = "",
    [Alias("u")]
    [switch] $Uninstall,
    [switch] $DryRun,
    [switch] $Clean,
    [switch] $Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ---------------------------------------------------------------------------
# Configuration (overridable via environment variables)
# ---------------------------------------------------------------------------
$GheHost   = if ($env:GH_HOST)    { $env:GH_HOST }    else { "github.com" }
$Repo      = if ($env:REPO)       { $env:REPO }       else { "jflopez08/sdd-assistant-agent" }
$SkillsDir = if ($env:SKILLS_DIR) { $env:SKILLS_DIR } else { Join-Path $HOME ".bob\skills" }
$AgentsDir = if ($env:AGENTS_DIR) { $env:AGENTS_DIR } else { Join-Path $HOME ".bob\agents" }
$RulesDir  = if ($env:RULES_DIR)  { $env:RULES_DIR }  else { Join-Path $HOME ".bob\rules-sdd-assistant" }
$ModesDir  = if ($env:MODES_DIR)  { $env:MODES_DIR }  else { Join-Path $HOME ".bob\settings" }
$GhToken   = if ($env:GH_TOKEN)   { $env:GH_TOKEN }   else { "" }

# -Version flag takes precedence over the $env:VERSION environment variable.
# Support piped/iex invocation that traditionally set $env:VERSION.
if (-not $Version -and $env:VERSION) { $Version = $env:VERSION }

# Script-scope state — initialised here so StrictMode and the finally block are safe
$script:WorkspaceRoot = ""
$script:TmpDir        = $null
$script:RepoDir       = $null

# Canonical embedded manifest for offline / piped -Uninstall (active tree: 23 skills, 17 personas)
$script:ManagedSkills = @(
    "gh-cli-workflows",
    "git-workflows",
    "qa-bash",
    "qa-go",
    "qa-powershell",
    "qa-python",
    "qa-rust",
    "release-prepare",
    "release-publish",
    "sdd-constitution",
    "sdd-governance",
    "sdd-plan",
    "sdd-requirements",
    "sdd-rotate-phase",
    "sdd-status",
    "sdd-tasks",
    "sdd-validation",
    "skill-creator",
    "subagent-creator",
    "task-implement",
    "task-merge",
    "task-review",
    "task-verify"
)

$script:ManagedAgents = @(
    "gh-workflows-runner.md",
    "git-workflows-runner.md",
    "qa-runner-bash.md",
    "qa-runner-go.md",
    "qa-runner-powershell.md",
    "qa-runner-python.md",
    "qa-runner-rust.md",
    "release-changelog-validator.md",
    "release-preflight-checker.md",
    "release-qa-reviewer.md",
    "sdd-phase-planner.md",
    "sdd-snapshot-agent.md",
    "sdd-spec-author.md",
    "sdd-spec-validator.md",
    "task-implementer.md",
    "task-reviewer.md",
    "task-verifier.md"
)

# ---------------------------------------------------------------------------
# Colorized output — disabled when NO_COLOR is set or output is redirected
# ---------------------------------------------------------------------------
$script:UseColor = (-not $env:NO_COLOR) -and [Console]::IsOutputRedirected -eq $false

function Write-Info    { param([string]$Msg)
    if ($script:UseColor) { Write-Host "[INFO]    $Msg" -ForegroundColor Cyan }
    else { Write-Host "[INFO]    $Msg" }
}
function Write-Success { param([string]$Msg)
    if ($script:UseColor) { Write-Host "[SUCCESS] $Msg" -ForegroundColor Green }
    else { Write-Host "[SUCCESS] $Msg" }
}
function Write-Warn    { param([string]$Msg)
    if ($script:UseColor) { Write-Host "[WARN]    $Msg" -ForegroundColor Yellow }
    else { Write-Host "[WARN]    $Msg" }
}
function Write-Err     { param([string]$Msg)
    if ($script:UseColor) { Write-Host "[ERROR]   $Msg" -ForegroundColor Red }
    else { Write-Host "[ERROR]   $Msg" }
}
function Write-DryRun  { param([string]$Msg)
    if ($script:UseColor) { Write-Host "[DRY-RUN] $Msg" -ForegroundColor Yellow }
    else { Write-Host "[DRY-RUN] $Msg" }
}

# ---------------------------------------------------------------------------
# Print usage
# ---------------------------------------------------------------------------
function Show-Help {
    Write-Host @"

Usage: .\install.ps1 [-Version <tag>] [-Workspace <path>] [-Uninstall] [-DryRun] [-Clean] [-Help]

Flags:
  -Version <tag>     Install a specific release tag (e.g. -Version v1.30.0).
                     Without this flag the installer copies from the local working tree.
  -Workspace <path>  Install into or uninstall from <path>\.bob\{custom_modes.yaml,skills,agents,rules-sdd-assistant}
                     instead of `$HOME\.bob.
                     Also installs sdd-rules.md to `$HOME\.bob\rules-sdd-assistant as a global
                     fallback unless RULES_DIR is overridden. -Workspace -Uninstall removes only
                     the workspace copy (run -Uninstall without -Workspace to remove the global fallback copy).
  -Uninstall, -u     Surgically remove installed sdd-assistant skills, agents, rules, and mode entry
                     (leaves unrelated user skills, agents, rules, and custom modes intact).
                     Works offline/piped without downloading a tarball; pair with -Workspace, -DryRun, or -Clean.
  -DryRun            Print all intended actions without modifying any files.
  -Clean             Remove stale/retired rules, retired skills, retired personas, and legacy v1.30.0 artifacts; warn about other orphaned skills.
  -Help              Print this help text and exit.

Environment variables:
  GH_TOKEN     Personal access token (optional for public GitHub; required for private repos/GHE or avoiding rate limits)
  SKILLS_DIR   Skills install directory      (default: `$HOME\.bob\skills, or <workspace>\.bob\skills with -Workspace)
  AGENTS_DIR   Agents install directory      (default: `$HOME\.bob\agents, or <workspace>\.bob\agents with -Workspace)
  RULES_DIR    Rules install directory       (default: `$HOME\.bob\rules-sdd-assistant, or <workspace>\.bob\rules-sdd-assistant with -Workspace)
  MODES_DIR    Custom modes directory        (default: `$HOME\.bob\settings, or <workspace>\.bob with -Workspace)
  GH_HOST      GitHub host                  (default: github.com; override for GHE)
  REPO         Repository path              (default: jflopez08/sdd-assistant-agent)
  NO_COLOR     Set to any value to disable colored output

Offline / local-clone usage:
  Run without -Version to install directly from the local working tree.
  The -Version flag downloads the specified release tarball from GitHub Releases.
  With -Uninstall (or -u), no tarball is ever downloaded — works offline and when piped/iex'd
  using the embedded managed manifest (merged with any local checkout if present).

"@
}

# ---------------------------------------------------------------------------
# Discover skill directories dynamically (any skills\ subdirectory containing SKILL.md; active tree: 23 skills)
# ---------------------------------------------------------------------------
function Get-SkillDirs {
    param([string]$SkillsRoot)
    $dirs = @()
    if (-not (Test-Path $SkillsRoot)) { return $dirs }
    Get-ChildItem -Path $SkillsRoot -Directory | ForEach-Object {
        $skillMd = Join-Path $_.FullName "SKILL.md"
        if (Test-Path $skillMd) { $dirs += $_.Name }
    }
    return $dirs | Sort-Object
}

# ---------------------------------------------------------------------------
# Resolve the latest release tag from GitHub Releases API
# ---------------------------------------------------------------------------
function Get-LatestReleaseTag {
    Write-Info "Resolving latest release tag from $GheHost..."

    $apiUrl = "https://$GheHost/api/v3/repos/$Repo/releases/latest"
    if ($GheHost -eq "github.com") {
        $apiUrl = "https://api.$GheHost/repos/$Repo/releases/latest"
    }

    $authHeaders = @{}
    if ($GhToken) { $authHeaders["Authorization"] = "token $GhToken" }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers $authHeaders -UseBasicParsing -ErrorAction Stop
        if ($release -and $release.tag_name) {
            $script:Version = $release.tag_name
            Write-Info "Resolved latest release: $script:Version"
            return
        }
    } catch {
        Write-Err "Could not resolve latest release tag from $apiUrl."
        if (-not $GhToken) { Write-Err "This host may require authentication — try setting `$env:GH_TOKEN." }
        exit 1
    }

    Write-Err "Could not resolve latest release tag from $apiUrl."
    exit 1
}

# ---------------------------------------------------------------------------
# Set $script:RepoDir: either the local working tree or a downloaded release tarball
# ---------------------------------------------------------------------------
function Set-RepoDir {
    if (-not $script:Version) {
        # Check if running via iex / piped (no $PSScriptRoot and no skills directory in current location)
        if (-not $PSScriptRoot -or -not (Test-Path (Join-Path $PSScriptRoot "skills"))) {
            if (-not (Test-Path (Join-Path (Get-Location).Path "skills"))) {
                Write-Info "Running via pipe/iex with no version specified — fetching latest release..."
                Get-LatestReleaseTag
                Get-Release
                return
            }
        }

        # No -Version and local source tree found: use the local working tree
        $script:RepoDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
        Write-Info "Installing from local working tree: $($script:RepoDir)"
        return
    }

    # -Version <tag>: validate tag then download tarball
    Confirm-Tag
    Get-Release
}

# ---------------------------------------------------------------------------
# Validate that the requested tag exists on GitHub Releases
# ---------------------------------------------------------------------------
function Confirm-Tag {
    # Normalise: ensure leading v
    if (-not $script:Version.StartsWith("v")) { $script:Version = "v$script:Version" }
    Write-Info "Validating tag $script:Version on $GheHost..."

    $apiUrl = "https://$GheHost/api/v3/repos/$Repo/releases/tags/$script:Version"
    if ($GheHost -eq "github.com") {
        $apiUrl = "https://api.$GheHost/repos/$Repo/releases/tags/$script:Version"
    }

    $authHeaders = @{}
    if ($GhToken) { $authHeaders["Authorization"] = "token $GhToken" }

    try {
        $null = Invoke-RestMethod -Uri $apiUrl -Headers $authHeaders -UseBasicParsing -ErrorAction Stop
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Err "tag $script:Version not found in GitHub releases"
        Write-Err "(HTTP $statusCode from $apiUrl)"
        exit 1
    }

    Write-Success "Tag $script:Version confirmed."
}

# ---------------------------------------------------------------------------
# Download and extract the release tarball to a temp directory
# ---------------------------------------------------------------------------
function Get-Release {
    $tempBase = if ($env:TEMP) { $env:TEMP } elseif ($env:TMPDIR) { $env:TMPDIR } else { "/tmp" }
    $script:TmpDir = Join-Path $tempBase "sdd-assistant-agent-install-$(Get-Random)"
    New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null

    $authHeaders = @{}
    if ($GhToken) { $authHeaders["Authorization"] = "token $GhToken" }

    $tarballUrl = if ($GheHost -ne "github.com") {
        "https://$GheHost/$Repo/archive/$script:Version.tar.gz"
    } else {
        "https://$GheHost/$Repo/archive/refs/tags/$script:Version.tar.gz"
    }

    Write-Info "Downloading $tarballUrl..."
    $tarballPath = Join-Path $script:TmpDir "source.tar.gz"

    try {
        Invoke-WebRequest -Uri $tarballUrl -Headers $authHeaders -OutFile $tarballPath `
            -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Err "Failed to download release tarball: $($_.Exception.Message)"
        Write-Err "Check your network access and that $script:Version exists as a release."
        if (-not $GhToken) { Write-Err "This host may require authentication — try setting `$env:GH_TOKEN." }
        exit 2
    }

    # Validate gzip magic bytes — GitHub Enterprise returns HTML on auth failure
    $tarballBytes = [System.IO.File]::ReadAllBytes($tarballPath)
    if ($tarballBytes.Length -lt 2 -or $tarballBytes[0] -ne 0x1F -or $tarballBytes[1] -ne 0x8B) {
        Write-Err "Download returned an unexpected response — authentication may be required."
        Write-Err "Set `$env:GH_TOKEN to a valid personal access token and retry."
        exit 2
    }

    $extractDir = Join-Path $script:TmpDir "extracted"
    New-Item -ItemType Directory -Path $extractDir -Force | Out-Null

    if (Get-Command tar -ErrorAction SilentlyContinue) {
        & tar xzf $tarballPath -C $extractDir 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Err "tar extraction failed. The downloaded archive may be corrupt."
            exit 2
        }
    } else {
        Write-Err "tar is not available. Please install Git for Windows (which includes tar) and retry."
        exit 2
    }

    $extracted = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1
    if (-not $extracted) {
        Write-Err "Could not locate extracted repository directory."
        exit 2
    }

    $script:RepoDir = $extracted.FullName
    Write-Success "Downloaded and extracted $script:Version."
}

# ---------------------------------------------------------------------------
# Resolve -Workspace target directory and derive workspace-scoped paths
# ---------------------------------------------------------------------------
function Initialize-WorkspaceTargets {
    if (-not $Workspace) { return }
    if (-not (Test-Path -Path $Workspace -PathType Container)) {
        Write-Err "Workspace directory does not exist: $Workspace"
        exit 1
    }
    $script:WorkspaceRoot = (Resolve-Path -Path $Workspace).Path
    if (-not $env:SKILLS_DIR) { $script:SkillsDir = Join-Path $script:WorkspaceRoot ".bob\skills" }
    if (-not $env:AGENTS_DIR) { $script:AgentsDir = Join-Path $script:WorkspaceRoot ".bob\agents" }
    if (-not $env:RULES_DIR)  { $script:RulesDir  = Join-Path $script:WorkspaceRoot ".bob\rules-sdd-assistant" }
    if (-not $env:MODES_DIR)  { $script:ModesDir  = Join-Path $script:WorkspaceRoot ".bob" }
}

# ---------------------------------------------------------------------------
# Check if $HOME\.bob\ exists; warn if not (skipped for workspace installs)
# ---------------------------------------------------------------------------
function Test-BobInstallation {
    if ($script:WorkspaceRoot) { return }
    $bobDir = Join-Path $HOME ".bob"
    if (-not (Test-Path $bobDir)) {
        Write-Warn "$bobDir does not exist — Bob AI may not be installed."
        Write-Warn "Skills and agents will be installed and available once Bob is set up."
    }
}

# ---------------------------------------------------------------------------
# Install all discovered skill directories
# ---------------------------------------------------------------------------
function Install-Skills {
    param([string[]]$SkillDirs)
    Write-Info "Installing $($SkillDirs.Count) skill(s) to $SkillsDir..."
    if (-not $DryRun) {
        if (-not (Test-Path $SkillsDir)) { New-Item -ItemType Directory -Path $SkillsDir -Force | Out-Null }
    }

    $installed = 0
    $skipped   = 0

    foreach ($skill in $SkillDirs) {
        $src = Join-Path $script:RepoDir "skills\$skill"
        $dst = Join-Path $SkillsDir $skill

        if (-not (Test-Path $src)) {
            Write-Warn "  Skill directory not found in source: $skill (skipped)"
            $skipped++
            continue
        }

        if ($DryRun) {
            Write-DryRun "  Would install: $skill → $dst"
        } else {
            if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
            Copy-Item -Recurse -Force -Path $src -Destination $dst
            Write-Info "  Installed: $skill → $dst"
        }
        $installed++
    }

    if ($DryRun) {
        Write-DryRun "Skills: would install $installed skill(s), $skipped skipped."
    } else {
        Write-Success "Skills installed: $installed installed, $skipped skipped."
    }
}

# ---------------------------------------------------------------------------
# Install agent persona files (active tree: 17 personas)
# ---------------------------------------------------------------------------
function Install-Agents {
    $agentsSrc = Join-Path $script:RepoDir "agent_personas"

    if (-not (Test-Path $agentsSrc)) {
        Write-Info "No agent_personas\ directory found in source — skipping agent install."
        return
    }

    $agentFiles = Get-ChildItem -Path $agentsSrc -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne "AGENTS.md" }
    if (-not $agentFiles -or $agentFiles.Count -eq 0) {
        Write-Info "agent_personas\ directory is empty — no agents to install."
        return
    }

    Write-Info "Installing $($agentFiles.Count) agent file(s) to $AgentsDir..."
    if (-not $DryRun) {
        if (-not (Test-Path $AgentsDir)) { New-Item -ItemType Directory -Path $AgentsDir -Force | Out-Null }
    }

    foreach ($agentFile in $agentFiles) {
        $dest = Join-Path $AgentsDir $agentFile.Name
        if ($DryRun) {
            Write-DryRun "  Would install agent: $($agentFile.Name) → $dest"
        } else {
            Copy-Item -Force -Path $agentFile.FullName -Destination $dest
            Write-Info "  Installed agent: $($agentFile.Name) → $dest"
        }
    }

    if (-not $DryRun) {
        Write-Success "Agents installed: $($agentFiles.Count) file(s)."
    }
}

# ---------------------------------------------------------------------------
# Install rules (active tree: 1 consolidated rule file, sdd-rules.md) to $HOME\.bob\rules-sdd-assistant\ (or <workspace>\.bob\rules-sdd-assistant\)
# ---------------------------------------------------------------------------
function Install-Rules {
    $rulesSrc = Join-Path $script:RepoDir "rules"

    if (-not (Test-Path $rulesSrc)) {
        Write-Info "No rules\ directory found in source — skipping rules install."
        return
    }

    $ruleFiles = Get-ChildItem -Path $rulesSrc -Filter "*.md" -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne "AGENTS.md" }
    if (-not $ruleFiles -or $ruleFiles.Count -eq 0) {
        Write-Info "rules\ directory is empty — no rules to install."
        return
    }

    Write-Info "Installing $($ruleFiles.Count) rule file(s) to $RulesDir..."
    if (-not $DryRun) {
        if (-not (Test-Path $RulesDir)) { New-Item -ItemType Directory -Path $RulesDir -Force | Out-Null }
    }

    foreach ($ruleFile in $ruleFiles) {
        $dest = Join-Path $RulesDir $ruleFile.Name
        if ($DryRun) {
            Write-DryRun "  Would install rule: $($ruleFile.Name) → $dest"
        } else {
            Copy-Item -Force -Path $ruleFile.FullName -Destination $dest
            Write-Info "  Installed rule: $($ruleFile.Name) → $dest"
        }
    }

    if (-not $DryRun) {
        Write-Success "Rules installed: $($ruleFiles.Count) file(s)."
    }

    # For workspace installs without an explicit RULES_DIR override, also install
    # rules to $HOME\.bob\rules-sdd-assistant as a global fallback.
    if ($script:WorkspaceRoot -and -not $env:RULES_DIR) {
        $fallbackRulesDir = Join-Path $HOME ".bob\rules-sdd-assistant"
        if ($RulesDir.TrimEnd('\', '/') -ne $fallbackRulesDir.TrimEnd('\', '/')) {
            Write-Info "Installing $($ruleFiles.Count) global fallback rule file(s) to $fallbackRulesDir..."
            if (-not $DryRun) {
                if (-not (Test-Path $fallbackRulesDir)) { New-Item -ItemType Directory -Path $fallbackRulesDir -Force | Out-Null }
            }

            foreach ($ruleFile in $ruleFiles) {
                $dest = Join-Path $fallbackRulesDir $ruleFile.Name
                if ($DryRun) {
                    Write-DryRun "  Would install global fallback rule: $($ruleFile.Name) → $dest"
                } else {
                    Copy-Item -Force -Path $ruleFile.FullName -Destination $dest
                    Write-Info "  Installed global fallback rule: $($ruleFile.Name) → $dest"
                }
            }

            if (-not $DryRun) {
                Write-Success "Global fallback rules installed: $($ruleFiles.Count) file(s)."
            }
        }
    }
}

# ---------------------------------------------------------------------------
# Install-Mode — YAML-aware merge of sdd-assistant mode into custom_modes.yaml
# ---------------------------------------------------------------------------
function Install-Mode {
    $modeSrc     = Join-Path $script:RepoDir "modes\sdd-assistant.yaml"
    $customModes = Join-Path $ModesDir "custom_modes.yaml"

    if (-not (Test-Path $modeSrc)) {
        Write-Warn "modes\sdd-assistant.yaml not found in source — skipping mode install."
        return
    }

    # Check for python3
    $py = Get-Command python3 -ErrorAction SilentlyContinue
    if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
    if (-not $py) {
        Write-Warn "python3 not found — skipping automatic mode install."
        Write-Warn "To install manually, merge modes\sdd-assistant.yaml into ${customModes}:"
        Write-Warn "  Add or replace the 'sdd-assistant' entry in the customModes list."
        return
    }

    if ($DryRun) {
        Write-DryRun "Would merge sdd-assistant mode into $customModes"
        return
    }

    Write-Info "Installing sdd-assistant mode into $customModes..."
    if (-not (Test-Path $ModesDir)) { New-Item -ItemType Directory -Path $ModesDir -Force | Out-Null }

    # Backup before any modification
    $backup = ""
    if (Test-Path $customModes) {
        $ts     = (Get-Date -Format "yyyyMMddHHmmss")
        $backup = "$customModes.bak.$ts"
        Copy-Item -Force $customModes $backup
        Write-Info "  Backed up $customModes → $backup"
    }

    $tmpOut = "$customModes.tmp"

    # Create a temporary venv so pyyaml is available regardless of how Python
    # was installed (winget, scoop, pyenv-win, etc.) without touching system packages.
    $venvDir = Join-Path ([System.IO.Path]::GetTempPath()) ("sdd-venv-" + [System.IO.Path]::GetRandomFileName())
    & $py.Source -m venv --system-site-packages $venvDir 2>$null
    $venvPy  = Join-Path $venvDir "Scripts\python.exe"
    $venvPip = Join-Path $venvDir "Scripts\pip.exe"
    if (-not (Test-Path $venvPy)) {
        # Unix-layout venv (e.g. WSL-style or cross-platform Python on Windows)
        $venvPy  = Join-Path $venvDir "bin/python3"
        $venvPip = Join-Path $venvDir "bin/pip"
    }
    & $venvPy -c "import yaml" 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        & $venvPip install --quiet pyyaml 2>$null | Out-Null
    }

    $pyScript = @'
import sys, os

try:
    import yaml
except ImportError:
    print("[WARN]    PyYAML not available — skipping mode install.", file=sys.stderr)
    sys.exit(0)

# Use a literal block representer for multi-line strings so the output
# stays human-readable (matching the source file style) instead of emitting
# quoted scalars with backslash line-continuations.
class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    """Recursively wrap multi-line strings so they serialise as literal blocks."""
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

mode_src, custom_modes_path, tmp_out = sys.argv[1], sys.argv[2], sys.argv[3]

with open(mode_src, "r", encoding="utf-8") as f:
    source_doc = yaml.safe_load(f)

if not isinstance(source_doc, dict):
    print(f"[ERROR]   {mode_src} is not a valid YAML mapping.", file=sys.stderr)
    sys.exit(3)

if "customModes" in source_doc:
    entries = source_doc.get("customModes", []) or []
    mode_entry = next((e for e in entries if e.get("slug") == "sdd-assistant"), None)
    if mode_entry is None:
        print("[ERROR]   No slug 'sdd-assistant' found in modes/sdd-assistant.yaml.", file=sys.stderr)
        sys.exit(3)
else:
    mode_entry = source_doc

existing_doc = {"customModes": []}
if os.path.exists(custom_modes_path):
    with open(custom_modes_path, "r", encoding="utf-8") as f:
        loaded = yaml.safe_load(f)
    if loaded is not None:
        existing_doc = loaded
    if "customModes" not in existing_doc or not isinstance(existing_doc["customModes"], list):
        existing_doc["customModes"] = []

modes_list = existing_doc["customModes"]
replaced = False
for i, entry in enumerate(modes_list):
    if isinstance(entry, dict) and entry.get("slug") == "sdd-assistant":
        modes_list[i] = mode_entry
        replaced = True
        break
if not replaced:
    modes_list.append(mode_entry)

existing_doc["customModes"] = modes_list

# Mark multi-line strings before dumping so they use literal block style
existing_doc = _mark_multiline(existing_doc)

with open(tmp_out, "w", encoding="utf-8") as f:
    yaml.dump(existing_doc, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

with open(tmp_out, "r", encoding="utf-8") as f:
    yaml.safe_load(f)

print(f"[ok] {'replaced' if replaced else 'appended'} sdd-assistant entry")
'@

    if (-not $script:TmpDir) {
        $tempBase = if ($env:TEMP) { $env:TEMP } elseif ($env:TMPDIR) { $env:TMPDIR } else { "/tmp" }
        $script:TmpDir = Join-Path $tempBase "sdd-assistant-agent-install-$(Get-Random)"
        New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null
    }
    $pyScriptPath = Join-Path $script:TmpDir "mode_merge.py"
    [System.IO.File]::WriteAllText($pyScriptPath, $pyScript, [System.Text.Encoding]::UTF8)

    & $venvPy $pyScriptPath $modeSrc $customModes $tmpOut
    $pyExit = $LASTEXITCODE
    Remove-Item -Recurse -Force $venvDir -ErrorAction SilentlyContinue

    if ($pyExit -ne 0) {
        Write-Err "Mode merge failed (exit $pyExit)."
        if ($backup -and (Test-Path $backup)) {
            Copy-Item -Force $backup $customModes
            Write-Warn "  Restored backup from $backup."
        }
        if (Test-Path $tmpOut) { Remove-Item -Force $tmpOut }
        exit $pyExit
    }

    if (-not (Test-Path $tmpOut)) {
        Write-Warn "PyYAML not available — mode install skipped (see WARN above)."
        return
    }

    Move-Item -Force $tmpOut $customModes
    Write-Success "Mode sdd-assistant installed to $customModes."
}

# ---------------------------------------------------------------------------
# -Clean: remove stale/retired rules, skills, and personas; warn about orphaned skills
# ---------------------------------------------------------------------------
function Invoke-Clean {
    param([string[]]$SkillDirs)
    Write-Info "Running -Clean: checking for stale artifacts..."

    $staleRules          = @("critical.md", "code-style.md", "testing.md", "documentation.md")
    $retiredRules        = @("01-critical.md", "02-code-style.md", "03-testing.md", "04-documentation.md")
    $removedRules        = 0
    $removedRetiredRules = 0

    if (Test-Path $RulesDir) {
        foreach ($fname in $staleRules) {
            if ($script:RepoDir) {
                $srcRule = Join-Path (Join-Path $script:RepoDir "rules") $fname
                if (Test-Path $srcRule) { continue }
            }
            $stalePath = Join-Path $RulesDir $fname
            if (Test-Path $stalePath) {
                if ($DryRun) {
                    Write-DryRun "  Would remove stale rule: $stalePath"
                } else {
                    Remove-Item -Force $stalePath
                    Write-Warn "  Removed stale rule: $stalePath"
                }
                $removedRules++
            }
        }

        foreach ($fname in $retiredRules) {
            if ($script:RepoDir) {
                $srcRule = Join-Path (Join-Path $script:RepoDir "rules") $fname
                if (Test-Path $srcRule) { continue }
            }
            $retiredRulePath = Join-Path $RulesDir $fname
            if (Test-Path $retiredRulePath) {
                if ($DryRun) {
                    Write-DryRun "  Would remove retired rule (retired in v1.27.0): $retiredRulePath (replacement: sdd-rules.md)"
                } else {
                    Remove-Item -Force $retiredRulePath
                    Write-Warn "  Removed retired rule (retired in v1.27.0): $retiredRulePath (replacement: sdd-rules.md)"
                }
                $removedRules++
                $removedRetiredRules++
            }
        }
    }
    if ($removedRules -eq 0) {
        Write-Info "  No stale or retired rule files found."
    } elseif ($removedRetiredRules -gt 0) {
        Write-Info "  Rule replacement: 01-critical.md/02-code-style.md/03-testing.md/04-documentation.md -> sdd-rules.md."
    }

    # Deprecated skill directories retired in v1.26.0 (Phase 32), v1.27.0 (Phase 33), and v1.30.0 (Phase 36)
    $deprecatedSkillsP32 = @("sdd-docs", "sdd-plan-next-phase", "sdd-populate-tasks", "sdd-validate")
    $deprecatedSkillsP33 = @("quick-commit", "task-commit")
    $deprecatedSkillsP36 = @("github-cli")
    $deprecatedSkills    = $deprecatedSkillsP32 + $deprecatedSkillsP33 + $deprecatedSkillsP36
    $removedSkills       = 0
    $removedSkillsP32    = 0
    $removedSkillsP33    = 0
    $removedSkillsP36    = 0

    if (Test-Path $SkillsDir) {
        foreach ($skillName in $deprecatedSkillsP32) {
            if ($SkillDirs -contains $skillName) { continue }
            $deprecatedPath = Join-Path $SkillsDir $skillName
            if (Test-Path $deprecatedPath) {
                if ($DryRun) {
                    Write-DryRun "  Would remove deprecated skill (retired in v1.26.0): $deprecatedPath"
                } else {
                    Remove-Item -Recurse -Force $deprecatedPath
                    Write-Warn "  Removed deprecated skill (retired in v1.26.0): $deprecatedPath"
                }
                $removedSkills++
                $removedSkillsP32++
            }
        }

        foreach ($skillName in $deprecatedSkillsP33) {
            if ($SkillDirs -contains $skillName) { continue }
            $deprecatedPath = Join-Path $SkillsDir $skillName
            if (Test-Path $deprecatedPath) {
                if ($DryRun) {
                    Write-DryRun "  Would remove deprecated skill (retired in v1.27.0): $deprecatedPath (replacement: git-workflows)"
                } else {
                    Remove-Item -Recurse -Force $deprecatedPath
                    Write-Warn "  Removed deprecated skill (retired in v1.27.0): $deprecatedPath (replacement: git-workflows)"
                }
                $removedSkills++
                $removedSkillsP33++
            }
        }

        foreach ($skillName in $deprecatedSkillsP36) {
            if ($SkillDirs -contains $skillName) { continue }
            $deprecatedPath = Join-Path $SkillsDir $skillName
            if (Test-Path $deprecatedPath) {
                if ($DryRun) {
                    Write-DryRun "  Would remove deprecated skill (retired in v1.30.0): $deprecatedPath (replacement: gh-cli-workflows)"
                } else {
                    Remove-Item -Recurse -Force $deprecatedPath
                    Write-Warn "  Removed deprecated skill (retired in v1.30.0): $deprecatedPath (replacement: gh-cli-workflows)"
                }
                $removedSkills++
                $removedSkillsP36++
            }
        }
    }
    if ($removedSkills -eq 0) {
        Write-Info "  No deprecated skill directories found."
    } else {
        if ($removedSkillsP32 -gt 0) {
            Write-Info "  Skill replacements (v1.26.0): sdd-docs -> sdd-constitution/sdd-requirements/sdd-plan/sdd-tasks/sdd-validation/sdd-governance; sdd-plan-next-phase -> sdd-plan; sdd-populate-tasks -> sdd-tasks; sdd-validate -> sdd-status."
        }
        if ($removedSkillsP33 -gt 0) {
            Write-Info "  Skill replacements (v1.27.0): quick-commit -> git-workflows; task-commit -> git-workflows."
        }
        if ($removedSkillsP36 -gt 0) {
            Write-Info "  Skill replacement (v1.30.0): github-cli -> gh-cli-workflows."
        }
    }

    # Legacy rules directory retired in v1.30.0 (Phase 36 rebrand: rules-sdd-workflower -> rules-sdd-assistant)
    $trimmedRulesDir = $RulesDir.TrimEnd('\', '/')
    if ((Split-Path -Leaf $trimmedRulesDir) -eq "rules-sdd-assistant") {
        $legacyRulesDir = Join-Path (Split-Path -Parent $trimmedRulesDir) "rules-sdd-workflower"
        if (Test-Path -Path $legacyRulesDir -PathType Container) {
            if ($DryRun) {
                Write-DryRun "  Would remove legacy rules directory (retired in v1.30.0): $legacyRulesDir (replacement: $RulesDir)"
            } else {
                Remove-Item -Recurse -Force $legacyRulesDir
                Write-Warn "  Removed legacy rules directory (retired in v1.30.0): $legacyRulesDir (replacement: $RulesDir)"
            }
        } else {
            Write-Info "  No legacy rules-sdd-workflower directory found."
        }
    }

    # Legacy custom mode slug retired in v1.30.0 (Phase 36 rebrand: sdd-workflower -> sdd-assistant)
    $customModes = Join-Path $ModesDir "custom_modes.yaml"
    if (Test-Path -Path $customModes -PathType Leaf) {
        $py = Get-Command python3 -ErrorAction SilentlyContinue
        if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
        if (-not $py) {
            Write-Warn "  python3 not found — skipping legacy sdd-workflower mode entry check in $customModes."
        } else {
            $ts     = (Get-Date -Format "yyyyMMddHHmmss")
            $backup = "$customModes.bak.$ts"
            $tmpOut = "$customModes.clean.tmp"

            $venvDir = Join-Path ([System.IO.Path]::GetTempPath()) ("sdd-venv-" + [System.IO.Path]::GetRandomFileName())
            & $py.Source -m venv --system-site-packages $venvDir 2>$null
            $venvPy  = Join-Path $venvDir "Scripts\python.exe"
            $venvPip = Join-Path $venvDir "Scripts\pip.exe"
            if (-not (Test-Path $venvPy)) {
                $venvPy  = Join-Path $venvDir "bin/python3"
                $venvPip = Join-Path $venvDir "bin/pip"
            }
            & $venvPy -c "import yaml" 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) {
                & $venvPip install --quiet pyyaml 2>$null | Out-Null
            }

            $pyCleanScript = @'
import sys, os, shutil

try:
    import yaml
except ImportError:
    print("[WARN]    PyYAML not available — skipping legacy mode entry cleanup.", file=sys.stderr)
    print("skip")
    sys.exit(0)

class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

custom_modes_path, tmp_out, backup_path, dry_run_flag = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
dry_run = (dry_run_flag == "1")

with open(custom_modes_path, "r", encoding="utf-8") as f:
    loaded = yaml.safe_load(f)

if not isinstance(loaded, dict):
    print("none")
    sys.exit(0)

modes_list = loaded.get("customModes")
if not isinstance(modes_list, list):
    print("none")
    sys.exit(0)

new_modes = [e for e in modes_list if not (isinstance(e, dict) and e.get("slug") == "sdd-workflower")]
if len(new_modes) == len(modes_list):
    print("none")
    sys.exit(0)

if dry_run:
    print("dry-run")
    sys.exit(0)

loaded["customModes"] = new_modes
loaded = _mark_multiline(loaded)

shutil.copy2(custom_modes_path, backup_path)
with open(tmp_out, "w", encoding="utf-8") as f:
    yaml.dump(loaded, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

with open(tmp_out, "r", encoding="utf-8") as f:
    yaml.safe_load(f)

print("removed")
'@

            if (-not $script:TmpDir) {
                $tempBase = if ($env:TEMP) { $env:TEMP } elseif ($env:TMPDIR) { $env:TMPDIR } else { "/tmp" }
                $script:TmpDir = Join-Path $tempBase "sdd-assistant-agent-install-$(Get-Random)"
                New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null
            }
            $pyCleanPath = Join-Path $script:TmpDir "mode_clean.py"
            [System.IO.File]::WriteAllText($pyCleanPath, $pyCleanScript, [System.Text.Encoding]::UTF8)

            $dryArg = if ($DryRun) { "1" } else { "0" }
            $pyCleanOut = & $venvPy $pyCleanPath $customModes $tmpOut $backup $dryArg
            $pyExit = $LASTEXITCODE
            Remove-Item -Recurse -Force $venvDir -ErrorAction SilentlyContinue

            if ($pyExit -ne 0) {
                Write-Err "Legacy mode cleanup failed (exit $pyExit)."
                if (Test-Path $backup) {
                    Copy-Item -Force $backup $customModes
                    Write-Warn "  Restored backup from $backup."
                }
                if (Test-Path $tmpOut) { Remove-Item -Force $tmpOut }
                exit $pyExit
            }

            $cleanStatus = ($pyCleanOut | Out-String).Trim()
            if ($cleanStatus -eq "dry-run") {
                Write-DryRun "  Would remove legacy mode entry (retired in v1.30.0): slug 'sdd-workflower' from $customModes (replacement: sdd-assistant)"
            } elseif ($cleanStatus -eq "removed") {
                if (Test-Path $tmpOut) {
                    Move-Item -Force $tmpOut $customModes
                    Write-Info "  Backed up $customModes → $backup"
                    Write-Warn "  Removed legacy mode entry (retired in v1.30.0): slug 'sdd-workflower' from $customModes (replacement: sdd-assistant)"
                }
            } elseif ($cleanStatus -eq "none") {
                Write-Info "  No legacy sdd-workflower mode entry found in $customModes."
            }
        }
    }

    # Deprecated agent personas retired in v1.27.0 (Phase 33) and v1.28.0 (Phase 34)
    $deprecatedAgents = @(
        "quick-commit-agent.md",
        "sdd-status-analyzer.md",
        "release-preflight-clean-tree.md",
        "release-preflight-tag-check.md",
        "release-preflight-test-suite.md"
    )
    $removedAgents    = 0
    $removedAgentsP33 = 0
    $removedAgentsP34 = 0

    if (Test-Path $AgentsDir) {
        foreach ($agentName in $deprecatedAgents) {
            if ($script:RepoDir) {
                $srcAgent = Join-Path (Join-Path $script:RepoDir "agent_personas") $agentName
                if (Test-Path $srcAgent) { continue }
            }
            $deprecatedAgentPath = Join-Path $AgentsDir $agentName
            if (Test-Path $deprecatedAgentPath) {
                $retiredVer  = ""
                $replacement = ""
                switch ($agentName) {
                    "quick-commit-agent.md" {
                        $retiredVer  = "v1.27.0"
                        $replacement = "git-workflows-runner.md"
                        $removedAgentsP33++
                    }
                    "sdd-status-analyzer.md" {
                        $retiredVer  = "v1.28.0"
                        $replacement = "sdd-spec-validator.md"
                        $removedAgentsP34++
                    }
                    default {
                        $retiredVer  = "v1.28.0"
                        $replacement = "release-preflight-checker.md"
                        $removedAgentsP34++
                    }
                }
                if ($DryRun) {
                    Write-DryRun "  Would remove deprecated persona (retired in $retiredVer): $deprecatedAgentPath (replacement: $replacement)"
                } else {
                    Remove-Item -Force $deprecatedAgentPath
                    Write-Warn "  Removed deprecated persona (retired in $retiredVer): $deprecatedAgentPath (replacement: $replacement)"
                }
                $removedAgents++
            }
        }
    }
    if ($removedAgents -eq 0) {
        Write-Info "  No deprecated agent personas found."
    } else {
        if ($removedAgentsP33 -gt 0) {
            Write-Info "  Persona replacement (v1.27.0): quick-commit-agent.md -> git-workflows-runner.md."
        }
        if ($removedAgentsP34 -gt 0) {
            Write-Info "  Persona replacements (v1.28.0): sdd-status-analyzer.md -> sdd-spec-validator.md; release-preflight-{clean-tree,tag-check,test-suite}.md -> release-preflight-checker.md."
        }
    }

    if (Test-Path $SkillsDir) {
        $orphaned = 0
        Get-ChildItem -Path $SkillsDir -Directory | ForEach-Object {
            $skillName = $_.Name
            if (($SkillDirs -notcontains $skillName) -and ($deprecatedSkills -notcontains $skillName)) {
                Write-Warn "  Orphaned skill (not in current release): $skillName at $($_.FullName)"
                $orphaned++
            }
        }
        if ($orphaned -eq 0) { Write-Info "  No orphaned skill directories found." }
    }
}

# ---------------------------------------------------------------------------
# Resolve uninstall target lists by merging embedded manifest with local repo (offline-safe)
# ---------------------------------------------------------------------------
function Get-UninstallTargets {
    $script:RepoDir = $null
    $skills = @($script:ManagedSkills)
    $agents = @($script:ManagedAgents)

    $candidate = $null
    if ($PSScriptRoot -and (
        (Test-Path -Path (Join-Path $PSScriptRoot "skills") -PathType Container) -or
        (Test-Path -Path (Join-Path $PSScriptRoot "agent_personas") -PathType Container)
    )) {
        $candidate = $PSScriptRoot
    } elseif (
        (Test-Path -Path (Join-Path (Get-Location).Path "skills") -PathType Container) -or
        (Test-Path -Path (Join-Path (Get-Location).Path "agent_personas") -PathType Container)
    ) {
        $candidate = (Get-Location).Path
    }

    if ($candidate) {
        $script:RepoDir = $candidate
        $skillsRoot = Join-Path $candidate "skills"
        if (Test-Path -Path $skillsRoot -PathType Container) {
            $discoveredSkills = @(Get-SkillDirs -SkillsRoot $skillsRoot)
            $skills = @($skills + $discoveredSkills)
        }
        $agentsRoot = Join-Path $candidate "agent_personas"
        if (Test-Path -Path $agentsRoot -PathType Container) {
            $discoveredAgents = @(
                Get-ChildItem -Path $agentsRoot -File -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -ne "AGENTS.md" -and $_.Name.EndsWith(".md") } |
                    ForEach-Object { $_.Name }
            )
            $agents = @($agents + $discoveredAgents)
        }
        Write-Info "Using embedded manifest merged with local checkout: $($script:RepoDir)"
    } else {
        Write-Info "No local checkout detected — using embedded managed manifest (offline mode)."
    }

    return @{
        Skills = @($skills | Sort-Object -Unique)
        Agents = @($agents | Sort-Object -Unique)
    }
}

# ---------------------------------------------------------------------------
# Surgically uninstall managed skills, agent personas, rules, and custom mode entry
# ---------------------------------------------------------------------------
function Invoke-Uninstall {
    param([hashtable]$Targets)

    $stats = @{
        SkillsRemoved   = 0
        AgentsRemoved   = 0
        RulesRemoved    = 0
        RulesDirRemoved = $false
        ModeStatus      = "absent"
    }

    # 1. Remove only managed skill directories
    $skillList = @($Targets.Skills)
    if (Test-Path -Path $SkillsDir -PathType Container) {
        Write-Info "Checking $($skillList.Count) managed skill(s) in $SkillsDir..."
        foreach ($skill in $skillList) {
            $skillPath = Join-Path $SkillsDir $skill
            if (Test-Path -Path $skillPath -PathType Container) {
                if ($DryRun) {
                    Write-DryRun "  Would remove skill: $skillPath"
                } else {
                    Remove-Item -Recurse -Force -Path $skillPath
                    Write-Info "  Removed skill: $skillPath"
                }
                $stats.SkillsRemoved++
            }
        }
        if ($stats.SkillsRemoved -eq 0) {
            Write-Info "  No managed skill directories found in $SkillsDir."
        } elseif ($DryRun) {
            Write-DryRun "Skills: would remove $($stats.SkillsRemoved) managed skill(s)."
        } else {
            Write-Success "Skills removed: $($stats.SkillsRemoved) managed skill(s)."
        }
    } else {
        Write-Info "Skills directory not found (already absent): $SkillsDir"
    }

    # 2. Remove only managed agent persona files
    $agentList = @($Targets.Agents)
    if (Test-Path -Path $AgentsDir -PathType Container) {
        Write-Info "Checking $($agentList.Count) managed agent persona(s) in $AgentsDir..."
        foreach ($agent in $agentList) {
            $agentPath = Join-Path $AgentsDir $agent
            if (Test-Path -Path $agentPath -PathType Leaf) {
                if ($DryRun) {
                    Write-DryRun "  Would remove agent: $agentPath"
                } else {
                    Remove-Item -Force -Path $agentPath
                    Write-Info "  Removed agent: $agentPath"
                }
                $stats.AgentsRemoved++
            }
        }
        if ($stats.AgentsRemoved -eq 0) {
            Write-Info "  No managed agent personas found in $AgentsDir."
        } elseif ($DryRun) {
            Write-DryRun "Agents: would remove $($stats.AgentsRemoved) managed persona(s)."
        } else {
            Write-Success "Agents removed: $($stats.AgentsRemoved) managed persona(s)."
        }
    } else {
        Write-Info "Agents directory not found (already absent): $AgentsDir"
    }

    # 3. Remove sdd-rules.md and remove $RulesDir only if leaf is rules-sdd-assistant and empty
    if (Test-Path -Path $RulesDir -PathType Container) {
        $rulePath = Join-Path $RulesDir "sdd-rules.md"
        $hasRule = Test-Path -Path $rulePath -PathType Leaf
        if ($hasRule) {
            if ($DryRun) {
                Write-DryRun "  Would remove rule: $rulePath"
            } else {
                Remove-Item -Force -Path $rulePath
                Write-Info "  Removed rule: $rulePath"
            }
            $stats.RulesRemoved++
        } else {
            Write-Info "  Rule file not found (already absent): $rulePath"
        }

        $trimmedRulesDir = $RulesDir.TrimEnd('\', '/')
        if ($trimmedRulesDir -and (Split-Path -Leaf $trimmedRulesDir) -eq "rules-sdd-assistant") {
            $remaining = @(Get-ChildItem -Force -Path $RulesDir -ErrorAction SilentlyContinue)
            if ($DryRun) {
                $wouldBeEmpty = ($remaining.Count -eq 0) -or ($hasRule -and $remaining.Count -eq 1 -and $remaining[0].Name -eq "sdd-rules.md")
                if ($wouldBeEmpty) {
                    Write-DryRun "  Would remove empty rules directory: $RulesDir"
                    $stats.RulesDirRemoved = $true
                } else {
                    Write-Info "  Leaving non-empty rules directory intact: $RulesDir ($($remaining.Count) item(s) remaining)"
                }
            } else {
                if ($remaining.Count -eq 0) {
                    Remove-Item -Force -Path $RulesDir
                    Write-Info "  Removed empty rules directory: $RulesDir"
                    $stats.RulesDirRemoved = $true
                } else {
                    Write-Info "  Leaving non-empty rules directory intact: $RulesDir ($($remaining.Count) item(s) remaining)"
                }
            }
        } else {
            Write-Info "  Skipping directory removal for custom RULES_DIR (leaf is not 'rules-sdd-assistant'): $RulesDir"
        }
    } else {
        Write-Info "Rules directory not found (already absent): $RulesDir"
    }

    if ($script:WorkspaceRoot -and -not $env:RULES_DIR) {
        $fallbackRulesDir = Join-Path $HOME ".bob\rules-sdd-assistant"
        $fallbackRulePath = Join-Path $fallbackRulesDir "sdd-rules.md"
        if (($RulesDir.TrimEnd('\', '/') -ne $fallbackRulesDir.TrimEnd('\', '/')) -and (Test-Path -Path $fallbackRulePath -PathType Leaf)) {
            Write-Info "  Preserved global fallback rule file: $fallbackRulePath"
            Write-Info "  To remove the global fallback copy, run '.\install.ps1 -Uninstall' (without -Workspace)."
        }
    }

    # 4. Surgically remove only slug == "sdd-assistant" from custom_modes.yaml
    $customModes = Join-Path $ModesDir "custom_modes.yaml"
    if (Test-Path -Path $customModes -PathType Leaf) {
        $py = Get-Command python3 -ErrorAction SilentlyContinue
        if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
        if (-not $py) {
            Write-Warn "  python3 not found — skipping sdd-assistant mode entry removal in $customModes."
            $stats.ModeStatus = "skipped-no-python"
        } else {
            $ts     = (Get-Date -Format "yyyyMMddHHmmss")
            $backup = "$customModes.bak.$ts"
            if (Test-Path -Path $backup) {
                $backup = "$customModes.bak.$ts.pre-uninstall"
            }
            $tmpOut = "$customModes.uninstall.tmp"

            $venvDir = Join-Path ([System.IO.Path]::GetTempPath()) ("sdd-venv-" + [System.IO.Path]::GetRandomFileName())
            & $py.Source -m venv --system-site-packages $venvDir 2>$null
            $venvPy  = Join-Path $venvDir "Scripts\python.exe"
            $venvPip = Join-Path $venvDir "Scripts\pip.exe"
            if (-not (Test-Path $venvPy)) {
                $venvPy  = Join-Path $venvDir "bin/python3"
                $venvPip = Join-Path $venvDir "bin/pip"
            }
            & $venvPy -c "import yaml" 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) {
                & $venvPip install --quiet pyyaml 2>$null | Out-Null
            }

            $pyUninstallScript = @'
import sys, os, shutil

try:
    import yaml
except ImportError:
    print("[WARN]    PyYAML not available — skipping mode entry removal.", file=sys.stderr)
    print("skip")
    sys.exit(0)

class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

custom_modes_path, tmp_out, backup_path, dry_run_flag = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
dry_run = (dry_run_flag == "1")

with open(custom_modes_path, "r", encoding="utf-8") as f:
    loaded = yaml.safe_load(f)

if not isinstance(loaded, dict):
    print("none")
    sys.exit(0)

modes_list = loaded.get("customModes")
if not isinstance(modes_list, list):
    print("none")
    sys.exit(0)

new_modes = [e for e in modes_list if not (isinstance(e, dict) and e.get("slug") == "sdd-assistant")]
if len(new_modes) == len(modes_list):
    print("none")
    sys.exit(0)

if dry_run:
    print("dry-run")
    sys.exit(0)

loaded["customModes"] = new_modes
loaded = _mark_multiline(loaded)

shutil.copy2(custom_modes_path, backup_path)
with open(tmp_out, "w", encoding="utf-8") as f:
    yaml.dump(loaded, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

with open(tmp_out, "r", encoding="utf-8") as f:
    reloaded = yaml.safe_load(f)

if not isinstance(reloaded, dict) or not isinstance(reloaded.get("customModes"), list):
    raise RuntimeError("Round-trip validation failed: customModes list missing")

print("removed")
'@

            if (-not $script:TmpDir) {
                $tempBase = if ($env:TEMP) { $env:TEMP } elseif ($env:TMPDIR) { $env:TMPDIR } else { "/tmp" }
                $script:TmpDir = Join-Path $tempBase "sdd-assistant-agent-install-$(Get-Random)"
                New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null
            }
            $pyUninstallPath = Join-Path $script:TmpDir "mode_uninstall.py"
            [System.IO.File]::WriteAllText($pyUninstallPath, $pyUninstallScript, [System.Text.Encoding]::UTF8)

            $dryArg = if ($DryRun) { "1" } else { "0" }
            $pyUninstallOut = & $venvPy $pyUninstallPath $customModes $tmpOut $backup $dryArg
            $pyExit = $LASTEXITCODE
            Remove-Item -Recurse -Force $venvDir -ErrorAction SilentlyContinue

            if ($pyExit -ne 0) {
                Write-Err "Mode entry removal failed (exit $pyExit)."
                if (-not $DryRun -and (Test-Path -Path $backup)) {
                    Copy-Item -Force $backup $customModes
                    Write-Warn "  Restored backup from $backup."
                }
                if (Test-Path -Path $tmpOut) { Remove-Item -Force $tmpOut }
                exit $pyExit
            }

            $uninstallStatus = ($pyUninstallOut | Out-String).Trim()
            if ($uninstallStatus -eq "dry-run") {
                Write-DryRun "  Would remove mode entry: slug 'sdd-assistant' from $customModes"
                $stats.ModeStatus = "would-remove"
            } elseif ($uninstallStatus -eq "removed") {
                if (Test-Path -Path $tmpOut) {
                    Move-Item -Force $tmpOut $customModes
                    Write-Info "  Backed up $customModes → $backup"
                    Write-Success "  Removed mode entry: slug 'sdd-assistant' from $customModes"
                    $stats.ModeStatus = "removed"
                }
            } elseif ($uninstallStatus -eq "skip") {
                $stats.ModeStatus = "skipped-no-pyyaml"
            } else {
                Write-Info "  No 'sdd-assistant' mode entry found in $customModes."
                $stats.ModeStatus = "absent"
            }
        }
    } else {
        Write-Info "custom_modes.yaml not found (already absent): $customModes"
    }

    return $stats
}

# ---------------------------------------------------------------------------
# Print uninstall summary
# ---------------------------------------------------------------------------
function Show-UninstallSummary {
    param([hashtable]$Stats)
    Write-Host ""
    if ($DryRun) {
        Write-DryRun "Uninstall dry run complete — no files were modified."
    } else {
        Write-Success "Uninstall complete!"
    }
    Write-Host ""
    if ($script:WorkspaceRoot) {
        Write-Host "  Scope:      workspace ($script:WorkspaceRoot)"
    } else {
        Write-Host "  Scope:      global ($(Join-Path $HOME '.bob'))"
    }
    Write-Host "  Skills dir: $SkillsDir"
    Write-Host "  Agents dir: $AgentsDir"
    Write-Host "  Rules dir:  $RulesDir"
    Write-Host "  Modes dir:  $ModesDir"
    Write-Host ""
    $verb = if ($DryRun) { "would remove" } else { "removed" }
    Write-Host "  Skills:     $verb $($Stats.SkillsRemoved)"
    Write-Host "  Agents:     $verb $($Stats.AgentsRemoved)"
    Write-Host "  Rules:      $verb $($Stats.RulesRemoved) (rules dir removed: $($Stats.RulesDirRemoved))"
    Write-Host "  Mode entry: $($Stats.ModeStatus)"
    Write-Host ""
    if ($Stats.ModeStatus -eq "removed") {
        Write-Info "A timestamped backup of custom_modes.yaml (*.bak.*) was created next to the file."
        Write-Host ""
    }
    Write-Info "Documentation: https://$GheHost/$Repo"
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Print installation summary
# ---------------------------------------------------------------------------
function Show-Summary {
    param([string[]]$SkillDirs)
    Write-Host ""
    if ($DryRun) {
        Write-DryRun "Dry run complete — no files were modified."
    } else {
        Write-Success "Installation complete!"
    }
    Write-Host ""
    if ($script:Version) {
        Write-Host "  Version:    $script:Version"
    } else {
        Write-Host "  Source:     local working tree"
    }
    if ($script:WorkspaceRoot) {
        Write-Host "  Scope:      workspace ($script:WorkspaceRoot)"
    } else {
        Write-Host "  Scope:      global ($(Join-Path $HOME '.bob'))"
    }
    Write-Host "  Skills dir: $SkillsDir"
    Write-Host "  Agents dir: $AgentsDir"
    Write-Host "  Rules dir:  $RulesDir"
    if ($script:WorkspaceRoot -and -not $env:RULES_DIR) {
        $fallbackRulesDir = Join-Path $HOME ".bob\rules-sdd-assistant"
        if ($RulesDir.TrimEnd('\', '/') -ne $fallbackRulesDir.TrimEnd('\', '/')) {
            Write-Host "  Rules fallback: $fallbackRulesDir"
        }
    }
    Write-Host "  Modes dir:  $ModesDir"
    Write-Host ""
    if (-not $DryRun) {
        Write-Host "Installed skills:"
        foreach ($skill in $SkillDirs) {
            if (Test-Path (Join-Path $SkillsDir $skill)) {
                Write-Host "  [ok] $skill"
            }
        }
        Write-Host ""
    }
    if ($script:WorkspaceRoot) {
        Write-Info "Workspace notes:"
        Write-Info "  - Trust this workspace in Bob before running the sdd-assistant mode."
        Write-Info "  - Consider adding .bob/custom_modes.yaml.bak.* to .gitignore (backup files: .bob\custom_modes.yaml.bak.*)."
        Write-Host ""
    }
    Write-Info "Documentation: https://$GheHost/$Repo"
    Write-Host ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
function Main {
    if ($Help) { Show-Help; exit 0 }

    Write-Host ""
    if ($Uninstall) {
        Write-Info "sdd-assistant agent for Bob — uninstaller (Windows)"
    } else {
        Write-Info "sdd-assistant agent for Bob — installer (Windows)"
    }
    if ($DryRun) { Write-DryRun "Dry-run mode active — no files will be modified." }
    Write-Host ""

    # Expose $Version as a script-scoped mutable variable for Confirm-Tag normalisation
    $script:Version = $Version

    try {
        Initialize-WorkspaceTargets
        if ($Uninstall) {
            $targets = Get-UninstallTargets
            $stats = Invoke-Uninstall -Targets $targets
            if ($Clean) {
                Invoke-Clean -SkillDirs $targets.Skills
                if (-not $DryRun -and (Test-Path -Path $RulesDir -PathType Container)) {
                    $trimmedRulesDir = $RulesDir.TrimEnd('\', '/')
                    if ($trimmedRulesDir -and (Split-Path -Leaf $trimmedRulesDir) -eq "rules-sdd-assistant") {
                        $remaining = @(Get-ChildItem -Force -Path $RulesDir -ErrorAction SilentlyContinue)
                        if ($remaining.Count -eq 0) {
                            Remove-Item -Force -Path $RulesDir
                            Write-Info "  Removed empty rules directory: $RulesDir"
                            $stats.RulesDirRemoved = $true
                        }
                    }
                }
            }
            Show-UninstallSummary -Stats $stats
            return
        }
        Set-RepoDir
        $skillDirs = Get-SkillDirs -SkillsRoot (Join-Path $script:RepoDir "skills")
        Test-BobInstallation
        Install-Skills   -SkillDirs $skillDirs
        Install-Agents
        Install-Rules
        Install-Mode
        if ($Clean) { Invoke-Clean -SkillDirs $skillDirs }
        Show-Summary -SkillDirs $skillDirs
    } finally {
        if ($script:TmpDir -and (Test-Path $script:TmpDir)) {
            Remove-Item -Recurse -Force $script:TmpDir -ErrorAction SilentlyContinue
        }
    }
}

Main
