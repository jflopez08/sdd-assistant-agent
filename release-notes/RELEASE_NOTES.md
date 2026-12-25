## [v1.29.0] - 2026-12-24

### Added
- **Read-only `skills/task-review/` (`SPEC-188`)** — standalone subagent-free PR/diff review skill covering 5-dimension review, deterministic base-branch & Step 1.5 phase inference, phase-PR completion gate auditing (`tasks.md`, `validation.md`, zero frozen-phase mutations), and structured verdicts (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`), paired 1:1 with `agent_personas/task-reviewer.md` (with migrated `references/review-checklist.md` and `templates/review-report.md`).
- **Bash & PowerShell QA skills (`SPEC-190`, `SPEC-191`)** — added `skills/qa-bash/` (`bash -n`, `shellcheck`, `shfmt`, `bats-core`) and `skills/qa-powershell/` (PowerShell AST parser, `PSScriptAnalyzer`, `Pester` v5, `pwsh` / Windows PowerShell 5.1+) following the `qa-{go,python,rust}` layout (`references/`, `templates/`, `scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}`, `evals/`) with graceful missing-tool reporting.
- **Bash & PowerShell QA personas (`SPEC-190`, `SPEC-191`)** — added strictly read-only `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` (`groups: read, execute, skill`) returning structured JSON findings in `## Output Constraints`. Net repository totals are now **23 skills**, **17 agent personas**, and **1 rule file** (`95` rules).
- **Promoted CI parity gates (`SPEC-193`)** — added Pass 4 canonical `- (Letter-##)` prefix & zero-trailing-suffix rules format check in `scripts/ci-lint.sh`, Check 4 `modes/sdd-workflower.yaml` `allowedSubagents:` + `customInstructions` parity check in `scripts/ci-validate-personas.sh`, `install.sh` syntax check plus conditional `pwsh` AST syntax check on `install.ps1` in `scripts/ci-test.sh`, unconditional `pwsh` AST syntax check in `.github/workflows/skill-lint.yml`, and expanded `paths:` triggers in `.github/workflows/skill-lint.yml` (`rules/**`, `modes/sdd-workflower.yaml`, `install.sh`, `install.ps1`) and `.github/workflows/agent-persona-lint.yml` (`modes/sdd-workflower.yaml`).
- **`scripts/release.sh` CLI flags (`SPEC-192`)** — added `--dry-run` (preserving `DRY_RUN=true` backward compatibility) and `-h`/`--help` flags with order-independent argument parsing.
- **Phase 35 ADRs (`DEC-P35-01`–`DEC-P35-06`)** — recorded accepted decisions in `specs/decisions.md` covering the `task-review`/`task-merge` split, Bash & PowerShell QA skills/personas, public GitHub alignment & `--dry-run`, promoted CI parity gates, and `MINOR` release `v1.29.0`.

### Changed
- **Install / Upgrade Quick Start — public GitHub default (`https://github.com/jflopez08/sdd-workflower-agent`)** — `GH_TOKEN` is optional for public GitHub (required only for private repos, GitHub Enterprise, or avoiding API rate limits); `GH_HOST`, `REPO`, and `GH_TOKEN` overrides remain supported for GHE and private forks:
  ```bash
  # macOS / Linux
  curl -fsSL https://raw.githubusercontent.com/jflopez08/sdd-workflower-agent/main/install.sh | bash
  ```
  ```powershell
  # Windows (PowerShell)
  irm https://raw.githubusercontent.com/jflopez08/sdd-workflower-agent/main/install.ps1 | iex
  ```
  Upgrading from `v1.28.0` requires no retired-asset removals (no skills or personas were retired in Phase 35). Users upgrading from `v1.27.0` or earlier should pass `--clean` (macOS/Linux) or `-Clean` (Windows) to remove older retired artifacts.
- **Merge-only `skills/task-merge/` (`SPEC-189`)** — narrowed to merge-only PR integration (`--strategy rebase|squash|merge`, `--base <branch>`, push, `gh pr merge --delete-branch`, local cleanup) with lightweight pre-merge guardrails (review-status prompt recommending `task-review`, `BLOCKED` verdict halt, and phase-PR `tasks.md`/`validation.md` gate check).
- **Aligned `agent_personas/task-reviewer.md` (`SPEC-188`)** — re-pointed to `use_skill("task-review")` for clean 1:1 pairing with the read-only review skill.
- **Public GitHub default alignment (`SPEC-192`)** — aligned `scripts/release.sh` (`GH_HOST=github.com`), `install.sh`, `install.ps1`, `docs/INSTALL.md`, and `README.md` to `github.com/jflopez08/sdd-workflower-agent`.
- **`modes/sdd-workflower.yaml` (`SPEC-194`)** — updated for **23 skills**, **17/17** `allowedSubagents:` parity, Bash/PowerShell QA wiring, and Stage 5 `task-review` → gate `C-17` → `task-merge` separation.
- **Governance, docs & `AGENTS.md` sync (`SPEC-193`, `SPEC-194`)** — amended `specs/constitution.md` to v1.20; refreshed `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `specs/spec-index.md` (`SPEC-188`–`SPEC-194` implemented; `SPEC-022` updated to 23 managed skills), and `specs/risk-register.md` (`RSK-P35-01`–`RSK-P35-06` mitigated).
- **`VERSION` & `skills/*/SKILL.md` (`SPEC-194`)** — bumped `VERSION` to `1.29.0` and synchronized `metadata.version: "1.29.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`.

### Removed
- **Duplicated review assets in `skills/task-merge/` (`SPEC-188`, `SPEC-189`)** — removed `skills/task-merge/references/review-checklist.md` and `skills/task-merge/templates/review-report.md` (migrated to `skills/task-review/`).
