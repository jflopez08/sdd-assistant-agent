# Installing the sdd-workflower agent for Bob

This guide covers installing the **sdd-workflower agent for Bob** — a coherent bundle of a custom
mode, skills, agent personas, and rule files for subagents — into your local Bob environment.
For usage after installation see the [README](../README.md).

---

## Overview

The `sdd-workflower-agent` repository is the **sdd-workflower agent for Bob**: a bundle of a
custom mode, skills, and agent personas that deliver a complete spec-driven development (SDD)
workflow. The install scripts:

- Copy each `skills/<name>` subdirectory (dynamically discovered) into `~/.bob/skills/`
- Copy agent persona files from `agent_personas/` into `~/.bob/agents/`
- Copy rule files from `rules/` into `~/.bob/rules-sdd-workflower/`
- Merge the `sdd-workflower` custom mode into `~/.bob/settings/custom_modes.yaml`

No compiled binaries are installed — the installer copies `SKILL.md` files and supporting
content that Bob reads directly.

---

## Prerequisites

- **Bob AI** must be installed and configured on your machine.
- **Internet access** to reach `github.ibm.com`.
- **`git`** in your PATH (recommended; the installer falls back to `curl` if git is absent).
- **`GH_TOKEN`** — a GitHub Enterprise personal access token with the following minimum
  permissions on the `jfls/sdd-workflower-agent` repository:

| Permission  | Scope                | Why                                                              |
|-------------|----------------------|------------------------------------------------------------------|
| **Contents** | Read               | Download `install.sh` / `install.ps1` from the repository       |
| **Releases** | Read (via Contents) | Fetch release metadata and download the source archive           |

> **Classic PAT:** Select the `repo` scope (read-only access to private repositories is
> sufficient — `public_repo` alone is not enough for GHE private repos).
>
> **Fine-grained PAT:** Grant **Contents → Read** on the `jfls/sdd-workflower-agent` repository.
> No other permissions are needed.

---

## Quick Start

### macOS / Linux

**Option A — install from local clone (no token needed for local use):**

```bash
# Clone the repository and run directly from the working tree
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
git clone https://x-token:$GH_TOKEN@github.ibm.com/jfls/sdd-workflower-agent.git
cd sdd-workflower-agent
bash install.sh
```

**Option B — pipe from raw URL (token required for SAML-protected GHE):**

```bash
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash
```

> **Why `export`?** Using `GH_TOKEN=value curl …` sets the variable only for `curl`'s
> environment, not for the `bash` subshell spawned by `| bash`. The install script calls
> the GitHub API (`/releases/latest`) internally, so the child process needs `GH_TOKEN`
> in its environment. `export` ensures it is inherited.

> **Tip:** You can also use `op run` to inject secrets automatically:
> ```bash
> op run --env-file=.env -- bash -c 'curl -fsSL -H "Authorization: token $GH_TOKEN" \
>   https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh | bash'
> ```
> where `.env` contains `GH_TOKEN=op://Tools/GHES-PAT/credential`.

This installs the latest published release into the default directories:

| Type   | Default path                       |
|--------|------------------------------------|
| Skills | `~/.bob/skills/`                   |
| Agents | `~/.bob/agents/`                   |
| Rules  | `~/.bob/rules-sdd-workflower/`     |
| Mode   | `~/.bob/settings/custom_modes.yaml`|

### Windows (PowerShell)

**Option A — install from local clone (no token needed for local use):**

```powershell
# Clone the repository and run directly from the working tree
git clone https://x-token:$env:GH_TOKEN@github.ibm.com/jfls/sdd-workflower-agent.git
cd sdd-workflower-agent
.\install.ps1
```

**Option B — pipe from raw URL (token required for SAML-protected GHE):**

```powershell
$env:GH_TOKEN = op read "op://Tools/GHES-PAT/credential"
$headers = @{ Authorization = "token $env:GH_TOKEN" }
irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex
Remove-Item Env:GH_TOKEN
```

This installs into:

| Type   | Default path                              |
|--------|-------------------------------------------|
| Skills | `$HOME\.bob\skills\`                      |
| Agents | `$HOME\.bob\agents\`                      |
| Rules  | `$HOME\.bob\rules-sdd-workflower\`        |
| Mode   | `$HOME\.bob\settings\custom_modes.yaml`   |

---

## Installer Flags

Both `install.sh` and `install.ps1` support the following flags:

| Flag (bash) | Flag (PowerShell) | Description |
|---|---|---|
| `--version <tag>` | `-Version <tag>` | Download and install a specific release tag (e.g. `v1.22.2`). Without this flag the installer uses the local working tree. |
| `--dry-run` | `-DryRun` | Print all intended actions without modifying any destination files. Exit 0. |
| `--clean` | `-Clean` | Remove stale unordered rule filenames (`critical.md`, etc.), the 4 numbered rule files retired in v1.27.0 (`01-critical.md`–`04-documentation.md`), retired skill directories (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate` from v1.26.0; `quick-commit`, `task-commit` from v1.27.0), and retired agent personas (`quick-commit-agent.md` from v1.27.0; `sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` from v1.28.0); warn about other orphaned skill directories not present in the current release. |
| `--help` | `-Help` | Print usage text and exit 0. |

---

## Install a Specific Version

Use `--version` / `-Version` to download and install a tagged release from GitHub Releases.
The installer validates that the tag exists before downloading; if not found, it exits non-zero
without modifying any destination files.

### macOS / Linux

```bash
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
bash install.sh --version v1.22.2
```

Or when piping from raw URL:

```bash
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh -o install.sh
bash install.sh --version v1.22.2
```

### Windows (PowerShell)

```powershell
$env:GH_TOKEN = op read "op://Tools/GHES-PAT/credential"
.\install.ps1 -Version v1.22.2
Remove-Item Env:GH_TOKEN
```

---

## Mode Installation

The installer automatically merges the `sdd-workflower` custom mode into
`~/.bob/settings/custom_modes.yaml` (macOS/Linux) or
`$HOME\.bob\settings\custom_modes.yaml` (Windows).

**Behavior:**

- If a `sdd-workflower` entry already exists in `custom_modes.yaml`, it is replaced.
- If no entry exists, the mode is appended.
- A timestamped backup is created before any modification:
  `custom_modes.yaml.bak.<timestamp>`
- If the merge fails, the backup is restored automatically.
- If `python3` is not available, the mode step is skipped with a WARN message and
  manual merge instructions are printed.

**Requirements:** `python3` must be in your PATH. No pre-installed `PyYAML` is required.

The installer creates a **temporary Python virtual environment** (`python3 -m venv`) at
runtime, installs `pyyaml` into it, runs the merge, then deletes the environment. This
means the mode step works out of the box on:

- **Homebrew Python** (macOS) — where system-level `pip install` is blocked by PEP 668
- **`pyenv`-managed Python**
- **Windows Python** from winget, scoop, or the Microsoft Store
- Any other Python 3.3+ installation

No packages are installed into your system or user site-packages.

> **Manual merge:** If `python3` is unavailable, copy the `sdd-workflower` entry from
> `modes/sdd-workflower.yaml` and add it to the `customModes` list in
> `~/.bob/settings/custom_modes.yaml`.

---

## Override Install Directories

By default the installer uses `~/.bob/skills/`, `~/.bob/agents/`, and `~/.bob/rules-sdd-workflower/`. You can override any of them:

### macOS / Linux

```bash
SKILLS_DIR=/custom/path/skills \
AGENTS_DIR=/custom/path/agents \
RULES_DIR=/custom/path/rules-sdd-workflower \
MODES_DIR=/custom/path/settings \
bash install.sh
```

### Windows (PowerShell)

```powershell
$env:SKILLS_DIR = "C:\custom\path\skills"
$env:AGENTS_DIR = "C:\custom\path\agents"
$env:RULES_DIR  = "C:\custom\path\rules-sdd-workflower"
$headers = @{ Authorization = "token $env:GH_TOKEN" }
irm -Headers $headers https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.ps1 | iex
```

---

## Manual Install (without piping to shell)

The recommended approach is to clone the repository and run the script locally:

```bash
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
git clone --depth 1 https://x-token:$GH_TOKEN@github.ibm.com/jfls/sdd-workflower-agent.git
cd sdd-workflower-agent
bash install.sh
```

Or download the script, review it, then run it:

```bash
export GH_TOKEN=$(op read "op://Tools/GHES-PAT/credential")
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  https://raw.github.ibm.com/jfls/sdd-workflower-agent/main/install.sh -o install.sh
less install.sh
bash install.sh
```

---

## What Gets Installed

### Skills (`~/.bob/skills/`)

Each of the **20 skills** corresponds to a subdirectory under `skills/` in the repository
(e.g. `skills/task-implement/SKILL.md`).

| Skill                  | Description                                                              |
|------------------------|--------------------------------------------------------------------------|
| `git-workflows`        | Unified Git operations: tracked task/phase commits & PRs (`--no-pr`, `--base`), `/quick-commit` ad-hoc pushes, branching, base sync, `git worktree`, and conflict resolution |
| `github-cli`           | GitHub CLI (`gh`) reference for repositories, PRs, issues, Actions, and releases |
| `qa-go`                | Go code quality: `go test`, `go vet`, `golangci-lint`, and `gofmt`      |
| `qa-python`            | Python code quality: `pytest`, `ruff`, `mypy`/`pyright`, and fixtures    |
| `qa-rust`              | Rust code quality: `cargo test`, `clippy`, `rustfmt`, and `cargo audit`  |
| `release-prepare`      | Analyze git log, propose version bump, and write release notes           |
| `release-publish`      | Tag the repo, run sync script, create GitHub release                     |
| `sdd-constitution`     | Create, update, and validate `specs/constitution.md`                     |
| `sdd-governance`       | Create, update, and validate `decisions.md`, `risk-register.md`, and `spec-index.md` |
| `sdd-plan`             | Own living `specs/plan.md` roadmap and permanent `specs/phases/phase-<NN>/plan.md` |
| `sdd-requirements`     | Create, update, and validate `specs/requirements.md`                     |
| `sdd-rotate-phase`     | Freeze completed `specs/phases/phase-<NN>/` in place, write 7-section `notes.md`; supports `--stage phase-branch\|post-merge\|full` |
| `sdd-status`           | Read-only cross-document integrity audit, progress report, and gated `--sync` |
| `sdd-tasks`            | Own permanent `specs/phases/phase-<NN>/tasks.md` with topological ordering |
| `sdd-validation`       | Own permanent `specs/phases/phase-<NN>/validation.md` gate tracking        |
| `skill-creator`        | Create, modify, evaluate, and optimize Bob skills                        |
| `subagent-creator`     | Guided workflow for designing and deploying Bob agent personas           |
| `task-implement`       | Implement a task from the active phase `tasks.md` step by step           |
| `task-merge`           | Review and merge a task or phase PR (`--base`, `--strategy rebase\|squash\|merge`) |
| `task-verify`          | Verify and test that a completed task is working correctly                |

### Agents (`~/.bob/agents/`)

All **15** custom-agent persona Markdown (`.md`) files in the repository's `agent_personas/`
directory are copied to `~/.bob/agents/`. They are registered in `modes/sdd-workflower.yaml`
under `allowedSubagents:` for mandatory per-workflow delegation (`C-20`) and remain independently
invocable via `@agent:<name>`.

### Rules (`~/.bob/rules-sdd-workflower/`)

The single consolidated rule file `rules/sdd-rules.md` (95 rules in canonical `- (Letter-##)`
prefix format) is copied to `~/.bob/rules-sdd-workflower/sdd-rules.md`. The `sdd-workflower`
mode reads this file at runtime before executing any workflow, applying its four ordered
sections (Critical Rules overrides all other sections on conflict, `C-00`):

| Precedence | Section in `sdd-rules.md` | Contents |
|------------|---------------------------|----------|
| 1 (highest) | Critical Rules (Highest Precedence) | Mandatory constraints (`C-00` … `C-20`, 21 rules) |
| 2 | Code Style Rules | Coding conventions (`S-01` … `S-33`, 33 rules) |
| 3 | Testing Rules | Testing standards (`T-01` … `T-15`, 15 rules) |
| 4 | Documentation & Process Rules | Documentation and process standards (`D-01` … `D-26`, 26 rules) |

---

## Upgrade

Re-run the install command to upgrade to the latest version. The install is idempotent:
existing skill directories are replaced cleanly and the mode entry is updated in place.

```bash
# Upgrade to latest (from local clone)
git pull && bash install.sh

# Upgrade to a specific version (downloads from GitHub Releases)
bash install.sh --version v1.22.2
```

### Stale artifact cleanup

When upgrading from a version prior to v1.22.0, rule files used unordered filenames
(`critical.md`, `code-style.md`, `testing.md`, `documentation.md`). These are replaced
by zero-padded prefixed names (`01-critical.md`, etc.) starting in v1.22.0.

When upgrading from v1.25.0 or earlier to v1.26.0+, four legacy SDD skills were retired and
replaced by the 8-skill SDD lifecycle:

- `sdd-docs` → `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`
- `sdd-plan-next-phase` → `sdd-plan`
- `sdd-populate-tasks` → `sdd-tasks`
- `sdd-validate` → `sdd-status`

When upgrading from v1.26.0 or earlier to **v1.27.0+**, seven additional legacy artifacts were
retired and consolidated:

- **4 retired numbered rule files** → `sdd-rules.md`:
  - `01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`
- **2 retired skills** → `git-workflows`:
  - `quick-commit`, `task-commit`
- **1 retired agent persona** → `git-workflows-runner.md`:
  - `quick-commit-agent.md`

When upgrading from v1.27.0 or earlier to **v1.28.0+**, four additional legacy agent personas were
retired and consolidated (with replacement hints reported during cleanup):

- **1 retired SDD status persona** → `sdd-spec-validator.md`:
  - `sdd-status-analyzer.md`
- **3 retired release preflight personas** → `release-preflight-checker.md`:
  - `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`

Run `--clean` (macOS/Linux) or `-Clean` (Windows PowerShell) after upgrading to remove stale rule
files, retired skill directories, and retired personas:

```bash
bash install.sh --clean
```

```powershell
.\install.ps1 -Clean
```

Or preview what would be removed without making changes:

```bash
bash install.sh --dry-run --clean
```

```powershell
.\install.ps1 -DryRun -Clean
```

---

## Uninstall

To remove all installed skills, agents, rules, and the custom mode:

### macOS / Linux

```bash
# Remove all sdd-workflower-agent skills (dynamically discovered at install time)
for skill_dir in "${HOME}/.bob/skills"/*/; do
  [ -f "${skill_dir}SKILL.md" ] && rm -rf "${skill_dir}" && echo "Removed: $(basename ${skill_dir})"
done

# Remove rule files
rm -rf "${HOME}/.bob/rules-sdd-workflower"

# Remove the custom mode entry from custom_modes.yaml (manual step — edit the file directly)
```

### Windows (PowerShell)

```powershell
# Remove skill directories (those containing SKILL.md)
Get-ChildItem (Join-Path $HOME ".bob\skills") -Directory | Where-Object {
    Test-Path (Join-Path $_.FullName "SKILL.md")
} | ForEach-Object {
    Remove-Item -Recurse -Force $_.FullName
    Write-Host "Removed: $($_.Name)"
}

# Remove rule files
$rulesDir = Join-Path $HOME ".bob\rules-sdd-workflower"
if (Test-Path $rulesDir) { Remove-Item -Recurse -Force $rulesDir }
```

---

## Troubleshooting

**`git: command not found`**

The installer prefers `git clone` but falls back to a `curl` tarball download. If both are
unavailable, install git first:

- **macOS:** `xcode-select --install` or `brew install git`
- **Linux:** `sudo apt install git` or `sudo yum install git`
- **Windows:** [https://git-scm.com/download/win](https://git-scm.com/download/win)

**Could not determine latest release version**

The installer queries the GitHub API to find the latest tag. Pass `--version` explicitly as a
workaround:

```bash
bash install.sh --version v1.20.0
```

**Permission denied**

If `~/.bob/skills/` requires elevated permissions, use `SKILLS_DIR` to install to a writable
location:

```bash
SKILLS_DIR="${HOME}/my-bob-skills" bash install.sh
```

**Bob does not recognize the installed skills**

- Confirm the skills are in the correct directory: `ls ~/.bob/skills/`
- Ensure each skill directory contains a `SKILL.md` file: `ls ~/.bob/skills/sdd-status/`
- Restart Bob (some hosts require a restart to pick up new skills).

**Windows: execution policy error**

If PowerShell blocks the script, run:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Then retry the install command.

---

## Environment Variable Reference

| Variable          | Platform   | Default                          | Description                                        |
|-------------------|------------|----------------------------------|----------------------------------------------------|
| `GH_TOKEN`        | Both       | _(optional)_                     | Personal access token — required only when using `--version` / `-Version` |
| `SKILLS_DIR`      | bash       | `~/.bob/skills`                  | Skills install directory                            |
| `AGENTS_DIR`      | bash       | `~/.bob/agents`                  | Agents install directory                            |
| `RULES_DIR`       | bash       | `~/.bob/rules-sdd-workflower`    | Rules install directory                             |
| `MODES_DIR`       | bash       | `~/.bob/settings`                | Custom modes directory                              |
| `GH_HOST`         | Both       | `github.ibm.com`                 | GitHub host (use `github.com` for public GitHub)    |
| `REPO`            | Both       | `jfls/sdd-workflower-agent`      | Repository path                                     |
| `NO_COLOR`        | Both       | _(unset)_                        | Set to any value to disable colored output          |
| `$env:SKILLS_DIR` | PowerShell | `$HOME\.bob\skills`              | Skills install directory                            |
| `$env:AGENTS_DIR` | PowerShell | `$HOME\.bob\agents`              | Agents install directory                            |
| `$env:RULES_DIR`  | PowerShell | `$HOME\.bob\rules-sdd-workflower` | Rules install directory                            |
| `$env:MODES_DIR`  | PowerShell | `$HOME\.bob\settings`            | Custom modes directory                              |
