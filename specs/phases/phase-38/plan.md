# Phase 38 Plan — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability (`v1.32.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.32.0` (`1.31.0` → `1.32.0`, MINOR)  
**Planned On:** 2026-12-25  
**Baseline:** `VERSION` `1.31.0`; planning baseline commit `6c09798` (`main`); prior frozen phase `specs/phases/phase-37/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-38/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 38 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability

### Objectives

1. **Goal 1 — Consolidate Delegation, Rule Loading, Preconditions & Skill Taxonomy DRYly (`#55`, `#56`, `#57`, `#58`, `#65`, `#66`, `#70`):**
   - Consolidate all 5 repeated delegation/built-in-agent/override blocks in `modes/sdd-assistant.yaml` into a single canonical `SUBAGENT DELEGATION — MANDATORY (C-20)` section in `roleDefinition`, replacing the 4 repeated copies with short pointers (`#55`, `#66`). Document the residual external Bob platform-prompt conflict strictly in this repo's `specs/decisions.md` (never cited from installed runtime files).
   - Consolidate all 4 repeated rule-loading blocks in `modes/sdd-assistant.yaml` into one `NORMATIVE RULES — MANDATORY LOADING` definition in `roleDefinition` that skips redundant `read_file` when already injected as a project rule, clarifies state-changing/review/release vs. read-only scope, preserves workspace-first → global `~/.bob/rules-sdd-assistant/sdd-rules.md` fallback, and includes an actionable stop message with the public GitHub repository URL and `install.sh` / `install.ps1` commands (`#56`, `#65`).
   - Unify the Missing-`specs/` precondition into a single canonical 4-state rule in `rules/sdd-rules.md` (`D-25` Step 4: uninitialized, constitution-only, phase-only, both present) plus the single list of 4 standalone/read-only exceptions, replacing the duplicated block in `modes/sdd-assistant.yaml` with a 1-line pointer (`#58`).
   - Switch `modes/sdd-assistant.yaml` and the 8 affected skills from stale `"3-step"` counts to count-free `deterministic phase resolution (D-25)` (`#57`).
   - Add a concise `C-20` failure-fallback header to `AVAILABLE SKILLS` in `modes/sdd-assistant.yaml` and tag all **23** skills inline across the 3 execution tiers + context-dependent meta tier (`[parent]`, `[dual: <persona> / parent]`, `[delegated: <persona>]`, `[task-implementer / ad-hoc parent]`) with zero duplicated skill lists (`#70`).

2. **Goal 2 — Fix Task Execution Gates, Runner Inputs, `C-14` Tool Reference & Universal Line-Count Rule (`#62`, `#63`, `#64`, `#67`, `#68`, `#69`):**
   - Reorder Task Execution Stages 3–4 and Example 3 in `modes/sdd-assistant.yaml` so `git-workflows-runner` runs **before** Gate 1 (`C-15`) using the proposed commit message (`#62`, `#67`), list explicit ordered gates with inputs (**Gate 1** commit → **Gate 5** push → `gh-workflows-runner` + **Gate 2** PR omitted when `--no-pr`), and state that a post-gate check failure re-opens that gate (`#62`, `#69`).
   - Add optional `commit_message` input to `agent_personas/git-workflows-runner.md` (validating it via `validate_commit.sh` / `validate_commit.py`, falling back to `git log -1` only when omitted) (`#67`).
   - Fix all three stale references in `agent_personas/task-implementer.md` lines 41–42: `.bob/rules-sdd-assistant/sdd-rules.md` (+ global fallback), `qa-go`/`qa-python`/`qa-rust`/`qa-bash`/`qa-powershell`, and `.bob/agents/` (+ `agent_personas/` source fallback per `D-09`) (`#68`).
   - Reword `C-14` in `rules/sdd-rules.md`, the `modes/sdd-assistant.yaml` summary, and `skills/git-workflows/SKILL.md` to drop the non-existent `create_pull_request` tool and specify `git-workflows` / `gh pr create` after Gate 2 (`#64`).
   - Apply maintainer-selected **Option 1** for `#63`: drop `"Phase 32+"` from `D-24` in `rules/sdd-rules.md` and across reusable `skills/sdd-*/SKILL.md` so `wc -l <= 1000` applies universally to all active/new phases while exempting pre-existing `Status: 🔒 Frozen` phases; extend `scripts/ci-lint.sh` Pass 3 to enforce `<= 1,000` lines on `NN >= 32` **and** any non-`🔒 Frozen` phase spec.

3. **Goal 3 — Standardize Non-Task Branching, Post-Merge Closeout & Two-Phase Release Pipeline (`#59`, `#60`, `#61`):**
   - Expand `S-25` (and reference from `D-23`) in `rules/sdd-rules.md` once with canonical non-task branch conventions: `docs/<slug>`, `chore/phase-<NN>-closeout`, and `release/v<X.Y.Z>`.
   - Add one compact **Shared Stage 0 (Branch & Landing Policy — `C-01`, `S-25`, `D-23`)** block above Structured SDD Workflows in `modes/sdd-assistant.yaml`, with concise 1-line Stage 0 and landing-policy pointers on Workflows 1, 2, 5, and Knowledge Capture (`#60`).
   - Standardize `--stage post-merge` closeout on short-lived branch `chore/phase-<NN>-closeout` cut from `<base-branch>` (landing via Gates 1/5/2/3, or direct `<base-branch>` commit only with explicit `C-01` approval) across `modes/sdd-assistant.yaml` (Workflow 5 + Example 5), `skills/sdd-rotate-phase/SKILL.md`, and `agent_personas/sdd-snapshot-agent.md` (`#59`).
   - Reorder Workflow 4 (Release Pipeline) and Example 4 in `modes/sdd-assistant.yaml` into a compact, repo-agnostic two-phase pipeline (Stage 0 baseline clean-tree preflight on `<base-branch>` → Stage 1 prep on `release/v<X.Y.Z>` → Stage 2 land prep PR via `git-workflows`/`task-merge` per Gates 1/5/2/3 or `C-01` → Stage 3 final preflight + Gate 4 `C-18` & Gate 5 `C-19` tag push → Stage 4 publish & QA), and update `agent_personas/release-preflight-checker.md` to tolerate untracked `release-notes/RELEASE_NOTES.md` when drafting (`#61`).

4. **Goal 4 — Eliminate Post-Install Dead References Across All 4 Installed Asset Classes & Add CI Portability Guard:**
   - **Correction 1 (`modes/sdd-assistant.yaml`):** Replace repo-only `§2.6`, `specs/constitution.md §7.5`, and `specs/constitution.md §7.6` citations with generic rule IDs (`D-24`, `D-08`, `D-09`), and keep DRY inline/pointer formatting across all Phase 38 mode edits.
   - **Correction 2 (`rules/sdd-rules.md`):** Remove repo-only `DEC-P33-04` / `DEC-P34-06` / `modes/sdd-assistant.yaml` citations from header prose and `(specs/constitution.md §2.6)` from `D-24`.
   - **Correction 3 (`agent_personas/`):** Remove repo-only `specs/constitution.md §2.6`/`§7.5`/`§7.6`, `DEC-P33-02`, and removed `phase-file-examples/` citations from `sdd-snapshot-agent.md`, `sdd-phase-planner.md`, `sdd-spec-validator.md`, and `task-implementer.md`; keep `release-preflight-checker.md` free of hard-coded repo scripts.
   - **Correction 4 (`skills/`):** Remove dead `specs/root-files-conventions.md` (`skills/release-prepare/SKILL.md`), removed `phase-file-examples/` references (`sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-rotate-phase`), and internal `DEC-P30-*` / `DEC-P33-02` IDs (`subagent-creator`, `sdd-rotate-phase`), pointing to each skill's own bundled `templates/` and `references/`.
   - Add an automated post-install portability lint check (Pass 5 in `scripts/ci-lint.sh`) blocking repo-only leaks in installed assets (`modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, `skills/*/SKILL.md`).

5. **Goal 5 — Track Every GitHub Issue Active → Closed With Commit SHA, Synchronize All Governance Files & Publish `v1.32.0`:**
   - Move every GitHub issue (`#55`–`#70`) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting its work, and close each issue once resolved and verified removing `in-progress` with a comment citing the resolving commit SHA(s).
   - Synchronize all required governance files at phase end: all 6 `AGENTS.md` files (incl. removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`constitution.md` v1.22 → v1.23, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-38/{plan,tasks,validation,notes}.md`).
   - Run full CI validation, bump `VERSION` → `1.32.0`, sync all 23 skills, validate `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, rehearse `./scripts/release.sh --dry-run 1.32.0`, merge PR, publish tag `v1.32.0`, and freeze Phase 38 in place via `chore/phase-38-closeout`.

---

### GitHub Issues Resolution Matrix (`#55`–`#70`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing the resolving commit SHA(s)** once verified.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY & Portable) |
|-------|-----------|---------|------------------------|-------------------------------------|
| `#55` | A, C | T38-01, T38-04 | `specs/decisions.md`, `modes/sdd-assistant.yaml` | Single delegation override in `roleDefinition` + `C-20` (pointers elsewhere via `#66`); residual platform-prompt ADR strictly in `specs/decisions.md` (not cited by mode) |
| `#56` | C | T38-04 | `modes/sdd-assistant.yaml` | Keep workspace-first → global `~/.bob/rules-sdd-assistant/sdd-rules.md` lookup once in `roleDefinition` with GitHub repo URL + `install.sh`/`install.ps1` (`--workspace`, `--clean`) commands |
| `#57` | C, D | T38-04, T38-08 | `modes/sdd-assistant.yaml`, 8 `skills/*/SKILL.md` | Replace stale `3-step` counts with count-free `deterministic phase resolution (D-25)` in mode and 8 skills |
| `#58` | B, C | T38-03, T38-04 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Canonical 4-state Missing-`specs/` precondition + 4 read-only exceptions owned solely by `D-25` Step 4; 1-line pointer in mode |
| `#59` | B, C, D | T38-03, T38-06, T38-07, T38-08 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/sdd-snapshot-agent.md`, `skills/sdd-rotate-phase/SKILL.md` | Add `chore/phase-<NN>-closeout` to `S-25`; run `post-merge` on closeout branch + Gates 1/5/2/3 (or direct push only with explicit `C-01` approval) |
| `#60` | B, C | T38-03, T38-06 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Expand `S-25`/`D-23` (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`); add compact Shared Stage 0 + 1-line landing pointers on Workflows 1, 2, 5 & Knowledge Capture |
| `#61` | B, C, D | T38-03, T38-06, T38-07 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/release-preflight-checker.md` | Compact repo-agnostic Two-Phase Release Pipeline (clean baseline preflight → `release/v<X.Y.Z>` prep → land PR → re-check + Gate 4/5 → publish); preflight tolerates untracked `RELEASE_NOTES.md` |
| `#62` | C | T38-05 | `modes/sdd-assistant.yaml` | Run `git-workflows-runner` before Gate 1; explicit Gate 1 → Gate 5 → `gh-workflows-runner` + Gate 2 order; post-gate check failure re-opens gate |
| `#63` | B, D | T38-03, T38-08, T38-09 | `rules/sdd-rules.md`, `skills/sdd-*/SKILL.md`, `scripts/ci-lint.sh` | Option 1 (maintainer-selected): drop `Phase 32+` from `D-24` & skills (universal `<= 1,000` lines; pre-existing frozen phases exempt); extend `ci-lint.sh` Pass 3 to `NN >= 32` + any non-frozen phase |
| `#64` | B, C, D | T38-03, T38-04, T38-08 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `skills/git-workflows/SKILL.md` | Reword `C-14`, mode summary, and `git-workflows/SKILL.md` to use `git-workflows` / `gh pr create` after Gate 2 (dropping `create_pull_request`) |
| `#65` | C | T38-04 | `modes/sdd-assistant.yaml` | Single `NORMATIVE RULES` definition with scope split and context-injection guard skipping redundant `read_file`; pointers from other 4 spots |
| `#66` | C | T38-04 | `modes/sdd-assistant.yaml` | Keep single full `SUBAGENT DELEGATION` block (citing `C-20`) in `roleDefinition`; replace 4 copies with concise pointers |
| `#67` | C, D | T38-05, T38-07 | `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md` | Add optional `commit_message` input to `git-workflows-runner.md` (fallback `git log -1` only when omitted) and pass proposed message from Stage 4 |
| `#68` | D | T38-07 | `agent_personas/task-implementer.md` | Fix lines 41–42: `.bob/rules-sdd-assistant/sdd-rules.md` (+ global fallback), `qa-go`/`qa-python`/`qa-rust`/`qa-bash`/`qa-powershell`, `.bob/agents/` (+ `agent_personas/` source fallback) |
| `#69` | C | T38-05 | `modes/sdd-assistant.yaml` | Order Task Execution Stage 4 & Example 3 as Gate 1 (`C-15`) → Gate 5 (`C-19`) → conditional Gate 2 (`C-16`, omitted on `--no-pr`) |
| `#70` | C | T38-04 | `modes/sdd-assistant.yaml` | Add 2-line `C-20` fallback header under `AVAILABLE SKILLS` and inline execution-tier tags covering all 23 skills with zero duplicated lists |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 38 governance baseline (`DEC-P38-01`–`DEC-P38-06` incl. `#55` residual ADR, `RSK-P38-01`–`RSK-P38-05`, `SPEC-210`–`SPEC-216`), `specs/plan.md` verified, `in-progress` label & `#55`–`#70` baseline | A | T38-01 | governance |
| `specs/constitution.md` amended (v1.22 → v1.23) & `specs/requirements.md` updated for post-install portability invariant, 4-state `D-25` Step 4, `post-merge` closeout branch, universal active-phase line cap & `phase-file-examples/` removal | A | T38-02 | governance |
| `rules/sdd-rules.md` updated (`95` rules preserved): `C-14`, `S-25`/`D-23`, `D-24`, `D-25` Step 4 + Portability Correction #2 | B | T38-03 | refactor |
| `modes/sdd-assistant.yaml` DRY consolidation & Portability Correction #1 (`#55`, `#56`, `#57`*, `#58`, `#64`*, `#65`, `#66`, `#70`) | C | T38-04 | fix |
| `modes/sdd-assistant.yaml` Task Execution gate ordering, `commit_message` handoff & `--no-pr` conditioning (`#62`, `#67`*, `#69`) | C | T38-05 | fix |
| `modes/sdd-assistant.yaml` Shared Stage 0 branching, `chore/phase-<NN>-closeout` post-merge & repo-agnostic Two-Phase Release Pipeline (`#59`*, `#60`, `#61`*) | C | T38-06 | fix |
| `agent_personas/` updates (`git-workflows-runner`, `task-implementer`, `release-preflight-checker`, `sdd-snapshot-agent`, `sdd-phase-planner`, `sdd-spec-validator`) + Portability Correction #3 (`#59`*, `#61`, `#67`, `#68`) | D | T38-07 | fix |
| `skills/` updates (`git-workflows`, `sdd-rotate-phase`, `sdd-constitution`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-status`, `task-implement`, `task-verify`, `release-prepare`, `subagent-creator`) + Portability Correction #4 (`#57`, `#59`, `#63`, `#64`) | D | T38-08 | fix |
| Automated post-install portability lint pass (Pass 5) & non-frozen phase line-cap check (Pass 3) in `scripts/ci-lint.sh` (`#63`, portability guard) | D | T38-09 | testing |
| All required governance files synchronized: all 6 `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` | E | T38-10 | governance |
| Full CI validation, GitHub issue lifecycle audit (`#55`–`#70` all closed with SHAs), portability/DRYness audit, line-limit & frozen-history audits | E | T38-11 | validation |
| Pre-tag gates `V38-01`–`V38-12` recorded, `RSK-P38-01`–`RSK-P38-05` mitigated, `VERSION` → `1.32.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.32.0` | F | T38-12 | release |
| Release PR merged (all CI green), tag `v1.32.0` & GitHub release published, `V38-13`–`V38-15` closed, Phase 38 frozen in place + 7-section `notes.md` via `chore/phase-38-closeout` | F | T38-13 | release |

---

### Workstreams

#### Workstream A — Governance Baseline, Constitution & Issue Setup (`T38-01`–`T38-02`)
- Record `DEC-P38-01` (DRY delegation/rule-loading/precondition consolidation + `#55` residual Bob platform-prompt acceptance strictly in `specs/decisions.md`), `DEC-P38-02` (3-tier + meta inline `AVAILABLE SKILLS` taxonomy for all 23 skills & `C-14` tool update), `DEC-P38-03` (canonical non-task branches in `S-25`, `chore/phase-<NN>-closeout` post-merge, Shared Stage 0 & repo-agnostic Two-Phase Release Pipeline), `DEC-P38-04` (universal active/new-phase `<= 1,000`-line ceiling per maintainer Option 1 on `#63` + frozen-phase exemption), `DEC-P38-05` (post-install portability invariant across `modes/`, `rules/`, `agent_personas/`, `skills/` enforced by `ci-lint.sh` Pass 5), and `DEC-P38-06` (`MINOR` release `v1.32.0`).
- Record `RSK-P38-01`–`RSK-P38-05` in `specs/risk-register.md` and register `SPEC-210`–`SPEC-216` as `Planned` in `specs/spec-index.md`.
- Amend `specs/constitution.md` (v1.22 → v1.23) and `specs/requirements.md` (`T38-02`) to codify the post-install portability invariant, 4-state `D-25` Step 4, `chore/phase-<NN>-closeout` post-merge closeout, universal active-phase line-cap policy, and removal of stale `phase-file-examples/` citations.

#### Workstream B — Rules Consolidation & Remediation (`T38-03`)
- Update `rules/sdd-rules.md` while keeping all `95` rule IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) intact in `- (Letter-##)` prefix format: reword `C-14` (`#64`), extend `S-25` & `D-23` (`#59`, `#60`, `#61`), generalize `D-24` (`#63` Option 1), define the 4-state `D-25` Step 4 + 4 read-only exceptions (`#58`), and remove repo-only header/section citations (Portability Correction #2).

#### Workstream C — Mode DRY Consolidation, Gates, Branching & Release Pipeline (`T38-04`–`T38-06`)
- Execute sequentially on `modes/sdd-assistant.yaml` to avoid edit conflicts:
  - `T38-04`: DRY consolidation of `SUBAGENT DELEGATION` (`#55`, `#66`), `NORMATIVE RULES` (`#56`, `#65`), count-free `D-25` & `C-14` summary (`#57`, `#64`), 1-line `D-25 Step 4` pointer (`#58`), inline-tagged 23-skill `AVAILABLE SKILLS` (`#70`), and Portability Correction #1.
  - `T38-05`: Task Execution Stages 3–4 & Example 3 pre-commit lint ordering (`#62`, `#67`*) and explicit Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`) progression (`#69`).
  - `T38-06`: Compact Shared Stage 0 + 1-line pointers on non-task workflows (`#60`), `chore/phase-<NN>-closeout` post-merge in Workflow 5 & Example 5 (`#59`*), and repo-agnostic Two-Phase Release Pipeline in Workflow 4 & Example 4 (`#61`*).

#### Workstream D — Personas, Skills & CI Portability Enforcement (`T38-07`–`T38-09`)
- `T38-07` (`agent_personas/` via `subagent-creator` §7.6): update `git-workflows-runner.md` (`#67`), `task-implementer.md` (`#68`), `release-preflight-checker.md` (`#61`), `sdd-snapshot-agent.md` (`#59`), and apply Portability Correction #3 across `sdd-snapshot-agent.md`, `sdd-phase-planner.md`, `sdd-spec-validator.md`, and `task-implementer.md`.
- `T38-08` (`skills/` via `skill-creator` §7.5): align `git-workflows` (`#57`, `#64`), `sdd-rotate-phase` (`#59`, `#63`), `sdd-constitution`/`sdd-plan`/`sdd-tasks`/`sdd-validation`/`sdd-status`/`task-implement`/`task-verify` (`#57`, `#63`), and apply Portability Correction #4 across `release-prepare`, `sdd-*`, and `subagent-creator`.
- `T38-09` (`scripts/ci-lint.sh`): add Pass 5 automated post-install portability check scanning `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md` for repo-only references (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P[0-9]`, `specs/constitution\.md.*§[0-9]`), and update Pass 3 to enforce `<= 1,000` lines on `NN >= 32` **and** any non-`🔒 Frozen` phase spec.

#### Workstream E — Governance Synchronization & Full Validation (`T38-10`–`T38-11`)
- `T38-10`: Synchronize all 6 `AGENTS.md` files (removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` → `Implemented`).
- `T38-11`: Run full CI validation (`ci-test.sh all`, `ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`), verify all `16/16` GitHub issues (`#55`–`#70`) are closed citing resolving commit SHAs with `0` lingering `in-progress` labels, verify DRYness/portability greps, verify `phase-38/{plan,tasks}.md <= 1,000` lines, and confirm zero diff on frozen `phase-01`..`phase-37`.

#### Workstream F — Release `v1.32.0` & Freeze-in-Place Closeout (`T38-12`–`T38-13`)
- `T38-12`: Record pre-tag gates `V38-01`–`V38-12`, mitigate `RSK-P38-01`–`RSK-P38-05`, bump `VERSION` → `1.32.0`, sync 23 skills via `scripts/sync-skill-versions.sh`, update `README.md`, `CHANGELOG.md` (`[v1.32.0]`), and `release-notes/RELEASE_NOTES.md`, validate changelog, and rehearse `./scripts/release.sh --dry-run 1.32.0`.
- `T38-13`: Merge release PR (all CI green), publish tag `v1.32.0` & GitHub release, close `V38-13`–`V38-15`, freeze `specs/phases/phase-38/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-38/notes.md`, and land living-doc closeout (`specs/plan.md`, `specs/phases/README.md`, `DEC-P38-06`) via `chore/phase-38-closeout`.

---

## Phase 38 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 38

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-37/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No splitting `rules/sdd-rules.md` or adding/renumbering the 95 existing rule IDs** (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`).
- **No new skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).
- **No changes to external Bob platform prompt text** (`#55` residual documented in `specs/decisions.md` only).
- **No references to repo-only files (`specs/constitution.md §*`, `DEC-P*`, `phase-file-examples/`, `specs/root-files-conventions.md`, `docs/INSTALL.md`, `scripts/release.sh`) inside installed runtime assets.**

### Specs and Governance Update Tracker

| Document | Phase 38 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §2.5/§2.6/§7.6 portability invariant, 4-state `D-25` Step 4, `chore/phase-<NN>-closeout`, universal active-phase line cap, remove `phase-file-examples/` | T38-02 | Version 1.22 → 1.23 |
| `specs/requirements.md` | Post-install portability, DRY mode/rules contract, non-task branching & two-phase release pipeline | T38-02 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 38 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | planning, T38-10, T38-13 | Root roadmap |
| `specs/phases/phase-38/{plan,tasks,validation}.md` | Phase 38 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T38-12, T38-13 | `plan`/`tasks` `<= 1000` lines |
| `specs/phases/phase-38/notes.md` | 7-section retrospective created at closeout | T38-13 | Freeze-in-place |
| `specs/phases/README.md` | Register Phase 38 (`v1.32.0`) | T38-13 | Via `chore/phase-38-closeout` |
| `specs/decisions.md` | `DEC-P38-01`–`DEC-P38-06` appended | T38-01, T38-13 | Append-only |
| `specs/risk-register.md` | `RSK-P38-01`–`RSK-P38-05` added and mitigated | T38-01, T38-12 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-210`–`SPEC-216` added & promoted to `Implemented` | T38-01, T38-10 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` synced (§9.3) | T38-10 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `CHANGELOG.md` | Synced to Phase 38 remediation, portability guard & `[v1.32.0]` | T38-10, T38-12 | |

### Dependencies

- **Phase 37 complete (`v1.31.0`, baseline `6c09798`):** `23` skills, `17` custom personas (`19` `allowedSubagents`), `95` rules in `rules/sdd-rules.md`, surgical uninstall in `install.sh`/`install.ps1`, `phase-file-examples/` removed.
- **Inter-workstream ordering:** `T38-01` → `T38-02` → `T38-03` unlocks parallel `T38-04` (leading `T38-05` → `T38-06` sequentially on `modes/sdd-assistant.yaml`), `T38-07` (`agent_personas/`), and `T38-08` (`skills/`); `T38-04` + `T38-07` + `T38-08` unlock `T38-09` (`ci-lint.sh` Pass 5 & Pass 3); `T38-06` + `T38-09` converge in `T38-10` → `T38-11` → `T38-12` → `T38-13`.
- **Governance tools:** `skill-creator` (§7.5) before editing `skills/`; `subagent-creator` (§7.6) before editing `agent_personas/`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for dated entries (`C-05`).

### Exit Criteria

- [ ] **EC-38-A1:** `DEC-P38-01`–`DEC-P38-06` (incl. `#55` residual ADR), `RSK-P38-01`–`RSK-P38-05`, and `SPEC-210`–`SPEC-216` recorded with zero historical deletions; `in-progress` label & `#55`–`#70` open baseline verified.
- [ ] **EC-38-A2:** `specs/constitution.md` amended to v1.23 and `specs/requirements.md` updated (portability invariant, 4-state `D-25` Step 4, `chore/phase-<NN>-closeout`, universal active-phase line cap, removed `phase-file-examples/` refs).
- [ ] **EC-38-B1:** `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with updated `C-14`, `S-25`/`D-23`, `D-24`, `D-25` Step 4, and zero repo-only `DEC-P*`/`§2.6`/`modes/` leaks.
- [ ] **EC-38-C1:** `modes/sdd-assistant.yaml` consolidates delegation (`#55`, `#66`) and rule loading (`#56`, `#65`), uses count-free `D-25` (`#57`), 1-line `D-25 Step 4` pointer (`#58`), updated `C-14` summary (`#64`), inline-tagged 23-skill `AVAILABLE SKILLS` (`#70`), and zero `§2.6`/`§7.5`/`§7.6` leaks.
- [ ] **EC-38-C2:** Task Execution Workflow 3 & Example 3 run `git-workflows-runner` (with proposed `commit_message`) before Gate 1, enforce Gate 1 → Gate 5 → `gh-workflows-runner` + conditional Gate 2 (`--no-pr`), and re-open gates on post-gate check failure (`#62`, `#69`).
- [ ] **EC-38-C3:** Compact Shared Stage 0 + 1-line pointers cover all non-task file-editing workflows (`#60`), `post-merge` runs on `chore/phase-<NN>-closeout` (`#59`), and Release Pipeline + Example 4 follow the repo-agnostic two-phase flow with Gate 4 + Gate 5 (`#61`).
- [ ] **EC-38-D1:** `agent_personas/` updated (`git-workflows-runner`, `task-implementer`, `release-preflight-checker`, `sdd-snapshot-agent`, `sdd-phase-planner`, `sdd-spec-validator`) resolving `#59`, `#61`, `#67`, `#68` and Portability Correction #3; `ci-validate-personas.sh` passes.
- [ ] **EC-38-D2:** `skills/` updated (`git-workflows`, `sdd-rotate-phase`, `sdd-constitution`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-status`, `task-implement`, `task-verify`, `release-prepare`, `subagent-creator`) resolving `#57`, `#59`, `#63`, `#64` and Portability Correction #4; `validate-skill.sh` passes.
- [ ] **EC-38-D3:** `scripts/ci-lint.sh` enforces Pass 5 post-install portability across all 4 installed asset classes (0 leaks) and Pass 3 `<= 1,000`-line check on `NN >= 32` + any non-`🔒 Frozen` phase spec.
- [ ] **EC-38-E1:** All required governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` `Implemented`).
- [ ] **EC-38-E2:** All 16 GitHub issues (`#55`–`#70`) moved through `in-progress` and closed citing resolving commit SHAs (`0` open, `0` `in-progress`); full CI suite passes (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`).
- [ ] **EC-38-E3:** `specs/phases/phase-38/{plan,tasks}.md` `<= 1,000` lines; frozen `specs/phases/phase-01`–`phase-37` unmodified vs `6c09798`; `RSK-P38-01`–`RSK-P38-05` mitigated (`0` open `🔴` risks).
- [ ] **EC-38-F1:** `VERSION` is `1.32.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.32.0"`.
- [ ] **EC-38-F2:** `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.32.0]`, and `./scripts/release.sh --dry-run 1.32.0` exits `0`.
- [ ] **EC-38-F3:** Release PR passes all GitHub Actions checks, tag `v1.32.0` & GitHub release published, Phase 38 frozen in place with 7-section `specs/phases/phase-38/notes.md`, and post-merge closeout landed via `chore/phase-38-closeout`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | DRY consolidation (`#55`, `#56`, `#65`, `#66`, `#70`) | Single canonical definitions for `SUBAGENT DELEGATION` and `NORMATIVE RULES` in `roleDefinition` with 1-line pointers elsewhere; record `#55` residual Bob platform-prompt conflict only in `specs/decisions.md`; annotate all 23 `AVAILABLE SKILLS` inline across 3 execution tiers + meta tier without duplicating skill lists. |
| D2 | Preconditions, phase resolution & line limits (`#57`, `#58`, `#63`, `#64`) | Count-free `per D-25` in mode and skills; canonical 4-state Missing-`specs/` precondition owned solely by `D-25` Step 4; maintainer-selected Option 1 for `#63` (universal `<= 1,000` lines on active/new phases, frozen legacy phases exempt); drop `create_pull_request` from `C-14` and `git-workflows`. |
| D3 | Task gates, non-task branching & release pipeline (`#59`–`#62`, `#67`–`#69`) | Pre-commit `git-workflows-runner` (with optional `commit_message`) before Gate 1, then Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`); add `docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` to `S-25`; compact Shared Stage 0 + 1-line workflow pointers; repo-agnostic Two-Phase Release Pipeline. |
| D4 | Post-install portability across all 4 asset classes | Installed assets (`modes/`, `rules/`, `agent_personas/`, `skills/`) must never reference repo-only files (`specs/constitution.md §*`, `DEC-P*`, `phase-file-examples/`, `specs/root-files-conventions.md`, `docs/INSTALL.md`, `scripts/release.sh`); enforce in `scripts/ci-lint.sh` Pass 5. |
| D5 | GitHub issue lifecycle & `v1.32.0` release | Move each issue (`#55`–`#70`) to active (`in-progress` + `@me`) before starting work, close removing `in-progress` citing resolving commit SHA(s) once verified, sync all governance/docs/specs, and target **`MINOR` release `v1.32.0`**. |
