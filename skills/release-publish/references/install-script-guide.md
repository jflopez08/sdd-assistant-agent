# Install Script Guide

Reference for writing and adapting `install.sh` and `install.ps1` installer scripts.
Covers the two canonical installer patterns, configurable variables, placement rules,
and per-project-type adaptation guidance.

---

## Contents

- [Placement Rule](#placement-rule)
- [Two Canonical Installer Patterns](#two-canonical-installer-patterns)
- [Per-Project-Type Adaptation Table](#per-project-type-adaptation-table)
- [When No Install Scripts Exist](#when-no-install-scripts-exist)
- [Authentication Notes](#authentication-notes)

---

## Placement Rule

**Both `install.sh` and `install.ps1` must always be placed at the repository root.**

They are the entry point that users curl/pipe directly:

```bash
# Bash (macOS / Linux)
curl -fsSL https://raw.<host>/<org>/<repo>/main/install.sh | bash

# PowerShell (Windows)
irm https://raw.<host>/<org>/<repo>/main/install.ps1 | iex
```

Because users fetch the script from a raw URL and pipe it straight to the shell, the file
**must** be at the root — subdirectories break the one-liner pattern. Do not nest installers
under `scripts/`, `tools/`, or any other directory.

---

## Two Canonical Installer Patterns

The `sdd-assistant-agent` source repository (not present in installed workspaces) documents two distinct installer patterns. Choose the one that matches your
project type; adapt variables as described in the [adaptation table](#per-project-type-adaptation-table).

---

### Pattern 1 — Binary Installer

**Reference implementation:** `install.sh` and `install.ps1` at the `sdd-assistant-agent` source repository root (not present in installed workspaces) — adapt the binary distribution configuration block.

**Use for:** projects that compile and release platform-specific binaries (Go, Rust, C, etc.).

#### How it works

1. **Detect platform** — Identifies OS and CPU architecture (e.g., `darwin-arm64`, `linux-amd64`, `windows-amd64`).
2. **Resolve version** — Reads `$VERSION` if set; otherwise queries the GitHub Releases API for the latest tag.
3. **Download release archive** — Fetches `<binary>-<version>-<platform>.tar.gz` (Linux/macOS) or `<binary>-<version>-windows-<arch>.zip` (Windows) from the release's asset list via the API asset endpoint. Using the API endpoint (rather than `browser_download_url`) avoids SAML redirect failures on GitHub Enterprise.
4. **Verify SHA256** — Downloads `SHA256SUMS.txt` from the same release. Verifies the archive hash using `shasum` or `sha256sum` (bash) / `Get-FileHash` (PowerShell). Aborts on mismatch.
5. **Extract binary** — Unpacks the archive to a temp directory. Binary is expected at `<binary-name>/<binary-name>[-version-platform]` inside the archive.
6. **Install to `INSTALL_DIR`** — Copies the binary, sets executable permissions. On macOS, clears quarantine xattrs and applies an ad-hoc codesign.
7. **Ensure PATH** — If `INSTALL_DIR` is not already on `$PATH`, appends an export line to the user's shell rc file and prints a reminder to reload.

#### Configurable variables

| Variable | Default (bash) | Default (PowerShell) | Description |
|----------|----------------|----------------------|-------------|
| `REPO` | `jfls/jira-mcp` | `jfls/jira-mcp` | `org/repo` path on the GitHub host |
| `GHE_HOST` / `GH_HOST` | `github.ibm.com` | `github.ibm.com` | GitHub host (use `github.com` for public GitHub) |
| `VERSION` | _(latest)_ | _(latest)_ | Pin to a specific release tag, e.g. `v1.17.0` |
| `GHE_TOKEN` / `GH_TOKEN` | _(unset)_ | _(unset)_ | Personal access token — required for SAML-protected GHE hosts |
| `INSTALL_DIR` | `~/go/bin` | `%LOCALAPPDATA%\Programs\<binary>` | Directory where the binary is installed |
| `BINARY_NAME` | `jira-mcp` | `jira-mcp.exe` | Filename of the installed binary |

#### Archive naming convention

The installer derives the archive name from the above variables:

```
<BINARY_NAME>-<VERSION>-<PLATFORM>.tar.gz   # Linux / macOS
<BINARY_NAME>-<VERSION>-windows-<ARCH>.zip  # Windows
```

Your release workflow must produce archives with exactly this naming scheme and include a
`SHA256SUMS.txt` asset in the same release.

---

### Pattern 2 — File / Skill Installer

**Reference implementation:** `install.sh` and `install.ps1` at the `sdd-assistant-agent` source repository root (not present in installed workspaces).

**Use for:** projects that distribute files, directories, or skill packages — no platform-specific
binary is involved.

#### How it works

1. **Resolve version** — Reads `$VERSION` if set; otherwise queries the GitHub Releases API.
2. **Acquire source** — Clones the repository at the release tag using `git clone --depth 1`.
   Falls back to downloading and extracting a source tarball if `git` is unavailable.
3. **Check destination** — Warns if the target directory (`~/.bob/`) does not exist.
4. **Install skill directories** — Iterates a hardcoded list of directory names (`SKILL_DIRS`).
   For each entry found in the cloned source, removes the existing destination and copies fresh
   (idempotent overwrite).
5. **Install agent files** — Copies any files found in the source repository's `agent_personas/` directory (not present in installed workspaces) to
   `AGENTS_DIR`. Skips gracefully if the directory is absent or empty.
6. **Print summary** — Lists installed skills and confirms the target paths.

This pattern does **not** verify SHA256 checksums of individual files. The integrity guarantee
comes from the signed git tag or the tag-scoped tarball URL on GitHub.

#### Configurable variables

| Variable | Default (bash) | Default (PowerShell) | Description |
|----------|----------------|----------------------|-------------|
| `REPO` | `jflopez08/sdd-assistant-agent` | `jflopez08/sdd-assistant-agent` | `org/repo` path on the GitHub host |
| `GH_HOST` | `github.ibm.com` | `github.ibm.com` | GitHub host |
| `VERSION` | _(latest)_ | _(latest)_ | Pin to a specific release tag |
| `GH_TOKEN` | _(unset)_ | _(unset)_ | Personal access token |
| `SKILLS_DIR` | `~/.bob/skills` | `$HOME\.bob\skills` | Directory where skill subdirectories are installed |
| `AGENTS_DIR` | `~/.bob/agents` | `$HOME\.bob\agents` | Directory where agent YAML files are installed |

#### Skill list

The list of skill directories to install is hardcoded in `SKILL_DIRS` (bash) / `$SkillDirs`
(PowerShell). Update this list whenever a skill is added to or removed from the repository.
The list must mirror `specs/constitution.md §7.5` (or equivalent manifest section) to stay
authoritative.

---

## Per-Project-Type Adaptation Table

| Project type | Pattern to use | Key variables to customize | Notes |
|---|---|---|---|
| **Binary project** (Go, Rust, C) | Binary installer (Pattern 1) | `BINARY_NAME`, `INSTALL_DIR`, `REPO`, `GHE_HOST` | Release workflow must produce platform archives and `SHA256SUMS.txt`. |
| **Skill repo** (Bob skills) | File/skill installer (Pattern 2) | `REPO`, `GH_HOST`, `SKILLS_DIR`, `AGENTS_DIR`, `SKILL_DIRS` list | Update `SKILL_DIRS` to match the authoritative skill manifest in the constitution. |
| **Docs-only repo** (markdown, PDFs) | File/skill installer (Pattern 2) | `REPO`, `GH_HOST`; replace `SKILLS_DIR`/`AGENTS_DIR` with target doc paths | Remove the skills/agents logic; replace with a simple directory copy to the target path. |
| **Mixed (skills + agent YAML)** | File/skill installer (Pattern 2) | Both `SKILLS_DIR` and `AGENTS_DIR` | Already the default in this repo — `install_agents()` is a separate function that runs after `install_skills()`. |

---

## When No Install Scripts Exist

If neither `install.sh` nor `install.ps1` is present at the repository root, the
`release-publish` skill will note the absence and suggest one of the following actions:

### Option A — Create from template

Copy the appropriate reference installer and adapt the configuration block:

**Binary project:** use `install.sh` / `install.ps1` from the `sdd-assistant-agent` source repository root (not present in installed workspaces) as a starting point and adapt
`REPO`, `GHE_HOST`, `BINARY_NAME`, and `INSTALL_DIR` for a binary distribution layout.

**Skill / docs repo:** copy `install.sh` / `install.ps1` from the `sdd-assistant-agent` source repository root (not present in installed workspaces)
and update `REPO`, `GH_HOST`, `SKILLS_DIR`, `AGENTS_DIR`, and `SKILL_DIRS`.

Place both files at the **repository root** before creating the GitHub release so that
users can install with the standard one-liner.

### Option B — Document manual install steps in README.md

If an automated installer is not appropriate for the project (e.g., the files are meant to be
checked into another repository manually, or the project is an internal library with no
end-user install flow), document the installation steps explicitly in `README.md` under
an `## Installation` heading. Include:

- The release download URL or `gh release download` command.
- The exact files or directories to copy and their target paths.
- Any post-install steps (e.g., shell rc modifications, environment variable exports).

This ensures users and the release-publish skill can identify the correct install procedure
even when no automated script is present.

---

## Authentication Notes

Both patterns support authentication via a personal access token for SAML-protected GitHub
Enterprise hosts.

| Scenario | Bash variable | PowerShell variable |
|----------|--------------|---------------------|
| Public GitHub (`github.com`) | Not required | Not required |
| GitHub Enterprise (SAML) | `GH_TOKEN` or `GHE_TOKEN` | `$env:GH_TOKEN` or `$env:GHE_TOKEN` |

The API asset endpoint (`/api/v3/repos/<repo>/releases/tags/<version>/assets/<id>`) is used for
binary downloads to avoid SAML redirect failures that occur with direct `browser_download_url`
links. The file/skill installer avoids this issue by cloning via HTTPS with the token embedded
in the URL, or by downloading the tag-scoped source tarball.

---

*Part of the `release-publish` skill — see [`SKILL.md`](../SKILL.md) for the full publish workflow.*
