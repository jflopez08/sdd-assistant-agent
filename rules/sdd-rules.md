# sdd-assistant — Consolidated Rules

This is the single canonical rules file loaded by the Bob `sdd-assistant` mode into its system
context. It consolidates the former `01-critical.md`–`04-documentation.md` files (Phase 33,
`DEC-P33-04`, `v1.27.0`) and the non-critical orchestrator rules previously embedded in
`modes/sdd-assistant.yaml` (Phase 34, `DEC-P34-06`, `v1.28.0`) into four ordered sections
totalling **95 rules** (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) without
renumbering any existing rule ID. Every rule bullet uses the canonical leading prefix format
`- (<PREFIX>-<NN>) <Rule-definition>`.

**Section Precedence:** On any conflict, rules in **Critical Rules (Highest Precedence)** override
rules in **Code Style Rules**, **Testing Rules**, and **Documentation & Process Rules** (`C-00`).

---

## Critical Rules (Highest Precedence)

- (C-00) Intra-file section precedence: rules in this **Critical Rules** section override all rules in the **Code Style Rules**, **Testing Rules**, and **Documentation & Process Rules** sections on conflict.
- (C-01) Never commit directly to `main` (or the configured `<base-branch>`) without a PR unless the user explicitly approves a direct push.
- (C-02) Never force-push. If `git push` fails due to non-fast-forward, stop and report to the user.
- (C-03) Gate every irreversible or destructive action behind explicit user confirmation (`ask_followup_question`) before proceeding.
- (C-04) Never invent task IDs, file paths, test results, or commit SHAs.
- (C-05) Never hard-code or guess a date; always run `date +%Y-%m-%d` first and use its output.
- (C-06) Never rewrite a SKILL.md body in full without explicit user instruction.
- (C-07) Never rename skill directories.
- (C-08) Never change the `name` field in a SKILL.md without changing the directory name to match, or vice versa.
- (C-09) Never add dependencies not listed in §3.1 of `constitution.md`.
- (C-10) Never commit API tokens, passwords, or personal access tokens to any file.
- (C-11) Never log or print values from environment variables that could contain credentials.
- (C-12) Mark a task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` only after implementation AND verification pass.
- (C-13) Do not proceed to a confirmation gate if any verification command fails; diagnose and fix first.
- (C-14) If `create_pull_request` is unavailable, output the equivalent `gh` CLI command instead; do not skip PR creation.
- (C-15) Before committing: confirm proposed message and staged file list via `ask_followup_question`.
- (C-16) Before opening a PR: present title, target branch, and full body via `ask_followup_question`.
- (C-17) Before merging a PR: present merge strategy and diff summary via `ask_followup_question`.
- (C-18) Before tagging or releasing: present version, release notes summary, and scripts via `ask_followup_question`.
- (C-19) Before pushing to a remote branch: confirm target remote and branch name via `ask_followup_question`.
- (C-20) Mandatory subagent delegation & opener: whenever a workflow designates an `allowedSubagents` persona, delegate via `spawn_subagent` (using `name: "<persona>"`) and begin `description` with `Act as the <agent_persona_name> agent persona.`; inline execution is permitted only as a reported failure fallback, with a scoped exception for trivial single-tool reads or searches. This mode's mandatory delegation overrides the generic `spawn_subagent` default of doing the work yourself for named-persona workflow stages.

---

## Code Style Rules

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
- (S-15) Shell scripts must include `set -euo pipefail` at the top.
- (S-16) Shell scripts must be executable (`chmod +x`).
- (S-17) Shell scripts must support `--dry-run` flag for all write operations.
- (S-18) Scripts print errors to stderr (`>&2`) and progress to stdout.
- (S-19) Scripts exit with documented codes: 0 = success, 1 = config error, 2 = validation error.
- (S-20) Markdown: use `##` for top-level headings and `###` for sub-sections within skill bodies; avoid deeper nesting.
- (S-21) Code blocks in markdown must include a language identifier (e.g. ` ```bash`, ` ```yaml`).
- (S-22) Skill body lines should be kept under 100 characters where practical.
- (S-23) SKILL.md files must not exceed 500 lines total; move excess prose to `references/` and link from the body.
- (S-24) No skill body may reference absolute file paths; use relative paths and `~` conventions only.
- (S-25) Branch naming: `feature/<task-id-lowercase>` for per-task PRs (e.g. T01-01 → `feature/t01-01`), or `phase/<NN>-<slug>` / `feature/phase-<NN>` for branch-per-phase PRs (e.g. `phase/33-consolidation`, `feature/phase-33`).
- (S-26) Commit messages must follow Conventional Commits (`feat`, `fix`, `chore`, `docs`, `refactor`).
- (S-27) `VERSION` file: plain semver, no `v` prefix (e.g. `1.1.0`).
- (S-28) `metadata.version` in SKILL.md must match the `VERSION` file exactly, quoted.
- (S-29) `sync-skill-versions.sh` must never `import yaml`; use pure-regex frontmatter patching only.
- (S-30) Any agent-run inline `python3 -c` that imports `yaml` must use the venv pattern and clean up afterwards.
- (S-31) A single Workstream A commit should touch only SKILL.md files (no scripts, no specs).
- (S-32) A single Workstream B commit should touch only the sync script and SKILL.md `version:` fields.
- (S-33) Do not mix workstream concerns in a single commit.

---

## Testing Rules

- (T-01) Every script in `scripts/` must have `--dry-run` mode verified to make no file changes before merging.
- (T-02) Every script must be validated for idempotency: running twice produces no second change.
- (T-03) Every script must be tested against a SKILL.md with an unquoted `version:` value as an edge case.
- (T-04) Every SKILL.md change must pass the YAML validity check in Gate V-03 before committing.
- (T-05) After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'iconName'` must produce no output.
- (T-06) After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'example_prompts'` must produce no output.
- (T-07) When verification involves independent test suites, spawn them as parallel subagents (each with its own persona `name`) in the same turn.
- (T-08) Always derive specific test commands from the target project's specs and manifests; never hard-code toolchain commands without first confirming the project uses that toolchain.
- (T-09) Collect all parallel verification results before continuing; fail-fast on any non-zero exit code.
- (T-10) Run the task's Verification block immediately after implementation; do not advance to the commit gate until it passes.
- (T-11) GitHub Actions workflows must declare explicit `permissions:` blocks (least privilege).
- (T-12) GitHub Actions workflows must use `actions/checkout@v4` and `actions/setup-python@v5` for Python-based steps.
- (T-13) GitHub Actions workflows must use `ubuntu-latest` as the default runner.
- (T-14) GitHub Actions workflows must use only `GITHUB_TOKEN` for authentication; no PATs committed or referenced as secrets.
- (T-15) GitHub Actions workflow YAML must be valid (parseable by `yaml.safe_load`).

---

## Documentation & Process Rules

- (D-01) `docs/ARCHITECTURE.md` must be kept fully synchronized with the actual skills, personas, modes, and folder layouts present in the active repository.
- (D-02) Whenever skills are added, removed, renamed, moved, consolidated, or replaced, `docs/ARCHITECTURE.md` must be reviewed and updated.
- (D-03) Every PR targeting the configured `<base-branch>` (default: `main`) must reference the task ID (e.g. `T2-01`) or phase ID (e.g. `Phase 33`) in the PR description; on concurrent phase branches, defer edits to shared root living files until post-merge closeout or integration.
- (D-04) Every PR to `main` (or the configured `<base-branch>`) must include the output of the relevant validation commands as evidence.
- (D-05) PRs must not introduce new missing metadata fields.
- (D-06) Merge strategy: support approved `--strategy rebase|squash|merge` overrides targeting `<base-branch>` (default: `rebase` with no merge commits for single-task PRs; `merge` or `squash` recommended for divergent multi-commit phase branches). On concurrent phase branches, defer edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout or integration.
- (D-07) All validation gates in the active `specs/phases/phase-<NN>/validation.md` for the current phase must be `✅ PASS` before the phase is closed.
- (D-08) When any file in a managed skill directory is created, modified, or enhanced, activate the `skill-creator` skill before applying changes.
- (D-09) When any custom-agent Markdown (`.md`) file in `agent_personas/` is created or modified, activate the `subagent-creator` skill before applying changes.
- (D-10) Keep `specs/` documents (including `specs/plan.md` and the active `specs/phases/phase-<NN>/plan.md`, `specs/phases/phase-<NN>/tasks.md`, and `specs/phases/phase-<NN>/validation.md`) accurate and up to date.
- (D-11) All project work is governed by the active `specs/phases/phase-<NN>/tasks.md`; never start work outside the task list without explicit user instruction.
- (D-12) Always read the active `specs/phases/phase-<NN>/tasks.md` before starting any implementation to confirm the task ID is valid, dependencies are complete, and the task is not already marked `[x]`.
- (D-13) Use `update_todo_list` to track progress through multi-step pipelines; mark each step `[x]` when complete and `[-]` only for the step currently in progress.
- (D-14) After implementation and verification pass, mark the task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` (and add its `**Task record:**` line) before presenting the confirmation gate.
- (D-15) At the end of every completed pipeline, report: task ID and goal; files created/modified with links; verification results; commit SHA; PR URL or `gh` command; next task ID.
- (D-16) Do not answer from generic assumptions when project documentation exists; prefer repository content over external references.
- (D-17) When a new dependency is required, document it in `specs/decisions.md` with rationale and macOS installation instructions.
- (D-18) No PII in skill bodies, example prompts, or scripts; example prompts must use fictional names and generic scenarios.
- (D-19) Scripts print only: file paths, version strings, and exit codes; no full SKILL.md body to stdout.
- (D-20) Install scripts must print a summary of installed skills and their paths on completion.
- (D-21) Constitution updates to §7 (Agent Rules) or §8 (Versioning) require explicit maintainer approval via a `docs(specs):` PR.
- (D-22) Discover target-project context dynamically before every task: read `specs/constitution.md`, `specs/plan.md`, `Makefile`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod` in priority order before writing any code or choosing toolchain commands.
- (D-23) Create a task or phase branch before touching any file: `git checkout -b feature/<task-id-lowercase>` (per-task PR) or `git checkout -b phase/<NN>-<slug>` / `git checkout -b feature/phase-<NN>` (branch-per-phase PR; use `--no-pr` via `git-workflows` for intermediate commits on a phase branch and open one phase PR into `--base <branch>` when ready).
- (D-24) Permanent phase layout (`specs/constitution.md` §2.6): phase artifacts live permanently under `specs/phases/phase-<NN>/` with freeze-in-place rotation (`Status: 🔒 Frozen`, never moved or trimmed) and a hard ≤ 1,000-line ceiling (`wc -l <= 1000`) on Phase 32+ `plan.md` and `tasks.md`; never modify frozen phase directories.
- (D-25) Deterministic phase resolution (3-step + Step 1.5 branch-name inference): resolve the target `specs/phases/phase-<NN>/tasks.md` in priority order — Step 1 (`--phase <NN>` or `T<N>-XX` task-ID prefix, zero-padded) → Step 1.5 (`git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)`) → Step 2 (active status header scan for `Status: 🔵 Active` or `Status: 🔵 In Progress`, halting if multiple match) → Step 3 (legacy root `specs/tasks.md` fallback with migration hint when no active phase directory exists).
- (D-26) Documentation conflict & freeze-distinction rule: distinguish active specs from `Status: 🔒 Frozen` phases; never invent paths, filenames, owners, or procedures; when documentation conflicts, state the conflict and escalate to the authoritative owner for review rather than guessing.
