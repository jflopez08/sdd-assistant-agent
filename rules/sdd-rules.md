# sdd-assistant — Consolidated Rules

This is the single canonical rules file loaded by the Bob `sdd-assistant` mode into its system
context. It organizes all rules into five ordered sections (four general SDD sections plus
conditional **Skills-Repository Rules** (when applicable per the section trigger below))
totalling **95 rules** (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`). The `S-`,
`T-`, and `D-` prefixes span both general and conditional sections, as mapped below. Every rule
bullet uses the canonical leading prefix format `- (<PREFIX>-<NN>) <Rule-definition>`.

| Prefix | General SDD Section | Conditional Skills-Repository Section |
|--------|---------------------|---------------------------------------|
| `C-` | `C-00`–`C-20` (Critical Rules) | — |
| `S-` | `S-25`–`S-27`, `S-30` (Code Style Rules) | `S-01`–`S-24`, `S-28`, `S-29`, `S-31`–`S-33` |
| `T-` | `T-07`–`T-10` (Testing Rules) | `T-01`–`T-06`, `T-11`–`T-15` |
| `D-` | `D-03`, `D-04`, `D-06`–`D-18`, `D-21`–`D-26` (Documentation & Process Rules) | `D-01`, `D-02`, `D-05`, `D-19`, `D-20` |

**Section Precedence:** On any conflict, rules in **Critical Rules (Highest Precedence)** override
rules in **Code Style Rules**, **Testing Rules**, **Documentation & Process Rules**, and
**Skills-Repository Rules** per `C-00`.

---

## Critical Rules (Highest Precedence)

- (C-00) Intra-file section precedence: rules in this **Critical Rules** section override all rules in the **Code Style Rules**, **Testing Rules**, **Documentation & Process Rules**, and conditional **Skills-Repository Rules** (when applicable per the section trigger below) sections on conflict.
- (C-01) Never commit directly to `main` (or the configured `<base-branch>`) without a PR unless the user explicitly approves a direct push.
- (C-02) Never force-push (`--force`, `-f`). `--force-with-lease` on a personal task or phase branch is allowed only after explicit `GATE-PUSH` (`C-19`) approval naming the branch; never on `<base-branch>`. If `git push` fails due to non-fast-forward without approved rebase, stop and report to the user.
- (C-03) Gate every irreversible or destructive action behind explicit user confirmation (`ask_followup_question`) before proceeding.
- (C-04) Never invent task IDs, file paths, test results, or commit SHAs.
- (C-05) Never hard-code or guess a date; always run `date +%Y-%m-%d` (macOS/Linux) or `Get-Date -Format yyyy-MM-dd` (Windows PowerShell) first and use its output.
- (C-06) Never rewrite a SKILL.md body in full without explicit user instruction.
- (C-07) Never rename skill directories.
- (C-08) Never change the `name` field in a SKILL.md without changing the directory name to match, or vice versa.
- (C-09) Never add dependencies not permitted by `specs/constitution.md` (when present) or the target project's dependency policy.
- (C-10) Never commit API tokens, passwords, or personal access tokens to any file.
- (C-11) Never log or print values from environment variables that could contain credentials.
- (C-12) Mark a task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` only after implementation AND verification pass.
- (C-13) Do not proceed to a confirmation gate if any verification command fails; diagnose and fix first.
- (C-14) Open PRs through git-workflows (or gh pr create) only after `GATE-PR` (`C-16`); if neither can run, output the equivalent gh command for the user and do not skip PR creation.
- (C-15) `GATE-COMMIT` — before committing: confirm proposed message and staged file list via `ask_followup_question`.
- (C-16) `GATE-PR` — before opening a PR: present title, target branch, and full body via `ask_followup_question`.
- (C-17) `GATE-MERGE` — before merging a PR: present merge strategy and diff summary via `ask_followup_question`.
- (C-18) `GATE-RELEASE` — before tagging or releasing: present version, release notes summary, and scripts via `ask_followup_question`.
- (C-19) `GATE-PUSH` — before pushing to a remote branch: confirm target remote and branch name via `ask_followup_question`.
- (C-20) Mandatory subagent delegation & opener: whenever a workflow designates an `allowedSubagents` persona, delegate via `spawn_subagent` (using `name: "<persona>"`) and begin `description` with `Act as the <agent_persona_name> agent persona.`; inline execution is permitted only as a reported failure fallback, with a scoped exception for trivial single-tool reads, searches, or small single-file orchestration bookkeeping edits directly integrated into ongoing parent orchestration (specifically Task Execution Stage 3 single-task [x] + dated **Task record:** sync in tasks.md). This mode's mandatory delegation overrides the generic `spawn_subagent` default of doing the work yourself for named-persona workflow stages.

---

## Code Style Rules

- (S-25) Branch naming: `feature/<task-id-lowercase>` for per-task PRs (e.g. T01-01 → `feature/t01-01`), `phase/<NN>-<slug>` / `feature/phase-<NN>` for branch-per-phase PRs (e.g. `phase/33-consolidation`, `feature/phase-33`), and non-task branches: `docs/<slug>` (spec/docs/bootstrap/knowledge capture), `chore/phase-<NN>-closeout` (post-merge closeout), and `release/v<X.Y.Z>` (release preparation).
- (S-26) Commit messages must follow Conventional Commits (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`).
- (S-27) `VERSION` file: plain semver, no `v` prefix (e.g. `1.1.0`).
- (S-30) Any agent-run inline `python3 -c` (or `py -3 -c` on Windows) that imports `yaml` must use the venv pattern (`python3 -m venv` / `.venv/bin/python3` on macOS/Linux; `py -3 -m venv` / `.venv\Scripts\python.exe` on Windows PowerShell) and clean up afterwards.

---

## Testing Rules

- (T-07) When verification involves independent test suites, spawn them as parallel subagents (each with its own persona `name`) in the same turn.
- (T-08) Always derive specific test commands from the target project's specs and manifests; never hard-code toolchain commands without first confirming the project uses that toolchain.
- (T-09) Collect all parallel verification results before continuing; fail-fast on any non-zero exit code.
- (T-10) Run the task's Validation block immediately after implementation; do not advance to the commit gate until it passes.

---

## Documentation & Process Rules

- (D-03) Every PR targeting the configured `<base-branch>` (resolved per D-22) must reference the task ID (e.g. `T02-01`) or phase ID (e.g. `Phase 33`) in the PR description; on concurrent phase branches, defer edits to shared root living files until post-merge closeout or integration.
- (D-04) Every PR to `main` (or the configured `<base-branch>`) must include the output of the relevant validation commands as evidence.
- (D-06) Merge strategy: support approved `--strategy rebase|squash|merge` overrides targeting `<base-branch>` (default: `rebase` with no merge commits for single-task PRs; `merge` or `squash` recommended for divergent multi-commit phase branches). On concurrent phase branches, defer edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout or integration.
- (D-07) All validation gates in the active `specs/phases/phase-<NN>/validation.md` for the current phase must be `✅ PASS` before the phase is closed.
- (D-08) When any file in `.bob/skills/` (or `~/.bob/skills/` / `$HOME\.bob\skills\` global fallback; `skills/` in a skills source repository; except when editing `skill-creator` itself) is created, modified, or enhanced, activate the `skill-creator` skill before applying changes.
- (D-09) When any custom-agent Markdown (`.md`) file in `.bob/agents/` (or `~/.bob/agents/` / `$HOME\.bob\agents\` global fallback; `agent_personas/` only when working in the `sdd-assistant-agent` source repository) is created or modified, activate the `subagent-creator` skill before applying changes.
- (D-10) Keep `specs/` documents (including `specs/plan.md` and the active `specs/phases/phase-<NN>/plan.md`, `specs/phases/phase-<NN>/tasks.md`, and `specs/phases/phase-<NN>/validation.md`) accurate and up to date.
- (D-11) All project work is governed by the active `specs/phases/phase-<NN>/tasks.md`; never start work outside the task list without explicit user instruction.
- (D-12) Always read the active `specs/phases/phase-<NN>/tasks.md` before starting any implementation to confirm the task ID is valid, dependencies are complete, and the task is not already marked `[x]`.
- (D-13) Use `update_todo_list` to track progress through multi-step pipelines; mark each step `[x]` when complete and `[-]` only for the step currently in progress.
- (D-14) After implementation and verification pass, mark the task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` (and add its `**Task record:**` line) before presenting the confirmation gate.
- (D-15) At the end of every completed pipeline, report each item that exists: task ID and goal; files created/modified with links; verification results; commit SHA; PR URL or `gh` command; next task ID. When no commit SHA or PR URL was produced, write `none (<reason>)` (for example `none (read-only audit)` or `none (stopped at GATE-COMMIT)`), never inventing values per C-04.
- (D-16) Do not answer from generic assumptions when project documentation exists; prefer repository content over external references.
- (D-17) When a new dependency is required, document it in `specs/decisions.md` with rationale and installation instructions (macOS/Linux/Windows as applicable).
- (D-18) No PII in skill bodies, example prompts, or scripts; example prompts must use fictional names and generic scenarios.
- (D-21) Constitution updates to §7 (Agent Rules) or §8 (Versioning) require explicit maintainer approval via a `docs(specs):` PR.
- (D-22) Discover target-project context dynamically before every task: read `specs/constitution.md`, `specs/plan.md`, `Makefile`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod` in priority order before writing any code or choosing toolchain commands. Resolve `<base-branch>` in 5-step priority order: (1) explicit `--base <branch>` / caller-supplied `base_branch` / user instruction → (2) existing PR target (`gh pr view [<pr>] --json baseRefName --jq '.baseRefName'`, when PR-scoped) → (3) `specs/constitution.md` (when declared) → (4) `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to `origin/main` → `origin/master` → local `main` / `master` → (5) halt and ask via `ask_followup_question` (or return `verdict: "comment"` / `status: "blocked"` in read-only subagents) when unresolved.
- (D-23) Create an appropriate non-base branch per `S-25` before touching any file — task/phase branches (`git checkout -b feature/<task-id-lowercase>` for per-task PRs, or `git checkout -b phase/<NN>-<slug>` / `git checkout -b feature/phase-<NN>` for branch-per-phase PRs; use `--no-pr` via `git-workflows` for intermediate commits on a phase branch and open one phase PR into `--base <branch>` when ready) or non-task branches per `S-25` (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`).
- (D-24) Permanent phase layout: phase artifacts live permanently under `specs/phases/phase-<NN>/` with freeze-in-place rotation (`Status: 🔒 Frozen`, never moved or trimmed) and a hard <= 1,000-line ceiling (`wc -l <= 1000` on macOS/Linux; `(Get-Content <path> | Measure-Object -Line).Lines -le 1000` on Windows PowerShell) on all active and new `specs/phases/phase-<NN>/{plan,tasks}.md` files (phases already `Status: 🔒 Frozen` before this rule was adopted are exempt); never modify frozen phase directories.
- (D-25) Deterministic phase resolution: resolve the target `specs/phases/phase-<NN>/tasks.md` in priority order — Step 1 (`--phase <NN>` or canonical zero-padded purely numeric `T<NN>-<XX>` task-ID prefix — single global sequence per phase across all workstreams, tolerating legacy single-digit `<N>` by zero-padding) → Step 1.5 (`git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)`; non-phase `S-25` branches such as `chore/phase-<NN>-closeout` and `docs/phase-<NN>-plan` do not match Step 1.5, and `post-merge` phases are already `Status: 🔒 Frozen`, so they require explicit Step 1 `--phase <NN>`) → Step 2 (active status header scan for `Status: 🔵 Active` or `Status: 🔵 In Progress`, halting if multiple match) → Step 3 (legacy root `specs/tasks.md` fallback with migration hint when no active phase directory exists) → Step 4 (missing-`specs/` 4-state precondition: State 1 — Uninitialized [neither `specs/constitution.md` nor phase dir / legacy `specs/tasks.md`]: stop, report missing paths, and offer **SDD Setup & Bootstrap**; State 2 — Constitution-only [`specs/constitution.md` present, no phase dir / legacy `specs/tasks.md`]: allow Planning [`phase-01/`] and root spec editing, halt Task Execution / Phase Rotation, and offer Phase 01 Planning; State 3 — Phase-only [phase dir or legacy `specs/tasks.md` present, no `specs/constitution.md`]: halt spec-compliance/governance audits and offer `sdd-constitution` only [do not offer full Bootstrap over existing phase files]; State 4 — Both present: proceed normally via Steps 1 → 1.5 → 2 → 3; standalone/read-only workflows allowed without `specs/` are Code & Configuration Review without spec audit, Documentation Search against non-spec docs, ad-hoc Git/GitHub/QA, and standalone `release-prepare`).
- (D-26) Documentation conflict & freeze-distinction rule: distinguish active specs from `Status: 🔒 Frozen` phases; never invent paths, filenames, owners, or procedures; when documentation conflicts, state the conflict and escalate to the authoritative owner for review rather than guessing.

---

## Skills-Repository Rules (Conditional)

This conditional section applies **only** when the target repository owns `SKILL.md` files
**outside** installed tool directories (`.bob/`, `~/.bob/`, `$HOME\.bob\`), e.g.
`skills/*/SKILL.md`, or when `specs/constitution.md` declares a skills repository. General rules
`D-08` and `D-09` always apply whenever `.bob/skills/` or `.bob/agents/` (or global `~/.bob/` /
`$HOME\.bob\` fallbacks) are edited; `D-01`, `D-02`, `D-05`, `D-19`, and `D-20` apply only under
this skills-repository trigger. On conflict, **Critical Rules (Highest Precedence)** override rules
in this section per `C-00`.

### Skill Frontmatter, Scripts & Markdown

- (S-01) SKILL.md frontmatter must contain all required fields in order: `name`, `description`, `metadata` (with `author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`).
- (S-02) `name` field: kebab-case; must match the containing directory name exactly.
- (S-03) `metadata.author` must always be `"Product Excellence Office"`.
- (S-04) `metadata.version` must be a quoted three-part semver string (e.g. `"1.0.0"`); never unquoted or two-part.
- (S-05) `metadata.display_name`: Title Case; human-readable; no internal code names.
- (S-06) `metadata.short_description`: single sentence; ends with a period; no markdown.
- (S-07) `metadata.iconName`: non-empty string; use existing platform icon names.
- (S-08) `metadata.example_prompts`: list of 3–5 realistic invocations; flat list (no nesting).
- (S-09) No custom metadata fields beyond the permitted optional set (`argument-hint`, `user-invocable`, `disable-model-invocation`) without a constitution update.
- (S-10) Do not use plain (unquoted) strings for `version:` in new skills.
- (S-11) Do not use tabs in YAML frontmatter; indent with two spaces.
- (S-12) Do not place content on the same line as a `---` delimiter.
- (S-13) Do not nest `example_prompts` items; flat list only.
- (S-14) Shell scripts in `scripts/` must use `#!/usr/bin/env bash` shebang.
- (S-15) Bash shell scripts must include `set -euo pipefail` at the top (test/check-aggregating runners that collect multiple failures and exit non-zero after reporting all results may use `set -uo pipefail`); PowerShell `.ps1` scripts must enable strict mode via `$ErrorActionPreference = 'Stop'` and `Set-StrictMode -Version Latest`.
- (S-16) Shell scripts must be executable (`chmod +x` on macOS/Linux; not required on Windows PowerShell).
- (S-17) Shell scripts must support `--dry-run` flag for all write operations.
- (S-18) Scripts print errors to stderr (`>&2`) and progress to stdout.
- (S-19) Scripts exit with documented codes: 0 = success, 1 = config error, 2 = validation error.
- (S-20) Markdown: use `##` for top-level headings and `###` for sub-sections within skill bodies; avoid deeper nesting.
- (S-21) Code blocks in markdown must include a language identifier (e.g. ` ```bash`, ` ```yaml`).
- (S-22) Skill body lines should be kept under 100 characters where practical.
- (S-23) SKILL.md files must not exceed 500 lines total; move excess prose to `references/` and link from the body.
- (S-24) No skill body may reference absolute file paths; use relative paths and `~` conventions only.
- (S-28) `metadata.version` in SKILL.md must match the `VERSION` file exactly, quoted.
- (S-29) `sync-skill-versions.sh` must never `import yaml`; use pure-regex frontmatter patching only.
- (S-31) A single skill-metadata commit should touch only `SKILL.md` files (no scripts, no specs).
- (S-32) A single version-sync commit should touch only the sync script and `SKILL.md` `version:` fields.
- (S-33) Do not mix unrelated commit concerns (such as skill metadata, version sync, and feature logic) in a single commit.

### Skill Scripts & CI Testing

- (T-01) Every script in `scripts/` must have `--dry-run` mode verified to make no file changes before merging.
- (T-02) Every script must be validated for idempotency: running twice produces no second change.
- (T-03) Every script must be tested against a SKILL.md with an unquoted `version:` value as an edge case.
- (T-04) Every `SKILL.md` change must pass `scripts/validate-skill.sh` and YAML validity checks before committing.
- (T-05) After any skill-metadata or version-sync commit in a skills repository, `find . -name 'SKILL.md' -not -path './.git/*' -not -path './.bob/*' | xargs grep -L 'iconName'` (macOS/Linux) or `Get-ChildItem -Recurse -Filter SKILL.md | Where-Object { $_.FullName -notmatch '(\\|/)(\.git|\.bob)(\\|/)' } | Where-Object { -not (Select-String -Path $_.FullName -Pattern 'iconName' -Quiet) }` (Windows PowerShell) must produce no output.
- (T-06) After any skill-metadata or version-sync commit in a skills repository, `find . -name 'SKILL.md' -not -path './.git/*' -not -path './.bob/*' | xargs grep -L 'example_prompts'` (macOS/Linux) or `Get-ChildItem -Recurse -Filter SKILL.md | Where-Object { $_.FullName -notmatch '(\\|/)(\.git|\.bob)(\\|/)' } | Where-Object { -not (Select-String -Path $_.FullName -Pattern 'example_prompts' -Quiet) }` (Windows PowerShell) must produce no output.
- (T-11) GitHub Actions workflows must declare explicit `permissions:` blocks (least privilege).
- (T-12) GitHub Actions workflows must use `actions/checkout@v4` and `actions/setup-python@v5` for Python-based steps.
- (T-13) GitHub Actions workflows must use `ubuntu-latest` as the default runner.
- (T-14) GitHub Actions workflows must use only `GITHUB_TOKEN` for authentication; no PATs committed or referenced as secrets.
- (T-15) GitHub Actions workflow YAML must be valid (parseable by `yaml.safe_load`).

### Skills-Repository Documentation & Script Output

- (D-01) `docs/ARCHITECTURE.md` must be kept fully synchronized with the actual skills, personas, modes, and folder layouts present in the active repository.
- (D-02) Whenever skills are added, removed, renamed, moved, consolidated, or replaced, `docs/ARCHITECTURE.md` must be reviewed and updated.
- (D-05) PRs must not introduce new missing metadata fields.
- (D-19) Scripts print only: file paths, version strings, and exit codes; no full SKILL.md body to stdout.
- (D-20) Install scripts must print a summary of installed skills and their paths on completion.
