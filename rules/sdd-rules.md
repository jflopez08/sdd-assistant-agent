# sdd-workflower — Consolidated Rules

This is the single canonical rules file loaded by the Bob `sdd-workflower` mode into its system
context. It consolidates the former `01-critical.md`–`04-documentation.md` files (Phase 33,
`DEC-P33-04`, `v1.27.0`) into four ordered sections while preserving every rule ID (`C-00`–`C-19`,
`S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) without renumbering.

**Section Precedence:** On any conflict, rules in **Critical Rules (Highest Precedence)** override
rules in **Code Style Rules**, **Testing Rules**, and **Documentation & Process Rules** (`C-00`).

---

## Critical Rules (Highest Precedence)

- Intra-file section precedence: rules in this **Critical Rules** section override all rules in the **Code Style Rules**, **Testing Rules**, and **Documentation & Process Rules** sections on conflict. (C-00)
- Never commit directly to `main` (or the configured `<base-branch>`) without a PR unless the user explicitly approves a direct push. (C-01)
- Never force-push. If `git push` fails due to non-fast-forward, stop and report to the user. (C-02)
- Gate every irreversible or destructive action behind explicit user confirmation (`ask_followup_question`) before proceeding. (C-03)
- Never invent task IDs, file paths, test results, or commit SHAs. (C-04)
- Never hard-code or guess a date; always run `date +%Y-%m-%d` first and use its output. (C-05)
- Never rewrite a SKILL.md body in full without explicit user instruction. (C-06)
- Never rename skill directories. (C-07)
- Never change the `name` field in a SKILL.md without changing the directory name to match, or vice versa. (C-08)
- Never add dependencies not listed in §3.1 of `constitution.md`. (C-09)
- Never commit API tokens, passwords, or personal access tokens to any file. (C-10)
- Never log or print values from environment variables that could contain credentials. (C-11)
- Mark a task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` only after implementation AND verification pass. (C-12)
- Do not proceed to a confirmation gate if any verification command fails; diagnose and fix first. (C-13)
- If `create_pull_request` is unavailable, output the equivalent `gh` CLI command instead; do not skip PR creation. (C-14)
- Before committing: confirm proposed message and staged file list via `ask_followup_question`. (C-15)
- Before opening a PR: present title, target branch, and full body via `ask_followup_question`. (C-16)
- Before merging a PR: present merge strategy and diff summary via `ask_followup_question`. (C-17)
- Before tagging or releasing: present version, release notes summary, and scripts via `ask_followup_question`. (C-18)
- Before pushing to a remote branch: confirm target remote and branch name via `ask_followup_question`. (C-19)

---

## Code Style Rules

- SKILL.md frontmatter must contain all required fields in order: `name`, `description`, `metadata` (with `author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`). (S-01)
- `name` field: kebab-case; must match the containing directory name exactly. (S-02)
- `metadata.author` must always be `"Product Excellence Office"`. (S-03)
- `metadata.version` must be a quoted three-part semver string (e.g. `"1.0.0"`); never unquoted or two-part. (S-04)
- `metadata.display_name`: Title Case; human-readable; no internal code names. (S-05)
- `metadata.short_description`: single sentence; ends with a period; no markdown. (S-06)
- `metadata.iconName`: non-empty string; use existing platform icon names. (S-07)
- `metadata.example_prompts`: list of 3–5 realistic invocations; flat list (no nesting). (S-08)
- No custom metadata fields beyond the permitted optional set (`argument-hint`, `user-invocable`, `disable-model-invocation`) without a constitution update. (S-09)
- Do not use plain (unquoted) strings for `version:` in new skills. (S-10)
- Do not use tabs in YAML frontmatter; indent with two spaces. (S-11)
- Do not place content on the same line as a `---` delimiter. (S-12)
- Do not nest `example_prompts` items; flat list only. (S-13)
- Shell scripts in `scripts/` must use `#!/usr/bin/env bash` shebang. (S-14)
- Shell scripts must include `set -euo pipefail` at the top. (S-15)
- Shell scripts must be executable (`chmod +x`). (S-16)
- Shell scripts must support `--dry-run` flag for all write operations. (S-17)
- Scripts print errors to stderr (`>&2`) and progress to stdout. (S-18)
- Scripts exit with documented codes: 0 = success, 1 = config error, 2 = validation error. (S-19)
- Markdown: use `##` for top-level headings and `###` for sub-sections within skill bodies; avoid deeper nesting. (S-20)
- Code blocks in markdown must include a language identifier (e.g. ` ```bash`, ` ```yaml`). (S-21)
- Skill body lines should be kept under 100 characters where practical. (S-22)
- SKILL.md files must not exceed 500 lines total; move excess prose to `references/` and link from the body. (S-23)
- No skill body may reference absolute file paths; use relative paths and `~` conventions only. (S-24)
- Branch naming: `feature/<task-id-lowercase>` for per-task PRs (e.g. T01-01 → `feature/t01-01`), or `phase/<NN>-<slug>` / `feature/phase-<NN>` for branch-per-phase PRs (e.g. `phase/33-consolidation`, `feature/phase-33`). (S-25)
- Commit messages must follow Conventional Commits (`feat`, `fix`, `chore`, `docs`, `refactor`). (S-26)
- `VERSION` file: plain semver, no `v` prefix (e.g. `1.1.0`). (S-27)
- `metadata.version` in SKILL.md must match the `VERSION` file exactly, quoted. (S-28)
- `sync-skill-versions.sh` must never `import yaml`; use pure-regex frontmatter patching only. (S-29)
- Any agent-run inline `python3 -c` that imports `yaml` must use the venv pattern and clean up afterwards. (S-30)
- A single Workstream A commit should touch only SKILL.md files (no scripts, no specs). (S-31)
- A single Workstream B commit should touch only the sync script and SKILL.md `version:` fields. (S-32)
- Do not mix workstream concerns in a single commit. (S-33)

---

## Testing Rules

- Every script in `scripts/` must have `--dry-run` mode verified to make no file changes before merging. (T-01)
- Every script must be validated for idempotency: running twice produces no second change. (T-02)
- Every script must be tested against a SKILL.md with an unquoted `version:` value as an edge case. (T-03)
- Every SKILL.md change must pass the YAML validity check in Gate V-03 before committing. (T-04)
- After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'iconName'` must produce no output. (T-05)
- After any Workstream A or B commit, `find . -name 'SKILL.md' ... | xargs grep -L 'example_prompts'` must produce no output. (T-06)
- When verification involves independent test suites, spawn them as parallel subagents (`name: "general"`) in the same turn. (T-07)
- Always derive specific test commands from the target project's specs and manifests; never hard-code toolchain commands without first confirming the project uses that toolchain. (T-08)
- Collect all parallel verification results before continuing; fail-fast on any non-zero exit code. (T-09)
- Run the task's Verification block immediately after implementation; do not advance to the commit gate until it passes. (T-10)
- GitHub Actions workflows must declare explicit `permissions:` blocks (least privilege). (T-11)
- GitHub Actions workflows must use `actions/checkout@v4` and `actions/setup-python@v5` for Python-based steps. (T-12)
- GitHub Actions workflows must use `ubuntu-latest` as the default runner. (T-13)
- GitHub Actions workflows must use only `GITHUB_TOKEN` for authentication; no PATs committed or referenced as secrets. (T-14)
- GitHub Actions workflow YAML must be valid (parseable by `yaml.safe_load`). (T-15)

---

## Documentation & Process Rules

- `docs/ARCHITECTURE.md` must be kept fully synchronized with the actual skills, personas, modes, and folder layouts present in the active repository. (D-01)
- Whenever skills are added, removed, renamed, moved, consolidated, or replaced, `docs/ARCHITECTURE.md` must be reviewed and updated. (D-02)
- Every PR targeting the configured `<base-branch>` (default: `main`) must reference the task ID (e.g. `T2-01`) or phase ID (e.g. `Phase 33`) in the PR description; on concurrent phase branches, defer edits to shared root living files until post-merge closeout or integration. (D-03)
- Every PR to `main` (or the configured `<base-branch>`) must include the output of the relevant validation commands as evidence. (D-04)
- PRs must not introduce new missing metadata fields. (D-05)
- Merge strategy: support approved `--strategy rebase|squash|merge` overrides targeting `<base-branch>` (default: `rebase` with no merge commits for single-task PRs; `merge` or `squash` recommended for divergent multi-commit phase branches). On concurrent phase branches, defer edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout or integration. (D-06)
- All validation gates in the active `specs/phases/phase-<NN>/validation.md` for the current phase must be `✅ PASS` before the phase is closed. (D-07)
- When any file in a managed skill directory is created, modified, or enhanced, activate the `skill-creator` skill before applying changes. (D-08)
- When any custom-agent Markdown (`.md`) file in `agent_personas/` is created or modified, activate the `subagent-creator` skill before applying changes. (D-09)
- Keep `specs/` documents (including `specs/plan.md` and the active `specs/phases/phase-<NN>/plan.md`, `specs/phases/phase-<NN>/tasks.md`, and `specs/phases/phase-<NN>/validation.md`) accurate and up to date. (D-10)
- All project work is governed by the active `specs/phases/phase-<NN>/tasks.md`; never start work outside the task list without explicit user instruction. (D-11)
- Always read the active `specs/phases/phase-<NN>/tasks.md` before starting any implementation to confirm the task ID is valid, dependencies are complete, and the task is not already marked `[x]`. (D-12)
- Use `update_todo_list` to track progress through multi-step pipelines; mark each step `[x]` when complete and `[-]` only for the step currently in progress. (D-13)
- After implementation and verification pass, mark the task `[x]` in the active `specs/phases/phase-<NN>/tasks.md` before presenting the confirmation gate. (D-14)
- At the end of every completed pipeline, report: task ID and goal; files created/modified with links; verification results; commit SHA; PR URL or `gh` command; next task ID. (D-15)
- Do not answer from generic assumptions when project documentation exists; prefer repository content over external references. (D-16)
- When a new dependency is required, document it in `specs/decisions.md` with rationale and macOS installation instructions. (D-17)
- No PII in skill bodies, example prompts, or scripts; example prompts must use fictional names and generic scenarios. (D-18)
- Scripts print only: file paths, version strings, and exit codes; no full SKILL.md body to stdout. (D-19)
- Install scripts must print a summary of installed skills and their paths on completion. (D-20)
- Constitution updates to §7 (Agent Rules) or §8 (Versioning) require explicit maintainer approval via a `docs(specs):` PR. (D-21)
- Discover target-project context dynamically before every task: read `specs/constitution.md`, `specs/plan.md`, `Makefile`, `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod` in priority order before writing any code or choosing toolchain commands. (D-22)
- Create a task or phase branch before touching any file: `git checkout -b feature/<task-id-lowercase>` (per-task PR) or `git checkout -b phase/<NN>-<slug>` / `git checkout -b feature/phase-<NN>` (branch-per-phase PR). (D-23)
