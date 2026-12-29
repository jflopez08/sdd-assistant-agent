# Phase 41 Plan — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment (`v1.35.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.35.0` (`1.34.0` → `1.35.0`, MINOR)  
**Planned On:** 2026-12-27  
**Baseline:** `VERSION` `1.34.0`; planning baseline commit `d20fb5b` (`main`); prior frozen phase `specs/phases/phase-40/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-41/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 41 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 41 — `sdd-assistant` Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment

### Objectives

1. **Goal 1 — Remediate Orchestrator, Ownership, Gate & Headless-Delegation Contracts (`#98`, `#99`, `#100`, `#101`, `#104`, `#105`, `#107`, `#108`):**
   - **`#98` (caller-supplied date):** Keep `execute` omitted on write-capable `sdd-spec-author` and `sdd-snapshot-agent` (least privilege); parent computes date once via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` and passes `date: "<YYYY-MM-DD>"` in every dated spawn; both personas halt with a blocking error/warning if dated content is requested without `date`.
   - **`#99` (strict single `CHANGELOG.md` writer):** Keep `release-prepare` as the sole `CHANGELOG.md` writer; remove `CHANGELOG.md` edits from `sdd-rotate-phase`, `sdd-snapshot-agent`, `sdd-status --sync`, and `modes/sdd-assistant.yaml` Example 5.
   - **`#100` (clean publish-only `release-publish`):** Delete the duplicate `VERSION`/`README.md` commit and `git commit --amend` section in `release-publish/SKILL.md` in favor of OS-aware `VERSION`/clean-tree verification; mark `README.md`'s `Current Version` row optional (if present) in `release-prepare/SKILL.md`; delegate post-publish QA to `release-qa-reviewer` under `sdd-assistant` (inline standalone only); clarify mode Stage 4 wording.
   - **`#101` (single-prompt Gates 1–5):** Keep Gates 1–5 in the parent orchestrator with one DRY **Gate Pre-Approval Handoff** block (exact payload + invalidation on change) in `modes/sdd-assistant.yaml`, and add one uniform exact-payload pre-approval rule in `git-workflows`, `task-merge`, `release-publish`, and `sdd-status` (`--sync`) while retaining standalone prompts.
   - **`#104` (named runner inputs & valid scopes):** Add one DRY **Runner Input Derivation** note in `modes/sdd-assistant.yaml`; pass all required named inputs (`repository`, `repository_path`, `module_root`/`workspace_root`/`project_root`, `scope: "pre-merge"` for `git-workflows-runner`, `scope: "all"` for `gh-workflows-runner` & `qa-runner-*`, `run_full_suite: true` for `task-verifier`); replace `"non-zero exit"` with actual runner JSON failure fields.
   - **`#105` (remove hardcoded `default: main`):** Remove `(default: main)` from Release Pipeline & Example 4 in `modes/sdd-assistant.yaml` (plus residual `(default: main)` in `rules/sdd-rules.md` `D-03` and `branching.md:74`), resolving `<base-branch>` once per `D-22` at Stage 0 and passing `base_branch` to `release-preflight-checker`.
   - **`#107` (`D-06` concurrent-phase root deferral in Task Planning):** Add an OS-aware unmerged-phase-branch concurrency check (`git branch -a --no-merged <base-branch>` + optional `gh pr list`) in Task Planning Stage 0/1; skip Stage 1 `sdd-spec-author` root updates when another phase branch is open (record deferred updates in phase `plan.md`/`tasks.md`), make completion criteria conditional per `D-06`, and add defense-in-depth `defer_root_edits: true|false` to `sdd-spec-author.md`.
   - **`#108` (DRY headless-delegation contract):** Add one canonical **Headless Delegated Execution** rule in `modes/sdd-assistant.yaml` (parent owns pre-spawn approvals incl. `D-21`/scope/overwrite/`stage`/`date` and post-delegation git/PR/merge) + compact Check-8-safe headless notes across all 10 delegated skills (`sdd-rotate-phase` [Step 7.2 standalone/parent-only], `sdd-governance`, `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `task-implement`, `task-verify`, `task-review`).

2. **Goal 2 — Align Review Verdicts, 5-Input Scope, All 5 `S-25` Branch Families & Terminology/Rule Scoping (`#102`, `#103`, `#106`, `#109`, `#110`):**
   - **`#102` (lossless verdict mapping & unified 5 dimension names):** Unify all 5 dimension titles across `task-review` and `task-reviewer` on the persona's JSON-aligned labels; make `"approve"` strictly require all 5 `"pass"` + `blocking_findings: []` (`"comment"` for warnings-only → `NEEDS CHANGES`, or incomplete/unresolved → halt; `"request-changes"` → `BLOCKED`); maintain ONE canonical mapping table in `skills/task-review/references/review-checklist.md` with DRY 1-line pointers across `task-review`, `task-reviewer`, `task-merge`, and `modes/sdd-assistant.yaml`.
   - **`#103` (5-input Code & Config Review):** Extend `task-reviewer.md` and `task-review/SKILL.md` with optional `paths` and `diff_range` (`scope.review_type`: `"task | phase | pr | diff | files"`, full-file read fallback when no diff, standalone no-`specs/` support per `D-25` Step 4), aligned 1:1 with Code & Configuration Review in `modes/sdd-assistant.yaml`.
   - **`#106` (all 5 `S-25` branch families & dynamic protected branches):** Generalize `git-workflows` Workflow 1 to all 5 `S-25` branches (non-task `docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` skip Step 2 `tasks.md` check while keeping Steps 3–6 commit/push/PR; Workflow 2 remains ad-hoc no-PR); add non-task `S-25` classification + strategy default to `task-merge`; protect `<resolved-base-branch> (D-22) ∪ {main, master, develop}` across `git-workflows`, `branching.md`, `task-merge`, `task-review`, and `git-workflows-runner.md`.
   - **`#109` (terminology, Task record, `D-25` Step 1.5 & conditional `S-20`–`S-24`):** Standardize on `Validation` block (`**Validation:**`) across `T-10`, `task-verify`, `task-implement`, and mode (keeping legacy `**Verification:**` parse tolerance only at parse sites); align `task-verifier.md` `suggested_task_record` to `sdd-tasks` format (drop `"Verified "`); add DRY `D-25` Step 1.5 to `task-verify` & `task-implement`; relocate `S-20`–`S-24` under `## Skills-Repository Rules (Conditional)` (`50` always-on + `45` conditional = `95` unchanged rule IDs); qualify `task-implement:117` as standalone use.
   - **`#110` (DRY `D-22` summary pointers):** Replace the two stale one-line `<base-branch>` summaries in `task-review/SKILL.md:54` and `task-merge/SKILL.md:71` with concise `D-22` pointers.

3. **Goal 3 — Add GitHub Issue Reading & Single/Multi-Issue Remediation Planning to `gh-cli-workflows` and `sdd-assistant`:**
   - Enhance `skills/gh-cli-workflows/` (`SKILL.md <= 500L`, `references/issues.md`, new portable `templates/issue-remediation-plan.md`, `README.md`, `evals/evals.json`) with OS-aware single/multi-issue reading (`gh issue view` / `gh issue list --json` + comments), codebase-grounded ambiguity classification (Clear vs. Ambiguous + repo-grounded recommendations), structured remediation plan generation (ready for SDD phase planning or standalone execution), and explicit `in-progress` → close-with-SHA lifecycle guidance.
   - Extend `agent_personas/gh-workflows-runner.md` with optional `issue_numbers` and full issue detail retrieval under `scope: "issue-audit"` so read-only issue ingestion delegates cleanly under `C-20`.
   - Update `modes/sdd-assistant.yaml` (`whenToUse`, `AVAILABLE SKILLS`, and `customInstructions`) with an explicit **GitHub Issue-to-Plan** workflow/option linking `gh-workflows-runner` / `gh-cli-workflows` into Task Planning (`sdd-phase-planner` + `sdd-spec-author` + `sdd-spec-validator`) or standalone remediation.

4. **Goal 4 — Enforce Issue Lifecycle, DRY / Portability / OS-Awareness, Governance Sync & Release `v1.35.0`:**
   - Move every GitHub issue (`#98`–`#110`) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting work, and close each issue once verified and pushed, removing `in-progress` and citing every resolving commit SHA.
   - Maintain strict DRYness, post-install portability (`ci-lint.sh` Pass 5 across all `227` files incl. new `templates/issue-remediation-plan.md`), and OS-awareness (paired Bash + PowerShell commands/paths) throughout.
   - Synchronize all required governance files at phase end: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`constitution.md` v1.25 → v1.26 per `D-21`, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-41/{plan,tasks,validation,notes}.md`), validate full CI, and publish **`v1.35.0`** (`1.34.0` → `1.35.0`, MINOR).

---

### GitHub Issues Resolution Matrix (`#98`–`#110`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing resolving commit SHA(s)** once verified and pushed.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|-------|-----------|---------|------------------------|-----------------------------------------------|
| `#98` | B, C, D | T41-04, T41-05, T41-10 | `modes/sdd-assistant.yaml`, `agent_personas/{sdd-spec-author,sdd-snapshot-agent}.md`, `skills/{sdd-governance,sdd-rotate-phase}/SKILL.md` | Parent computes date once (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) & passes `date`; keep `execute` omitted; both personas halt if dated content requested without `date` |
| `#99` | B, C, D | T41-04, T41-05, T41-10 | `modes/sdd-assistant.yaml`, `agent_personas/sdd-snapshot-agent.md`, `skills/{sdd-rotate-phase,sdd-status}/SKILL.md` (+ refs/README) | Strict single `CHANGELOG.md` writer (`release-prepare`); remove `CHANGELOG.md` writes from `sdd-rotate-phase`, `sdd-snapshot-agent`, `sdd-status --sync`, and mode Example 5 |
| `#100` | B, D | T41-04, T41-09 | `skills/release-{prepare,publish}/SKILL.md`, `modes/sdd-assistant.yaml` | Remove `VERSION`/`README.md` commit & `--amend` from `release-publish` (OS-aware verify only); optional `README.md` row in `release-prepare`; delegate post-publish QA under mode |
| `#101` | B, D | T41-04, T41-08, T41-09, T41-10 | `modes/sdd-assistant.yaml`, `skills/{git-workflows,task-merge,release-publish,sdd-status}/SKILL.md` | Parent owns Gates 1–5 with one DRY Gate Pre-Approval Handoff block; uniform exact-payload pre-approval bullet in parent-run skills (standalone prompts preserved) |
| `#102` | B, C, D | T41-04, T41-06, T41-08 | `skills/task-review/{SKILL.md,references/review-checklist.md,templates/review-report.md}`, `agent_personas/task-reviewer.md`, `skills/task-merge/SKILL.md`, `modes/sdd-assistant.yaml` | Unify all 5 dimension names; lossless verdict rules (`approve` = all `pass`, `comment` = `NEEDS CHANGES` or incomplete halt, `request-changes` = `BLOCKED`); single table in `review-checklist.md` |
| `#103` | B, C, D | T41-04, T41-06, T41-08 | `agent_personas/task-reviewer.md`, `skills/task-review/SKILL.md`, `modes/sdd-assistant.yaml` | Extend `task-reviewer` & `task-review` with optional `paths` & `diff_range` (`review_type: files\|diff`, full-file & standalone no-`specs/` fallback) aligned 1:1 with mode Code Review |
| `#104` | B | T41-04 | `modes/sdd-assistant.yaml` | DRY Runner Input Derivation note; pass explicit `repository`, `repository_path`, `*_root`, valid per-stage `scope` (`pre-merge`/`all`), `run_full_suite: true`; use runner JSON failure fields |
| `#105` | B, D | T41-03, T41-04, T41-08 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` (`D-03`), `skills/git-workflows/references/branching.md` | Remove hardcoded `default: main` in Release Pipeline & Example 4 (+ `D-03`/`branching.md:74`); resolve `<base-branch>` once per `D-22` and pass `base_branch` |
| `#106` | C, D | T41-06, T41-08 | `skills/{git-workflows,task-merge,task-review}/SKILL.md`, `skills/git-workflows/references/branching.md`, `agent_personas/git-workflows-runner.md` | Generalize Workflow 1 & `task-merge` to all 5 `S-25` branches (non-task skips Step 2 `tasks.md`, keeps PR/commit/push); dynamic protected branches `<base-branch> ∪ {main, master, develop}` |
| `#107` | B, C | T41-04, T41-05 | `modes/sdd-assistant.yaml`, `agent_personas/sdd-spec-author.md` | OS-aware unmerged phase-branch concurrency pre-check in Task Planning; skip Stage 1 root edits when concurrent (`D-06`), conditional completion criterion, `defer_root_edits` guard in persona |
| `#108` | B, D | T41-04, T41-08, T41-10, T41-11 | `modes/sdd-assistant.yaml`, 10 delegated `skills/*/SKILL.md` | One canonical Headless Delegated Execution rule in mode + compact Check-8-safe headless notes in all 10 delegated skills (`sdd-rotate-phase` Step 7.2 standalone/parent-only) |
| `#109` | A, B, C, D | T41-02, T41-03, T41-06, T41-11 | `specs/constitution.md`, `rules/sdd-rules.md`, `agent_personas/task-verifier.md`, `skills/{task-verify,task-implement}/` | Standardize `Validation` block (`T-10` + skills), align `task-verifier` `suggested_task_record`, add DRY `D-25` Step 1.5, relocate `S-20`–`S-24` conditional (`50/45=95`), qualify `task-implement:117` |
| `#110` | D | T41-08 | `skills/{task-review,task-merge}/SKILL.md` | Replace lines 54 & 71 stale summaries with concise 1-line `D-22` pointers |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 41 governance baseline (`DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, `SPEC-233`–`SPEC-242` `Planned`), `specs/plan.md`, `in-progress` label & `#98`–`#110` baseline | A | T41-01 | governance |
| `specs/constitution.md` (`v1.25` → `v1.26` per `D-21`) & `specs/requirements.md` updated (`50/45` conditional `S-20`–`S-24`, `task-reviewer` 5-input/verdict contract, caller-supplied `date`/`defer_root_edits`, `gh-cli-workflows` issue-to-plan) | A | T41-02 | governance |
| `rules/sdd-rules.md` updated (`95` exact IDs preserved: `S-20`–`S-24` relocated conditional `50/45`, `T-10` `Validation` block, `D-03` `D-22` wording) | B | T41-03 | fix |
| `modes/sdd-assistant.yaml` updated DRYly (`#98`–`#105`, `#107`–`#108` + new **GitHub Issue-to-Plan** workflow/option & triggers) | B | T41-04 | feat |
| `agent_personas/{sdd-spec-author,sdd-snapshot-agent,gh-workflows-runner}.md` updated (`#98`, `#99`, `#107` + issue-reading planning support) | C | T41-05 | feat |
| `agent_personas/{task-reviewer,task-verifier,git-workflows-runner}.md` updated (`#102`, `#103`, `#106`, `#109`) | C | T41-06 | fix |
| `skills/gh-cli-workflows/` enhanced with issue reading, ambiguity triage, single/multi-issue remediation plan generation (`templates/issue-remediation-plan.md`, `references/issues.md`, `README.md`, `evals/evals.json`) + issue lifecycle | D | T41-07 | feat |
| `skills/{task-review,task-merge,git-workflows}/` remediated (`#101`, `#102`, `#103`, `#105`, `#106`, `#108`, `#110`) | D | T41-08 | fix |
| `skills/release-{prepare,publish}/SKILL.md` remediated (`#100`, `#101`) | D | T41-09 | fix |
| `skills/{sdd-rotate-phase,sdd-status,sdd-governance,sdd-constitution,sdd-requirements,sdd-plan,sdd-tasks,sdd-validation}/` remediated (`#98`, `#99`, `#101`, `#108`) | D | T41-10 | fix |
| `skills/{task-verify,task-implement}/` remediated (`#108`, `#109`) | D | T41-11 | fix |
| All required governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` (`SPEC-233`–`SPEC-242` → `Implemented`) | E | T41-12 | governance |
| Full CI suite (Passes 1–5 incl. `227` portable files), `#98`–`#110` issue lifecycle audit (`13/13` closed with SHAs), DRY/portability/OS-awareness, line-limit & frozen-history audits | E | T41-13 | validation |
| Pre-tag gates `V41-01`–`V41-14` recorded, `RSK-P41-01`–`RSK-P41-06` mitigated, `VERSION` → `1.35.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.35.0` | F | T41-14 | release |
| Release PR merged (all CI green), tag `v1.35.0` & GitHub Release published, `V41-15`–`V41-17` closed, Phase 41 frozen in place + 7-section `notes.md` via `chore/phase-41-closeout` | F | T41-15 | release |

---

### Workstreams

- **Workstream A — Governance Baseline, Constitution & Issue Setup (`T41-01`–`T41-02`):** Record `DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, `SPEC-233`–`SPEC-242`; amend `specs/constitution.md` (`v1.25` → `v1.26` per `D-21`) and `specs/requirements.md`.
- **Workstream B — Rules & Mode Remediation + Issue-to-Plan Orchestration (`T41-03`–`T41-04`):** Relocate `S-20`–`S-24` conditional (`50/45=95`), align `T-10`/`D-03`; update `modes/sdd-assistant.yaml` DRYly for `#98`–`#108` and add the **GitHub Issue-to-Plan** workflow/option.
- **Workstream C — Agent Personas Remediation (`T41-05`–`T41-06`, `subagent-creator` per `D-09`):** Update `sdd-spec-author`, `sdd-snapshot-agent`, `gh-workflows-runner`, `task-reviewer`, `task-verifier`, and `git-workflows-runner`.
- **Workstream D — Skills Remediation & `gh-cli-workflows` Enhancement (`T41-07`–`T41-11`, `skill-creator` per `D-08`):** Build `gh-cli-workflows` issue-reading & remediation-plan workflow (`T41-07`), and remediate review/merge/git (`T41-08`), release (`T41-09`), SDD lifecycle (`T41-10`), and task verify/implement (`T41-11`) skills while preserving `SKILL.md <= 500L`, Check 8, and Pass 5.
- **Workstream E — Governance Sync & Full Validation (`T41-12`–`T41-13`):** Sync all 6 `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, and living `specs/`; pass full CI, `13/13` issue closure audit (`#98`–`#110`), DRY/portability/OS-awareness, line-limit, and frozen-history audits.
- **Workstream F — Release `v1.35.0` & Freeze-in-Place Closeout (`T41-14`–`T41-15`):** Close `V41-01`–`V41-14`, mitigate risks, bump `VERSION` → `1.35.0`, sync 23 skills, validate changelog/dry-run, merge release PR, publish `v1.35.0`, and freeze Phase 41 in place via `chore/phase-41-closeout`.

---

## Phase 41 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 41

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-40/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No adding, deleting, or renumbering any of the `95` rule IDs** in `rules/sdd-rules.md` (`S-20`–`S-24` relocate cleanly into `## Skills-Repository Rules (Conditional)` giving `50` always-on + `45` conditional = `95`).
- **No adding `execute` to `sdd-spec-author` or `sdd-snapshot-agent`** (`#98` preserves least-privilege `[read, edit, skill]` via caller-supplied `date`).
- **No new skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).
- **No expanding `CHANGELOG.md` format to `[Unreleased]` or `[Phase NN Complete]`** (`#99` enforces strict single-writer `release-prepare`).

### Specs and Governance Update Tracker

| Document | Phase 41 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §2.5 `S-20`–`S-24` conditional (`50/45=95`), §7.6 `task-reviewer` 5-input/verdict, `sdd-spec-author`/`sdd-snapshot-agent` date/deferral/changelog, `gh-workflows-runner` issue planning | T41-02 | Version `1.25` → `1.26` (`D-21`) |
| `specs/requirements.md` | `#98`–`#110` invariants + `gh-cli-workflows` issue-to-plan & mode integration | T41-02 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 41 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | planning, T41-12, T41-15 | Root roadmap |
| `specs/phases/phase-41/{plan,tasks,validation}.md` | Phase 41 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T41-14, T41-15 | `plan`/`tasks` `<= 1000` lines |
| `specs/phases/phase-41/notes.md` | 7-section retrospective created at closeout | T41-15 | Freeze-in-place |
| `specs/phases/README.md` | Register Phase 41 (`v1.35.0`) | T41-15 | Via `chore/phase-41-closeout` |
| `specs/decisions.md` | `DEC-P41-01`–`DEC-P41-07` appended | T41-01, T41-15 | Append-only |
| `specs/risk-register.md` | `RSK-P41-01`–`RSK-P41-06` added and mitigated | T41-01, T41-14 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-233`–`SPEC-242` added & promoted to `Implemented` | T41-01, T41-12 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` synced (§9.3) | T41-12 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `CHANGELOG.md` | Synced to `#98`–`#110`, `gh-cli-workflows` issue-to-plan & `[v1.35.0]` | T41-12, T41-14 | |

### Dependencies

- **Phase 40 complete (`v1.34.0`, baseline `d20fb5b`):** `23` skills, `17` custom personas (`19` `allowedSubagents`), `95` rules (`55/40`), Pass 5 across `226` files, OS-awareness parity.
- **Inter-workstream ordering:** `T41-01` → `T41-02` → `T41-03` unlocks parallel `T41-04` (`modes/`), `T41-05` (`sdd-spec-author`/`sdd-snapshot-agent`/`gh-workflows-runner`), and `T41-06` (`task-reviewer`/`task-verifier`/`git-workflows-runner`); those unlock parallel `T41-07` (`gh-cli-workflows`), `T41-08` (`task-review`/`task-merge`/`git-workflows`), `T41-09` (`release-*`), `T41-10` (SDD lifecycle skills), and `T41-11` (`task-verify`/`task-implement`); all converge into `T41-12` → `T41-13` → `T41-14` → `T41-15`.
- **Governance tools:** `skill-creator` (§7.5 / `D-08`) before editing `skills/`; `subagent-creator` (§7.6 / `D-09`) before editing `agent_personas/`; `python3 -m venv --system-site-packages` (Windows: `py -3 -m venv`) for `pyyaml`; `date +%Y-%m-%d` (`Get-Date -Format yyyy-MM-dd`) for dated entries (`C-05`).

### Exit Criteria

- [x] **EC-41-A1:** `DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, and `SPEC-233`–`SPEC-242` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#98`–`#110` open baseline verified.
- [x] **EC-41-A2:** `specs/constitution.md` amended to `v1.26` (with `D-21` approval) and `specs/requirements.md` updated for `#98`–`#110` and `gh-cli-workflows` issue-to-plan.
- [x] **EC-41-B1:** `rules/sdd-rules.md` retains all `95` exact rule IDs (`50` always-on + `45` conditional with `S-20`–`S-24` relocated), `T-10` uses `Validation` block, and `D-03` references `D-22`.
- [x] **EC-41-B2:** `modes/sdd-assistant.yaml` resolves `#98`–`#105`, `#107`–`#108` DRYly and adds the **GitHub Issue-to-Plan** workflow/option & triggers; `ci-validate-personas.sh` and `ci-lint.sh` pass.
- [x] **EC-41-C1:** `sdd-spec-author.md`, `sdd-snapshot-agent.md`, and `gh-workflows-runner.md` updated for `#98`, `#99`, `#107`, and issue-reading planning support; `ci-validate-personas.sh` passes.
- [x] **EC-41-C2:** `task-reviewer.md`, `task-verifier.md`, and `git-workflows-runner.md` updated for `#102`, `#103`, `#106`, and `#109`; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`).
- [x] **EC-41-D1:** `skills/gh-cli-workflows/` reads single/multiple GitHub issues, classifies ambiguity, generates structured remediation plans (`templates/issue-remediation-plan.md`), documents `in-progress` → close-with-SHA lifecycle, stays `<= 500` lines, and passes `validate-skill.sh` + `test_gh_scripts.sh`.
- [x] **EC-41-D2:** `skills/{task-review,task-merge,git-workflows}/` remediated for `#101`, `#102`, `#103`, `#105`, `#106`, `#108`, and `#110` (`SKILL.md <= 500L`, `validate-skill.sh` passes).
- [x] **EC-41-D3:** `skills/release-{prepare,publish}/SKILL.md` remediated for `#100` (zero `git commit`/`--amend` in `release-publish`, OS-aware `VERSION`/clean-tree check, mode QA delegation) and `#101`.
- [x] **EC-41-D4:** `skills/sdd-rotate-phase`, `sdd-status`, and the 6 SDD authoring skills remediated for `#98`, `#99`, `#101`, and `#108` (zero `CHANGELOG.md` writes outside `release-prepare`; Check-8-safe headless notes).
- [x] **EC-41-D5:** `skills/{task-verify,task-implement}/` remediated for `#108` and `#109` (`Validation` block, DRY `D-25` Step 1.5, standalone qualifier).
- [x] **EC-41-E1:** All 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-233`–`SPEC-242` `Implemented`) synchronized.
- [x] **EC-41-E2:** Full CI suite passes (`ci-lint.sh` Passes 1–5 across `227` files, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), all 13 GitHub issues (`#98`–`#110`) closed citing resolving commit SHAs (`0` open, `0` `in-progress`), and DRY/portability/OS-awareness audit passes.
- [ ] **EC-41-E3:** `specs/phases/phase-41/{plan,tasks}.md` `<= 1,000` lines; all 23 `skills/*/SKILL.md` `<= 500` lines; frozen `specs/phases/phase-01`–`phase-40` unmodified vs `d20fb5b`; `RSK-P41-01`–`RSK-P41-06` mitigated (`0` open `🔴` risks).
- [ ] **EC-41-F1:** `VERSION` is `1.35.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.35.0"`.
- [ ] **EC-41-F2:** `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.35.0]`, and `./scripts/release.sh --dry-run 1.35.0` exits `0`.
- [ ] **EC-41-F3:** Release PR passes all GitHub Actions checks, tag `v1.35.0` & GitHub Release published, Phase 41 frozen in place with 7-section `specs/phases/phase-41/notes.md`, and post-merge closeout landed via `chore/phase-41-closeout`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Date passing, changelog ownership & publish cleanup (`#98`, `#99`, `#100`) | `#98` Option 1: parent passes `date: "<YYYY-MM-DD>"` (keep `execute` omitted on `sdd-spec-author`/`sdd-snapshot-agent`). `#99` Option 1: `release-prepare` is sole `CHANGELOG.md` writer. `#100`: remove commit/`--amend` from `release-publish` (verify only) and delegate post-publish QA under mode. |
| D2 | Gate handoff, headless delegation & runner contracts (`#101`, `#104`, `#107`, `#108`) | `#101` Option 1: parent owns Gates 1–5 with exact-payload pre-approval handoff. `#104`: DRY input derivation, explicit named inputs (`scope: "pre-merge"` / `"all"`, `run_full_suite: true`) & JSON failure fields. `#107`: skip Stage 1 root edits when concurrent + `defer_root_edits` persona guard. `#108`: single canonical headless rule in mode + compact notes in all 10 delegated skills. |
| D3 | Review verdicts, 5-input scope & `S-25` / `D-22` (`#102`, `#103`, `#105`, `#106`, `#110`) | `#102`: unified 5 dimension titles + lossless mapping (`approve`=all `pass`, `comment`=`NEEDS CHANGES`/incomplete halt, `request-changes`=`BLOCKED`). `#103` Option 1: add `paths` & `diff_range` to `task-reviewer`/`task-review`. `#105`/`#110`: remove hardcoded `default: main` and use DRY `D-22` pointers. `#106`: generalize `git-workflows` Workflow 1 & `task-merge` to all 5 `S-25` branches + dynamic protected `<base-branch> ∪ {main, master, develop}`. |
| D4 | Terminology & conditional `S-20`–`S-24` (`#109`) | Standardize `Validation` block (legacy parse fallback only), align `task-verifier` `suggested_task_record`, add DRY `D-25` Step 1.5, relocate `S-20`–`S-24` under `## Skills-Repository Rules (Conditional)` (`50/45=95`), qualify `task-implement:117` standalone. |
| D5 | `gh-cli-workflows` Issue-to-Plan, issue lifecycle & `v1.35.0` | Add OS-aware single/multi-issue reading, ambiguity classification & remediation plan template/workflow to `gh-cli-workflows` + `gh-workflows-runner` + `modes/sdd-assistant.yaml`; enforce `in-progress` → closed-with-SHA lifecycle on `#98`–`#110`; sync all governance/docs/specs and target **`MINOR` release `v1.35.0`**. |
