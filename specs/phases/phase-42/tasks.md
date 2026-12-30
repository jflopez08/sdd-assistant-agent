# Current Tasks — sdd-assistant-agent

**Phase:** 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment

**Version:** 1.35.0 → 1.36.0

**Target Release:** `v1.36.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-42/tasks.md` and is never moved on phase rotation. At Phase 42 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-41/tasks.md`](../phase-41/tasks.md). Never modify frozen phase directories.

---

## Phase 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment

### Overview

Phase 42 resolves all 7 open GitHub issues (`#114`–`#120`) discovered after Phase 41 — strictly
preserving DRYness, post-install portability (`ci-lint.sh` Pass 5 across `227` files), and
cross-platform OS-awareness (macOS/Linux Bash + Windows PowerShell). Every issue `#114`–`#120` is
tracked from `in-progress` through closure citing resolving commit SHA(s), all required governance
files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`) are synchronized at phase
end, and release **`v1.36.0`** (`1.35.0` → `1.36.0`, MINOR) is published. Net repository totals
remain **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` =
`19` `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and
**1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline & Mode Remediation:** 2 tasks (`T42-01`–`T42-02`)
- **B — Agent Personas Remediation:** 1 task (`T42-03`)
- **C — Skills Remediation:** 2 tasks (`T42-04`–`T42-05`)
- **D — Governance Synchronization & Full Validation:** 2 tasks (`T42-06`–`T42-07`)
- **E — Release `v1.36.0` & Freeze-in-Place Closeout:** 2 tasks (`T42-08`–`T42-09`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T42-01 | Record `DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, `SPEC-243`–`SPEC-247`, verify `specs/plan.md`, `in-progress` label & `#114`–`#120` baseline | A | — | — | [x] |
| T42-02 | Remediate `modes/sdd-assistant.yaml` for `#116` (`qa-runner-*` fail-fast & completion criteria split) and `#119` (conditional Gate 5 `C-19` with Gate 3 `C-17` for `--strategy rebase`) | A | `#116`, `#119` | T42-01 | [x] |
| T42-03 | Remediate `sdd-snapshot-agent.md` (`#118`), `release-qa-reviewer.md` (`#120`), and `git-workflows-runner.md` (`#117`*) | B | `#117`*, `#118`, `#120` | T42-01 | [x] |
| T42-04 | Remediate `skills/task-review/` (`#115`), `skills/git-workflows/` (`pr-body.md`, `clean_branches.sh`, `test_clean_branches.sh`, `#117`), and `skills/gh-cli-workflows/templates/pr-body.md` (`#117`*) | C | `#115`, `#117` | T42-01, T42-03 | [x] |
| T42-05 | Clean stale `CHANGELOG.md` write references across `skills/sdd-rotate-phase/` and `skills/sdd-status/` (incl. `evals/train.json`, `commit-patterns.md`, `troubleshooting.md` §9) for `#114` | C | `#114` | T42-01 | [x] |
| T42-06 | Synchronize required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` `SPEC-243`–`SPEC-247` → `Implemented`) | D | — | T42-02, T42-03, T42-04, T42-05 | [x] |
| T42-07 | Run full CI suite (`ci-lint.sh` Passes 1–5 incl. `227` portable files), `#114`–`#120` issue lifecycle audit (`7/7` closed with SHAs), DRY/portability/OS-awareness, line-limit & frozen-history audits | D | `#114`–`#120` (audit) | T42-06 | [x] |
| T42-08 | Record pre-tag gates `V42-01`–`V42-08`, mitigate `RSK-P42-01`–`RSK-P42-04`, bump `VERSION` → `1.36.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | E | — | T42-07 | [x] |
| T42-09 | Merge release PR, publish tag `v1.36.0` & GitHub Release, close `V42-09`–`V42-11`, freeze Phase 42 in place & write 7-section `notes.md` via `chore/phase-42-closeout` | E | — | T42-08 | [x] |

*\*Multi-task issue work: `#117` spans `T42-03` (`git-workflows-runner.md`) and `T42-04` (`pr-body.md` templates, `clean_branches.sh`, `test_clean_branches.sh`). Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is committed and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T42-01`, `T42-02` (`modes/`), `T42-03` (`agent_personas/`), and `T42-05` (`sdd-rotate-phase`/`sdd-status`) own disjoint files and can run in parallel. `T42-04` runs once `T42-03` aligns `git-workflows-runner.md` (or in parallel if coordinated).

**Conventions for every task:**
- Branch: `phase/42-issue-remediation-114-120` from `main` baseline `f150234` (or per-task `feature/t42-<NN>`).
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, committed, and pushed to the branch, close it removing `in-progress` and highlighting every resolving commit SHA:
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-42/plan.md` and `tasks.md` `<= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-41/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (Rule `C-05`).
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline & Mode Remediation

### T42-01 — Record Phase 42 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 42 architectural decisions (`#114`–`#120` refined resolutions), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm the `in-progress` label and `#114`–`#120` open baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P42-01` through `DEC-P42-05`)
- `specs/risk-register.md` (modified — add `RSK-P42-01` through `RSK-P42-04`)
- `specs/spec-index.md` (modified — add `SPEC-243` through `SPEC-247` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P42-01`–`DEC-P42-05` to `specs/decisions.md` (append-only):
   - `DEC-P42-01`: `#116` split `task-verifier` vs. `qa-runner-*` fail-fast/completion wording in `modes/sdd-assistant.yaml` (no persona schema churn) and `#119` conditional Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase`.
   - `DEC-P42-02`: `#118` optional `scaffold_next` in `sdd-snapshot-agent.md` (`full`/`post-merge` only, no-overwrite, reuse `files_written`, no invented date) and `#120` optional/self-discovered `project context` in `release-qa-reviewer.md`.
   - `DEC-P42-03`: `#117` `D-22` alignment in both `pr-body.md` templates, script-level `D-22` fallback in `clean_branches.sh` (supporting remote-only refs without parsing `specs/constitution.md`), and aligned `git-workflows-runner.md`.
   - `DEC-P42-04`: `#114` complete secondary-doc/template/eval `CHANGELOG.md` cleanup (incl. `evals/train.json`, `commit-patterns.md:122`, `troubleshooting.md` §9; retaining `rotation-checklist.md:181` guard) and `#115` `"Architecture & Maintainability"` rename.
   - `DEC-P42-05`: `MINOR` release `v1.36.0` (`1.35.0` → `1.36.0`; `23` skills, `17` custom personas + `2` built-ins = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
2. Add `RSK-P42-01`–`RSK-P42-04` to `specs/risk-register.md` (`clean_branches.sh` remote-only ref edge cases; `sdd-snapshot-agent` accidental overwrite or `phase-branch` leak; stale `CHANGELOG.md` refs missed in evals/templates; incomplete `#114`–`#120` lifecycle or frozen-phase edits).
3. Register `SPEC-243`–`SPEC-247` as `Planned` in `specs/spec-index.md`.
4. Confirm `specs/plan.md` lists Phase 42 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#114`–`#120` are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P42-" specs/decisions.md
grep -c "^| RSK-P42-" specs/risk-register.md
grep -cE "^| SPEC-24[3-7] " specs/spec-index.md
gh label list | grep -q "in-progress"
```

**Gate:** `V42-01`

**Task record:** Completed 2026-12-29 (`DEC-P42-01`–`DEC-P42-05` = `5`, `RSK-P42-01`–`RSK-P42-04` = `4` + `V-RSK-P42-01..04`, `SPEC-243`–`SPEC-247` = `5`, `specs/risk-register.md` `v2.9`, `specs/spec-index.md` `v6.12`; `specs/phases/phase-42/plan.md` `EC-42-*` `Done` column added; `specs/plan.md` lists Phase 42 `🔵 In Progress`; `in-progress` label verified; `#114`–`#120` open baseline confirmed; zero historical deletions).

---

### T42-02 — Remediate `modes/sdd-assistant.yaml` (`#116`, `#119`)

- [x] **Complete**

**Objective:** Fix `qa-runner-*` fail-fast/completion wording (`#116`) and pair conditional Gate 5 (`C-19`) with Gate 3 (`C-17`) before `task-merge --strategy rebase` (`#119`) in `modes/sdd-assistant.yaml`.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — Stage 2 `L560`, Completion Criteria `L584`, Stage 5, Example 3 `L739`)

**Dependencies:** `T42-01`

**Implementation Steps:**
1. Move `#116` and `#119` to active (`in-progress` + `@me`).
2. Split Stage 2 (`L560`) fail-fast rule and Completion Criteria (`L584`): `task-verifier` uses `overall_status` + non-empty `blocking_issues`; `qa-runner-*` uses `blocking_issues` non-`null` (`string | null`) or any failing `test_results`, lint, type, format, or syntax finding per `T-09`.
3. Update Task Execution Stage 5 and Example 3 (`L739`) to present **Gate 5 (`C-19`, naming the personal branch for `--force-with-lease`)** alongside **Gate 3 (`C-17`)** specifically when `--strategy rebase` (default) will push `--force-with-lease` (not required for `--strategy merge`/`squash` without history rewrite), passing both approved payloads verbatim per **Gate Pre-Approval Handoff**.
4. Validate with `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push, then close `#116` and `#119` citing the commit SHA and removing `in-progress`.

**Validation:**
```bash
grep -q 'blocking_issues.*null' modes/sdd-assistant.yaml
grep -q 'Gate 5' modes/sdd-assistant.yaml
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```

**Gate:** `V42-02`

**Task record:** Completed 2026-12-29 (`modes/sdd-assistant.yaml`, `838L` `+5/-4` — split Stage 2 L561 and Completion Criteria L585 for `task-verifier` `overall_status` vs. `qa-runner-*` `blocking_issues` non-`null` / failing findings `#116`; paired conditional Gate 5 `C-19` naming personal branch for `--force-with-lease` alongside Gate 3 `C-17` in Stage 5 L576 and Example 3 L740 for `--strategy rebase` `#119`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents` and `ci-lint.sh` `227/227` exited `0`).

---

## Workstream B — Agent Personas Remediation

### T42-03 — Remediate `sdd-snapshot-agent.md`, `release-qa-reviewer.md`, and `git-workflows-runner.md` (`#117`*, `#118`, `#120`)

- [x] **Complete**

**Objective:** Align persona contracts for `scaffold_next` (`#118`), optional self-discovered `project context` (`#120`), and script-level `D-22` base-branch fallback (`#117`*).

**Expected changes:**
- `agent_personas/sdd-snapshot-agent.md` (modified — `#118`)
- `agent_personas/release-qa-reviewer.md` (modified — `#120`)
- `agent_personas/git-workflows-runner.md` (modified — `#117`*)

**Dependencies:** `T42-01`

**Implementation Steps:**
1. Activate `subagent-creator` (`D-09`) before editing persona files.
2. Move `#117`, `#118`, and `#120` to active (`in-progress` + `@me`).
3. **`sdd-snapshot-agent.md` (`#118`):** Add optional `scaffold_next` (boolean, default `false`) to Mode A/B (`full` and `post-merge` only; strictly skipped in `phase-branch` with warning if `true`); update Behaviour rule `L68` to allow creating `Status: 🔲 Planned` placeholder headers at `specs/phases/phase-<NN+1>/{plan,tasks,validation}.md`; forbid overwriting if `phase-<NN+1>/` already exists (record skip in `warnings`); reuse `files_written` (no new JSON key); do not invent dates for placeholder headers.
4. **`release-qa-reviewer.md` (`#120`):** Mark `project context` (`PROJECT_TYPE`, script presence, install script presence) optional / self-discovered (`L3`, `L13–L14`, `L65`); keep `<VERSION>` required (do not re-read `VERSION` file); retain paired Bash/PowerShell checks and `[SKIP]` for absent install scripts.
5. **`git-workflows-runner.md` (`#117`*):** Update `L25` and `L37` to state `clean_branches.sh` applies script-level `D-22` fallback when `--base` is omitted (after persona-level `D-22` resolution).
6. Validate with `./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh`, commit & push, then close `#118` and `#120` citing the commit SHA (leave `#117` `in-progress` until `T42-04` closes it).

**Validation:**
```bash
grep -q 'scaffold_next' agent_personas/sdd-snapshot-agent.md
grep -q 'optional' agent_personas/release-qa-reviewer.md
grep -q 'D-22' agent_personas/git-workflows-runner.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```

**Gate:** `V42-03`

**Task record:** Completed 2026-12-29 (`agent_personas/sdd-snapshot-agent.md` `+11/-9` optional `scaffold_next` in `full`/`post-merge`, no-overwrite guard, reuse `files_written`, no invented date, `execute` omitted `#118`; `agent_personas/release-qa-reviewer.md` `+3/-4` optional/self-discovered `project context`, `<VERSION>` required `#120`; `agent_personas/git-workflows-runner.md` `+2/-2` script-level `D-22` fallback `#117`*; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents` and `ci-lint.sh` `227/227` exited `0`).

---

## Workstream C — Skills Remediation

### T42-04 — Remediate `task-review`, `git-workflows`, and `gh-cli-workflows` (`#115`, `#117`)

- [x] **Complete**

**Objective:** Unify dimension 5 name to `"Architecture & Maintainability"` (`#115`) and eliminate hardcoded `default: main` in `pr-body.md` templates and `clean_branches.sh` (`#117`).

**Expected changes:**
- `skills/task-review/README.md`, `skills/task-review/references/troubleshooting.md`, `skills/task-review/evals/evals.json` (modified — `#115`)
- `skills/git-workflows/templates/pr-body.md`, `skills/gh-cli-workflows/templates/pr-body.md` (modified — `#117`)
- `skills/git-workflows/scripts/clean_branches.sh`, `skills/git-workflows/scripts/test_clean_branches.sh` (modified — `#117`)

**Dependencies:** `T42-01`, `T42-03`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing skill files.
2. Move `#115` to active (`in-progress` + `@me`; `#117` already active from `T42-03`).
3. **`#115`:** Replace `"Architecture & Alignment"` → `"Architecture & Maintainability"` in `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` and verify all 5 dimension names match `SKILL.md` and `task-reviewer.md`.
4. **`#117`:**
   - Replace `*(default: \`main\`)*` → `*(resolved per \`D-22\`)*` in both `pr-body.md` templates (`git-workflows` and `gh-cli-workflows`).
   - Update `skills/git-workflows/scripts/clean_branches.sh` (`L3`, `L43`, `L63–L77`) to resolve `--base` fallback in script-checkable `D-22` order (`origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` → exit `1` asking for `--base`), supporting remote-only refs (`origin/trunk`), without parsing `specs/constitution.md`, keeping `--dry-run`, exit codes, and `set -euo pipefail` unchanged (`S-15`, `S-17`, `S-19`).
   - Add unit tests in `skills/git-workflows/scripts/test_clean_branches.sh` covering `origin/HEAD` → `trunk`, remote-only `origin/trunk`, unresolvable base exiting `1` with `--base` hint, and `--dry-run` no-op.
5. Run validations, commit & push, then close `#115` and `#117` (citing both `T42-03` and `T42-04` SHAs for `#117`) and remove `in-progress`.

**Validation:**
```bash
! grep -rn 'Architecture & Alignment' skills/ modes/ agent_personas/ rules/
! grep -rn 'default: `main`' skills/
bash skills/git-workflows/scripts/test_clean_branches.sh
for d in task-review git-workflows gh-cli-workflows; do ./scripts/validate-skill.sh "skills/${d}"; done
./scripts/ci-lint.sh
```

**Gate:** `V42-04`

**Task record:** Completed 2026-12-29 (`skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}` unified all 5 canonical dimension names incl. `Architecture & Maintainability` `#115`; both `pr-body.md` templates updated to `*(resolved per \`D-22\`)*` `#117`; `skills/git-workflows/scripts/clean_branches.sh` `+45/-10` script-level `D-22` fallback supporting remote-only refs w/ `exit 1` `--base` hint `#117`; `skills/git-workflows/scripts/test_clean_branches.sh` `14/14` passed; `validate-skill.sh` `3/3` and `ci-lint.sh` `227/227` exited `0`).

---

### T42-05 — Clean Stale `CHANGELOG.md` References in `sdd-rotate-phase` and `sdd-status` (`#114`)

- [x] **Complete**

**Objective:** Remove every remaining secondary-doc, template, reference, and eval claim that `sdd-rotate-phase` or `sdd-status --sync` writes `CHANGELOG.md` (including `evals/train.json`), keeping `release-prepare` as sole owner.

**Expected changes:**
- `skills/sdd-rotate-phase/{README.md,templates/rotation-commit-message.md,templates/phase-snapshot-manifest.md,references/eval-schemas.md,references/testing-workflow.md,evals/evals.json}` (modified)
- `skills/sdd-status/{templates/status-report.md,references/eval-schemas.md,references/testing-workflow.md,references/commit-patterns.md,references/troubleshooting.md,evals/evals.json,evals/train.json}` (modified)

**Dependencies:** `T42-01`

**Implementation Steps:**
1. Activate `skill-creator` (`D-08`) before editing skill files.
2. Move `#114` to active (`in-progress` + `@me`).
3. Remove `CHANGELOG.md` as an edited output across the `sdd-rotate-phase` files listed above (change eval write assertions to `"leaves CHANGELOG.md untouched"`); keep `references/rotation-checklist.md:181` read-only guard intact.
4. Remove Section 3 (`CHANGELOG.md Status`) and staged `CHANGELOG.md` from `sdd-status/templates/status-report.md`; update `sdd-status` `references/{eval-schemas,testing-workflow}.md`, `evals/evals.json`, and `evals/train.json` (`L23`, `L27`).
5. Replace `skills/sdd-status/references/commit-patterns.md:122` with a 1-line pointer (`CHANGELOG.md` is owned solely by `release-prepare`; defer shared-root edits to `sdd-rotate-phase --stage post-merge`).
6. Update `skills/sdd-status/references/troubleshooting.md` §9 to remove `## [Unreleased]` guidance and provide read-only OS-aware conflict-marker verification (Bash `grep` + PowerShell `Select-String`).
7. Validate JSON evals, skills, and lint; commit & push; close `#114` citing the commit SHA and remove `in-progress`.

**Validation:**
```bash
python3 -m json.tool skills/sdd-rotate-phase/evals/evals.json >/dev/null
python3 -m json.tool skills/sdd-status/evals/evals.json >/dev/null
python3 -m json.tool skills/sdd-status/evals/train.json >/dev/null
for d in sdd-rotate-phase sdd-status; do ./scripts/validate-skill.sh "skills/${d}"; done
./scripts/ci-lint.sh
```

**Gate:** `V42-05`

**Task record:** Completed 2026-12-29 (15 files cleaned across `skills/sdd-rotate-phase/` [incl. `evals/train.json:51`] and `skills/sdd-status/` [incl. `templates/status-commit-message.md:22,74`, `templates/status-report.md`, `evals/train.json:23,27`, `references/commit-patterns.md:121`, OS-aware read-only `references/troubleshooting.md` §9] `#114`; `rotation-checklist.md:181` read-only guard retained; `json.tool` `3/3`, `validate-skill.sh` `2/2`, and `ci-lint.sh` `227/227` exited `0`).

---

## Workstream D — Governance Synchronization & Full Validation

### T42-06 — Synchronize Required Governance Files & `specs/spec-index.md`

- [x] **Complete**

**Objective:** Synchronize all required governance files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`) with the post-Phase-42 codebase state.

**Expected changes:**
- Relevant `AGENTS.md` files (root, `skills/`, `agent_personas/`, `scripts/` as affected)
- `README.md` (keeping `Current Version` at `1.35.0` until `T42-08`)
- `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (as affected)
- `specs/plan.md` (`Architecture Overview` only; keep Phase 42 row `🔵 In Progress` until `T42-09`)
- `specs/spec-index.md` (promote `SPEC-243`–`SPEC-247` → `Implemented`)

**Dependencies:** `T42-02`, `T42-03`, `T42-04`, `T42-05`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`).
2. Audit and update affected `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and `specs/plan.md` (`Architecture Overview`) so every documented script, test count (`test_clean_branches.sh`), persona contract, and workflow matches code.
3. Promote `SPEC-243`–`SPEC-247` from `Planned` to `Implemented` in `specs/spec-index.md`.
4. Commit & push.

**Validation:**
```bash
test "$(grep -cE '^\| SPEC-24[3-7] .*Implemented' specs/spec-index.md)" -eq 5
./scripts/ci-lint.sh
```

**Gate:** `V42-06`

**Task record:** Completed 2026-12-29 (`9` governance/docs files synced: root/`skills/`/`agent_personas/`/`scripts/` `AGENTS.md`, `README.md` [`Current Version` kept at `1.35.0`], `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` [`Architecture Overview` only; Phase 42 remains `🔵 In Progress`], `specs/spec-index.md` [`v6.13`, `SPEC-243`–`SPEC-247` `5/5 Implemented`]; `rules/AGENTS.md`, `specs/AGENTS.md`, `docs/INSTALL.md` audited clean; `ci-lint.sh` `227/227` exited `0`).

---

### T42-07 — Full CI Suite, Issue Lifecycle, DRY/Portability/OS-Awareness & History Audits

- [x] **Complete**

**Objective:** Verify the entire repository passes CI, all 7 GitHub issues (`#114`–`#120`) are closed citing resolving commit SHAs with zero lingering `in-progress` labels, line limits hold, and frozen phases `phase-01`–`phase-41` remain unmodified.

**Expected changes:** None (read-only verification + `**Task record:**` update)

**Dependencies:** `T42-06`

**Implementation Steps:**
1. Run full CI: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Verify via `gh issue view <N> --json state,labels,comments` for `#114`–`#120` that `7/7` are `CLOSED`, `0` carry `in-progress`, and each closing comment cites resolving commit SHA(s).
3. Verify DRYness, Pass 5 portability (`227` files), OS-awareness (Bash + PowerShell parity), `SKILL.md <= 500L`, `phase-42/{plan,tasks}.md <= 1,000L`, and `git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41` is empty.
4. Record results in `**Task record:**`, commit & push.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41
```

**Gate:** `V42-07`, `V42-08`

**Task record:** Completed 2026-12-29 (full CI exit `0`: `ci-lint.sh` Passes 1–5 [`23/23` skills, `23/23` phase specs, `95` rules, `227/227` portable files = `42` primary + `185` support], `ci-validate.sh` `23/23`, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`, `ci-test.sh all` [`13/13` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21/21` `.sh` syntax; `pwsh` skipped locally]; GitHub audit: `7/7` `#114`–`#120` `CLOSED` citing SHAs, `0` `in-progress`; line limits clean [`phase-42/plan.md` `120L`, `tasks.md` `385L`, max `SKILL.md` `420L`]; empty frozen diff vs `f150234` across `phase-01`..`phase-41`; zero `Architecture & Alignment` / zero `default: main` in `skills/`).

---

## Workstream E — Release `v1.36.0` & Freeze-in-Place Closeout

### T42-08 — Record Pre-Tag Gates, Bump `VERSION` to `1.36.0`, Validate Changelog & Dry-Run Release

- [x] **Complete**

**Objective:** Close `V42-01`–`V42-08`, transition `RSK-P42-01`–`RSK-P42-04` to `🟢 Mitigated`, bump `VERSION` → `1.36.0`, sync all 23 skills, update `README.md`, `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, validate, and dry-run release.

**Expected changes:**
- `VERSION`, 23 `skills/*/SKILL.md` (`metadata.version: "1.36.0"`), `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`
- `specs/risk-register.md` (`RSK-P42-01`–`RSK-P42-04` → `🟢 Mitigated`)
- `specs/phases/phase-42/validation.md` (`V42-01`–`V42-08` → `✅ PASS`)

**Dependencies:** `T42-07`

**Implementation Steps:**
1. Record evidence for `V42-01`–`V42-08` in `specs/phases/phase-42/validation.md` and mitigate `RSK-P42-01`–`RSK-P42-04` in `specs/risk-register.md`.
2. Bump `VERSION` to `1.36.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` `Current Version` to `1.36.0`.
3. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`), update `CHANGELOG.md` (`[v1.36.0]`, sole writer `release-prepare`) and `release-notes/RELEASE_NOTES.md`.
4. Validate `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` and run `./scripts/release.sh --dry-run 1.36.0`.
5. Commit & push.

**Validation:**
```bash
cat VERSION
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
./scripts/release.sh --dry-run 1.36.0
```

**Gate:** `V42-08`, `V42-09`, `V42-10`

**Task record:** Completed 2026-12-29 (`V42-01`–`V42-08` evidence recorded `✅ PASS` in `validation.md` [`8/11`]; `RSK-P42-01`–`RSK-P42-04` and `V-RSK-P42-01..04` transitioned to `🟢 Mitigated`/`✅ PASS` [`0` open `🔴`]; `VERSION` & `README.md` bumped to `1.36.0`, `23/23` `skills/*/SKILL.md` synced via `sync-skill-versions.sh`; `release-notes/RELEASE_NOTES.md` drafted, validated via `validate-changelog.sh`, and prepended to `CHANGELOG.md` via `cleanup.sh`; full CI exit `0`; `release.sh --dry-run 1.36.0` verified on clean tree after commit).

---

### T42-09 — Merge Release PR, Publish `v1.36.0` & Freeze Phase 42 in Place

- [x] **Complete**

**Objective:** Land the Phase 42 PR with all GitHub Actions green, publish annotated tag `v1.36.0` and GitHub Release, close `V42-09`–`V42-11`, and freeze Phase 42 in place with 7-section `notes.md` via `chore/phase-42-closeout`.

**Expected changes:**
- Release tag `v1.36.0` and GitHub Release `v1.36.0`
- `specs/phases/phase-42/{plan,tasks,validation}.md` (`Status: 🔒 Frozen`), `specs/phases/phase-42/notes.md` (7 sections)
- `specs/plan.md`, `specs/phases/README.md` (via `chore/phase-42-closeout`)

**Dependencies:** `T42-08`

**Implementation Steps:**
1. Open and merge the Phase 42 PR (behind Gates 1/5/2/3; `C-15`, `C-19`, `C-16`, `C-17`) once all CI checks pass.
2. Publish annotated tag `v1.36.0` and GitHub Release `v1.36.0` (behind Gates 4 & 5; `C-18`, `C-19`); run `release-qa-reviewer` post-publish verification.
3. On `chore/phase-42-closeout` cut from `main`: freeze `specs/phases/phase-42/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-42/notes.md`, close `V42-09`–`V42-11`, update `specs/plan.md` Roadmap row to `✅ Complete` and `specs/phases/README.md`, and land via PR.

**Validation:**
```bash
git tag -l v1.36.0
gh release view v1.36.0 --json tagName,url
test -s specs/phases/phase-42/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-42/plan.md specs/phases/phase-42/tasks.md specs/phases/phase-42/validation.md
```

**Gate:** `V42-11`

**Task record:** Completed 2026-12-29 (Release PR `#122` passed all 3 GitHub Actions checks [`12s`, `1m14s`, `1m24s`] and rebase-merged onto `main` as `a0b55db`..`cbf9a21`; annotated tag `v1.36.0` [`e6cfe35` → `cbf9a21`] and GitHub Release `https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.36.0` [`publishedAt: "2026-12-30T01:40:10Z"`] published; post-publish QA passed [`install.sh`/`install.ps1` `0` hardcoded `v1.36.0` strings]; `7/7` issues `#114`–`#120` `CLOSED` citing SHAs with `0` `in-progress`; `V42-09`–`V42-11` marked `✅ PASS` [`11/11`]; `phase-42/{plan,tasks,validation}.md` frozen in place [`Status: 🔒 Frozen`], 7-section `specs/phases/phase-42/notes.md` created, and `specs/plan.md`, `specs/phases/README.md`, and `DEC-P42-05` updated via `chore/phase-42-closeout`).
