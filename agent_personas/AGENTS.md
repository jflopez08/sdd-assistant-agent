# sdd-assistant — Agent Personas Directory

This file describes the `agent_personas/` directory to agents working on persona development
or maintenance. Read this before creating or modifying any persona file here.

## Directory Purpose

`agent_personas/` is the canonical location for **declarative custom-agent persona Markdown
files** (`.md` with YAML frontmatter) declared in `modes/sdd-assistant.yaml`
(`allowedSubagents:` — 19 entries total: these 17 custom personas plus IBM Bob's 2 built-in
agents `explore` and `general` for ad-hoc/exploration delegation only), resolved
workspace-first from `.bob/agents/` with global fallback `~/.bob/agents/`, and invoked via
`@agent:<name>` or `spawn_subagent` (passing `name: "<persona>"`) from custom modes.
Each file describes one subagent's identity, tool groups, behaviour constraints, and output
constraints using the official IBM Bob custom-agent schema.

## File Format

Each persona file uses the `.md` extension and must have a YAML frontmatter block followed
by a freeform Markdown body:

```yaml
---
name: <kebab-case-identifier>
description: <single-line description of what this persona does and when it is invoked>
groups:
  - read          # Bob tool group: read_file, glob, grep, etc.
  - edit          # Bob tool group: write_file, apply_diff, etc.
  - execute       # Bob tool group: execute_command
  - skill         # Required when the body instructs calling use_skill("<skill-name>")
# modelTier: fast         # optional: fast | premium | ultra (Bob rejects `model:`)
# maxTurns: 25            # optional: positive integer (> 0)
# allowTools:             # optional: allow-list within declared groups (block list)
#   - read_file
# denyTools:              # optional: deny-list of individual tools (block list)
#   - use_skill
---
```

**Official frontmatter fields (all 7 optional):** `name`, `description`, `groups`,
`modelTier`, `maxTurns`, `allowTools`, `denyTools`.

**Valid `groups` values (10 total):** `read`, `edit`, `execute`, `mcp`, `skill`, `workflow`,
`todo`, `subtask`, `subagent`, `mode`.

**Rejected by Bob / validator:**
- Inline YAML lists (e.g. `groups: [read]`) — ignored by Bob at runtime; always use
  multi-line block lists (`- item`).
- Legacy `tools:` key — migrate to multi-line `groups:`.
- `model:` key — use `modelTier` (`fast` | `premium` | `ultra`).
- `browser` group value — not a valid Bob tool group.
- Reserved built-in names: `explore`, `general`.

The Markdown body must include:
- A short identity statement (`You are the [Name] — [description].`).
- A **Your task** section (including invocation mode and explicit
  `use_skill("<skill-name>")` instructions when the persona leverages a skill).
- A **Behaviour rules** section listing hard constraints.
- **`## Output Constraints`** as the **final section heading** of the prompt (`DEC-P30-01`),
  defining the exact output structure/JSON schema the persona must return.

## Current Persona Inventory (17 files)

| File | Purpose |
|------|---------|
| `gh-workflows-runner.md` | GitHub CLI operations subagent (open PRs, failing workflows, issue backlog, optional `issue_numbers`/`milestone` with `issue_numbers` precedence, `updatedAt` staleness, `status:*`/`type:*` + legacy labels, full issue JSON body/comments, release readiness) |
| `git-workflows-runner.md` | Local Git operations subagent aligned with unified `git-workflows` (commit lint with optional `commit_message` input falling back to `git log -1` before `GATE-COMMIT` (`C-15`), `C-02` `--force-with-lease` behind `GATE-PUSH` (`C-19`), dynamic `D-22` protected-branch check, `clean_branches.sh` script-level `D-22` fallback `origin/HEAD` → `origin/main` → `origin/master` → `main` → `master` exiting `1` if unresolved, branch/phase/worktree audit, hooks, pre-merge checks) |
| `qa-runner-bash.md` | Bash/POSIX shell `bash -n`, `shellcheck`, `shfmt`, and `bats` QA subagent aligned with `qa-bash` (unified `run_checks.sh` discovery + cross-platform parity) |
| `qa-runner-go.md` | Go `go test`, `go vet`, and lint subagent (unified `run_checks.sh` discovery + Windows/PowerShell equivalents) |
| `qa-runner-powershell.md` | PowerShell AST syntax, `PSScriptAnalyzer`, and `Pester` v5 QA subagent aligned with `qa-powershell` (unified `run_checks.ps1`/`run_checks.sh` discovery + cross-platform parity) |
| `qa-runner-python.md` | Python `pytest`, `ruff`, and type-check subagent (unified `run_checks.sh` discovery + Windows/PowerShell equivalents) |
| `qa-runner-rust.md` | Rust `cargo test`, `clippy`, and `rustfmt` subagent (unified `run_checks.sh` discovery + Windows/PowerShell equivalents) |
| `release-changelog-validator.md` | Dual-file `RELEASE_NOTES.md` and `CHANGELOG.md` format validation subagent with dual-OS path lookup falling back strictly to explicit inline rules (no `"training knowledge"` fallback) |
| `release-preflight-checker.md` | Consolidated, language-agnostic pre-release preflight checker (`clean-tree` tolerating untracked `release-notes/RELEASE_NOTES.md`, `tag-check`, dynamically discovered `test-suite` per `D-22`, DRY pointer to canonical 5-step `D-22` `<base-branch>` ladder) |
| `release-qa-reviewer.md` | Post-publish release QA review subagent (optional/self-discovered `project context`: `PROJECT_TYPE`, script presence, install script presence) |
| `sdd-phase-planner.md` | Permanent `specs/phases/phase-NN/` artifact author strictly scoped to `create \| update` for `plan.md`, `tasks.md`, and `validation.md` (incremental `Insert-Task`, enforces universal ≤ 1,000-line ceiling per `D-24` & `D-06` using bundled skill templates; phase freeze/closeout belongs exclusively to `sdd-snapshot-agent.md`) |
| `sdd-snapshot-agent.md` | Sole owner of freeze-in-place phase rotation (`full` / `phase-branch` / `post-merge` via `chore/phase-<NN>-closeout` per `S-25`/`C-01`, `D-25` Step 1.5 Option A caller-supplied `phase` or `branch` for `phase-branch` / `phase/*` inference; explicit `phase` required for `post-merge` / non-phase branches) and 7-section `notes.md` authoring (`groups: [read, edit, skill]`, no `execute`; pre-write caller-supplied `date` & Mode A JSON halt; optional `scaffold_next` in `full`/`post-merge` only with no-overwrite guard, `files_written` reuse & no invented date; zero `CHANGELOG.md` refs) |
| `sdd-spec-author.md` | Repo-wide living SDD specification author (`specs/*.md`; no `execute`; caller-supplied `date` halt & `defer_root_edits` guard) |
| `sdd-spec-validator.md` | Read-only (`groups: [read, execute, skill]`) SDD schema, cross-doc, and universal ≤ 1,000-line validator (`D-24`/`D-25`) with explicit OS-aware read-only allow-list (Unix: `wc -l`, `grep`, `find`, `date +%Y-%m-%d`, `git branch --show-current`, `git status --short`; PowerShell: `(Get-Content <file> \| Measure-Object -Line).Lines`, `Select-String`, `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, `git branch --show-current`, `git status --short`; optional `line_counts` cross-check), plus fast `scope: "status-only"` `tasks.md` progress analyst with Step 1.5 branch-name inference (explicit `--phase <NN>` note for `docs/phase-<NN>-plan` / `chore/phase-<NN>-closeout`) |
| `task-implementer.md` | Full single-task implementation subagent aligned with `task-implement` (`groups:` `read`, `edit`, `execute`, `mcp`, `skill`, `todo`; excludes `mode`, `subagent`, `subtask`, `workflow`; leaves `update_task_checkbox` unset in Stage 1 — `true` standalone Mode B only; uses `.bob/rules-sdd-assistant/sdd-rules.md`, `.bob/agents/` / `agent_personas/` per `D-09`, and `qa-*` skills; confirmation-gate safe — never commits, pushes, tags, or merges) |
| `task-reviewer.md` | Independent, strictly read-only 5-input (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`, `review_type: "task \| phase \| pr \| diff \| files"`, `,body` PR fetch + Dimension 1 closing-keyword audit, full-file & no-`specs/` fallback) 5-dimension reviewer aligned with `task-review`, lossless verdict mapping citing `review-checklist.md`, `specs/constitution.md`, `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`), active `tasks.md`, and DRY pointer to canonical 5-step `D-22` |
| `task-verifier.md` | Headless, language-agnostic task verification runner aligned with `task-verify`, numeric zero-padded `T<NN>-<XX>` (`T03-01`), and `D-22` (runs `Validation block` + optional test suite, returning dated JSON evidence with `sdd-tasks`-aligned `suggested_task_record`, no `"Verified "` prefix) |

> **Retired in Phase 34 (`DEC-P34-02`, `DEC-P34-03`):** Four overlapping/fragmented personas were retired and consolidated:
> - `sdd-status-analyzer.md` → merged into `sdd-spec-validator.md` (`scope: "status-only"` + Step 1.5 branch-name inference).
> - `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md` → consolidated into language-agnostic `release-preflight-checker.md`.
>
> **Retired in Phase 33 (`DEC-P33-05`):** `quick-commit-agent.md` was retired when `quick-commit`, `task-commit`, and `git-workflows` were consolidated into the unified `skills/git-workflows/` skill (subagent-free per `DEC-P31-01`). Local Git checks run through `git-workflows-runner.md`.

## Subagent-Creator Consultation (Mandatory)

**Any creation or modification** of a file in this directory requires activating the
`subagent-creator` skill before applying changes. See `specs/constitution.md §7.6`.

Procedure:
1. `use_skill("subagent-creator")` — load subagent-creator into context.
2. Follow its guided workflow: identity → system prompt → tool-group selection →
   output constraints → behaviour constraints.
3. Validate with `scripts/validate_agent.py` (or `scripts/ci-validate-personas.sh`) and
   confirm the persona is coherent.

## Key Constraints

- File extension: always `.md` (never `.yaml` or `.yml`).
- `name` in frontmatter must match the filename (without extension), kebab-case, and must not
  be a reserved Bob name (`explore` or `general`).
- Skill-leveraging personas whose body contains `use_skill("<skill-name>")` must include
  `skill` in their frontmatter `groups:` block list.
- Each persona must end with **`## Output Constraints`** as its final section heading
  (`DEC-P30-01`) specifying the exact output contract / JSON schema the parent caller parses.
- **`modes/sdd-assistant.yaml` `allowedSubagents:` parity (`DEC-P34-05`, `DEC-P37-01`):**
  `modes/sdd-assistant.yaml` declares **19 entries** in its flat multi-line
  `allowedSubagents:` YAML block-list — all **17** active custom persona files in
  `agent_personas/` (minus `AGENTS.md`) plus IBM Bob's **2** allow-listed built-in agents
  `explore` and `general` (for ad-hoc/exploration delegation only). Enforced by
  `scripts/ci-validate-personas.sh` Check 4, which also verifies every custom persona stem is
  wired into `customInstructions`.
- Never reference skills or personas by absolute path; named workflow delegations pass
  `name: "<persona>"` with the required opener (`Act as the <agent_persona_name> agent persona.`)
  and mandatory precedence over generic inline defaults (`C-20`).
- **Unified QA runner script discovery:** All 5 `qa-runner-{bash,go,python,rust,powershell}.md`
  personas search for `run_checks.sh` (and `.ps1` where applicable) in one order: `use_skill`
  path → `.bob/skills/...` → `~/.bob/skills/...` / `$HOME\.bob\skills\...` → `skills/...` →
  `scripts/...`, with Windows/PowerShell execution equivalents.
- **Post-install portability (`ci-lint.sh` Pass 5):** Persona files must not cite repo-only
  files or IDs (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P*`, `DEC-0*`,
  `specs/constitution.md §*`, bare `§2.6`/`§7.5`/`§7.6`, `"Phase 32+"`, unguarded
  `agent_personas/`, unguarded `rules/sdd-rules.md`, unguarded `"this repository('s)? root"`,
  `docs/INSTALL.md`, `scripts/release.sh`); cite generic rule IDs (`C-02`, `D-08`, `D-09`,
  `D-24`, `D-25`) and bundled skill templates instead.
- Adding or modifying a persona is a `MINOR` version bump (see `specs/constitution.md §8.1`).

## AGENTS.md Update Policy

When a persona file is added, removed, or renamed, update this file and `modes/sdd-assistant.yaml`
(`allowedSubagents:` and workflow assignments) in the **same PR** as the structural change.
