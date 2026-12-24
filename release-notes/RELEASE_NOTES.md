## [v1.27.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P33-01`–`DEC-P33-06`)** — accepted ADRs adopting branch-per-phase execution with configurable `--base <branch>` and `--strategy rebase|squash|merge` (`DEC-P33-01`), Step 1.5 branch-name phase inference and two-stage `sdd-rotate-phase` closeout (`DEC-P33-02`), six conflict-avoidance guardrails with `git worktree` recipes (`DEC-P33-03`), consolidation of `rules/01-critical.md`–`04-documentation.md` into single `rules/sdd-rules.md` (`DEC-P33-04`), unification of `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/` (`DEC-P33-05`), and `MINOR` release `v1.27.0` with `--clean` upgrade guidance (`DEC-P33-06`).
- **Branch-per-phase workflow (`SPEC-176`)** — work on `phase/<NN>-<slug>` or `feature/phase-<NN>` branches (alongside per-task `feature/<task-id-lowercase>`) with `--no-pr` intermediate commits, configurable `--base <branch>`, `--strategy rebase|squash|merge`, and a phase-completion PR gate across `skills/git-workflows/` and `skills/task-merge/`.
- **Branch-name phase inference & two-stage `sdd-rotate-phase` (`SPEC-178`)** — Step 1.5 infers the active phase from the current branch via `^(feature/)?phase[-/]?0*([0-9]+)`, and `sdd-rotate-phase` / `sdd-snapshot-agent.md` support `--stage phase-branch|post-merge|full` so branch-side freezing and post-merge living-doc updates stay conflict-free.
- **Six conflict-avoidance guardrails & `git worktree` recipes (`SPEC-177`)** — covers disjoint ownership, phase-scoped IDs, shared-root-file deferral, periodic base sync, `merge`/`squash` for divergent phase PRs, and `git worktree` isolation across SDD lifecycle skills, `skills/git-workflows/references/branching.md`, and personas.

### Changed
- **Upgrade Guide (REQUIRED action when upgrading from `v1.26.0`):** run the installer with `--clean` (macOS/Linux) or `-Clean` (Windows) to remove all 7 retired artifacts and prevent stale rules, skills, or personas from shadowing the new consolidated layout:
  ```bash
  # macOS / Linux
  ./install.sh --clean
  ```
  ```powershell
  # Windows (PowerShell)
  .\install.ps1 -Clean
  ```
  **Retired artifacts removed by `--clean` / `-Clean` (7 total):**
  - Rules (4): `~/.bob/rules/01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md` → replaced by `~/.bob/rules/sdd-rules.md`
  - Skills (2): `~/.bob/skills/quick-commit/`, `~/.bob/skills/task-commit/` → replaced by `~/.bob/skills/git-workflows/`
  - Persona (1): `~/.bob/agents/quick-commit-agent.md` → replaced by `~/.bob/agents/git-workflows-runner.md`
  - Note: on Windows, paths live under `%USERPROFILE%\.bob\`. Upgrades from `v1.25.0` or earlier also remove the 4 Phase 32 retired skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`).
- **Single consolidated `rules/sdd-rules.md` (`SPEC-179`)** — consolidates all 91 rules (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) into one file with intra-file precedence (`C-00` Critical Rules highest), amending `specs/constitution.md` §2.5.
- **Unified `skills/git-workflows/` (`SPEC-180`)** — absorbs `task-commit` and `quick-commit` into one subagent-free skill (Workflow 1: tracked task/phase commits & PRs; Workflow 2: ad-hoc commits), adds `scripts/validate_commit.py` and commit/PR templates, and refreshes `agent_personas/git-workflows-runner.md` (**20 skills**, **15 personas**).
- **Enhanced `skills/task-merge/`** — adds `--base <branch>`, `--strategy rebase|squash|merge`, and phase-PR gate enforcement against `specs/phases/phase-<NN>/validation.md`.
- **`modes/sdd-workflower.yaml`, installers & docs (`SPEC-181`)** — updated custom mode, `install.sh` / `install.ps1` cleanup logic, `specs/constitution.md` (v1.18), `AGENTS.md` files, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md`, and `specs/risk-register.md`.
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.27.0` and synchronized `metadata.version: "1.27.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`.

### Removed
- **4 numbered rule files** — removed `rules/01-critical.md`, `rules/02-code-style.md`, `rules/03-testing.md`, and `rules/04-documentation.md` (replaced by `rules/sdd-rules.md`).
- **2 retired git skills & 1 retired persona** — removed `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` (replaced by `skills/git-workflows/` and `agent_personas/git-workflows-runner.md`).
- **Legacy `skills/git-workflows/reference/` directory** — replaced by canonical `skills/git-workflows/references/`.

### Fixed
- **Step 1.5 phase-branch regex slash separator** — updated phase-branch inference across 23 files to allow slash separators (`^(feature/)?phase[-/]?0*([0-9]+)`).
- **Phase 32 installer carryover fixes (`SPEC-181`)** — `install.sh` now creates Python validation venvs with `--system-site-packages` and verifies `import yaml`; `install.ps1` invokes `$py.Source` instead of `$pyExe`.
- **Constitution legacy-path cleanups** — corrected `agents/` → `agent_personas/` in `specs/constitution.md` §1.4 and removed stale root `specs/tasks.md` reference in §2.5.
