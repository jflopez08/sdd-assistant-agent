# Current Tasks — sdd-assistant-agent (transitioning from sdd-workflower-agent)

**Phase:** 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand

**Version:** 1.29.0 → 1.30.0

**Target Release:** `v1.30.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-36/tasks.md` and is never moved on phase rotation. At Phase 36 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-35/tasks.md`](../phase-35/tasks.md). Never modify frozen phase directories.

---

## Phase 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand

### Overview

Phase 36 delivers four major changes plus Phase 35's single carryover fix, targeting **`v1.30.0`**
(`1.29.0` → `1.30.0`, MINOR): (1) workspace-scoped installation (`--workspace` / `-Workspace`
installing into `<project>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with
workspace-first rule resolution and `--clean` migration); (2) repository-wide Apache License 2.0
unification via a canonical root `LICENSE` while keeping `skills/skill-creator/LICENSE.txt` only;
(3) renaming `skills/github-cli/` → `skills/gh-cli-workflows/` and enhancing it with `templates/`,
`scripts/` (+ offline tests), `evals/`, `eval-viewer/`, and TOC-compliant `references/` following
`skills/git-workflows/`; (4) rebranding from `SDD Workflower` / `sdd-workflower-agent` /
`sdd-workflower` to **`SDD Assistant`** / **`sdd-assistant-agent`** (`jflopez08/sdd-assistant-agent`)
/ mode slug **`sdd-assistant`** (`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`); and (5)
closing Phase 35 Carryover #1 (`scripts/release.sh` `run_sync --dry-run` propagation) and
synchronizing all living `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md`
files. Net totals remain **23 skills**, **17 agent personas**, and **1 rule file** (`95` rules).

**Workstreams:**
- **A — Governance Decisions, License Unification & Constitution:** 3 tasks (`T36-01`–`T36-03`)
- **B — `github-cli` → `gh-cli-workflows` Rename & Enhancement:** 3 tasks (`T36-04`–`T36-06`)
- **C — `SDD Workflower` → `SDD Assistant` Rebrand & Carryover Fix:** 2 tasks (`T36-07`–`T36-08`)
- **D — Workspace-Scoped Installation, `--clean` Migration & Full Docs Sync:** 3 tasks (`T36-09`–`T36-11`)
- **E — Validation & Quality Gates:** 2 tasks (`T36-12`–`T36-13`)
- **F — Release `v1.30.0` & Freeze-in-Place Closeout:** 2 tasks (`T36-14`–`T36-15`)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, ascending; ties sorted by task ID).
No task depends on a task appearing below it. Mark `[x]` only after implementation and the
task's Validation block pass (Rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T36-01 | Record `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, and `SPEC-195`–`SPEC-202` | A | — | [x] |
| T36-02 | Unify repository under Apache License 2.0 (add root `LICENSE`, remove `skills/subagent-creator/LICENSE.txt`, keep `skills/skill-creator/LICENSE.txt`) | A | T36-01 | [x] |
| T36-03 | Amend `specs/constitution.md` (v1.20 → v1.21) and update `specs/requirements.md` for `SDD Assistant`, `gh-cli-workflows`, workspace install & `LICENSE` | A | T36-01 | [x] |
| T36-04 | Rename `skills/github-cli/` → `skills/gh-cli-workflows/` and rewrite `SKILL.md` & `README.md` following `git-workflows` format | B | T36-01 | [x] |
| T36-05 | Enhance `skills/gh-cli-workflows/` with `references/` TOCs, `templates/`, `scripts/` (+ tests), `evals/`, and `eval-viewer/` mirroring `git-workflows` | B | T36-04 | [x] |
| T36-06 | Migrate `agent_personas/gh-workflows-runner.md` and all active `skills/` from `github-cli` to `gh-cli-workflows` | B | T36-04 | [x] |
| T36-07 | Rename `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, workspace-first rule resolution) and rebrand `rules/sdd-rules.md` | C | T36-04 | [x] |
| T36-08 | Rebrand `scripts/`, `.github/workflows/`, `templates/modes/`, and remaining active `skills/` to `sdd-assistant` + fix `release.sh` `run_sync --dry-run` | C | T36-06, T36-07 | [x] |
| T36-09 | Implement `--workspace`/`-w` installation, `sdd-assistant-agent` defaults, and `--clean` v1.30.0 migration in `install.sh` | D | T36-07 | [x] |
| T36-10 | Implement `-Workspace` installation, `sdd-assistant-agent` defaults, and `-Clean` v1.30.0 migration in `install.ps1` | D | T36-07 | [x] |
| T36-11 | Synchronize living `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files | D | T36-02, T36-03, T36-05, T36-08, T36-09, T36-10 | [x] |
| T36-12 | Run full CI suite, end-to-end workspace install & `--clean` test, `release.sh --dry-run`, rename/license/line-count/frozen-history audits | E | T36-11 | [x] |
| T36-13 | Record pre-tag gates `V36-01`–`V36-12` in `specs/phases/phase-36/validation.md` and mitigate `RSK-P36-01`–`RSK-P36-06` | E | T36-12 | [x] |
| T36-14 | Bump `VERSION` to `1.30.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | T36-13 | [x] |
| T36-15 | Merge release PR, publish tag `v1.30.0` & GitHub release, close `V36-13`–`V36-15`, freeze Phase 36 & write `notes.md` | F | T36-14 | [x] |

**Parallel opportunities:** Tier 1 (`T36-02`, `T36-03`, `T36-04`), Tier 2 (`T36-05`, `T36-06`,
`T36-07`), and Tier 3 (`T36-08`, `T36-09`, `T36-10`) operate on disjoint file sets and can run
in parallel once their direct prerequisites complete.

**Conventions for every task:**
- Branch per task (`feature/<task-id-lowercase>`) or branch-per-phase (`phase/36-workspace-install-sdd-assistant`). Baseline commit: `a15b783`.
- Activate `skill-creator` (`specs/constitution.md` §7.5) before creating or editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6) before creating or editing any file under `agent_personas/`.
- Keep `specs/phases/phase-36/plan.md` and `tasks.md` ≤ 1,000 lines (§2.6); never modify frozen `specs/phases/phase-01/`–`phase-35/`, `phase-file-examples/`, `phase-planning-prompts/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` before writing any dated content (Rule C-05); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Decisions, License Unification & Constitution

### T36-01 — Record `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, and `SPEC-195`–`SPEC-202`

- [x] **Complete**

**Objective:** Lock all Phase 36 architectural decisions, risks, and capability spec entries in the repo-wide governance registers before modifying code, skills, mode, or docs.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P36-01` through `DEC-P36-06`)
- `specs/risk-register.md` (modified — add `RSK-P36-01` through `RSK-P36-06`)
- `specs/spec-index.md` (modified — add `SPEC-195` through `SPEC-202` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and append `DEC-P36-01`–`DEC-P36-06` to `specs/decisions.md` (append-only):
   - `DEC-P36-01`: Workspace-scoped installation (`--workspace`/`-w` in `install.sh`, `-Workspace` in `install.ps1`) targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with mode-scoped rules (not workspace-wide `.bob/rules/`), workspace-first rule/agent resolution, and backup/trust guidance.
   - `DEC-P36-02`: Repository-wide Apache License 2.0 unification via canonical root `LICENSE`, retaining `skills/skill-creator/LICENSE.txt` only (for Apache 2.0 §4(a) standalone packaging) and deleting duplicate `skills/subagent-creator/LICENSE.txt`.
   - `DEC-P36-03`: Rename `skills/github-cli/` → `skills/gh-cli-workflows/` and enhance structure/content following `skills/git-workflows/` (`SKILL.md`, `README.md`, TOC-compliant `references/`, `templates/`, `scripts/` + tests, `evals/`, `eval-viewer/`).
   - `DEC-P36-04`: Rebrand from `SDD Workflower` / `sdd-workflower-agent` / `sdd-workflower` to `SDD Assistant` / `sdd-assistant-agent` (`jflopez08/sdd-assistant-agent`) / mode slug `sdd-assistant` (`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`), preserving frozen historical snapshots untouched and retiring legacy artifacts via `--clean`/`-Clean`.
   - `DEC-P36-05`: Propagate `--dry-run` in `scripts/release.sh` `run_sync` when `DRY_RUN=true` (Phase 35 Carryover #1).
   - `DEC-P36-06`: `MINOR` release `v1.30.0` (`1.29.0` → `1.30.0`; `23` skills, `17` personas, `1` rule file, `1` mode `sdd-assistant`).
2. Add `RSK-P36-01`–`RSK-P36-06` to `specs/risk-register.md` (incomplete rename breaking CI/installers; stale global rules or `.bob/rules/` mode leakage in workspace installs; backup `.bak.*` Git clutter in workspace repos; breaking upgrades for existing `sdd-workflower`/`github-cli` users; accidental edits to frozen historical snapshots; `gh-cli-workflows` exceeding 500 lines or failing skill/test validation).
3. Register `SPEC-195`–`SPEC-202` as `Planned` in `specs/spec-index.md`.

**Validation:**
```bash
grep -c "^## DEC-P36-" specs/decisions.md
grep -c "^| RSK-P36-" specs/risk-register.md
grep -cE "^\| SPEC-(19[5-9]|20[0-2]) " specs/spec-index.md
```
Expected: `6`, `6`, `8` (zero historical entries deleted).

**Gate:** `V36-01` (`EC-36-A1`)

**Task record:** 2026-12-24 — Appended `DEC-P36-01`–`DEC-P36-06` to `specs/decisions.md`, added `RSK-P36-01`–`RSK-P36-06` & `V-RSK-P36-01`–`06` to `specs/risk-register.md` (v2.3), and registered `SPEC-195`–`SPEC-202` as `Planned` in `specs/spec-index.md` (v6.0). Verified counts: `6`, `6`, `8` with zero historical deletions.

---

### T36-02 — Unify Repository Under Apache License 2.0

- [x] **Complete**

**Objective:** Add a canonical Apache License 2.0 `LICENSE` file at repository root while keeping `skills/skill-creator/LICENSE.txt` only and removing the duplicate `skills/subagent-creator/LICENSE.txt`.

**Expected changes:**
- `LICENSE` (created — Apache License 2.0 full text)
- `skills/subagent-creator/LICENSE.txt` (removed via `git rm`)

**Dependencies:** `T36-01`

**Implementation Steps:**
1. Create root `LICENSE` containing the canonical Apache License, Version 2.0 text (matching `skills/skill-creator/LICENSE.txt` cleanly with trailing newline).
2. Remove `skills/subagent-creator/LICENSE.txt` via `git rm skills/subagent-creator/LICENSE.txt` (consult `skill-creator` §7.5 if needed; ensure `skills/subagent-creator` still passes `scripts/validate-skill.sh`).
3. Verify `skills/skill-creator/LICENSE.txt` remains intact and no other license files exist.

**Validation:**
```bash
test -f LICENSE
test -f skills/skill-creator/LICENSE.txt
test ! -f skills/subagent-creator/LICENSE.txt
grep -q "Apache License" LICENSE && grep -q "Version 2.0" LICENSE
find . -maxdepth 3 -iname '*license*' -not -path './.git/*' | sort
./scripts/validate-skill.sh skills/subagent-creator
```
Expected: exit 0; `find` lists exactly `./LICENSE` and `./skills/skill-creator/LICENSE.txt`.

**Gate:** `V36-02` (`EC-36-A2`)

**Task record:** 2026-12-24 — Added canonical Apache 2.0 root `LICENSE`, removed duplicate `skills/subagent-creator/LICENSE.txt`, and retained `skills/skill-creator/LICENSE.txt`. Verified `find` returns exactly 2 license files and `validate-skill.sh skills/subagent-creator` exits `PASS: subagent-creator`.

---

### T36-03 — Amend `specs/constitution.md` (v1.20 → v1.21) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Update the project's normative constitution and living requirements document to reflect `SDD Assistant` / `sdd-assistant-agent`, `gh-cli-workflows`, workspace-scoped installation, `modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, and root `LICENSE`.

**Expected changes:**
- `specs/constitution.md` (modified — title, §1.3, §1.4, §2.2, §2.5, §7.5, §7.6, §9.3, Version History `1.21`)
- `specs/requirements.md` (modified — brand/repo identity, workspace install requirement, Apache 2.0 license, `gh-cli-workflows`)

**Dependencies:** `T36-01`

**Implementation Steps:**
1. Read `specs/constitution.md` and update:
   - Title & repository references to `sdd-assistant Agent for Bob` (`sdd-assistant-agent`).
   - §1.3, §2.2, and §7.5 managed directories list: replace `skills/github-cli/` with `skills/gh-cli-workflows/` (23 active skills).
   - §1.4 Install Scripts: codify `--workspace <path>` / `-Workspace <path>` workspace-scoped installation (`<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`) and `--clean` / `-Clean` retirement of `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries.
   - §2.5 Rule File Naming Convention: update install target to `rules-sdd-assistant/` (workspace-first `.bob/rules-sdd-assistant/sdd-rules.md`, global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`).
   - §7.6 Agent Personas Directory: update mode reference to `modes/sdd-assistant.yaml`.
   - §9.3 `AGENTS.md` Update Policy: include root `LICENSE` as a governed top-level entry point.
   - Run `date +%Y-%m-%d` and append Version History entry `1.21` (`Phase 36 — v1.30.0`).
2. Read `specs/requirements.md` and update repo/bundle identity (`SDD Assistant` / `sdd-assistant-agent`), `github-cli` → `gh-cli-workflows`, add workspace-scoped installation requirement, and note Apache 2.0 licensing.

**Validation:**
```bash
grep -q "1.21" specs/constitution.md
grep -q "skills/gh-cli-workflows/" specs/constitution.md
grep -q "modes/sdd-assistant.yaml" specs/constitution.md
grep -q "rules-sdd-assistant" specs/constitution.md
! grep -q "skills/github-cli/" specs/constitution.md
grep -q "gh-cli-workflows" specs/requirements.md
! grep -q "github-cli" specs/requirements.md
```
Expected: exit 0 on all checks.

**Gate:** `V36-03` (`EC-36-A3`)

**Task record:** 2026-12-24 — Amended `specs/constitution.md` (v1.20 → v1.21: `sdd-assistant`, `skills/gh-cli-workflows/`, §1.4 workspace install & `--clean`, §2.5 `rules-sdd-assistant/`, §7.6 `modes/sdd-assistant.yaml`, §9.3 root `LICENSE`) and updated `specs/requirements.md`. Verified all 7 grep checks exit 0.

---

## Workstream B — `github-cli` → `gh-cli-workflows` Rename & Enhancement

### T36-04 — Rename `skills/github-cli/` → `skills/gh-cli-workflows/` and Rewrite `SKILL.md` & `README.md`

- [x] **Complete**

**Objective:** Rename `skills/github-cli/` to `skills/gh-cli-workflows/` and restructure `SKILL.md` and `README.md` to mirror `skills/git-workflows/` format and workflow discipline.

**Expected changes:**
- `skills/github-cli/` → `skills/gh-cli-workflows/` (renamed via `git mv`)
- `skills/gh-cli-workflows/SKILL.md` (modified — `<= 500` lines, subagent-free, version `"1.29.0"` until `T36-14`)
- `skills/gh-cli-workflows/README.md` (modified — mirrors `skills/git-workflows/README.md`)

**Dependencies:** `T36-01`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and inspect `skills/git-workflows/{SKILL.md,README.md}` alongside `skills/github-cli/{SKILL.md,README.md}`.
2. Rename directory via `git mv skills/github-cli skills/gh-cli-workflows`.
3. Refactor `skills/gh-cli-workflows/SKILL.md`:
   - Frontmatter: `name: gh-cli-workflows`, `display_name: GitHub CLI Workflows`, `version: "1.29.0"`, inline single-line `description` without colons (`DEC-047`), updated `short_description` and `example_prompts`.
   - Body structure matching `skills/git-workflows/SKILL.md`: `## Workflow Selection` table, `## Use When` / `## Do Not Use When` / `## Routed From`, `## Operating Assumptions`, `## ⚠️ Mandatory Rules` (including `ask_followup_question`, destructive-operation confirmation gates, token secrecy `C-10`), `## Reference Files` table pointing to `references/*.md`, `templates/`, and `scripts/`, followed by structured workflows (**Workflow 1 — Pull Requests & Code Reviews**, **Workflow 2 — Issues, Labels & Backlog Triage**, **Workflow 3 — GitHub Actions & CI Inspection**, **Workflow 4 — Releases, Repositories & `gh api` Automation**).
   - Keep `SKILL.md` `<= 500` lines and strictly subagent-free (`DEC-P31-01`).
4. Rewrite `skills/gh-cli-workflows/README.md` mirroring `skills/git-workflows/README.md` (overview, workflows, directory structure, templates/scripts/evals usage, companion table using `sdd-assistant-agent` naming).

**Validation:**
```bash
test ! -d skills/github-cli
test -f skills/gh-cli-workflows/SKILL.md
grep -q '^name: gh-cli-workflows$' skills/gh-cli-workflows/SKILL.md
test "$(wc -l < skills/gh-cli-workflows/SKILL.md)" -le 500
! grep -q "github-cli" skills/gh-cli-workflows/SKILL.md skills/gh-cli-workflows/README.md
```
Expected: exit 0 on all checks.

**Gate:** `V36-04` (`EC-36-B1`)

**Task record:** 2026-12-24 — Renamed `skills/github-cli/` → `skills/gh-cli-workflows/` and rewrote `SKILL.md` (`343` lines, subagent-free, 4 structured workflows, `version: "1.29.0"`) and `README.md` (`127` lines) following `skills/git-workflows/`. Verified zero `github-cli` hits and `PASS: gh-cli-workflows`.

---

### T36-05 — Enhance `skills/gh-cli-workflows/` with `references/`, `templates/`, `scripts/`, `evals/`, and `eval-viewer/`

- [x] **Complete**

**Objective:** Bring `skills/gh-cli-workflows/` to full structural and tooling parity with `skills/git-workflows/` by adding `templates/`, `scripts/` (+ offline unit tests), `evals/`, `eval-viewer/`, and TOC-compliant `references/`.

**Expected changes:**
- `skills/gh-cli-workflows/references/{pull-requests.md,issues.md,repositories.md,workflows.md,releases.md,troubleshooting.md,README.md}` (updated/created, every `.md` with `## Contents` TOC)
- `skills/gh-cli-workflows/templates/{pr-body.md,pr-review-comment.md,issue-bug.md,issue-feature.md,release-notes.md}` (created)
- `skills/gh-cli-workflows/scripts/{check_gh_auth.sh,pr_status_summary.sh,test_gh_scripts.sh,validate_skill.py}` (created; `.sh` executable with `#!/usr/bin/env bash` & `set -euo pipefail`)
- `skills/gh-cli-workflows/evals/{evals.json,train.json}` (created)
- `skills/gh-cli-workflows/eval-viewer/{generate_review.py,viewer.html}` (created — mirroring `skills/git-workflows/eval-viewer/`)

**Dependencies:** `T36-04`

**Implementation Steps:**
1. Activate `use_skill("skill-creator")` (§7.5) and inspect `skills/git-workflows/{references,templates,scripts,evals,eval-viewer}/`.
2. Audit and enhance `skills/gh-cli-workflows/references/`: ensure `pull-requests.md`, `issues.md`, `repositories.md`, `workflows.md`, `troubleshooting.md`, new `releases.md` (covering `gh release`, tags, assets, `gh api`), and `README.md` all include `## Contents` TOCs and zero stale `github-cli` mentions.
3. Author `skills/gh-cli-workflows/templates/` (`pr-body.md`, `pr-review-comment.md`, `issue-bug.md`, `issue-feature.md`, `release-notes.md`).
4. Author `skills/gh-cli-workflows/scripts/`:
   - `check_gh_auth.sh`: read-only check verifying `gh` presence, `gh auth status`, and optional `--host` / `--repo` connectivity without ever printing tokens (`C-10`).
   - `pr_status_summary.sh`: read-only PR & CI status formatter accepting `--repo <owner/repo>` and `--state open|closed|all` via `gh pr list --json`.
   - `test_gh_scripts.sh`: offline unit tests stubbing `gh` on `PATH` so `scripts/ci-test.sh` exercises both scripts with zero network dependency.
   - `validate_skill.py`: local skill self-validator mirroring `skills/git-workflows/scripts/validate_skill.py`.
5. Author `skills/gh-cli-workflows/evals/{evals.json,train.json}` (covering PR, issue, workflow, release, and negative/local-git triggers) and `skills/gh-cli-workflows/eval-viewer/{generate_review.py,viewer.html}`.
6. Set `chmod +x` on `.sh` scripts and validate with `validate-skill.sh`, `bash -n`, and `test_gh_scripts.sh`.

**Validation:**
```bash
./scripts/validate-skill.sh skills/gh-cli-workflows
bash -n skills/gh-cli-workflows/scripts/check_gh_auth.sh skills/gh-cli-workflows/scripts/pr_status_summary.sh skills/gh-cli-workflows/scripts/test_gh_scripts.sh
bash skills/gh-cli-workflows/scripts/test_gh_scripts.sh
test -f skills/gh-cli-workflows/evals/evals.json && test -f skills/gh-cli-workflows/evals/train.json
test -f skills/gh-cli-workflows/eval-viewer/generate_review.py && test -f skills/gh-cli-workflows/eval-viewer/viewer.html
test -d skills/gh-cli-workflows/templates && test -f skills/gh-cli-workflows/references/releases.md
```
Expected: exit 0 on all checks.

**Gate:** `V36-05` (`EC-36-B2`)

**Task record:** 2026-12-24 — Added `references/releases.md`, fixed `references/{troubleshooting,README}.md` TOCs/links, created 5 `templates/`, 4 `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `test_gh_scripts.sh` 13/13 pass, `validate_skill.py`), `evals/{evals,train}.json`, and `eval-viewer/{generate_review.py,viewer.html}`. Verified `PASS: gh-cli-workflows`, zero `github-cli` hits across `agent_personas/` & `skills/`, and valid JSON/review viewer output.

---

### T36-06 — Migrate `agent_personas/gh-workflows-runner.md` & Active `skills/` References to `gh-cli-workflows`

- [x] **Complete**

**Objective:** Update the GitHub workflows runner persona and every active skill referencing `github-cli` to point cleanly to `gh-cli-workflows`.

**Expected changes:**
- `agent_personas/gh-workflows-runner.md` (modified — `use_skill("gh-cli-workflows")`, fix `reference/` → `references/`)
- Active `skills/` files referencing `github-cli`:
  - `skills/git-workflows/{SKILL.md,README.md,references/pull-requests.md}`
  - `skills/sdd-rotate-phase/{SKILL.md,README.md,references/phase-rotation-patterns.md}`
  - `skills/task-merge/{SKILL.md,README.md,evals/evals.json}`
  - Companion tables in `skills/{qa-bash,qa-go,qa-powershell,qa-python,qa-rust,release-prepare,release-publish,sdd-status,task-implement,task-verify}/README.md`

**Dependencies:** `T36-04`

**Implementation Steps:**
1. Activate `use_skill("subagent-creator")` (§7.6) and update `agent_personas/gh-workflows-runner.md`: replace every `github-cli` mention with `gh-cli-workflows` (`use_skill("gh-cli-workflows")`), fix `reference/` → `references/`, and validate via `scripts/validate_agent.py`.
2. Activate `use_skill("skill-creator")` (§7.5) and update every `github-cli` reference across all active `skills/` files listed above (and confirm via `grep -rn "github-cli" skills/ agent_personas/` that zero remain).
3. Validate affected skills with `scripts/validate-skill.sh`.

**Validation:**
```bash
grep -q 'use_skill("gh-cli-workflows")' agent_personas/gh-workflows-runner.md
! grep -rn "github-cli" agent_personas/ skills/
./scripts/validate-skill.sh skills/git-workflows && ./scripts/validate-skill.sh skills/sdd-rotate-phase && ./scripts/validate-skill.sh skills/task-merge
```
Expected: exit 0 on all checks (zero `github-cli` hits in `agent_personas/` or `skills/`).

**Gate:** `V36-06` (`EC-36-B3`)

**Task record:** 2026-12-24 — Migrated `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`, fixed `reference/` → `references/`) and 20 files under `skills/` (excluding `skills/gh-cli-workflows/`, owned by `T36-05`). Verified zero `github-cli` hits across `agent_personas/` and `skills/` (excl. `gh-cli-workflows/`), `validate_agent.py` valid, and `PASS:` for `git-workflows`, `sdd-rotate-phase`, and `task-merge`.

---

## Workstream C — `SDD Workflower` → `SDD Assistant` Rebrand & Carryover Fix

### T36-07 — Rename `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` & Rebrand `rules/sdd-rules.md`

- [x] **Complete**

**Objective:** Rename the custom Bob mode to `modes/sdd-assistant.yaml` (`slug: sdd-assistant`), enable workspace-first / global-fallback rule & agent resolution, update `github-cli` → `gh-cli-workflows`, and rebrand `rules/sdd-rules.md`.

**Expected changes:**
- `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (renamed via `git mv` and updated)
- `rules/sdd-rules.md` (modified — header/intro rebranded to `sdd-assistant` / `modes/sdd-assistant.yaml`)

**Dependencies:** `T36-04`

**Implementation Steps:**
1. Rename `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` via `git mv`.
2. Update `modes/sdd-assistant.yaml`:
   - `slug: sdd-assistant` and `name: 🌱 SDD Assistant`.
   - Replace `github-cli` → `gh-cli-workflows` in `**SDD LIFECYCLE SKILLS (23):**` and any workflow/trigger text.
   - Replace all hardcoded `~/.bob/rules-sdd-workflower/sdd-rules.md` instructions with workspace-first resolution: read `.bob/rules-sdd-assistant/sdd-rules.md` if present in the active workspace, otherwise fall back to `~/.bob/rules-sdd-assistant/sdd-rules.md` (and note agent personas reside in `.bob/agents/` workspace-local or `~/.bob/agents/` global).
   - Keep all 17 `allowedSubagents:` entries in flat multi-line YAML block-list syntax and confirm zero `sdd-workflower` / `SDD Workflower` / `github-cli` strings remain.
3. Update `rules/sdd-rules.md` header and intro paragraphs (`# sdd-assistant — Consolidated Rules`, `sdd-assistant` mode, `modes/sdd-assistant.yaml`) without changing any of the 95 `- (Letter-##)` rule definitions or IDs.
4. Validate `modes/sdd-assistant.yaml` with PyYAML (`venv`) and verify `rules/sdd-rules.md` has all 95 prefix-formatted bullets.

**Validation:**
```bash
test ! -f modes/sdd-workflower.yaml
test -f modes/sdd-assistant.yaml
grep -q "slug: sdd-assistant" modes/sdd-assistant.yaml
grep -q ".bob/rules-sdd-assistant/sdd-rules.md" modes/sdd-assistant.yaml
! grep -iE "sdd-workflower|sdd workflower|github-cli" modes/sdd-assistant.yaml rules/sdd-rules.md
grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md
```
Expected: exit 0 on all checks; final count `95`.

**Gate:** `V36-07` (`EC-36-C1`)

**Task record:** 2026-12-24 — Renamed `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`, `gh-cli-workflows`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback, `17/17` `allowedSubagents:`) and rebranded `rules/sdd-rules.md` header/intro only. Verified PyYAML parse OK, zero legacy strings, and `95` prefix-formatted rule bullets.

---

### T36-08 — Rebrand `scripts/`, `.github/workflows/`, `templates/modes/`, & Active `skills/` + Fix `release.sh` `run_sync --dry-run`

- [x] **Complete**

**Objective:** Update all CI scripts, GitHub Actions workflows, mode templates, and remaining active skill files to `sdd-assistant` / `sdd-assistant-agent` / `modes/sdd-assistant.yaml`, and propagate `--dry-run` in `scripts/release.sh` `run_sync`.

**Expected changes:**
- `scripts/ci-validate-personas.sh` (modified — Check 4 targets `modes/sdd-assistant.yaml`)
- `scripts/ci-test.sh` (modified — `sdd-assistant-agent` banner)
- `scripts/cleanup.sh` (modified — `sdd-assistant-agent` comments)
- `scripts/release.sh` (modified — `sdd-assistant-agent` banner + `run_sync` passes `--dry-run` when `DRY_RUN=true`)
- `.github/workflows/{skill-lint.yml,agent-persona-lint.yml}` (modified — `paths:` trigger `modes/sdd-assistant.yaml`)
- `templates/modes/mode-template.yaml.doc.md` (modified — `sdd-assistant` refs)
- Active `skills/` files referencing `sdd-workflower`: `skills/git-workflows/README.md`, `skills/release-prepare/references/{eval-schemas,script-reference}.md`, `skills/release-publish/references/{eval-schemas,install-script-guide,testing-workflow}.md`, `skills/sdd-status/references/commit-patterns.md`, `skills/task-merge/{SKILL.md,templates/final-report.md}`

**Dependencies:** `T36-06`, `T36-07`

**Implementation Steps:**
1. Update `scripts/ci-validate-personas.sh` Check 4 to read `modes/sdd-assistant.yaml` (instead of `modes/sdd-workflower.yaml`) and update `scripts/ci-test.sh`, `scripts/cleanup.sh`, and `scripts/release.sh` banners/headers to `sdd-assistant-agent`.
2. In `scripts/release.sh`, inspect `run_sync` and ensure that when `DRY_RUN=true`, it invokes `./scripts/sync-skill-versions.sh --dry-run` (or logs and mirrors the real dry-run sync path cleanly without modifying files), closing Phase 35 Carryover #1.
3. Update `.github/workflows/skill-lint.yml` and `.github/workflows/agent-persona-lint.yml` `paths:` from `modes/sdd-workflower.yaml` to `modes/sdd-assistant.yaml`.
4. Update `templates/modes/mode-template.yaml.doc.md` and remaining active `skills/` files referencing `sdd-workflower` (activating `skill-creator` §7.5 for `skills/` edits; leaving `skills/skill-creator/`, `phase-file-examples/`, and frozen snapshots untouched).
5. Run `bash -n`, `./scripts/ci-validate-personas.sh`, and `./scripts/release.sh --dry-run 1.30.0`.

**Validation:**
```bash
bash -n scripts/ci-validate-personas.sh scripts/ci-test.sh scripts/cleanup.sh scripts/release.sh
! grep -rniE "sdd-workflower|sdd workflower" scripts/ .github/ templates/ skills/ --exclude-dir=__pycache__
./scripts/ci-validate-personas.sh
./scripts/release.sh --dry-run 1.30.0
```
Expected: exit 0 on all checks (`17/17` personas, `Mode-parity: PASS`, `release.sh --dry-run` exits 0 with clean tree).

**Gate:** `V36-08` (`EC-36-C2`)

**Task record:** 2026-12-24 — Rebranded `scripts/` (incl. `ci-validate-personas.sh` Check 4 → `modes/sdd-assistant.yaml`, `ci-test.sh` wired to `gh-cli-workflows` script syntax/tests), `.github/workflows/{skill-lint,agent-persona-lint}.yml`, `templates/modes/mode-template.yaml.doc.md`, and 9 active `skills/` files; fixed `scripts/release.sh` `run_sync` to pass `--dry-run` when `DRY_RUN=true` (Phase 35 Carryover #1). Verified `bash -n`, zero legacy hits, `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`), and `release.sh --dry-run 1.30.0` exit 0.

---

## Workstream D — Workspace-Scoped Installation, `--clean` Migration & Full Docs Sync

### T36-09 — Implement `--workspace`/`-w`, `sdd-assistant` Defaults & `--clean` Migration in `install.sh`

- [x] **Complete**

**Objective:** Add workspace-scoped installation (`--workspace <path>` / `-w <path>`), update repository/mode/rules defaults to `sdd-assistant-agent` / `sdd-assistant` / `rules-sdd-assistant`, and extend `--clean` to migrate legacy `github-cli` and `sdd-workflower` artifacts in `install.sh`.

**Expected changes:**
- `install.sh` (modified)

**Dependencies:** `T36-07`

**Implementation Steps:**
1. Update defaults & banners: `REPO="${REPO:-jflopez08/sdd-assistant-agent}"`, default `RULES_DIR="${RULES_DIR:-${HOME}/.bob/rules-sdd-assistant}"`, mode source `modes/sdd-assistant.yaml`, mode slug `sdd-assistant`, and header/help text (`sdd-assistant agent for Bob`).
2. Add `--workspace <path>` (and `-w <path>`) argument parsing:
   - Require a non-empty path argument; validate directory exists (`[ -d "$FLAG_WORKSPACE" ]`) and resolve to absolute path.
   - Set derived workspace targets unless the user explicitly passed env overrides (`SKILLS_DIR`, `AGENTS_DIR`, `RULES_DIR`, `MODES_DIR`):
     - `SKILLS_DIR="${WORKSPACE_ROOT}/.bob/skills"`
     - `AGENTS_DIR="${WORKSPACE_ROOT}/.bob/agents"`
     - `RULES_DIR="${WORKSPACE_ROOT}/.bob/rules-sdd-assistant"`
     - `MODES_DIR="${WORKSPACE_ROOT}/.bob"` (so `install_mode` writes `<workspace>/.bob/custom_modes.yaml` directly under `.bob/`).
   - Skip `check_bob_installation` `~/.bob` warning when `--workspace` is set; log workspace target scope in summary plus a brief note on Bob workspace trust and `.gitignore` / backup file hygiene (`custom_modes.yaml.bak.*`).
3. Extend `run_clean()` (`--clean`) to clean v1.30.0 migrated artifacts in the active scope (global or workspace):
   - Add `"github-cli"` to deprecated skills (`retired in v1.30.0`, replacement: `gh-cli-workflows`).
   - Check sibling legacy rules directory `$(dirname "${RULES_DIR}")/rules-sdd-workflower` (when `RULES_DIR` ends with `rules-sdd-assistant`) and remove it if present (respecting `--dry-run`).
   - Check `custom_modes.yaml` in `MODES_DIR` for a legacy `slug: sdd-workflower` entry and remove that entry cleanly via PyYAML (with backup & round-trip validation; respecting `--dry-run`).
4. Test `bash -n install.sh`, `bash install.sh --help`, global `--dry-run`, and a real workspace install + `--clean` test inside `mktemp -d`.

**Validation:**
```bash
bash -n install.sh
bash install.sh --help | grep -q -- "--workspace"
grep -q 'jflopez08/sdd-assistant-agent' install.sh
grep -q 'rules-sdd-assistant' install.sh
grep -q 'sdd-assistant.yaml' install.sh
bash install.sh --dry-run
```
Expected: exit 0 on all checks; workspace install into a temp dir creates `.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with 23 skills, 17 agents, 1 rule file, and `slug: sdd-assistant`.

**Gate:** `V36-09` (`EC-36-D1`)

**Task record:** 2026-12-24 — Added `--workspace`/`-w` workspace-scoped installation (`<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with explicit env-var override preservation and workspace trust/backup notes), updated defaults to `jflopez08/sdd-assistant-agent` / `rules-sdd-assistant` / `modes/sdd-assistant.yaml`, and extended `--clean` for v1.30.0 migration (`github-cli`, `rules-sdd-workflower`, `sdd-workflower` mode entry). Verified `bash -n`, `--help`, global `--dry-run`, arg/override checks, workspace `--clean --dry-run`, and real temp-workspace install + `--clean` (`23` skills, `17` agents, `['my-custom-mode', 'sdd-assistant']`).

---

### T36-10 — Implement `-Workspace`, `sdd-assistant` Defaults & `-Clean` Migration in `install.ps1`

- [x] **Complete**

**Objective:** Bring `install.ps1` to full parity with `install.sh` (`T36-09`) for `-Workspace <path>`, `sdd-assistant-agent` / `sdd-assistant` / `rules-sdd-assistant` defaults, and `-Clean` v1.30.0 migration.

**Expected changes:**
- `install.ps1` (modified)

**Dependencies:** `T36-07`

**Implementation Steps:**
1. Update defaults & banners: `$Repo = "jflopez08/sdd-assistant-agent"`, default `$RulesDir = Join-Path $HOME ".bob\rules-sdd-assistant"`, mode source `modes\sdd-assistant.yaml`, mode slug `sdd-assistant`, and header/help text (`sdd-assistant agent for Bob`).
2. Add `[string] $Workspace = ""` parameter to `param(...)` and `Show-Help`:
   - Validate target directory exists (`Test-Path -Path $Workspace -PathType Container`) and resolve via `(Resolve-Path $Workspace).Path`.
   - Derive workspace targets unless explicitly overridden by `$env:SKILLS_DIR` / `$env:AGENTS_DIR` / `$env:RULES_DIR` / `$env:MODES_DIR`:
     - `$SkillsDir = Join-Path $wsRoot ".bob\skills"`
     - `$AgentsDir = Join-Path $wsRoot ".bob\agents"`
     - `$RulesDir  = Join-Path $wsRoot ".bob\rules-sdd-assistant"`
     - `$ModesDir  = Join-Path $wsRoot ".bob"` (`<ws>\.bob\custom_modes.yaml`).
   - Skip `Test-BobInstallation` warning when `$Workspace` is set; display workspace scope, trust note, and `.gitignore`/backup guidance in `Show-Summary`.
3. Extend `Invoke-Clean` (`-Clean`) with exact parity to `install.sh`:
   - Add `"github-cli"` to deprecated skills (`retired in v1.30.0`, replacement: `gh-cli-workflows`).
   - Remove sibling legacy `rules-sdd-workflower` directory if present (respecting `-DryRun`).
   - Remove legacy `slug: sdd-workflower` entry from `custom_modes.yaml` via PyYAML (with backup & round-trip validation; respecting `-DryRun`).
4. Run PowerShell AST syntax check if `pwsh` is installed locally (and verify via `./scripts/ci-test.sh syntax`).

**Validation:**
```bash
grep -q '\$Workspace' install.ps1
grep -q 'jflopez08/sdd-assistant-agent' install.ps1
grep -q 'rules-sdd-assistant' install.ps1
grep -q 'sdd-assistant.yaml' install.ps1
grep -q 'github-cli' install.ps1
./scripts/ci-test.sh syntax
```
Expected: exit 0 on all checks (plus clean `pwsh` AST parse on CI runner).

**Gate:** `V36-09` (`EC-36-D1`)

**Task record:** 2026-12-24 — Updated `install.ps1` with `-Workspace` parity (`<ws>\.bob\{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with env-var overrides, skipped `$HOME\.bob` warning, workspace trust/.gitignore notes), `jflopez08/sdd-assistant-agent` / `rules-sdd-assistant` / `modes\sdd-assistant.yaml` defaults, and `-Clean` v1.30.0 migration (`github-cli`, `rules-sdd-workflower`, legacy `sdd-workflower` mode entry). Verified all grep checks and `./scripts/ci-test.sh syntax` exit 0 (`15/15` shell syntax; `pwsh` AST check enforced on CI).

---

### T36-11 — Synchronize Living `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and All 6 `AGENTS.md` Files

- [x] **Complete**

**Objective:** Synchronize every living documentation, contributor guide, spec index, roadmap architecture section, and scoped `AGENTS.md` file with the Phase 36 changes.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (all 6 modified — §9.3)
- `docs/INSTALL.md` (modified — workspace-scoped install guide, `.bob/` layout table, workspace trust & `.gitignore` notes, `sdd-assistant-agent` URLs, `--clean` v1.30.0 migration)
- `docs/ARCHITECTURE.md` (modified — `SDD Assistant`, `modes/sdd-assistant.yaml`, `gh-cli-workflows`, workspace vs. global layout)
- `README.md` (modified — `SDD Assistant` / `sdd-assistant agent for Bob`, `jflopez08/sdd-assistant-agent`, workspace install example, `gh-cli-workflows` row, `sdd-assistant` mode table, new `## License` Apache 2.0 section)
- `CONTRIBUTING.md` (modified — `sdd-assistant-agent`, `gh-cli-workflows`, Apache 2.0 `LICENSE` & `skills/skill-creator/LICENSE.txt` policy)
- `specs/plan.md` (modified — Architecture Overview & Component Responsibilities synced to `sdd-assistant-agent`, `modes/sdd-assistant.yaml`, `gh-cli-workflows`, workspace install)
- `specs/spec-index.md` (modified — `SPEC-195`–`SPEC-202` promoted to `Implemented`, `SPEC-022` `github-cli` → `gh-cli-workflows`, title/identity synced to `SDD Assistant`)

**Dependencies:** `T36-02`, `T36-03`, `T36-05`, `T36-08`, `T36-09`, `T36-10`

**Implementation Steps:**
1. Update all 6 `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`) to reflect `SDD Assistant` / `sdd-assistant-agent`, `LICENSE` at root, `modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, `gh-cli-workflows`, workspace-scoped installation, and `release.sh` dry-run sync.
2. Update `docs/INSTALL.md` and `docs/ARCHITECTURE.md` with full workspace installation documentation (`--workspace` / `-Workspace`, `.bob/custom_modes.yaml`, `.bob/skills/`, `.bob/agents/`, `.bob/rules-sdd-assistant/`, workspace trust, `.gitignore`, `--clean` v1.30.0 migration, `jflopez08/sdd-assistant-agent` URLs).
3. Update `README.md` (keeping `Current Version` at `1.29.0` until `T36-14`, adding `## License` for Apache 2.0) and `CONTRIBUTING.md`.
4. Update `specs/plan.md` (Architecture Overview / Component Responsibilities) and `specs/spec-index.md` (promote `SPEC-195`–`SPEC-202` to `Implemented`, update `SPEC-022` from `github-cli` to `gh-cli-workflows`, annotate superseded specs cleanly).

**Validation:**
```bash
grep -q "jflopez08/sdd-assistant-agent" README.md docs/INSTALL.md
grep -q -- "--workspace" docs/INSTALL.md README.md
grep -q "gh-cli-workflows" README.md skills/AGENTS.md docs/INSTALL.md docs/ARCHITECTURE.md specs/spec-index.md
grep -q "Apache" README.md CONTRIBUTING.md AGENTS.md
grep -q "modes/sdd-assistant.yaml" AGENTS.md scripts/AGENTS.md rules/AGENTS.md docs/ARCHITECTURE.md
! grep -niE "sdd-workflower|sdd workflower" AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md rules/AGENTS.md scripts/AGENTS.md specs/AGENTS.md README.md CONTRIBUTING.md docs/ARCHITECTURE.md
```
Expected: exit 0 on all checks (note: `docs/INSTALL.md` may cite `sdd-workflower` and `github-cli` strictly inside its v1.30.0 `--clean` upgrade/migration section).

**Gate:** `V36-10` (`EC-36-D2`)

**Task record:** 2026-12-24 — Synchronized all 6 `AGENTS.md` files, `docs/{INSTALL,ARCHITECTURE}.md`, `README.md` (kept `Current Version` at `1.29.0`, added `## License`), `CONTRIBUTING.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-195`–`SPEC-202` → `Implemented`, `SPEC-022` → `gh-cli-workflows`, v6.1). Verified all `T36-11` grep checks exit 0 with zero stray `sdd-workflower` hits.

---

## Workstream E — Validation & Quality Gates

### T36-12 — Full CI Suite, End-to-End Workspace Install & `--clean` Audit, Rename & Frozen-History Check

- [x] **Complete**

**Objective:** Verify every CI validator, execute a real temporary-directory workspace installation and `--clean` migration test, confirm `release.sh --dry-run`, verify zero stray active renames or duplicate licenses, and confirm line-count & frozen-history compliance.

**Expected changes:** None (read-only verification + temp-dir smoke test cleaned up on exit)

**Dependencies:** `T36-11`

**Implementation Steps:**
1. Run full CI suite: `./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, `./scripts/ci-validate-personas.sh`.
2. Execute an end-to-end workspace install & `--clean` smoke test in `TMP_WS=$(mktemp -d)`:
   - Seed legacy `$TMP_WS/.bob/skills/github-cli/SKILL.md`, `$TMP_WS/.bob/rules-sdd-workflower/sdd-rules.md`, and `$TMP_WS/.bob/custom_modes.yaml` with `slug: sdd-workflower`.
   - Run `bash install.sh --workspace "$TMP_WS" --clean`.
   - Assert `$TMP_WS/.bob/custom_modes.yaml` contains `slug: sdd-assistant` and NOT `slug: sdd-workflower`, `$TMP_WS/.bob/rules-sdd-assistant/sdd-rules.md` exists, `$TMP_WS/.bob/rules-sdd-workflower` is gone, `$TMP_WS/.bob/skills/gh-cli-workflows/SKILL.md` exists (23 skills), `$TMP_WS/.bob/skills/github-cli` is gone, and `$TMP_WS/.bob/agents/` has 17 `.md` personas. Clean up `$TMP_WS`.
3. Run `./scripts/release.sh --dry-run 1.30.0` and confirm `git status --short` remains clean (verifying `run_sync --dry-run` propagation).
4. Audit license files (`./LICENSE` + `./skills/skill-creator/LICENSE.txt` only), line counts (`wc -l specs/phases/phase-36/{plan,tasks}.md <= 1000`), frozen-history diff (`specs/phases/phase-01`..`phase-35`, `phase-file-examples/`), and active-tree grep for stray `github-cli` / `sdd-workflower`.

**Validation:**
```bash
./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh
./scripts/release.sh --dry-run 1.30.0
wc -l specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md
git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples
find . -maxdepth 3 -iname '*license*' -not -path './.git/*' | sort
```
Expected: all CI scripts exit 0 (`23/23` skills, `17/17` personas, `95` rules, `Mode-parity: PASS`); `plan.md` & `tasks.md` `<= 1000` lines; frozen diff empty; exactly 2 license files.

**Gate:** `V36-11`, `V36-12` (`EC-36-E1`, `EC-36-E2`)

**Task record:** 2026-12-24 — `ci-test.sh all` (`23/23` skills, `13/13` `gh-cli-workflows` tests, `17/17` personas, `21/21` `validate_agent.py` tests, `15/15` shell syntax; `pwsh` enforced on CI), `ci-lint.sh` (`23/23` skills, `10/10` phase specs, `95` rules), `ci-validate.sh` (`23/23`), and `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`) all exit 0. Temp-workspace `install.sh --workspace ... --clean` smoke test passed (`23` skills, `17` agents, `['keep-me', 'sdd-assistant']`, legacy dirs removed, no `.bob/settings`). `release.sh --dry-run 1.30.0` exited 0 with empty `git status --short`. Audits clean: 2 license files, `plan.md` `166L` / `tasks.md` `663L`, empty frozen diff (`a15b783`), zero active `github-cli`/`sdd-workflower` hits.

---

### T36-13 — Record Pre-Tag Gates `V36-01`–`V36-12` & Mitigate `RSK-P36-*`

- [x] **Complete**

**Objective:** Sign off all 12 pre-tag validation gates in `specs/phases/phase-36/validation.md` with dated cited/re-run evidence and mark all 6 Phase 36 risks mitigated in `specs/risk-register.md`.

**Expected changes:**
- `specs/phases/phase-36/validation.md` (modified — mark `V36-01`–`V36-12` `✅ PASS`, populate Evidence Section, update top counter & Gate Coverage Summary)
- `specs/risk-register.md` (modified — transition `RSK-P36-01`–`RSK-P36-06` to `🟢 Mitigated`)

**Dependencies:** `T36-12`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and verify `T36-01`–`T36-12` are all `[x]` with recorded `**Task record:**` evidence.
2. Mark `V36-01`–`V36-12` `✅ PASS (YYYY-MM-DD)` in `specs/phases/phase-36/validation.md`, add labelled (`cited` / `re-run`) entries to `## Evidence Section`, and update both the top `**Status:**` counter (`12 of 15 gates passed (12 pre-tag passed, 3 release pending)`) and `## Gate Coverage Summary`.
3. Update `RSK-P36-01`–`RSK-P36-06` in `specs/risk-register.md` to `🟢 Mitigated` with gate evidence.

**Validation:**
```bash
grep -E "^\| V36-" specs/phases/phase-36/validation.md | grep -c "✅ PAS[S]"
grep -E "^\| V36-" specs/phases/phase-36/validation.md | grep -vc "✅ PAS[S]"
grep -c "^| RSK-.*🔴 Open" specs/risk-register.md
```
Expected: `12`, `3`, `0`.

**Gate:** `V36-12` (`EC-36-E2`)

**Task record:** 2026-12-24 — Recorded labelled (`cited`/`re-run`) evidence for `V36-01`–`V36-12` (`12 of 15 gates passed`, `12 pre-tag passed, 3 release pending`) in `specs/phases/phase-36/validation.md` and transitioned `RSK-P36-01`–`RSK-P36-06` to `🟢 Mitigated` (`V-RSK-P36-01`–`06` `✅ PASS (2026-12-24)`) in `specs/risk-register.md`. Verified `12`, `3`, `0` open `🔴` risks.

---

## Workstream F — Release `v1.30.0` & Freeze-in-Place Closeout

### T36-14 — Bump `VERSION` to `1.30.0`, Sync 23 Skills, Update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`

- [x] **Complete**

**Objective:** Prepare all release artifacts for `v1.30.0`, sync all 23 skills, validate changelog/release notes, and rehearse with `./scripts/release.sh --dry-run 1.30.0`.

**Expected changes:**
- `VERSION` (modified — `1.29.0` → `1.30.0`)
- All 23 `skills/*/SKILL.md` (`metadata.version: "1.30.0"` via `scripts/sync-skill-versions.sh`)
- `README.md` (`Current Version` → `1.30.0`)
- `CHANGELOG.md` (prepend `## [v1.30.0] - YYYY-MM-DD` with upgrade/migration notes)
- `release-notes/RELEASE_NOTES.md` (created/updated for `v1.30.0`)

**Dependencies:** `T36-13`

**Implementation Steps:**
1. Confirm all 12 pre-tag gates (`V36-01`–`V36-12`) are `✅ PASS` (`D-07`).
2. Run `date +%Y-%m-%d`, set `VERSION` to `1.30.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` `Current Version` to `1.30.0`.
3. Prepend `## [v1.30.0] - YYYY-MM-DD` to `CHANGELOG.md` and draft `release-notes/RELEASE_NOTES.md` highlighting workspace-scoped installation (`--workspace`/`-Workspace`), Apache 2.0 root `LICENSE`, `github-cli` → `gh-cli-workflows` enhancement, `SDD Assistant` (`sdd-assistant`, `jflopez08/sdd-assistant-agent`) rebrand, and `--clean` migration steps.
4. Validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`, full CI scripts, and `./scripts/release.sh --dry-run 1.30.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.30.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.30.0\]" CHANGELOG.md
./scripts/release.sh --dry-run 1.30.0
```
Expected: `23   version: "1.30.0"`, `validate-changelog.sh` OK, `[v1.30.0]` count `1`, `release.sh --dry-run` exits 0.

**Gate:** `V36-13`, `V36-14` (`EC-36-F1`, `EC-36-F2`)

**Task record:** 2026-12-24 — Bumped `VERSION` and `README.md` `Current Version` to `1.30.0`, synced all 23 `skills/*/SKILL.md` files (`23   version: "1.30.0"`), prepended `## [v1.30.0] - 2026-12-24` in `CHANGELOG.md`, and drafted `release-notes/RELEASE_NOTES.md` with `--clean`/`-Clean` upgrade guide. Verified `validate-changelog.sh` OK, `[v1.30.0]` count `1`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`, and `./scripts/release.sh --dry-run 1.30.0` exit 0.

---

### T36-15 — Merge Release PR, Publish `v1.30.0`, Close `V36-13`–`V36-15`, Freeze Phase 36 & Write `notes.md`

- [x] **Complete**

**Objective:** Land the Phase 36 release PR with green CI, publish tag `v1.30.0` & GitHub release, close release gates, freeze Phase 36 in place, and write its 7-section retrospective.

**Expected changes:**
- `specs/phases/phase-36/{plan.md,tasks.md,validation.md}` (frozen in place — `Status: 🔒 Frozen`, `V36-13`–`V36-15` `✅ PASS`, `15/15`)
- `specs/phases/phase-36/notes.md` (created — 7-section retrospective)
- `specs/plan.md` (Phase 36 row → `✅ Complete`)
- `specs/phases/README.md` (Phase 36 registered + Phase 36 rename note `sdd-workflower-agent` → `sdd-assistant-agent`)
- `specs/decisions.md` (`DEC-P36-06` final verification checkbox marked `[x]`)

**Dependencies:** `T36-14`

**Implementation Steps:**
1. Confirm GitHub repository rename (`jflopez08/sdd-workflower-agent` → `jflopez08/sdd-assistant-agent`) with maintainer if pending, open release PR behind Gate 2 (`C-16`), verify all GitHub Actions checks pass (`Skill Lint` incl. `pwsh` AST check on `install.ps1`, `Agent Persona Lint` verifying `modes/sdd-assistant.yaml`, `Skill Eval`), and merge behind Gate 3 (`C-17`).
2. Behind Gate 4 (`C-18`), publish annotated tag `v1.30.0` and GitHub release via `./scripts/release.sh 1.30.0`.
3. Run `date +%Y-%m-%d`, mark `V36-13`–`V36-15` `✅ PASS` (`15 of 15 gates passed`), check off `EC-36-*` in `plan.md`, freeze `specs/phases/phase-36/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-36/notes.md`, update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P36-06`.

**Validation:**
```bash
git tag -l v1.30.0 | grep -qx "v1.30.0"
test -s specs/phases/phase-36/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-36/plan.md specs/phases/phase-36/tasks.md specs/phases/phase-36/validation.md
grep -E "^\| V36-" specs/phases/phase-36/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.30.0`, non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V36-15` (`EC-36-F3`)

**Task record:** 2026-12-24 — PR `#32` (`https://github.com/jflopez08/sdd-workflower-agent/pull/32`) passed all 3 GitHub Actions checks (`Agent Persona Lint/lint`: PASS `16s` verifying `modes/sdd-assistant.yaml` `allowedSubagents:` `17/17` parity & `customInstructions` coverage; `Skill Eval/Validate changed skill directories`: PASS `1m15s`; `Skill Lint/lint`: PASS `1m27s` incl. native `pwsh` AST parse check on `install.ps1`) and rebase-merged into `main` (`a0daf36`..`3ecd854`). Published tag & GitHub release `v1.30.0` (`3ecd854`, `https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.30.0`) via `./scripts/release.sh 1.30.0` (`VERSION`: `1.30.0`, `23/23` `SKILL.md` synced, `[v1.30.0]` count `1`, `validate-changelog.sh` OK). Closed `V36-13`–`V36-15` (`15/15` gates passed), froze `specs/phases/phase-36/{plan,tasks,validation}.md` in place, created 7-section `specs/phases/phase-36/notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P36-06`. Follow-up: rename GitHub repository slug `jflopez08/sdd-workflower-agent` → `jflopez08/sdd-assistant-agent` in repository settings (old slug auto-redirects).
