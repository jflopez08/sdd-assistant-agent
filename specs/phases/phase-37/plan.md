# Phase 37 Plan — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall (`v1.31.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.31.0` (`1.30.0` → `1.31.0`, MINOR)  
**Planned On:** 2026-12-25  
**Baseline:** `VERSION` `1.30.0`; planning baseline commit `35a7597` (`main`); prior frozen phase `specs/phases/phase-36/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-37/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 37 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall

### Objectives

1. **Goal 1 — Fix Subagent Delegation, Built-In Agents & `use_skill` Tool Contracts (`#38`, `#39`, `#40`):**
   - Update `modes/sdd-assistant.yaml` `allowedSubagents:` to retain all 17 custom personas **and** add IBM Bob's two built-in agents (`explore`, `general`) for ad-hoc/exploration delegation (`#38`).
   - Update all ~40 `spawn_subagent(...)` calls and rule prose in `modes/sdd-assistant.yaml` and `rules/sdd-rules.md` (`C-20`, `T-07`) so named workflow stages pass `name: "<persona>"` (e.g., `name: "task-reviewer"`), while reserving `general` and `explore` for ad-hoc/non-persona delegation.
   - Update `scripts/ci-validate-personas.sh` Check 4 to allow-list built-in agents (`explore`, `general`) alongside exact 1:1 parity with the 17 custom personas in `agent_personas/`.
   - Add explicit precedence in `C-20` and `modes/sdd-assistant.yaml` stating that mandatory workflow delegation overrides the generic `spawn_subagent` "do it yourself" default (`#39`).
   - Replace invalid `use_skill: { skill: ..., input: ... }` examples in `modes/sdd-assistant.yaml` with `use_skill` using `skill_name: "<skill>"` plus plain-language parameter descriptions, and document that skill parameters are conveyed in conversation after activation (`#40`).

2. **Goal 2 — Fix Installed Paths, Release Consistency, Base-Branch Resolution & Missing-`specs/` Behaviour (`#41`, `#42`, `#43`, `#44`, `#46`, `#50`):**
   - Keep workspace-first (`.bob/rules-sdd-assistant/sdd-rules.md`) + global-fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md`) loading, define the canonical lookup once in `modes/sdd-assistant.yaml`, reference it elsewhere, and add a defined stop-and-install error when neither file exists (`#41`).
   - Replace non-existent runtime path references (`rules/sdd-rules.md`, `agent_personas/`) with installed paths (`.bob/rules-sdd-assistant/sdd-rules.md` with global fallback; `.bob/agents/` and `~/.bob/agents/`) across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` (`D-09`), `skills/task-review/`, and `agent_personas/task-reviewer.md` (`#42`).
   - Standardize the release notes path on `release-notes/RELEASE_NOTES.md` across `modes/sdd-assistant.yaml` (Timestamp Guard, Release Pipeline Outputs, Completion Criteria, Example 4), matching skills and `release-changelog-validator` (`#43`).
   - Align `release-prepare` invocations in Release Pipeline Stage 1 and Example 4 of `modes/sdd-assistant.yaml` with `skills/release-prepare/SKILL.md` (remove non-existent `mode: "audit"`; analyze git history, propose SemVer bump unless user supplies one, confirm bump, draft `release-notes/RELEASE_NOTES.md`) (`#44`).
   - Generalize Release Pipeline Prerequisites from `main` to `<base-branch> (default: main)`, update `agent_personas/release-preflight-checker.md` to accept optional `base_branch`, and document canonical 3-step `<base-branch>` resolution once in `rules/sdd-rules.md` (`#46`).
   - Add a missing-`specs/` precondition to `GENERAL REQUEST WORKFLOW` and Step 4 to `D-25` (stop, report missing paths, offer SDD Setup & Bootstrap), and enumerate read-only/standalone workflows permitted without `specs/` with caveats (`#50`).

3. **Goal 3 — Clarify Rule Scoping, Skill Taxonomy, Pipeline Reporting & Workflow Precedence (`#45`, `#47`, `#48`, `#49`):**
   - Keep `rules/sdd-rules.md` as a single consolidated file (`95` rules, unchanged IDs, `- (Letter-##)` format) while moving skills-repo-only rules (`S-01`–`S-13`, `S-28`–`S-29`, `S-31`–`S-33`, `T-03`–`T-06`, `D-08`) into a clearly labelled conditional section (*applies only when `SKILL.md` files exist per `D-22`*) and removing/generalizing undefined references (`§3.1`, `Gate V-03`, `Workstream A/B`) (`#45`).
   - Name the 8 spec-authoring skills in Setup & Bootstrap Purpose, rename the `roleDefinition` skills heading to `AVAILABLE SKILLS` (dropping hard-coded `(23)`), and group the 23 skills by category (`#47`).
   - Amend `D-15` (cross-referencing `C-04`) to specify writing `none (<reason>)` for commit SHA and PR URL when no commit or PR was produced (`#48`).
   - State explicitly in `modes/sdd-assistant.yaml` that structured workflow stages are part of requested scope (base "stop and report" rule applies only outside defined stages), require announcing the workflow and stages up front in Step 4, and label all optional/user-gated stages across the 5 workflows (`#49`).

4. **Goal 4 — Add Surgical Uninstall (`-u` / `--uninstall` and `-Uninstall` / `-u`) to Both Installers:**
   - Extend `install.sh` with `-u` / `--uninstall` and `install.ps1` with `[Alias("u")] [switch] $Uninstall` to cleanly and idempotently remove **only `sdd-assistant-agent`-owned items**:
     - The 23 managed skill directories in `SKILLS_DIR` (using embedded canonical list merged with local discovery so piped/offline `--uninstall` works without downloading a tarball).
     - The 17 managed agent persona `.md` files in `AGENTS_DIR`.
     - `sdd-rules.md` inside `RULES_DIR` (removing `rules-sdd-assistant/` if empty after removal).
     - Only the `slug: sdd-assistant` entry in `${MODES_DIR}/custom_modes.yaml` (with timestamped backup and round-trip YAML validation, leaving all other custom modes intact).
   - Full support for `--workspace` / `-w` (`-Workspace`), `--dry-run` (`-DryRun`), custom `SKILLS_DIR`/`AGENTS_DIR`/`RULES_DIR`/`MODES_DIR` env overrides, and optional `--clean` (`-Clean`) pairing for legacy retired artifacts.
   - Add automated integration test coverage verifying global + workspace install, `--uninstall --dry-run`, real `--uninstall` (preserving unrelated user skills/personas/modes), and idempotency (second run exits 0 cleanly).

5. **Goal 5 — Enforce GitHub Issue Lifecycle Tracking, Synchronize All Governance Files & Publish `v1.31.0`:**
   - Track every GitHub issue (`#38`–`#50`) end-to-end: ensure `in-progress` label exists, update `#38` acceptance criteria for built-in `general`/`explore`, assign `@me` + apply `in-progress` when starting each issue, and close each issue removing `in-progress` with a comment citing the exact resolving commit SHA once resolved and verified.
   - Update all required governance files at phase end: `AGENTS.md` (root + all 5 scoped `AGENTS.md` files), `README.md`, `CONTRIBUTING.md`, `docs/` (`INSTALL.md`, `ARCHITECTURE.md`), and `specs/` (`constitution.md` v1.21 → v1.22, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, and `specs/phases/phase-37/{plan,tasks,validation,notes}.md`).
   - Run full CI validation, bump `VERSION` to `1.31.0`, sync all 23 skills, prepare `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, rehearse `./scripts/release.sh --dry-run 1.31.0`, merge PR, tag `v1.31.0`, and freeze Phase 37 in place.

---

### GitHub Issues Resolution Matrix (`#38`–`#50`)

Every issue below follows the lifecycle: **open** → **`in-progress` + assigned `@me`** when its task begins → **closed (remove `in-progress`) citing the resolving commit SHA** once verified.

| Issue | Workstream | Task | Primary Files Affected | Resolution Summary |
|-------|-----------|------|------------------------|--------------------|
| `#38` | B | T37-03 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `scripts/ci-validate-personas.sh` | Add built-in `explore` & `general` to `allowedSubagents`; rewrite named-stage calls & `C-20`/`T-07` to `name: "<persona>"`; allow-list built-ins in CI Check 4 |
| `#39` | B | T37-03 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` | State explicit precedence in `C-20` & mode role/instructions overriding generic "do it yourself" default |
| `#40` | B | T37-04 | `modes/sdd-assistant.yaml` | Replace `use_skill: { skill, input }` with `skill_name: "<skill>"` + prose parameters; document conversational parameter passing |
| `#41` | C | T37-05 | `modes/sdd-assistant.yaml` | Keep workspace-first + global-fallback lookup; centralize canonical path rule once; add stop-and-install error when both are missing |
| `#42` | C | T37-05, T37-06, T37-07 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `skills/task-review/*`, `agent_personas/task-reviewer.md` | Replace `rules/sdd-rules.md` with `.bob/rules-sdd-assistant/sdd-rules.md` (+ global fallback); replace runtime `agent_personas/` with `.bob/agents/` + `~/.bob/agents/` (and update `D-09`) |
| `#43` | C | T37-05 | `modes/sdd-assistant.yaml`, `specs/decisions.md` | Standardize on `release-notes/RELEASE_NOTES.md` in Timestamp Guard, Release Pipeline Outputs/Criteria & Example 4 (`DEC-P37-02`) |
| `#44` | C | T37-05 | `modes/sdd-assistant.yaml` | Remove non-existent `mode: "audit"`; align Stage 1 & Example 4 with `skills/release-prepare/SKILL.md` (propose SemVer bump unless user supplies version) |
| `#45` | C | T37-07 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Move skills-repo-only rules into conditional 5th section (`SKILL.md` presence per `D-22`); generalize `C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`; keep all 95 IDs |
| `#46` | C | T37-05, T37-06, T37-07 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/release-preflight-checker.md` | Replace hard-coded `main` with `<base-branch> (default: main)`; pass `base_branch` to preflight checker; define 3-step resolution once in `D-22` |
| `#47` | C | T37-05 | `modes/sdd-assistant.yaml` | Name the 8 spec-authoring skills in Setup Purpose; rename `roleDefinition` list to `AVAILABLE SKILLS` grouped by category (drop hard-coded `(23)`) |
| `#48` | C | T37-07 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Amend `D-15` (cross-referencing `C-04`) to report `none (<reason>)` when no commit SHA or PR URL exists |
| `#49` | C | T37-05 | `modes/sdd-assistant.yaml` | Add workflow-scope precedence rule; announce workflow + stages up front in Step 4; label optional/user-gated stages across all 5 workflows |
| `#50` | C | T37-05, T37-07 | `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` | Add missing-`specs/` precondition in General Request Workflow + Step 4 in `D-25` (offer Setup & Bootstrap); list allowed read-only/standalone workflows with caveats |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 37 governance baseline: `DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, `SPEC-203`–`SPEC-209`, `in-progress` label, and `#38` AC update | A | T37-01 | governance |
| `specs/constitution.md` amended (v1.21 → v1.22) & `specs/requirements.md` updated for built-in `allowedSubagents`, conditional skills rules section, `<base-branch>`/`D-25` Step 4, and installer `-u`/`--uninstall` | A | T37-02 | governance |
| Issues `#38` & `#39` resolved: built-in `explore`/`general` in `allowedSubagents`, persona-named `spawn_subagent` calls, delegation precedence, and `ci-validate-personas.sh` Check 4 allow-list | B | T37-03 | fix |
| Issue `#40` resolved: all `use_skill` examples in `modes/sdd-assistant.yaml` converted to `skill_name` + conversational prose parameters | B | T37-04 | fix |
| Issues `#41`, `#43`, `#44`, `#47`, `#49` (and mode portions of `#42`, `#46`, `#50`) resolved in `modes/sdd-assistant.yaml` | C | T37-05 | fix |
| Issues `#42` & `#46` skill/persona updates: `skills/task-review/` (via `skill-creator`), `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` (via `subagent-creator`) | C | T37-06 | fix |
| Issues `#45`, `#48`, `#50` (and rules portions of `#42`, `#46`) resolved in `rules/sdd-rules.md` (`95` rules preserved, conditional skills section, `D-09`/`D-15`/`D-22`/`D-25` updates) | C | T37-07 | refactor |
| Surgical `-u` / `--uninstall` implemented in `install.sh` (supporting `--workspace`/`-w`, `--dry-run`, `--clean`, env overrides, offline/piped execution, idempotency) | D | T37-08 | feature |
| Surgical `-Uninstall` (`-u` alias) implemented in `install.ps1` with full parity to `install.sh` | D | T37-09 | feature |
| Automated installer uninstall integration test script/suite added and verified (global + workspace, `--dry-run`, surgical preservation, idempotency) | D | T37-10 | testing |
| All governance files synchronized: `AGENTS.md` + 5 scoped `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `specs/plan.md`, `specs/spec-index.md` | E | T37-11 | governance |
| Full CI validation (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), uninstall smoke tests, issue-closure audit (`#38`–`#50` all closed with SHAs), line-limit & frozen-history audits | E | T37-12 | validation |
| Pre-tag gates `V37-01`–`V37-12` recorded in `specs/phases/phase-37/validation.md`; `RSK-P37-01`–`RSK-P37-05` mitigated; `VERSION` → `1.31.0`, 23 skills synced, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.31.0` | F | T37-13 | release |
| Release PR merged (all CI checks green), tag `v1.31.0` & GitHub release published, `V37-13`–`V37-15` closed, Phase 37 frozen in place + 7-section `specs/phases/phase-37/notes.md` | F | T37-14 | release |

---

### Workstreams

#### Workstream A — Governance Baseline, Constitution & Issue Setup (`T37-01`–`T37-02`)
- Record `DEC-P37-01` (built-in `explore` & `general` in `allowedSubagents` + persona-named `spawn_subagent` calls + `ci-validate-personas.sh` Check 4 allow-list), `DEC-P37-02` (canonical `release-notes/RELEASE_NOTES.md` path), `DEC-P37-03` (single-file `rules/sdd-rules.md` conditional Skills-Repository section with preserved 95 IDs), `DEC-P37-04` (canonical 3-step `<base-branch>` resolution & missing-`specs/` Step 4 in `D-25`), `DEC-P37-05` (surgical `-u`/`--uninstall` & `-Uninstall`/`-u` installer design), and `DEC-P37-06` (`MINOR` release `v1.31.0`).
- Record risks `RSK-P37-01`–`RSK-P37-05` in `specs/risk-register.md` and register `SPEC-203`–`SPEC-209` as `Planned` in `specs/spec-index.md`.
- Confirm `in-progress` GitHub label and updated `#38` acceptance criteria on GitHub.
- Amend `specs/constitution.md` (v1.21 → v1.22) and `specs/requirements.md` (`T37-02`) covering §1.4 (`-u`/`--uninstall` & `-Uninstall`/`-u`), §2.5 (conditional 5th section in `rules/sdd-rules.md`), §2.6 (`D-25` Step 4 missing-`specs/` behaviour), and §7.6 (`allowedSubagents:` permitting built-in `explore` and `general` alongside the 17 custom personas).

#### Workstream B — Subagent & Skill Tool-Contract Fixes (`T37-03`–`T37-04`)
- Mark `#38`, `#39` `in-progress` (`T37-03`): update `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` (`C-20`, `T-07`), and `scripts/ci-validate-personas.sh` Check 4 (`BUILTIN_ALLOWED_SUBAGENTS = {"explore", "general"}`). Verify `grep -n 'name: "general"' modes/sdd-assistant.yaml rules/sdd-rules.md` returns empty for named-persona calls and `./scripts/ci-validate-personas.sh` passes (`17` custom personas + `2` built-in agents = `19` `allowedSubagents`, 0 duplicates). Close `#38` and `#39` citing resolving commit SHA.
- Mark `#40` `in-progress` (`T37-04`): convert every `use_skill: { skill: ..., input: ... }` example in `modes/sdd-assistant.yaml` to `use_skill` with `skill_name: "<skill>"` and plain-language parameter prose; add conversational parameter-passing note. Verify zero `use_skill:.*input:` hits; close `#40` citing resolving commit SHA.

#### Workstream C — Path Resolution, Release Alignment, Rule Scoping & Missing-`specs/` Handling (`T37-05`–`T37-07`)
- Mark `#41`, `#43`, `#44`, `#47`, `#49` (and `#42`, `#46`, `#50`) `in-progress` as their tasks begin:
  - `T37-05` (`modes/sdd-assistant.yaml`): centralize rules lookup + missing-rules error (`#41`), update runtime paths (`#42`), standardize `release-notes/RELEASE_NOTES.md` (`#43`), align `release-prepare` Stage 1 & Example 4 (`#44`), switch release prereq to `<base-branch>` (`#46`), clarify 8-skill subset & `AVAILABLE SKILLS` grouping (`#47`), add workflow-scope precedence + up-front stage announcement + optional-stage labels (`#49`), and add missing-`specs/` precondition + standalone read-only exceptions (`#50`). Close `#41`, `#43`, `#44`, `#47`, `#49` once verified.
  - `T37-06` (`skills/` & `agent_personas/`): consult `skill-creator` (§7.5) before updating `skills/task-review/` (`SKILL.md`, `README.md`, `references/review-checklist.md`) for `#42`; consult `subagent-creator` (§7.6) before updating `agent_personas/task-reviewer.md` (`#42`) and `agent_personas/release-preflight-checker.md` (`#46`, optional `base_branch` input). Validate via `validate-skill.sh` and `ci-validate-personas.sh`.
  - `T37-07` (`rules/sdd-rules.md`): reorganize skills-repo-only rules into the conditional 5th section and generalize undefined references (`#45`), update `D-09` (`#42`), amend `D-15` with `none (<reason>)` (`#48`), define canonical 3-step `<base-branch>` resolution in `D-22` (`#46`), and add Step 4 missing-`specs/` fallback to `D-25` (`#50`). Verify `ci-lint.sh` Pass 4 (`95` rules, 0 malformed bullets, 0 trailing suffixes). Close `#42`, `#45`, `#46`, `#48`, `#50` citing resolving commit SHAs.

#### Workstream D — Surgical Installer Uninstall (`T37-08`–`T37-10`)
- `T37-08` (`install.sh`): add `-u` / `--uninstall` flag to `parse_args`, `print_help`, and `main`. When `--uninstall` is set:
  - Skip tarball download even when piped via `curl ... | bash -s -- --uninstall` by using an embedded canonical list of the 23 skills and 17 personas (merged with local `REPO_DIR` discovery when running from a checkout).
  - Remove only managed skills from `SKILLS_DIR`, managed personas from `AGENTS_DIR`, `sdd-rules.md` from `RULES_DIR` (removing `RULES_DIR` if empty and basename is `rules-sdd-assistant`), and only `slug: sdd-assistant` from `${MODES_DIR}/custom_modes.yaml` (creating timestamped backup, preserving all other modes, round-trip validating YAML).
  - Honor `--workspace`/`-w`, `--dry-run`, custom env vars, and optional `--clean` (also removes legacy `sdd-workflower` / `github-cli` / retired artifacts); print a clear uninstall summary and exit 0 idempotently when already absent.
- `T37-09` (`install.ps1`): add `[Alias("u")] [switch] $Uninstall` with full feature parity (`-Workspace`, `-DryRun`, `-Clean`, env overrides, surgical YAML entry removal, idempotency, updated `Show-Help` and header comments).
- `T37-10` (Testing): add offline integration tests (`scripts/tests/test_install_uninstall.sh` wired into `scripts/ci-test.sh`) verifying: (a) global & workspace install + uninstall, (b) `--uninstall --dry-run` mutates zero files, (c) unrelated user skills/personas/modes survive untouched, and (d) running `--uninstall` twice is idempotent.

#### Workstream E — Governance Synchronization & Full Validation (`T37-11`–`T37-12`)
- `T37-11`: Update all governance and user-facing documentation to reflect the final Phase 37 codebase:
  - All 6 `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`).
  - `README.md` (uninstall flags, updated mode/rules notes, current status).
  - `CONTRIBUTING.md` (updated validation/governance notes as needed).
  - `docs/INSTALL.md` (global & workspace `-u`/`--uninstall` and `-Uninstall`/`-u` docs, `--dry-run`, backup note) and `docs/ARCHITECTURE.md` (built-in `explore`/`general` in `allowedSubagents`, 5-section conditional `rules/sdd-rules.md` layout, updated workflow/delegation diagrams/tables).
  - Living `specs/` (`specs/plan.md`, `specs/spec-index.md` promoting `SPEC-203`–`SPEC-209` → `Implemented`).
- `T37-12`: Run full CI validation (`./scripts/ci-test.sh all`, `./scripts/ci-lint.sh`, `./scripts/ci-validate.sh`, `./scripts/ci-validate-personas.sh`), execute uninstall integration tests, verify all 13 GitHub issues (`#38`–`#50`) are closed citing resolving commit SHAs with no lingering `in-progress` label, verify `phase-37/{plan,tasks}.md <= 1000` lines, and verify empty diff on frozen `phase-01`..`phase-36`.

#### Workstream F — Release `v1.31.0` & Freeze-in-Place Closeout (`T37-13`–`T37-14`)
- `T37-13`: Record pre-tag gates `V37-01`–`V37-12` in `specs/phases/phase-37/validation.md`, transition `RSK-P37-01`–`RSK-P37-05` to `🟢 Mitigated`, bump `VERSION` to `1.31.0`, sync all 23 skills via `scripts/sync-skill-versions.sh`, update `README.md`, `CHANGELOG.md` (`[v1.31.0]`), and `release-notes/RELEASE_NOTES.md`, validate via `scripts/validate-changelog.sh`, and rehearse `./scripts/release.sh --dry-run 1.31.0`.
- `T37-14`: Open and merge release PR (all GitHub Actions checks green, including `pwsh` AST check on `install.ps1` and `ci-validate-personas.sh` Check 4), publish tag `v1.31.0` & GitHub release, close `V37-13`–`V37-15`, freeze `specs/phases/phase-37/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-37/notes.md`, and update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06`.

---

## Phase 37 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 37

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-36/`, `phase-file-examples/`, `phase-planning-prompts/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No splitting `rules/sdd-rules.md` into multiple files and no renumbering of the 95 existing rule IDs** (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`).
- **No removal of unrelated user skills, personas, or custom modes during `-u` / `--uninstall`** — uninstall is strictly surgical to `sdd-assistant-agent`-owned items.
- **No new custom skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore` and `general` in `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).
- **No platform-side Bob tool changes** (e.g., upstream `use_skill` schema or platform `spawn_subagent` text are out of repo scope; handled via mode/rule precedence and prose conventions).

### Specs and Governance Update Tracker

| Document | Phase 37 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §1.4 `-u`/`--uninstall` & `-Uninstall`/`-u`; §2.5 conditional 5th section in `sdd-rules.md`; §2.6 `D-25` Step 4; §7.6 built-in `explore`/`general` in `allowedSubagents` | T37-02 | Version 1.21 → 1.22 |
| `specs/requirements.md` | Uninstall capability, built-in subagents, missing-`specs/` & conditional rule scoping | T37-02 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 37 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | T37-01, T37-11, T37-14 | Root roadmap |
| `specs/phases/phase-37/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T37-14 | `wc -l <= 1000` |
| `specs/phases/phase-37/tasks.md` | `T37-01`–`T37-14` (`🔵 Active` → `🔒 Frozen` in place) | planning, T37-14 | `wc -l <= 1000` |
| `specs/phases/phase-37/validation.md` | `V37-01`–`V37-15` (`🔵 Active` → `🔒 Frozen` in place) | planning, T37-13, T37-14 | Pre-tag vs. release |
| `specs/phases/phase-37/notes.md` | 7-section retrospective created at closeout | T37-14 | Freeze-in-place |
| `specs/phases/README.md` | Register Phase 37 (`v1.31.0`) | T37-14 | At closeout |
| `specs/decisions.md` | `DEC-P37-01`–`DEC-P37-06` appended | T37-01, T37-14 | Append-only |
| `specs/risk-register.md` | `RSK-P37-01`–`RSK-P37-05` added and mitigated | T37-01, T37-13 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-203`–`SPEC-209` added & promoted to `Implemented` | T37-01, T37-11 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` synced (§9.3) | T37-11 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `CHANGELOG.md` | Synced to Phase 37 fixes, `-u`/`--uninstall`, built-in subagents, conditional rules & `[v1.31.0]` | T37-11, T37-13 | |

### Dependencies

- **Phase 36 complete (`v1.30.0`, baseline `35a7597`):** `23` skills, `17` personas, `95` rules in `rules/sdd-rules.md`, workspace-scoped `install.sh` / `install.ps1`, and `modes/sdd-assistant.yaml`.
- **Inter-workstream ordering:** `T37-01` unlocks parallel `T37-02`, `T37-03`, `T37-08`, and `T37-09`; `T37-03` unlocks `T37-04` → `T37-05` (sequential on `modes/sdd-assistant.yaml` to avoid edit collisions), while `T37-06` (`T37-02`) and `T37-07` (`T37-02`, `T37-03`) can run in parallel with `T37-05`; `T37-08` + `T37-09` unlock `T37-10`; all implementation tasks converge in `T37-11` → `T37-12` → `T37-13` → `T37-14`.
- **Governance tools:** `skill-creator` (§7.5) before editing `skills/task-review/`; `subagent-creator` (§7.6) before editing `agent_personas/task-reviewer.md` and `agent_personas/release-preflight-checker.md`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for dated entries (`C-05`).

### Exit Criteria

- [x] **EC-37-A1:** `DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, and `SPEC-203`–`SPEC-209` recorded with zero historical deletions; `in-progress` label exists and `#38` acceptance criteria updated on GitHub.
- [x] **EC-37-A2:** `specs/constitution.md` amended to v1.22 and `specs/requirements.md` updated for built-in `allowedSubagents`, conditional rules section, `D-25` Step 4, and installer uninstall.
- [x] **EC-37-B1:** Issues `#38` & `#39` resolved: `explore` and `general` added to `allowedSubagents` (`19` total = `17` personas + `2` built-ins); zero `name: "general"` in named-persona workflow calls or `C-20`/`T-07`; delegation precedence explicit; `ci-validate-personas.sh` Check 4 passes.
- [x] **EC-37-B2:** Issue `#40` resolved: zero `use_skill:.*input:` or `skill:` object calls in `modes/sdd-assistant.yaml`; all parameters documented in prose next to `skill_name: "<skill>"`.
- [x] **EC-37-C1:** Issues `#41`, `#43`, `#44`, `#47`, `#49` resolved in `modes/sdd-assistant.yaml` (canonical rules lookup + missing-rules error, single `release-notes/RELEASE_NOTES.md` path, aligned `release-prepare` call, 8-skill subset + grouped `AVAILABLE SKILLS`, workflow-scope precedence + optional-stage labels).
- [x] **EC-37-C2:** Issues `#42` & `#46` resolved across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md` (`D-09`, `D-22`), `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` (installed paths, `<base-branch>` prerequisite + 3-step resolution).
- [x] **EC-37-C3:** Issues `#45`, `#48`, `#50` resolved in `rules/sdd-rules.md` & `modes/sdd-assistant.yaml` (conditional Skills-Repository section with all 95 IDs intact and zero undefined refs; `D-15` `none (<reason>)`; `D-25` Step 4 missing-`specs/` fallback + allowed standalone workflows).
- [x] **EC-37-D1:** `install.sh` (`-u` / `--uninstall`) and `install.ps1` (`-Uninstall` / `-u`) perform surgical, idempotent removal across global and workspace targets with `--dry-run`, env overrides, and offline/piped support, leaving unrelated user items intact.
- [x] **EC-37-D2:** Automated uninstall integration tests pass (global, workspace, `--dry-run`, preservation of unrelated skills/personas/modes, idempotent re-run) and `install.ps1` passes `pwsh` AST check.
- [ ] **EC-37-E1:** All governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `specs/plan.md`, and `specs/spec-index.md`.
- [ ] **EC-37-E2:** All 13 GitHub issues (`#38`–`#50`) moved through `in-progress` and closed citing their resolving commit SHA; full CI suite passes (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`).
- [ ] **EC-37-E3:** `specs/phases/phase-37/plan.md` and `tasks.md` are both `<= 1000` lines; frozen `specs/phases/phase-01`–`phase-36` and `phase-file-examples/` unmodified; `RSK-P37-01`–`RSK-P37-05` mitigated with zero open `🔴` risks.
- [ ] **EC-37-F1:** `VERSION` is `1.31.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.31.0"`.
- [ ] **EC-37-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh`, `CHANGELOG.md` contains `[v1.31.0]`, and `./scripts/release.sh --dry-run 1.31.0` exits 0.
- [ ] **EC-37-F3:** Release PR passes all GitHub Actions checks (including `pwsh` AST check on `install.ps1` and `ci-validate-personas.sh` Check 4), tag `v1.31.0` & GitHub release published, and Phase 37 frozen in place with 7-section `specs/phases/phase-37/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Issue `#38` built-in agents & persona names | Add Bob built-in agents `explore` and `general` to `allowedSubagents` for ad-hoc/exploration delegation, while rewriting all named workflow stages and `C-20`/`T-07` to `name: "<persona>"`. Update `scripts/ci-validate-personas.sh` Check 4 to allow-list `explore` and `general` alongside exact 1:1 parity with the 17 custom personas. |
| D2 | GitHub issue active/closed tracking | Create and apply the `in-progress` label + assign `@me` when starting work on each issue (`#38`–`#50`), then remove `in-progress` and close each issue with a comment citing the resolving commit SHA. |
| D3 | Installer `-u` / `--uninstall` scope | Surgical removal of `sdd-assistant-agent`-owned items only (23 managed skills, 17 managed personas, `sdd-rules.md` / empty `rules-sdd-assistant/`, and only `slug: sdd-assistant` in `custom_modes.yaml` with backup), supporting `--workspace`/`-w`, `--dry-run`, offline/piped execution, idempotency, and PowerShell `-Uninstall` / `-u` alias. |
| D4 | Rules file consolidation & scoping (`#41`, `#42`, `#45`) | Keep workspace-first + global-fallback loading (centralized once with missing-rules error); point runtime references to installed `.bob/` paths; keep a single `rules/sdd-rules.md` (95 unchanged IDs) with a conditional 5th section for skills-repo-only rules and generalized references (`C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`). |
| D5 | Release path, inputs & base branch (`#43`, `#44`, `#46`) | Standardize on `release-notes/RELEASE_NOTES.md`; remove invented `mode: "audit"` from `release-prepare` examples and align with `SKILL.md` prose; generalize release prerequisite to `<base-branch> (default: main)` with canonical 3-step resolution in `D-22`. |
| D6 | Clarity, reporting & missing `specs/` (`#47`–`#50`) | Drop hard-coded `(23)` and group `AVAILABLE SKILLS` while naming the 8 spec skills; amend `D-15` to `none (<reason>)`; state workflow-scope precedence + announce stages + label optional stages; add missing-`specs/` precondition + `D-25` Step 4 + allowed standalone read-only workflows. Target **`MINOR` release `v1.31.0`**. |
