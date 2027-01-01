# Installing the SDD Assistant agent for Bob

This guide covers installing the **SDD Assistant agent for Bob** (`sdd-assistant-agent`) — a
coherent bundle of a custom mode, skills, agent personas, and rule files for subagents — into
your global Bob environment or into a specific project workspace. For usage after installation
see the [README](../README.md).

---

## Overview

The `sdd-assistant-agent` repository is the **SDD Assistant agent for Bob**: a bundle of a
custom mode (`sdd-assistant`), 23 skills, 17 agent personas, and 1 consolidated rule file that
deliver a complete spec-driven development (SDD) workflow. The install scripts:

- Copy each `skills/<name>` subdirectory (dynamically discovered) into `~/.bob/skills/` (or `<workspace>/.bob/skills/`)
- Copy agent persona files from `agent_personas/` into `~/.bob/agents/` (or `<workspace>/.bob/agents/`)
- Copy rule files from `rules/` into `~/.bob/rules-sdd-assistant/` (or `<workspace>/.bob/rules-sdd-assistant/`)
- Merge the `sdd-assistant` custom mode into `~/.bob/settings/custom_modes.yaml` (or `<workspace>/.bob/custom_modes.yaml` directly under `.bob/`, with no `settings/` subdirectory)

No compiled binaries are installed — the installer copies `SKILL.md` files and supporting
content that Bob reads directly.

---

## Prerequisites

- **Bob AI** must be installed and configured on your machine.
- **Internet access** to reach `github.com` (or your GitHub Enterprise host when overriding `GH_HOST`).
- **`git`** in your PATH (recommended; the installer falls back to `curl` if git is absent).
- **`GH_TOKEN`** — **optional** for public GitHub (`github.com/jflopez08/sdd-assistant-agent`).
  Set `GH_TOKEN` only when installing from a private repository, a GitHub Enterprise instance,
  or to avoid unauthenticated GitHub API rate limits (for example with `--version` / `-Version`).

| Permission   | Scope               | Why (private repos / GHE / rate-limit bypass)                    |
|--------------|---------------------|------------------------------------------------------------------|
| **Contents** | Read                | Download `install.sh` / `install.ps1` from the repository        |
| **Releases** | Read (via Contents) | Fetch release metadata and download the source archive           |

> **Classic PAT:** Select `public_repo` (public repos) or `repo` (private repositories / GHE).
>
> **Fine-grained PAT:** Grant **Contents → Read** on the target repository (`jflopez08/sdd-assistant-agent`
> or your private fork). No other permissions are needed.

---

## Global Installation (Quick Start)

Global installation makes SDD Assistant available across all projects on your machine (`~/.bob/`
on macOS/Linux or `$HOME\.bob\` on Windows). To install into a single project instead, see
[Workspace-Scoped Installation](#workspace-scoped-installation) below.

### macOS / Linux

**Option A — install from local clone (no token needed for public GitHub):**

```bash
git clone https://github.com/jflopez08/sdd-assistant-agent.git
cd sdd-assistant-agent
bash install.sh
```

**Option B — pipe from raw URL (no token needed for public GitHub):**

```bash
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash
```

**Private fork or GitHub Enterprise (set `GH_TOKEN`, `GH_HOST`, and/or `REPO`):**

```bash
export GH_HOST="github.enterprise.example.com"
export REPO="<org>/sdd-assistant-agent"
export GH_TOKEN="$(op read 'op://Tools/GHE-PAT/credential')"
curl -fsSL -H "Authorization: token $GH_TOKEN" \
  "https://raw.${GH_HOST}/${REPO}/main/install.sh" | bash
```

> **Why `export`?** Using `GH_TOKEN=value curl …` sets the variable only for `curl`'s
> environment, not for the `bash` subshell spawned by `| bash`. The install script calls
> the GitHub API (`/releases/latest`) internally, so the child process needs `GH_TOKEN`
> (and `GH_HOST` / `REPO`) in its environment. `export` ensures they are inherited.

> **Tip:** You can also use `op run` to inject secrets automatically:
> ```bash
> op run --env-file=.env -- bash -c 'curl -fsSL -H "Authorization: token $GH_TOKEN" \
>   "https://raw.${GH_HOST:-github.com}/${REPO:-jflopez08/sdd-assistant-agent}/main/install.sh" | bash'
> ```
> where `.env` contains `GH_TOKEN=op://Tools/GHE-PAT/credential`.

This installs the latest published release into the default global directories:

| Type   | Global default path                 |
|--------|-------------------------------------|
| Skills | `~/.bob/skills/`                    |
| Agents | `~/.bob/agents/`                    |
| Rules  | `~/.bob/rules-sdd-assistant/`       |
| Mode   | `~/.bob/settings/custom_modes.yaml` |

### Windows (PowerShell)

**Option A — install from local clone (no token needed for public GitHub):**

```powershell
git clone https://github.com/jflopez08/sdd-assistant-agent.git
cd sdd-assistant-agent
.\install.ps1
```

**Option B — pipe from raw URL (no token needed for public GitHub):**

```powershell
irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1 | iex
```

**Private fork or GitHub Enterprise (set `$env:GH_TOKEN`, `$env:GH_HOST`, and/or `$env:REPO`):**

```powershell
$env:GH_HOST  = "github.enterprise.example.com"
$env:REPO     = "<org>/sdd-assistant-agent"
$env:GH_TOKEN = op read "op://Tools/GHE-PAT/credential"
$headers = @{ Authorization = "token $env:GH_TOKEN" }
irm -Headers $headers "https://raw.$($env:GH_HOST)/$($env:REPO)/main/install.ps1" | iex
Remove-Item Env:GH_TOKEN
```

This installs into:

| Type   | Global default path                     |
|--------|-----------------------------------------|
| Skills | `$HOME\.bob\skills\`                    |
| Agents | `$HOME\.bob\agents\`                    |
| Rules  | `$HOME\.bob\rules-sdd-assistant\`       |
| Mode   | `$HOME\.bob\settings\custom_modes.yaml` |

---

## Workspace-Scoped Installation

Use `--workspace <path>` (or `-w <path>`) in `install.sh` or `-Workspace <path>` in
`install.ps1` to install SDD Assistant into a single project instead of your global `~/.bob/`
directory.

### macOS / Linux

**Option A — install from local clone:**

```bash
bash install.sh --workspace /path/to/my-project
# or short form:
bash install.sh -w /path/to/my-project
```

**Option B — pipe from raw URL (pass flags via `bash -s --`):**

```bash
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash -s -- --workspace /path/to/my-project
```

### Windows (PowerShell)

**Option A — install from local clone:**

```powershell
.\install.ps1 -Workspace C:\path\to\my-project
```

**Option B — run from raw URL:**

```powershell
. ([scriptblock]::Create((irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1))) -Workspace C:\path\to\my-project
```

### Workspace Directory Layout

The target directory must already exist. Unless overridden by explicit `SKILLS_DIR`,
`AGENTS_DIR`, `RULES_DIR`, or `MODES_DIR` environment variables, assets are installed to:

| Type   | Workspace path                                   | Notes |
|--------|--------------------------------------------------|-------|
| Skills | `<workspace>/.bob/skills/`                       | 23 self-contained skill directories |
| Agents | `<workspace>/.bob/agents/`                       | 17 custom-agent persona `.md` files |
| Rules  | `<workspace>/.bob/rules-sdd-assistant/`          | Mode-scoped rule directory (avoids workspace-wide `.bob/rules/` leakage); also installs `sdd-rules.md` to the global fallback (`~/.bob/rules-sdd-assistant/` / `$HOME\.bob\rules-sdd-assistant\`) unless `RULES_DIR` overrides it |
| Mode   | `<workspace>/.bob/custom_modes.yaml`             | Directly under `.bob/` (no `settings/` subdir) |

### Workspace-First Resolution

The `sdd-assistant` custom mode (`modes/sdd-assistant.yaml`) resolves rules and agent personas
**workspace-first with global fallback**:

- **Rules:** reads `<workspace>/.bob/rules-sdd-assistant/sdd-rules.md` if present; otherwise
  falls back to `~/.bob/rules-sdd-assistant/sdd-rules.md` (or
  `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows). Unless `RULES_DIR` is explicitly
  set, `--workspace` / `-Workspace` also populates the global fallback copy so rule loading
  succeeds even if a workspace copy is absent or overridden.
- **Agents:** resolves personas from `<workspace>/.bob/agents/` if present; otherwise falls
  back to `~/.bob/agents/`.

### Workspace Trust & `.gitignore` / Backup Hygiene

- **Bob workspace trust:** Bob may prompt you to trust a workspace before loading
  `<workspace>/.bob/custom_modes.yaml`, skills, agents, or rules. Confirm trust only for
  repositories you own or have reviewed.
- **Backup files & Git hygiene:** Updating an existing `custom_modes.yaml` creates a
  timestamped backup at `<workspace>/.bob/custom_modes.yaml.bak.<timestamp>`. Add
  `.bob/custom_modes.yaml.bak.*` to your project's `.gitignore` (or remove backups after
  verifying the upgrade) to avoid committing ephemeral backup files.

---

## Installer Flags

Both `install.sh` and `install.ps1` support the following flags:

| Flag (bash) | Flag (PowerShell) | Description |
|---|---|---|
| `--version <tag>` | `-Version <tag>` | Download and install a specific release tag (e.g. `v1.30.0`). Without this flag the installer uses the local working tree. |
| `--workspace <path>`, `-w <path>` | `-Workspace <path>` | Install into a workspace-scoped `<path>/.bob/` layout (`skills/`, `agents/`, `rules-sdd-assistant/`, `custom_modes.yaml`). Explicit `SKILLS_DIR`/`AGENTS_DIR`/`RULES_DIR`/`MODES_DIR` env overrides take precedence. |
| `--dry-run` | `-DryRun` | Print all intended actions without modifying any destination files. Exit 0. |
| `--clean` | `-Clean` | Remove stale unordered rule filenames (`critical.md`, etc.), retired numbered rule files (v1.27.0: `01-critical.md`–`04-documentation.md`), retired skill directories (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate` from v1.26.0; `quick-commit`, `task-commit` from v1.27.0; `github-cli` from v1.30.0), retired agent personas (`quick-commit-agent.md` from v1.27.0; `sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` from v1.28.0), legacy sibling `rules-sdd-workflower/`, and legacy `slug: sdd-workflower` entry in `custom_modes.yaml`; warn about other orphaned skill directories not present in the current release. |
| `--uninstall`, `-u` | `-Uninstall`, `-u` | Surgically and idempotently remove only `sdd-assistant-agent`-owned assets (23 skills, 17 custom personas, `sdd-rules.md` and empty `rules-sdd-assistant/` dir only, and `slug: sdd-assistant` in `custom_modes.yaml` with timestamped backup & YAML round-trip check). Works offline/piped and preserves user-owned skills, agents, rules, and other modes. Pair with `--workspace`/`-w`, `--dry-run`, `--clean`, or env overrides. |
| `--help` | `-Help` | Print usage text and exit 0. |

---

## Install a Specific Version

Use `--version` / `-Version` to download and install a tagged release from GitHub Releases.
The installer validates that the tag exists before downloading; if not found, it exits non-zero
without modifying any destination files.

### macOS / Linux

```bash
# Public GitHub (GH_TOKEN is optional — export it only to avoid rate limits or for private repos/GHE)
bash install.sh --version v1.30.0
```

Or when downloading from raw URL:

```bash
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh -o install.sh
bash install.sh --version v1.30.0
```

### Windows (PowerShell)

```powershell
# Public GitHub ($env:GH_TOKEN is optional — set it only to avoid rate limits or for private repos/GHE)
.\install.ps1 -Version v1.30.0
```

---

## Mode Installation

The installer automatically merges the `sdd-assistant` custom mode into:

- **Global install:** `~/.bob/settings/custom_modes.yaml` (macOS/Linux) or
  `$HOME\.bob\settings\custom_modes.yaml` (Windows).
- **Workspace install (`--workspace` / `-Workspace`):** `<workspace>/.bob/custom_modes.yaml`
  (directly under `.bob/`, with no `settings/` subdirectory).

**Behavior:**

- If a `sdd-assistant` entry already exists in `custom_modes.yaml`, it is replaced.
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

> **Manual merge:** If `python3` is unavailable, copy the `sdd-assistant` entry from
> `modes/sdd-assistant.yaml` and add it to the `customModes` list in
> `~/.bob/settings/custom_modes.yaml` (or `<workspace>/.bob/custom_modes.yaml`).

---

## Override Install Directories

By default the global installer uses `~/.bob/skills/`, `~/.bob/agents/`,
`~/.bob/rules-sdd-assistant/`, and `~/.bob/settings/`. You can override any of them (explicit
env overrides also take precedence over `--workspace` / `-Workspace` derived paths):

### macOS / Linux

```bash
SKILLS_DIR=/custom/path/skills \
AGENTS_DIR=/custom/path/agents \
RULES_DIR=/custom/path/rules-sdd-assistant \
MODES_DIR=/custom/path/settings \
bash install.sh
```

### Windows (PowerShell)

```powershell
$env:SKILLS_DIR = "C:\custom\path\skills"
$env:AGENTS_DIR = "C:\custom\path\agents"
$env:RULES_DIR  = "C:\custom\path\rules-sdd-assistant"
$env:MODES_DIR  = "C:\custom\path\settings"
irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1 | iex
```

---

## Manual Install (without piping to shell)

The recommended approach is to clone the repository and run the script locally:

```bash
git clone --depth 1 https://github.com/jflopez08/sdd-assistant-agent.git
cd sdd-assistant-agent
bash install.sh
```

Or download the script, review it, then run it:

```bash
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh -o install.sh
less install.sh
bash install.sh
```

---

## What Gets Installed

### Skills (`~/.bob/skills/` or `<workspace>/.bob/skills/`)

Each of the **23 skills** corresponds to a subdirectory under `skills/` in the repository
(e.g. `skills/task-implement/SKILL.md`).

| Skill                  | Description                                                              |
|------------------------|--------------------------------------------------------------------------|
| `gh-cli-workflows`     | GitHub CLI (`gh`) workflows for PRs & reviews, single/multi-issue reading, ambiguity triage & `templates/issue-remediation-plan.md`, Actions/CI, and releases/`gh api` automation (with `templates/`, `scripts/`, `evals/`, `eval-viewer/`, and `references/releases.md`) |
| `git-workflows`        | Unified Git operations: all-5 `S-25` Workflow 1 tracked/non-task commits & PRs (`--no-pr`, `--base`), dynamic protected branches, `GATE-COMMIT`/`GATE-PUSH`/`GATE-PR` handoff, `/quick-commit` ad-hoc pushes, branching, base sync, `git worktree`, and conflict resolution |
| `qa-bash`              | Bash/POSIX shell QA: `bash -n`, `shellcheck`, `shfmt`, `bats-core`, strict mode, and portability |
| `qa-go`                | Go code quality: `go test`, `go vet`, `golangci-lint`, and `gofmt`      |
| `qa-powershell`        | PowerShell QA: AST syntax parsing, `PSScriptAnalyzer`, `Pester` v5, strict mode, and `pwsh`/5.1 compatibility |
| `qa-python`            | Python code quality: `pytest`, `ruff`, `mypy`/`pyright`, and fixtures    |
| `qa-rust`              | Rust code quality: `cargo test`, `clippy`, `rustfmt`, and `cargo audit`  |
| `release-prepare`      | Analyze git log, propose version bump, sole `CHANGELOG.md` writer + `release-notes/RELEASE_NOTES.md`, optional `README.md` `Current Version` row when present |
| `release-publish`      | Verify-only OS-aware `VERSION & Clean-Tree Verification` (zero `git commit`/`--amend`), `GATE-RELEASE`/`GATE-PUSH` handoff, tag/build/publish, mode-delegated post-publish QA & OS-aware artifact cleanup |
| `sdd-constitution`     | Create, update, and validate `specs/constitution.md`                     |
| `sdd-governance`       | Create, update, and validate `decisions.md`, `risk-register.md`, and `spec-index.md` |
| `sdd-plan`             | Own living `specs/plan.md` roadmap and permanent `specs/phases/phase-<NN>/plan.md` |
| `sdd-requirements`     | Create, update, and validate `specs/requirements.md`                     |
| `sdd-rotate-phase`     | Freeze completed `specs/phases/phase-<NN>/` in place, write 7-section `notes.md` (zero `CHANGELOG.md` writes); supports `--stage phase-branch\|post-merge\|full` |
| `sdd-status`           | Read-only cross-document integrity audit, progress report, and gated `--sync` (zero `CHANGELOG.md` writes; `GATE-COMMIT`/`GATE-PUSH` handoff) |
| `sdd-tasks`            | Own permanent `specs/phases/phase-<NN>/tasks.md` with topological ordering |
| `sdd-validation`       | Own permanent `specs/phases/phase-<NN>/validation.md` gate tracking        |
| `skill-creator`        | Create, modify, evaluate, and optimize Bob skills                        |
| `subagent-creator`     | Guided workflow for designing and deploying Bob agent personas           |
| `task-implement`       | Implement a task from the active phase `tasks.md` step by step           |
| `task-merge`           | Merge-only integration for an open task or phase PR with non-task `S-25` classification, accepted mapped verdicts, dynamic protected branches, and `GATE-MERGE`/`GATE-PUSH` handoff (`--base`, `--strategy rebase\|squash\|merge`) |
| `task-review`          | Strictly read-only unified 5-dimension PR/diff/files review (`--paths`/`--diff`), lossless 4-row verdict table, dynamic protected branches, and phase-PR gate audit; hands off to `task-merge` |
| `task-verify`          | Verify and test that a completed task is working correctly                |

### Agents (`~/.bob/agents/` or `<workspace>/.bob/agents/`)

All **17** custom-agent persona Markdown (`.md`) files in the repository's `agent_personas/`
directory are copied to `~/.bob/agents/` (or `<workspace>/.bob/agents/`), including
`qa-runner-bash.md` and `qa-runner-powershell.md`. They are registered alongside IBM Bob's
2 built-in agents (`explore` and `general`, for ad-hoc/exploration delegation only) in
`modes/sdd-assistant.yaml` under `allowedSubagents:` (19 entries total) for mandatory
per-workflow delegation (`C-20`), resolved workspace-first with global fallback, and remain
independently invocable via `@agent:<name>`.

### Rules (`~/.bob/rules-sdd-assistant/` or `<workspace>/.bob/rules-sdd-assistant/`)

The single consolidated rule file `rules/sdd-rules.md` (95 unchanged rule IDs in canonical
`- (Letter-##)` prefix format, kept fully portable for consumer repos with zero repo-only
citations) is copied to `~/.bob/rules-sdd-assistant/sdd-rules.md` (or
`<workspace>/.bob/rules-sdd-assistant/sdd-rules.md`, mode-scoped so it does not leak into
unrelated workspace modes). The `sdd-assistant` mode skips redundant `read_file` when
`sdd-rules.md` is already injected as a project rule, otherwise loads workspace-first with
global fallback (stopping with actionable `install.sh` / `install.ps1` instructions pointing to
`https://github.com/jflopez08/sdd-assistant-agent` if absent from both context and disk),
applying its four always-on SDD sections (**50 rules**, including `S-25`–`S-27`/`S-30` and
`D-08`) plus a conditional 5th **`Skills-Repository Rules (Conditional)`** section
(**45 rules**, including `S-20`–`S-24` with advisory `S-22`; single canonical trigger
excluding `.bob/`, `~/.bob/`, and `$HOME\.bob\`). Key cross-repo defaults include
`C-02` (`--force`/`-f` forbidden; `--force-with-lease` on personal task/phase branches only
after explicit `GATE-PUSH` (`C-19`) approval naming the branch, never on `<base-branch>`), `C-14`
(`git-workflows` / `gh pr create` after `GATE-PR` (`C-16`)), `S-26` (all 11 standard Conventional Commits
types), `S-25`/`D-23` non-task branches (`docs/<slug>`, `chore/phase-<NN>-closeout`,
`release/v<X.Y.Z>`), canonical **5-step `D-22` `<base-branch>` resolution ladder**
(referenced by `D-03` `(resolved per D-22)`), `T-10` `Validation block`, `S-15`
(`set -euo pipefail` with `set -uo pipefail` aggregator exception + PowerShell strict mode),
universal active/new-phase `<= 1,000`-line cap (`D-24`, pre-existing `Status: 🔒 Frozen`
phases exempt), and 4-state missing-`specs/` preconditions (`D-25` Step 4: uninitialized,
constitution-only, phase-only, both present, plus 4 standalone/read-only exceptions).
**Critical Rules (Highest Precedence)** overrides all other sections on conflict (`C-00`):

| Precedence | Section in `sdd-rules.md` | Contents |
|------------|---------------------------|----------|
| 1 (highest) | Critical Rules (Highest Precedence) | Mandatory constraints (`C-00`–`C-20`, 21 rules) |
| 2 | Code Style Rules | Coding conventions (`S-25`–`S-27`, `S-30`, 4 rules) |
| 3 | Testing Rules | Testing standards (`T-07`–`T-10`, 4 rules) |
| 4 | Documentation & Process Rules | Documentation and process standards (`D-03`, `D-04`, `D-06`–`D-18`, `D-21`–`D-26`, 21 rules) |
| 5 (conditional — excludes `.bob/`, `~/.bob/`, `$HOME\.bob\`) | Skills-Repository Rules (Conditional) | Skill metadata, script safety, sync, and authoring rules (`S-01`–`S-24`, `S-28`, `S-29`, `S-31`–`S-33`, `T-01`–`T-06`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`, 45 rules) |

---

## Upgrade

Re-run the install command to upgrade to the latest version. The install is idempotent:
existing skill directories are replaced cleanly and the mode entry is updated in place.

```bash
# Upgrade to latest (from local clone)
git pull && bash install.sh

# Upgrade to a specific version (downloads from GitHub Releases)
bash install.sh --version v1.30.0
```

### Upgrading to Named Confirmation Gates (`v1.39.0`)

Starting in **`v1.39.0`**, numbered confirmation gates are replaced by self-describing named
gates across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/`, `skills/`,
and governance docs (`C-15`–`C-19` rule IDs are unchanged):

| Legacy Name | Named Gate (`v1.39.0+`) | Rule ID | Purpose |
|-------------|-------------------------|---------|---------|
| Gate 1 | `GATE-COMMIT` | `C-15` | Stage and commit changes |
| Gate 5 | `GATE-PUSH` | `C-19` | Push branch/tag (incl. `--force-with-lease`) |
| Gate 2 | `GATE-PR` | `C-16` | Open a pull request |
| Gate 3 | `GATE-MERGE` | `C-17` | Merge a pull request |
| Gate 4 | `GATE-RELEASE` | `C-18` | Cut tag and publish release |

Re-install the updated bundle in your active scope to pick up the named gates and literal
YAML block-scalar mode formatting:

```bash
# macOS / Linux (global)
./install.sh

# macOS / Linux (workspace)
./install.sh --workspace <path>
```

```powershell
# Windows PowerShell (global)
.\install.ps1

# Windows PowerShell (workspace)
.\install.ps1 -Workspace <path>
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

### v1.30.0 Migration (`--clean` / `-Clean`)

When upgrading from v1.29.0 or earlier to **v1.30.0+** (`SDD Assistant` rebrand), run `--clean`
(macOS/Linux) or `-Clean` (Windows PowerShell) in the active scope (global or `--workspace` /
`-Workspace`) to remove renamed/legacy artifacts cleanly:

- **Retired skill directory:** `github-cli` → `gh-cli-workflows`
- **Legacy sibling rules directory:** `rules-sdd-workflower/` → `rules-sdd-assistant/`
- **Legacy custom mode entry:** `slug: sdd-workflower` in `custom_modes.yaml` → `slug: sdd-assistant`
  (removed cleanly via PyYAML with a timestamped `.bak.*` backup and round-trip validation)

Run `--clean` (macOS/Linux) or `-Clean` (Windows PowerShell) after upgrading to remove stale rule
files, retired skill directories, retired personas, and legacy v1.30.0 migration artifacts:

```bash
bash install.sh --clean
# or for a workspace install:
bash install.sh --workspace /path/to/my-project --clean
```

```powershell
.\install.ps1 -Clean
# or for a workspace install:
.\install.ps1 -Workspace C:\path\to\my-project -Clean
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

Both `install.sh` (`--uninstall` / `-u`) and `install.ps1` (`-Uninstall` / `-u` alias) provide
**surgical, idempotent removal** across global and workspace-scoped targets. Uninstall works
**offline and when piped**, never downloads a tarball, and removes **only**
`sdd-assistant-agent`-owned assets:

- **23** managed skill directories under `SKILLS_DIR`
- **17** managed custom-agent persona `.md` files under `AGENTS_DIR`
- `sdd-rules.md` under `RULES_DIR` (removing `rules-sdd-assistant/` **only** when empty;
  with `--workspace` / `-Workspace`, only the workspace copy is removed so sibling workspaces
  retain the global fallback)
- The `slug: sdd-assistant` entry in `custom_modes.yaml` (creating a timestamped `.bak.*`
  backup and validating the YAML via round-trip check before finishing)

User-owned skills, agents, custom rules, and other custom modes are preserved intact.

### macOS / Linux

```bash
# Global uninstall (from local clone)
bash install.sh --uninstall
# or short form:
bash install.sh -u

# Workspace-scoped uninstall
bash install.sh --workspace /path/to/my-project --uninstall

# Preview without deleting anything
bash install.sh --dry-run --uninstall

# Also remove retired legacy artifacts (v1.26–v1.30 migrations)
bash install.sh --uninstall --clean

# Piped offline execution (no clone or network tarball fetch)
curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.sh | bash -s -- --uninstall
```

### Windows (PowerShell)

```powershell
# Global uninstall (from local clone)
.\install.ps1 -Uninstall
# or alias:
.\install.ps1 -u

# Workspace-scoped uninstall
.\install.ps1 -Workspace C:\path\to\my-project -Uninstall

# Preview without deleting anything
.\install.ps1 -DryRun -Uninstall

# Also remove retired legacy artifacts (v1.26–v1.30 migrations)
.\install.ps1 -Uninstall -Clean

# Piped offline execution
. ([scriptblock]::Create((irm https://raw.githubusercontent.com/jflopez08/sdd-assistant-agent/main/install.ps1))) -Uninstall
```

Explicit `SKILLS_DIR`, `AGENTS_DIR`, `RULES_DIR`, and `MODES_DIR` environment overrides work
identically for uninstall. Re-running uninstall on an already-clean target exits `0` safely.
Automated offline coverage lives in `scripts/tests/test_install_uninstall.sh` (6 scenarios,
74 assertions, including workspace+global fallback installation and `RULES_DIR` override tests;
executed via `bash scripts/ci-test.sh validate`).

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
bash install.sh --version v1.30.0
```

**Permission denied**

If `~/.bob/skills/` requires elevated permissions, use `SKILLS_DIR` to install to a writable
location (or install into a writable project directory with `--workspace <path>`):

```bash
SKILLS_DIR="${HOME}/my-bob-skills" bash install.sh
```

**Bob does not recognize the installed skills**

- Confirm the skills are in the correct directory: `ls ~/.bob/skills/` (or `ls <workspace>/.bob/skills/`)
- Ensure each skill directory contains a `SKILL.md` file: `ls ~/.bob/skills/sdd-status/`
- For workspace installs, confirm you accepted the Bob workspace trust prompt.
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
| `GH_TOKEN`        | Both       | _(optional)_                     | Personal access token — optional for public GitHub; required only for private repositories, GitHub Enterprise (GHE), or avoiding API rate limits |
| `SKILLS_DIR`      | bash       | `~/.bob/skills`                  | Skills install directory (workspace default: `<workspace>/.bob/skills`) |
| `AGENTS_DIR`      | bash       | `~/.bob/agents`                  | Agents install directory (workspace default: `<workspace>/.bob/agents`) |
| `RULES_DIR`       | bash       | `~/.bob/rules-sdd-assistant`     | Rules install directory (workspace default: `<workspace>/.bob/rules-sdd-assistant`) |
| `MODES_DIR`       | bash       | `~/.bob/settings`                | Custom modes directory (workspace default: `<workspace>/.bob`) |
| `GH_HOST`         | Both       | `github.com`                     | GitHub host (override with your GHE hostname for enterprise installs) |
| `REPO`            | Both       | `jflopez08/sdd-assistant-agent`  | Repository path (`<owner>/<repo>`; override for private forks or GHE) |
| `NO_COLOR`        | Both       | _(unset)_                        | Set to any value to disable colored output          |
| `$env:SKILLS_DIR` | PowerShell | `$HOME\.bob\skills`              | Skills install directory (workspace default: `<workspace>\.bob\skills`) |
| `$env:AGENTS_DIR` | PowerShell | `$HOME\.bob\agents`              | Agents install directory (workspace default: `<workspace>\.bob\agents`) |
| `$env:RULES_DIR`  | PowerShell | `$HOME\.bob\rules-sdd-assistant` | Rules install directory (workspace default: `<workspace>\.bob\rules-sdd-assistant`) |
| `$env:MODES_DIR`  | PowerShell | `$HOME\.bob\settings`            | Custom modes directory (workspace default: `<workspace>\.bob`) |
