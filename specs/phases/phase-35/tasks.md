# Current Tasks — sdd-workflower-agent

**Phase:** 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment

**Version:** 1.28.0 → 1.29.0

**Target Release:** `v1.29.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-35/tasks.md` and is never moved on phase rotation. At Phase 35 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-34/tasks.md`](../phase-34/tasks.md). Never modify frozen phase directories.

---

## Phase 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA, CI Parity Gates & Public GitHub Alignment

### Overview

Phase 35 splits `skills/task-merge/` into read-only **`skills/task-review/`** (paired 1:1 with
`task-reviewer`) and merge-only **`skills/task-merge/`** (with lightweight pre-merge guardrails
in parent orchestrator mode), adds **`skills/qa-bash/`**, **`skills/qa-powershell/`**,
**`agent_personas/qa-runner-bash.md`**, and **`agent_personas/qa-runner-powershell.md`**
following the `qa-{go,python,rust}` / `qa-runner-{go,python,rust}` pattern, closes Phase 34
Carryover items 1–3 (`scripts/release.sh` `GH_HOST=github.com` + `--dry-run`, `install.ps1`
`pwsh` AST syntax check in CI, and promoted `allowedSubagents:` + `rules/sdd-rules.md` prefix
CI parity gates), aligns installers and docs to `https://github.com/jflopez08/sdd-workflower-agent`,
synchronizes `modes/sdd-workflower.yaml`, scoped `AGENTS.md`, `docs/`, and `README.md`, and
publishes **`v1.29.0`** (`1.28.0` → `1.29.0`, MINOR). Net totals become **23 skills**, **17 agent
personas**, and **1 rule file**.

**Workstreams:**
- **A — Governance Decisions & Constitution:** 2 tasks (`T35-01`–`T35-02`)
- **B — `task-merge` Split into `task-review` & `task-merge`:** 2 tasks (`T35-03`–`T35-04`)
- **C — New Bash & PowerShell QA Skills & Personas:** 4 tasks (`T35-05`–`T35-08`)
- **D — Tooling, Mode, CI Parity Gates & Docs Sync:** 4 tasks (`T35-09`–`T35-12`)
- **E — Validation & Quality Gates:** 2 tasks (`T35-13`–`T35-14`)
- **F — Release `v1.29.0` & Freeze-in-Place Closeout:** 2 tasks (`T35-15`–`T35-16`)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, ascending; ties sorted by task ID).
No task depends on a task appearing below it. Mark `[x]` only after implementation and the
task's Validation block pass (Rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T35-01 | Record `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, and `SPEC-188`–`SPEC-194` | A | — | [x] |
| T35-02 | Amend `specs/constitution.md` (v1.19 → v1.20: 23 skills, 17 personas, CI parity gates) | A | T35-01 | [x] |
| T35-03 | Create `skills/task-review/` (5-dimension PR/diff review & phase-PR gate) and update `agent_personas/task-reviewer.md` | B | T35-01 | [x] |
| T35-05 | Create `skills/qa-bash/` (`shellcheck`, `shfmt`, `bash -n`, `bats`) following `qa-*` pattern | C | T35-01 | [x] |
| T35-06 | Create `skills/qa-powershell/` (`PSScriptAnalyzer`, AST parser, `Pester` v5, `pwsh`/PS 5.1+) following `qa-*` pattern | C | T35-01 | [x] |
| T35-09 | Update `scripts/release.sh` (`GH_HOST=github.com`, `--dry-run`) and `install.sh`/`install.ps1` (`github.com` + `jflopez08/sdd-workflower-agent`) | D | T35-01 | [x] |
| T35-04 | Refactor `skills/task-merge/` to merge-only execution with lightweight pre-merge guardrails | B | T35-03 | [x] |
| T35-07 | Create `agent_personas/qa-runner-bash.md` leveraging `qa-bash` | C | T35-05 | [x] |
| T35-08 | Create `agent_personas/qa-runner-powershell.md` leveraging `qa-powershell` | C | T35-06 | [x] |
| T35-10 | Update `modes/sdd-workflower.yaml` (23 skills, 17 `allowedSubagents:`, Bash/PS QA & Stage 5 `task-review`/`task-merge`) | D | T35-04, T35-07, T35-08 | [x] |
| T35-11 | Promote CI parity gates (`ci-lint.sh`, `ci-validate-personas.sh`, `ci-test.sh`) & add `pwsh` AST check in `.github/workflows/` | D | T35-09, T35-10 | [x] |
| T35-12 | Synchronize `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md` | D | T35-02, T35-11 | [x] |
| T35-13 | Run full CI suite (`23/23` skills, `17/17` personas, mode & rules parity), installer dry-run, `release.sh --dry-run`, line-count & frozen-history audit | E | T35-12 | [x] |
| T35-14 | Record pre-tag gates `V35-01`–`V35-13` in `specs/phases/phase-35/validation.md` and mitigate `RSK-P35-*` | E | T35-13 | [x] |
| T35-15 | Bump `VERSION` to `1.29.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | T35-14 | [x] |
| T35-16 | Merge release PR, publish tag `v1.29.0` & GitHub release, close `V35-14`–`V35-16`, freeze Phase 35 & write `notes.md` | F | T35-15 | [x] |

**Parallel opportunities:** Tier 1 (`T35-02`, `T35-03`, `T35-05`, `T35-06`, `T35-09`) and Tier 2
(`T35-04`, `T35-07`, `T35-08`) touch disjoint file sets and can run in parallel once their direct
prerequisites complete.

**Conventions for every task:**
- Branch per task (`feature/<task-id-lowercase>`) or branch-per-phase (`phase/35-task-review-qa-shell-ci`). Baseline commit: `069f7e7`.
- Activate `skill-creator` (`specs/constitution.md` §7.5) before creating or editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6) before creating or editing any file under `agent_personas/`.
- Keep `specs/phases/phase-35/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6); never modify frozen `specs/phases/phase-01/`–`phase-34/`.
- Run `date +%Y-%m-%d` before writing any dated content (Rule C-05); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Decisions & Constitution

### T35-01 — Record `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, and `SPEC-188`–`SPEC-194`

- [x] **Complete**

**Objective:** Lock all Phase 35 architectural decisions, risks, and capability spec entries in the repo-wide governance registers before modifying skills, personas, tooling, mode, or docs.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P35-01` through `DEC-P35-06`)
- `specs/risk-register.md` (modified — add `RSK-P35-01` through `RSK-P35-06`)
- `specs/spec-index.md` (modified — add `SPEC-188` through `SPEC-194` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append `DEC-P35-01`–`DEC-P35-06` to `specs/decisions.md` (append-only):
   - `DEC-P35-01`: Split `task-merge` into read-only `task-review` (1:1 with `task-reviewer`) and merge-only `task-merge` with lightweight pre-merge guardrails; no new mutating merge persona (`git-workflows-runner` stays read-only local git; merge remains in parent orchestrator mode behind `C-17`/`C-19`).
   - `DEC-P35-02`: Add `skills/qa-bash/` and `skills/qa-powershell/` following the `qa-{go,python,rust}` directory and script conventions.
   - `DEC-P35-03`: Add `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` following `qa-runner-{go,python,rust}.md` (`groups: [read, execute, skill]`).
   - `DEC-P35-04`: Align default remote host/repo to `github.com` and `jflopez08/sdd-workflower-agent` across `install.sh`, `install.ps1`, `scripts/release.sh`, `docs/INSTALL.md`, and `README.md` (optional `GH_TOKEN` for public GitHub; retain `GH_HOST`/`REPO` overrides), plus add `--dry-run` CLI flag alias to `scripts/release.sh`.
   - `DEC-P35-05`: Promote `rules/sdd-rules.md` `- (Letter-##)` prefix check to `scripts/ci-lint.sh`, `modes/sdd-workflower.yaml` `allowedSubagents:` + `customInstructions` parity check to `scripts/ci-validate-personas.sh`, and `install.ps1` `pwsh` AST check to `scripts/ci-test.sh` & `.github/workflows/skill-lint.yml`.
   - `DEC-P35-06`: `MINOR` release `v1.29.0` (`1.28.0` → `1.29.0`, `23` skills, `17` personas).
2. Add `RSK-P35-01`–`RSK-P35-06` to `specs/risk-register.md` (unreviewed standalone `task-merge` bypass risk; missing Bash/PowerShell QA tools on developer hosts; `install.sh`/`install.ps1` URL regressions between `github.com` and GHE hosts; `allowedSubagents:` CI gate failing on intermediate edits; `pwsh` unavailability on local Linux hosts; doc/count drift across 23 skills and 17 personas).
3. Register `SPEC-188`–`SPEC-194` as `Planned` in `specs/spec-index.md`.

**Validation:**
```bash
grep -c "^## DEC-P35-" specs/decisions.md
grep -c "^| RSK-P35-" specs/risk-register.md
grep -cE "^\| SPEC-1(8[89]|9[0-4]) " specs/spec-index.md
```
Expected: `6`, `6`, `7` (zero historical entries deleted).

**Gate:** `V35-01` (`EC-35-A1`)
**Task record:** Verified 2026-12-24 — `DEC-P35-*` (`6`), `RSK-P35-*` (`6`), `SPEC-188`–`SPEC-194` (`7`) appended with zero historical deletions (`V35-01` PASS).

---

### T35-02 — Amend `specs/constitution.md` (v1.19 → v1.20: 23 Skills, 17 Personas, CI Parity Gates)

- [x] **Complete**

**Objective:** Update `specs/constitution.md` to codify the expanded 23-skill and 17-persona inventories and the promoted CI parity gates.

**Expected changes:**
- `specs/constitution.md` (modified — §1.3, §2.2, §2.5, §7.5, §7.6, Version History)

**Dependencies:** `T35-01`

**Implementation Steps:**
1. Read `specs/constitution.md` §1.3, §2.2, §2.5, §7.5, §7.6, and Version History.
2. Update §1.3, §2.2, and §7.5 from `20` to `23` managed skills (`+skills/task-review/`, `+skills/qa-bash/`, `+skills/qa-powershell/`).
3. Update §7.6 from `15` to `17` active personas (`+qa-runner-bash.md`, `+qa-runner-powershell.md`) and note CI enforcement of `allowedSubagents:` parity in `scripts/ci-validate-personas.sh`.
4. Update §2.5 to note CI enforcement of `- (<PREFIX>-<NN>) ` prefix formatting in `scripts/ci-lint.sh`.
5. Run `date +%Y-%m-%d` and append Version History entry `1.20` (`Phase 35 — v1.29.0`).

**Validation:**
```bash
grep -q "1.20" specs/constitution.md && grep -q "skills/task-review/" specs/constitution.md && grep -q "skills/qa-bash/" specs/constitution.md && grep -q "skills/qa-powershell/" specs/constitution.md && grep -q "qa-runner-bash.md" specs/constitution.md && grep -q "qa-runner-powershell.md" specs/constitution.md
```
Expected: exit 0.

**Gate:** `V35-02` (`EC-35-A2`)
**Task record:** Verified 2026-12-24 — `specs/constitution.md` v1.20 updated (§1.3, §2.2, §2.5, §7.5, §7.6, §9.2); grep checks exit 0 (`V35-02` PASS).

---

## Workstream B — `task-merge` Split into `task-review` & `task-merge`

### T35-03 — Create `skills/task-review/` and Update `agent_personas/task-reviewer.md`

- [x] **Complete**

**Objective:** Extract read-only 5-dimension PR/diff review and phase-PR completion gate auditing into `skills/task-review/`, and re-point `agent_personas/task-reviewer.md` to `use_skill("task-review")`.

**Expected changes:**
- `skills/task-review/SKILL.md` (created — `<= 500` lines, version `"1.28.0"` until `T35-15`)
- `skills/task-review/README.md` (created)
- `skills/task-review/references/review-checklist.md` (migrated/created with `## Contents` TOC)
- `skills/task-review/references/troubleshooting.md` (created with `## Contents` TOC)
- `skills/task-review/templates/review-report.md` (migrated/created)
- `skills/task-review/scripts/validate_skill.py` (created)
- `skills/task-review/evals/{evals.json,train.json}` (created)
- `agent_personas/task-reviewer.md` (modified — `use_skill("task-review")`)

**Dependencies:** `T35-01`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and inspect `skills/task-merge/` (`SKILL.md`, `references/review-checklist.md`, `templates/review-report.md`).
2. Create `skills/task-review/` covering branch/PR identification, deterministic base-branch & phase resolution (including Step 1.5 branch-name inference), read-only 5-dimension diff review, phase-PR completion gate (`tasks.md` all `[x]`, `validation.md` pre-tag `✅ PASS`, zero frozen-phase mutations), structured verdict (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`), and hand-off to `task-merge`. Strictly read-only and subagent-free (`DEC-P31-01`).
3. Activate `use_skill("subagent-creator")` (§7.6) and update `agent_personas/task-reviewer.md` so all references to `use_skill("task-merge")` and `task-merge` review dimensions point to `use_skill("task-review")` and `task-review`.
4. Validate `skills/task-review` and `agent_personas/task-reviewer.md`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/task-review
grep -q 'use_skill("task-review")' agent_personas/task-reviewer.md
! grep -q 'use_skill("task-merge")' agent_personas/task-reviewer.md
./scripts/ci-validate-personas.sh
```
Expected: exit 0 on all checks; `skills/task-review/SKILL.md` `<= 500` lines.

**Gate:** `V35-03` (`EC-35-B1`)
**Task record:** Verified 2026-12-24 — `skills/task-review/` (`209L`, `PASS: task-review`), `task-reviewer.md` → `use_skill("task-review")`, `ci-validate-personas.sh` `15/15` PASS (`V35-03` PASS).

---

### T35-04 — Refactor `skills/task-merge/` to Merge-Only Execution with Lightweight Pre-Merge Guardrails

- [x] **Complete**

**Objective:** Focus `skills/task-merge/` exclusively on syncing and merging PRs (`rebase` / `squash` / `merge`) while preserving lightweight pre-merge safety guardrails without duplicating the 5-dimension diff review.

**Expected changes:**
- `skills/task-merge/SKILL.md` (modified — merge-only workflow + lightweight pre-merge guardrails)
- `skills/task-merge/README.md` (modified)
- `skills/task-merge/references/troubleshooting.md` (modified)
- `skills/task-merge/references/review-checklist.md` (removed — moved to `skills/task-review/`)
- `skills/task-merge/templates/review-report.md` (removed — moved to `skills/task-review/`)
- `skills/task-merge/evals/{evals.json,train.json}` (updated for merge-focused triggers & guardrails)

**Dependencies:** `T35-03`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and read `skills/task-merge/SKILL.md` and supporting files.
2. Refactor `SKILL.md` to:
   - Identify branch, base branch (`--base`), PR number, and merge strategy (`--strategy rebase|squash|merge`).
   - Run **Lightweight Pre-Merge Guardrails**: confirm review status (if unreviewed, prompt via `ask_followup_question` recommending `task-review` first and halt on any `BLOCKED` verdict); on phase-branch PRs (`^(feature/)?phase[-/]?0*([0-9]+)`), verify all tasks in `specs/phases/phase-<NN>/tasks.md` are `[x]` and pre-tag gates in `validation.md` are `✅ PASS` (halt if incomplete).
   - Enforce Confirmation Gate (`C-17` / `C-19`) via `ask_followup_question` before mutating git/GitHub state.
   - Execute local sync (`rebase` or `merge`), push (`--force-with-lease` or normal), `gh pr merge <pr> --<strategy> --delete-branch`, local fast-forward, local branch cleanup, parity verification, and final report.
3. Remove duplicated `references/review-checklist.md` and `templates/review-report.md`, update `README.md`, `references/troubleshooting.md`, and `evals/`, and validate with `scripts/validate-skill.sh`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/task-merge
test ! -f skills/task-merge/references/review-checklist.md
test ! -f skills/task-merge/templates/review-report.md
grep -q "task-review" skills/task-merge/SKILL.md
```
Expected: exit 0 on all checks.

**Gate:** `V35-04` (`EC-35-B2`)
**Task record:** Verified 2026-12-24 — `skills/task-merge/` (`330L`, `PASS: task-merge`), duplicated review files removed, `task-review` cross-referenced (`V35-04` PASS).

---

## Workstream C — New Bash & PowerShell QA Skills & Personas

### T35-05 — Create `skills/qa-bash/` Following `qa-*` Pattern

- [x] **Complete**

**Objective:** Author a comprehensive Bash QA skill matching the structure, tooling rigor, and quality invariants of `qa-go`, `qa-python`, and `qa-rust`.

**Expected changes:**
- `skills/qa-bash/SKILL.md` (created — `<= 500` lines, version `"1.28.0"` until `T35-15`)
- `skills/qa-bash/README.md` (created)
- `skills/qa-bash/references/{testing-patterns.md,linting-config.md,ci-templates.md,quick-reference-details.md,troubleshooting.md}` (created, each with `## Contents` TOC)
- `skills/qa-bash/templates/{.shellcheckrc,.editorconfig,test_example.bats}` (created)
- `skills/qa-bash/scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}` (created; `.sh` executable with `#!/usr/bin/env bash` & `set -euo pipefail`)
- `skills/qa-bash/evals/{evals.json,train.json}` (created)

**Dependencies:** `T35-01`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and inspect `skills/qa-python/` and `skills/qa-go/` as structural references.
2. Author `skills/qa-bash/SKILL.md` covering `bash -n` syntax checking, `shellcheck` static analysis, `shfmt` formatting checks, `bats` (`bats-core`) unit testing, strict mode (`set -euo pipefail`), quoting/portability patterns, `## ⚠️ Mandatory Rules`, `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, and `## Routed From`. Keep subagent-free (`DEC-P31-01`).
3. Create `references/*.md` (all with `## Contents` TOC), `templates/`, `scripts/run_checks.sh` (accepting `--project-dir <path>` and `--scope syntax|lint|format|unit|all`, printing `[PASS]`/`[FAIL]`, read-only), `scripts/bootstrap_qa.sh` (supporting `--dry-run`), `scripts/validate_skill.py`, `README.md`, and `evals/`.
4. Set `chmod +x` on `.sh` scripts, run `bash -n` and `./scripts/validate-skill.sh skills/qa-bash`, and smoke-test `run_checks.sh --project-dir . --scope syntax`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/qa-bash
bash -n skills/qa-bash/scripts/run_checks.sh skills/qa-bash/scripts/bootstrap_qa.sh
bash skills/qa-bash/scripts/run_checks.sh --project-dir scripts --scope syntax
```
Expected: exit 0 on all checks.

**Gate:** `V35-05` (`EC-35-C1`)
**Task record:** Verified 2026-12-24 — `skills/qa-bash/` (`196L`, `PASS: qa-bash`), `bash -n` OK, `run_checks.sh --project-dir scripts --scope syntax` `11/11` PASS (`V35-05` PASS).

---

### T35-06 — Create `skills/qa-powershell/` Following `qa-*` Pattern

- [x] **Complete**

**Objective:** Author a comprehensive PowerShell QA skill matching the structure, tooling rigor, and quality invariants of `qa-go`, `qa-python`, and `qa-rust`.

**Expected changes:**
- `skills/qa-powershell/SKILL.md` (created — `<= 500` lines, version `"1.28.0"` until `T35-15`)
- `skills/qa-powershell/README.md` (created)
- `skills/qa-powershell/references/{testing-patterns.md,linting-config.md,ci-templates.md,quick-reference-details.md,troubleshooting.md}` (created, each with `## Contents` TOC)
- `skills/qa-powershell/templates/{PSScriptAnalyzerSettings.psd1,Example.Tests.ps1}` (created)
- `skills/qa-powershell/scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}` (created; `.sh` executable)
- `skills/qa-powershell/evals/{evals.json,train.json}` (created)

**Dependencies:** `T35-01`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and inspect `skills/qa-python/` and `skills/qa-rust/` as structural references.
2. Author `skills/qa-powershell/SKILL.md` covering PowerShell AST syntax checking (`[System.Management.Automation.Language.Parser]::ParseFile`), `PSScriptAnalyzer` linting/formatting rules, `Pester` v5 unit testing & mocking, strict mode (`Set-StrictMode -Version Latest`, `$ErrorActionPreference = 'Stop'`, `#Requires -Version 5.1`), and cross-platform `pwsh` / Windows PowerShell 5.1+ compatibility. Keep subagent-free (`DEC-P31-01`).
3. Create `references/*.md` (all with `## Contents` TOC), `templates/`, `scripts/run_checks.sh` (accepting `--project-dir <path>` and `--scope syntax|lint|unit|all`, invoking `pwsh` for AST parse / `Invoke-ScriptAnalyzer` / `Invoke-Pester`, printing `[PASS]`/`[FAIL]` and clean missing-tool errors, read-only), `scripts/bootstrap_qa.sh` (supporting `--dry-run`), `scripts/validate_skill.py`, `README.md`, and `evals/`.
4. Set `chmod +x` on `.sh` scripts, run `bash -n`, and run `./scripts/validate-skill.sh skills/qa-powershell`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/qa-powershell
bash -n skills/qa-powershell/scripts/run_checks.sh skills/qa-powershell/scripts/bootstrap_qa.sh
```
Expected: exit 0 on all checks.

**Gate:** `V35-06` (`EC-35-C2`)
**Task record:** Verified 2026-12-24 — `skills/qa-powershell/` (`256L`, `PASS: qa-powershell`), `bash -n` OK, missing-`pwsh` handling verified (`V35-06` PASS).

---

### T35-07 — Create `agent_personas/qa-runner-bash.md` Leveraging `qa-bash`

- [x] **Complete**

**Objective:** Create a headless, strictly read-only Bash QA runner persona aligned with `qa-runner-{go,python,rust}.md` that leverages `use_skill("qa-bash")`.

**Expected changes:**
- `agent_personas/qa-runner-bash.md` (created)

**Dependencies:** `T35-05`

**Implementation Steps:**
1. Activate `use_skill("subagent-creator")` (§7.6) and review `agent_personas/qa-runner-go.md` and `agent_personas/qa-runner-python.md`.
2. Create `agent_personas/qa-runner-bash.md` with single-line inline `description`, multi-line `groups:` (`read`, `execute`, `skill`), required inputs (`project_root`, `scope: syntax|lint|format|unit|all`), `use_skill("qa-bash")` call, `qa-bash/scripts/run_checks.sh` invocation, strict read-only behaviour rules (never edit files, never install packages, never run `git`), and final `## Output Constraints` JSON schema (`syntax_results`, `shellcheck_findings`, `format_issues`, `test_results`, `recommendations`, `blocking_issues`).
3. Validate with `scripts/validate_agent.py`.

**Validation:**
```bash
VENV_DIR=$(mktemp -d) && python3 -m venv --system-site-packages "$VENV_DIR" && ("$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml) && "$VENV_DIR/bin/python3" scripts/validate_agent.py agent_personas/qa-runner-bash.md; rc=$?; rm -rf "$VENV_DIR"; exit $rc
```
Expected: exit 0.

**Gate:** `V35-07` (`EC-35-C3`)
**Task record:** Verified 2026-12-24 — `agent_personas/qa-runner-bash.md` created; `scripts/validate_agent.py` exited 0 (`Agent file is valid.`).

---

### T35-08 — Create `agent_personas/qa-runner-powershell.md` Leveraging `qa-powershell`

- [x] **Complete**

**Objective:** Create a headless, strictly read-only PowerShell QA runner persona aligned with `qa-runner-{go,python,rust}.md` that leverages `use_skill("qa-powershell")`.

**Expected changes:**
- `agent_personas/qa-runner-powershell.md` (created)

**Dependencies:** `T35-06`

**Implementation Steps:**
1. Activate `use_skill("subagent-creator")` (§7.6) and review `agent_personas/qa-runner-python.md` and `agent_personas/qa-runner-rust.md`.
2. Create `agent_personas/qa-runner-powershell.md` with single-line inline `description`, multi-line `groups:` (`read`, `execute`, `skill`), required inputs (`project_root`, `scope: syntax|lint|unit|all`), `use_skill("qa-powershell")` call, `qa-powershell/scripts/run_checks.sh` invocation, strict read-only behaviour rules (never edit files, never run `Install-Module`, never run `git`), and final `## Output Constraints` JSON schema (`syntax_results`, `analyzer_findings`, `test_results`, `recommendations`, `blocking_issues`).
3. Validate with `scripts/validate_agent.py`.

**Validation:**
```bash
VENV_DIR=$(mktemp -d) && python3 -m venv --system-site-packages "$VENV_DIR" && ("$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml) && "$VENV_DIR/bin/python3" scripts/validate_agent.py agent_personas/qa-runner-powershell.md; rc=$?; rm -rf "$VENV_DIR"; exit $rc
```
Expected: exit 0.

**Gate:** `V35-07` (`EC-35-C3`)
**Task record:** Verified 2026-12-24 — `agent_personas/qa-runner-powershell.md` created; `scripts/validate_agent.py` exited 0 (`V35-07` PASS for both new QA personas).

---

## Workstream D — Tooling, Mode, CI Parity Gates & Docs Sync

### T35-09 — Update `scripts/release.sh`, `install.sh` & `install.ps1` Defaults to `github.com/jflopez08/sdd-workflower-agent`

- [x] **Complete**

**Objective:** Close Phase 34 Carryover #1 (`scripts/release.sh` host default & `--dry-run` flag) and align `install.sh` / `install.ps1` defaults to the public GitHub repository `https://github.com/jflopez08/sdd-workflower-agent` while preserving GHE overrides.

**Expected changes:**
- `scripts/release.sh` (modified — default `GH_HOST=github.com`, `--dry-run` / `--help` CLI flags)
- `install.sh` (modified — default `GH_HOST=github.com`, `REPO=jflopez08/sdd-workflower-agent`, optional `GH_TOKEN` help text)
- `install.ps1` (modified — default `GH_HOST=github.com`, `REPO=jflopez08/sdd-workflower-agent`, optional `GH_TOKEN` help text)

**Dependencies:** `T35-01`

**Implementation Steps:**
1. Update `scripts/release.sh`:
   - Change `GH_HOST="${GH_HOST:-github.ibm.com}"` → `GH_HOST="${GH_HOST:-github.com}"`.
   - Parse CLI flags (`--dry-run`, `-h|--help`, positional `<version>` in any order) while keeping `DRY_RUN=true` backward compatibility.
   - Update usage comments and verify `bash -n scripts/release.sh`.
2. Update `install.sh`:
   - Change `GH_HOST="${GH_HOST:-github.ibm.com}"` → `GH_HOST="${GH_HOST:-github.com}"` and `REPO="${REPO:-jfls/sdd-workflower-agent}"` → `REPO="${REPO:-jflopez08/sdd-workflower-agent}"`.
   - Update header comments and `show_help()` so `GH_TOKEN` is described as optional for public GitHub (required for private repos/GHE or avoiding rate limits), keeping `GH_HOST` and `REPO` overrides documented.
3. Update `install.ps1`:
   - Change `$GheHost` default from `"github.ibm.com"` to `"github.com"` and `$Repo` default from `"jfls/sdd-workflower-agent"` to `"jflopez08/sdd-workflower-agent"`.
   - Update header comments and `Show-Help` text identically to `install.sh`.

**Validation:**
```bash
bash -n scripts/release.sh install.sh
grep -q 'GH_HOST="${GH_HOST:-github.com}"' scripts/release.sh install.sh
grep -q 'REPO="${REPO:-jflopez08/sdd-workflower-agent}"' install.sh
grep -q '"github.com"' install.ps1 && grep -q '"jflopez08/sdd-workflower-agent"' install.ps1
./scripts/release.sh --help
```
Expected: exit 0 on all checks; `--dry-run` appears in `--help` output.

**Gate:** `V35-08` (`EC-35-D1`)
**Task record:** Verified 2026-12-24 — `bash -n` OK, `github.com` & `jflopez08/sdd-workflower-agent` defaults set, zero `jfls/`/`github.ibm.com`, `release.sh --help` exit 0 (`V35-08` PASS).

---

### T35-10 — Update `modes/sdd-workflower.yaml` (23 Skills, 17 `allowedSubagents:`, Bash/PS QA & Stage 5 Split)

- [x] **Complete**

**Objective:** Wire `task-review`, `qa-bash`, `qa-powershell`, `qa-runner-bash`, and `qa-runner-powershell` into `modes/sdd-workflower.yaml` with exact `17/17` `allowedSubagents:` parity.

**Expected changes:**
- `modes/sdd-workflower.yaml` (modified)

**Dependencies:** `T35-04`, `T35-07`, `T35-08`

**Implementation Steps:**
1. Update `**SDD LIFECYCLE SKILLS (20):**` → `**SDD LIFECYCLE SKILLS (23):**`: add `task-review`, `qa-bash`, `qa-powershell`, and update `task-merge` description to merge-only with pre-merge guardrails.
2. Add PR review and Bash/PowerShell QA trigger phrases to `whenToUse` (e.g., `"review the PR"`, `"run shellcheck"`, `"write bats tests"`, `"run PSScriptAnalyzer"`, `"write Pester tests"`).
3. Add `qa-runner-bash` and `qa-runner-powershell` to `allowedSubagents:` (17 entries, flat multi-line YAML block-list, alphabetical).
4. Wire `qa-runner-bash` and `qa-runner-powershell` into **Code and Configuration Review Workflow** and **Workflow 3 Stage 2** alongside `qa-runner-{go,python,rust}` (triggered via dynamic project discovery `D-22`).
5. Update **Workflow 3 Stage 5** (and corresponding Complete Flow Example) so `task-reviewer` runs read-only review via `task-review`, followed by Confirmation Gate 3 (`C-17`) and parent-mode merge via `task-merge`.
6. Verify YAML parse, `17/17` `allowedSubagents:` parity, and `17/17` `customInstructions` coverage via PyYAML.

**Validation:**
```bash
VENV_DIR=$(mktemp -d) && python3 -m venv --system-site-packages "$VENV_DIR" && ("$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml) && "$VENV_DIR/bin/python3" - <<'PY'
import glob, os, yaml
mode = yaml.safe_load(open("modes/sdd-workflower.yaml"))["customModes"][0]
allowed = set(mode["allowedSubagents"])
personas = {os.path.splitext(os.path.basename(p))[0] for p in glob.glob("agent_personas/*.md") if not p.endswith("AGENTS.md")}
assert allowed == personas and len(allowed) == 17, (len(allowed), allowed ^ personas)
ci = mode["customInstructions"]
missing = [p for p in sorted(personas) if p not in ci]
assert not missing, f"Missing in customInstructions: {missing}"
print("OK: 17/17 allowedSubagents & customInstructions parity")
PY
rc=$?; rm -rf "$VENV_DIR"; exit $rc
```
Expected: `OK: 17/17 allowedSubagents & customInstructions parity` and exit 0.

**Gate:** `V35-09` (`EC-35-D2`)
**Task record:** Verified 2026-12-24 — `modes/sdd-workflower.yaml` updated (`23` skills, `17/17` `allowedSubagents:` & `customInstructions` parity PASS, Stage 2 & Stage 5 updated) (`V35-09` PASS).

---

### T35-11 — Promote CI Parity Gates & Add `install.ps1` `pwsh` AST Syntax Check

- [x] **Complete**

**Objective:** Close Phase 34 Carryover items #2 and #3 by promoting `rules/sdd-rules.md` prefix checking, `modes/sdd-workflower.yaml` `allowedSubagents:` parity checking, and `install.ps1` `pwsh` AST syntax checking into the CI scripts and GitHub Actions workflows.

**Expected changes:**
- `scripts/ci-lint.sh` (modified — Pass 4: `rules/sdd-rules.md` `- (Letter-##)` prefix check & zero stray numbered rule files)
- `scripts/ci-validate-personas.sh` (modified — Check 4: `modes/sdd-workflower.yaml` `allowedSubagents:` 1:1 parity & `customInstructions` coverage)
- `scripts/ci-test.sh` (modified — include `install.sh` in `bash -n` and add conditional `pwsh` AST syntax check for `install.ps1`)
- `.github/workflows/skill-lint.yml` (modified — expand `paths:` for `rules/**`, `modes/sdd-workflower.yaml`, `install.sh`, `install.ps1`; add `pwsh` AST syntax check step for `install.ps1`)
- `.github/workflows/agent-persona-lint.yml` (modified — add `modes/sdd-workflower.yaml` to `paths:`)

**Dependencies:** `T35-09`, `T35-10`

**Implementation Steps:**
1. Add Pass 4 to `scripts/ci-lint.sh`: verify `rules/sdd-rules.md` exists, no stray `rules/[0-9][0-9]-*.md` files exist, every rule bullet matches `^- \([CSTD]-[0-9]{2}\) `, and zero lines end with trailing suffix ` \([CSTD]-[0-9]{2}\)$`.
2. Add Check 4 to `scripts/ci-validate-personas.sh`: parse `modes/sdd-workflower.yaml` via PyYAML (reusing its temp venv), assert `allowedSubagents:` equals the exact set of `agent_personas/*.md` stems (excluding `AGENTS.md`), and assert every persona name appears in `customInstructions`.
3. Update `scripts/ci-test.sh` `run_syntax`: check `install.sh` with `bash -n` alongside `scripts/*.sh`; if `command -v pwsh` succeeds, parse `install.ps1` using `[System.Management.Automation.Language.Parser]::ParseFile` and fail on any parse errors (otherwise log a `[WARN]` noting `pwsh` is not installed locally and is enforced in GitHub Actions).
4. Update `.github/workflows/skill-lint.yml` (expand `paths:` and add a `Run PowerShell AST syntax check on install.ps1` step invoking `pwsh -NoProfile -Command ...`) and `.github/workflows/agent-persona-lint.yml` (add `modes/sdd-workflower.yaml` to `paths:`).
5. Validate YAML syntax of both workflow files and run `ci-lint.sh`, `ci-validate-personas.sh`, and `ci-test.sh all`.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
VENV_DIR=$(mktemp -d) && python3 -m venv --system-site-packages "$VENV_DIR" && ("$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml) && "$VENV_DIR/bin/python3" -c "import yaml; [yaml.safe_load(open(p)) for p in ('.github/workflows/skill-lint.yml', '.github/workflows/agent-persona-lint.yml')]; print('Workflows OK')"; rc=$?; rm -rf "$VENV_DIR"; exit $rc
```
Expected: exit 0 on all checks; `Workflows OK`.

**Gate:** `V35-10` (`EC-35-D3`)
**Task record:** Verified 2026-12-24 — `ci-lint.sh` (`23/23` skills, `8/8` phase specs, `95` rules), `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`), `ci-test.sh all` (`21/21` unit tests, `12/12` shell syntax, `pwsh` warn), workflow YAML OK (`V35-10` PASS).

---

### T35-12 — Synchronize Scoped `AGENTS.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md` & `specs/spec-index.md`

- [x] **Complete**

**Objective:** Bring all user-facing docs, scoped `AGENTS.md` files (§9.3), and `specs/spec-index.md` into full alignment with 23 skills, 17 personas, public GitHub `https://github.com/jflopez08/sdd-workflower-agent` installation, and new CI/release capabilities.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md` (modified)
- `docs/INSTALL.md` (modified — public `https://github.com/jflopez08/sdd-workflower-agent` & `raw.githubusercontent.com` quick-start, optional `GH_TOKEN`, GHE override notes, 23 skills, 17 personas)
- `docs/ARCHITECTURE.md` (modified — 23 skills, 17 personas, `task-review`/`task-merge` split, `qa-bash`/`qa-powershell`, CI parity gates)
- `README.md` (modified — 23 skills, 17 personas, installation quick-start pointing to `https://github.com/jflopez08/sdd-workflower-agent`, keeping current version `1.28.0` until `T35-15`)
- `specs/spec-index.md` (modified — `SPEC-188`–`SPEC-194` marked `Implemented`)

**Dependencies:** `T35-02`, `T35-11`

**Implementation Steps:**
1. Update `docs/INSTALL.md`: replace `github.ibm.com/jfls/sdd-workflower-agent` defaults and `raw.github.ibm.com` URLs with `https://github.com/jflopez08/sdd-workflower-agent` and `https://raw.githubusercontent.com/jflopez08/sdd-workflower-agent/main/install.{sh,ps1}`; explain that `GH_TOKEN` is optional for public GitHub and document `GH_HOST` / `REPO` / `GH_TOKEN` env overrides for GitHub Enterprise / private forks; update installed skill table to **23 skills** and agents count to **17**.
2. Update `README.md`: update Quick Reference (`23` skills, `17` personas — keep version `1.28.0` until `T35-15`), add `task-review`, `qa-bash`, `qa-powershell` to Skill Inventory, add `qa-runner-bash` and `qa-runner-powershell` to Agent Personas, add concise Installation Quick Start referencing `https://github.com/jflopez08/sdd-workflower-agent` and `docs/INSTALL.md`, and update Project Layout tree.
3. Update `docs/ARCHITECTURE.md` and scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`) for 23 skills, 17 personas, `release.sh --dry-run`, and CI parity gates.
4. Update `specs/spec-index.md` to mark `SPEC-188`–`SPEC-194` `Implemented`.

**Validation:**
```bash
grep -q "jflopez08/sdd-workflower-agent" docs/INSTALL.md README.md
grep -q "task-review" README.md docs/ARCHITECTURE.md docs/INSTALL.md skills/AGENTS.md
grep -q "qa-bash" README.md docs/ARCHITECTURE.md docs/INSTALL.md skills/AGENTS.md
grep -q "qa-powershell" README.md docs/ARCHITECTURE.md docs/INSTALL.md skills/AGENTS.md
grep -q "qa-runner-bash" README.md docs/ARCHITECTURE.md agent_personas/AGENTS.md
grep -q "qa-runner-powershell" README.md docs/ARCHITECTURE.md agent_personas/AGENTS.md
! grep -q "jfls/sdd-workflower-agent" docs/INSTALL.md README.md install.sh install.ps1
```
Expected: exit 0 on all checks.

**Gate:** `V35-11` (`EC-35-D4`)
**Task record:** Verified 2026-12-24 — 8 doc/AGENTS/spec-index files synced (`23` skills, `17` personas, `jflopez08/sdd-workflower-agent`, zero `jfls/`, `SPEC-188`–`194` `Implemented`) (`V35-11` PASS).

---

## Workstream E — Validation & Quality Gates

### T35-13 — Full CI Suite, Installer Dry Run, `release.sh --dry-run`, Line-Count & Frozen-History Audit

- [x] **Complete**

**Objective:** Run every automated CI, installer, release dry-run, line-limit, and frozen-history check prior to recording pre-tag validation gates.

**Expected changes:**
- None (read-only verification run; fix any regressions if found)

**Dependencies:** `T35-12`

**Implementation Steps:**
1. Run `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, and `./scripts/ci-validate-personas.sh` — confirm `23/23` skills, `17/17` personas, `allowedSubagents:` parity, and `rules/sdd-rules.md` prefix checks all exit 0.
2. Run `bash install.sh --dry-run` (confirm `23` skills, `17` personas, `1` rule file, `github.com/jflopez08/sdd-workflower-agent`).
3. Verify `./scripts/release.sh --dry-run 1.29.0` parses `--dry-run` cleanly and targets `GH_HOST=github.com`.
4. Check `wc -l specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md` (both `<= 1000`) and verify `git diff --name-status 069f7e7 -- specs/phases/phase-01 specs/phases/phase-34 phase-file-examples` is empty.

**Validation:**
```bash
./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh
bash install.sh --dry-run | grep -E "skills|agent|jflopez08"
wc -l specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md
```
Expected: all CI scripts exit 0; line counts `<= 1000`; zero frozen-phase diffs.

**Gate:** `V35-12`, `V35-13` (`EC-35-E1`, `EC-35-E2`)
**Task record:** Verified 2026-12-24 — `ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh` all exit 0 (`23/23` skills, `17/17` personas, `95` rules, `Mode-parity: PASS`, `21/21` unit tests, `12/12` syntax); `install.sh --dry-run` (`23/17/1`, `jflopez08`); `release.sh --dry-run 1.29.0` exit 0 (`GH_HOST=github.com`); `plan.md` `169L` / `tasks.md` `639L` (`<= 1000`); frozen diff empty (`V35-12` PASS; `V35-13` pending risk closure in `T35-14`).

---

### T35-14 — Record Pre-Tag Gates `V35-01`–`V35-13` & Mitigate `RSK-P35-*`

- [x] **Complete**

**Objective:** Record verified evidence for all 13 pre-tag gates in `specs/phases/phase-35/validation.md` and transition `RSK-P35-01`–`RSK-P35-06` to `🟢 Mitigated`.

**Expected changes:**
- `specs/phases/phase-35/validation.md` (modified — `V35-01`–`V35-13` marked `✅ PASS`, Evidence Section & summary counts updated)
- `specs/risk-register.md` (modified — `RSK-P35-01`–`RSK-P35-06` → `🟢 Mitigated`)

**Dependencies:** `T35-13`

**Implementation Steps:**
1. Run `date +%Y-%m-%d`.
2. Update `specs/phases/phase-35/validation.md`: mark `V35-01`–`V35-13` `✅ PASS (YYYY-MM-DD)`, populate `## Evidence Section` with `re-run` / `cited` entries, and update the top counter (`13 of 16 gates passed (13 pre-tag passed, 3 release pending)`) and `## Gate Coverage Summary`.
3. Update `RSK-P35-01`–`RSK-P35-06` to `🟢 Mitigated` in `specs/risk-register.md` and confirm zero open `🔴` risks remain.

**Validation:**
```bash
test "$(grep -E '^\| V35-' specs/phases/phase-35/validation.md | grep -c '✅ PAS[S]')" -eq 13
test "$(grep -c '🔴 Open' specs/risk-register.md)" -eq 0
```
Expected: exit 0.

**Gate:** `V35-13` (`EC-35-E2`)
**Task record:** Verified 2026-12-24 — `V35-01`–`V35-13` (`13/13` pre-tag) marked `✅ PASS` with `cited`/`re-run` evidence in `validation.md`; `RSK-P35-01`–`06` transitioned to `🟢 Mitigated` (`0` open `🔴` risk data rows).

---

## Workstream F — Release `v1.29.0` & Freeze-in-Place Closeout

### T35-15 — Bump `VERSION` to `1.29.0`, Sync 23 Skills, Update `CHANGELOG.md` & `RELEASE_NOTES.md`, Dry-Run Release

- [x] **Complete**

**Objective:** Prepare release `v1.29.0` (`1.28.0` → `1.29.0`, MINOR) and rehearse the release pipeline using the new `--dry-run` CLI flag.

**Expected changes:**
- `VERSION` (modified — `1.29.0`)
- `skills/*/SKILL.md` (all 23 synced to `"1.29.0"`)
- `README.md` (modified — Current Version `1.29.0`)
- `CHANGELOG.md` (modified — `[v1.29.0]` entry with `date +%Y-%m-%d`)
- `release-notes/RELEASE_NOTES.md` (created/updated)

**Dependencies:** `T35-14`

**Implementation Steps:**
1. Confirm all 13 pre-tag gates in `specs/phases/phase-35/validation.md` are `✅ PASS`.
2. Run `date +%Y-%m-%d`, write `1.29.0` to `VERSION`, run `./scripts/sync-skill-versions.sh`, and update `README.md` Current Version to `1.29.0`.
3. Update `CHANGELOG.md` (`[v1.29.0]`) and draft `release-notes/RELEASE_NOTES.md` summarizing the `task-review`/`task-merge` split, `qa-bash`/`qa-powershell` skills & personas, CI parity gates & `pwsh` AST check, `release.sh --dry-run`, and `github.com/jflopez08/sdd-workflower-agent` default repo migration.
4. Run `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, `./scripts/ci-validate-personas.sh`, and `./scripts/release.sh --dry-run 1.29.0`.

**Validation:**
```bash
test "$(cat VERSION | tr -d '[:space:]')" = "1.29.0"
test "$(grep -h '^  version: "1.29.0"$' skills/*/SKILL.md | wc -l | tr -d '[:space:]')" -eq 23
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -q "\[v1.29.0\]" CHANGELOG.md
./scripts/release.sh --dry-run 1.29.0
```
Expected: exit 0 on all checks.

**Gate:** `V35-14`, `V35-15` (`EC-35-F1`, `EC-35-F2`)
**Task record:** Verified 2026-12-24 — `VERSION` `1.29.0`, `23/23` `SKILL.md` synced, `README.md` `1.29.0`, `CHANGELOG.md` `[v1.29.0]`, `validate-changelog.sh` OK, CI suites & `release.sh --dry-run 1.29.0` exit 0.

---

### T35-16 — Merge Release PR, Publish Tag `v1.29.0` & GitHub Release, Close `V35-14`–`V35-16`, Freeze Phase 35 & Write `notes.md`

- [x] **Complete**

**Objective:** Land the release PR after all GitHub Actions checks (including `pwsh` AST syntax check on `install.ps1`) pass, publish tag `v1.29.0` and its GitHub release, close release gates, and freeze Phase 35 in place.

**Expected changes:**
- Git tag `v1.29.0` & GitHub Release `v1.29.0`
- `specs/phases/phase-35/{plan.md,tasks.md,validation.md}` (status updated to `🔒 Frozen`; `V35-14`–`V35-16` marked `✅ PASS`)
- `specs/phases/phase-35/notes.md` (created — 7-section retrospective)
- `specs/plan.md` & `specs/phases/README.md` (Phase 35 marked `✅ Complete`)

**Dependencies:** `T35-15`

**Implementation Steps:**
1. Open/verify release PR, confirm all GitHub Actions checks pass (`Skill Lint` incl. `pwsh` AST check, `Agent Persona Lint`, `Skill Eval`), and merge into `main` behind Confirmation Gate `C-17`.
2. Behind Confirmation Gate `C-18`, run `./scripts/release.sh 1.29.0` (or tag/push + `gh release create v1.29.0`) and verify the published release on `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.29.0`.
3. Run `date +%Y-%m-%d`, mark `V35-14`–`V35-16` `✅ PASS` in `specs/phases/phase-35/validation.md` (`16 of 16 gates passed`), freeze `specs/phases/phase-35/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-35/notes.md`, and mark Phase 35 `✅ Complete` in `specs/plan.md` and `specs/phases/README.md`.

**Validation:**
```bash
git tag -l v1.29.0 | grep -q "^v1.29.0$"
test -s specs/phases/phase-35/notes.md
test "$(grep -E '^\| V35-' specs/phases/phase-35/validation.md | grep -c '✅ PAS[S]')" -eq 16
grep -c "Status:.*🔒 Frozen" specs/phases/phase-35/plan.md specs/phases/phase-35/tasks.md specs/phases/phase-35/validation.md
```
Expected: tag `v1.29.0` exists, `notes.md` non-empty, `16/16` gates passed, all 3 files `🔒 Frozen`.

**Gate:** `V35-14`, `V35-15`, `V35-16` (`EC-35-F1`, `EC-35-F2`, `EC-35-F3`)
**Task record:** Verified 2026-12-24 — PR #28 CI green (incl. pwsh AST check) & rebase-merged (ce7f70c); tag v1.29.0 & GH release published; 16/16 gates PASS; Phase 35 frozen & notes.md created.
