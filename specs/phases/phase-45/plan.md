# Phase 45 Plan — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars (`v1.39.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 45 — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars  
**Status:** 🔒 Frozen  
**Target Release:** Git tag `v1.39.0` (`1.38.0` → `1.39.0`, MINOR)  
**Planned On:** 2026-12-31  
**Baseline:** `VERSION` `1.38.0`; planning baseline commit `61ce4e3d70edbbbd7c108f6c6a429fb5ca182d3e` (`61ce4e3`, `main`); prior frozen phase `specs/phases/phase-44/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-45/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 45 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 45 — `sdd-assistant` Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars

### Objectives

1. **Goal 1 — Replace Numbered Confirmation Gates (`Gate 1`–`Gate 5`) with Named Gates Everywhere (`#162`):**
   - Replace every numbered gate identifier (`Gate 1`–`Gate 5`, `Gates 1–5`, `Gates 1/5/2`, `Gates 1/5/2/3`, `Gates 4 & 5`, `Gate 3/5`, lowercase `gates 1–5`) across all active runtime assets, constitution, and living documentation with action-named identifiers (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) while preserving all `95` rule IDs (`C-15`–`C-19` keep their numbers and meanings; each definition names its gate).
   - Update `specs/constitution.md` (`v1.27`, §2.6 & §7.7 + §9.2 under recorded `D-21` maintainer approval) and `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, and `D-15`, leaving `C-03` verb intact and Pass 4 `95`-rule format green).
   - Update all affected active runtime files (`modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md`, and `11` files across `5` skills: `git-workflows`, `task-merge`, `release-publish`, `sdd-status`, `sdd-rotate-phase`) plus living docs (`docs/ARCHITECTURE.md` incl. Mermaid labels, `docs/INSTALL.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`) while keeping append-only/frozen history (`specs/phases/phase-01/`–`phase-44/`, historical `CHANGELOG.md`, `specs/decisions.md`, `specs/spec-index.md`, `specs/risk-register.md`, `specs/requirements.md`, `specs/plan.md`) strictly untouched.
   - Add a permanent case-insensitive `\bgates?\s*[1-5]\b` regression guard to `scripts/ci-lint.sh` Pass 5 across all `227` scanned runtime & skill support files, and place the single DRY old-to-new mapping note in `CHANGELOG.md`, `specs/decisions.md`, and `docs/INSTALL.md` (zero legacy mapping tables inside installed runtime assets).

2. **Goal 2 — Eliminate YAML Folded-Scalar Corruption in `modes/sdd-assistant.yaml` & Add Installer Regression Tests (`#159`, `#160`):**
   - Switch both `whenToUse: >-` and `customInstructions: >-` in `modes/sdd-assistant.yaml` to literal block scalars (`|-`, matching `roleDefinition: |-`; keeping `description: >-` folded), fixing the shared root cause that caused `install.sh` and `install.ps1` (`yaml.safe_load` → `_LiteralStr`) to collapse the Standalone Operations Markdown table (`#159`), Knowledge Capture STEP 1 & STEP 2 lists (`#160`), all 5 workflow metadata headers, Documentation Search lists, Code Review headings, Issue-to-Plan metadata, and Example headers on both macOS/Linux and Windows.
   - Add round-trip YAML formatting regression assertions to `scripts/tests/test_install_uninstall.sh` verifying that installed `custom_modes.yaml` preserves multi-line Markdown tables, bullet lists, workflow metadata headers, and `whenToUse` trigger groups.

3. **Goal 3 — Align Mode Orchestration, Persona Capabilities & Skill Ownership Contracts (`#157`, `#158`, `#161`):**
   - **`#157` (`sdd-plan` multi-persona ownership):** Update `AVAILABLE SKILLS` in `modes/sdd-assistant.yaml` to `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]`, preserving the `[dual: <persona> / parent]` convention (`C-20`) without overloading it.
   - **`#158` (`sdd-snapshot-agent` Step 1.5 branch inference — Option A):** Keep `sdd-snapshot-agent.md` least-privilege (`groups: [read, edit, skill]`, no `execute`), add cross-platform `branch` (`git branch --show-current`) to `modes/sdd-assistant.yaml` **Runner Input Derivation** (for headless non-`execute` Step 1.5 on `phase/*` branches; explicit `phase: "<NN>"` mandatory for `post-merge` / `chore/phase-<NN>-closeout` per `D-25`), add a deterministic Mode A JSON halt contract in `agent_personas/sdd-snapshot-agent.md` when neither `phase` nor matching `branch` resolves a unique phase, and sync headless inputs in `skills/sdd-rotate-phase/SKILL.md`.
   - **`#161` (Code Review STEP 3 JSON field parity):** Update `modes/sdd-assistant.yaml` Code Review Workflow STEP 3 to reference `` `blocking_findings` `` and `` `non_blocking_findings` `` matching `agent_personas/task-reviewer.md`.

4. **Goal 4 — Enforce Issue Lifecycle, DRY / Portability / OS-Awareness, Governance Sync & Release `v1.39.0`:**
   - Move every GitHub issue (`#157`–`#162` — `6` issues) to active (`@me` + active status label `in-progress` / `status:in-progress`) before starting work, and close each issue once verified, committed, and pushed, removing active status labels and citing every resolving commit SHA.
   - Maintain strict DRYness, post-install portability (`scripts/ci-lint.sh` Pass 5 across `227` files + Pass 4 `95` rules), `SKILL.md <= 500` lines (`S-23`), `phase-45/{plan,tasks}.md <= 1,000` lines (`D-24`), and paired macOS/Linux Bash + Windows PowerShell OS-awareness throughout.
   - Synchronize all required governance files (`AGENTS.md` root + scoped, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/`), validate full CI, and publish **`v1.39.0`** (`1.38.0` → `1.39.0`, MINOR).

---

### GitHub Issues Resolution Matrix (`#157`–`#162`)

Every issue follows the mandatory lifecycle: **open** → **active (`@me` + active status label)** when work begins → **closed (remove active label) citing every resolving commit SHA** once verified and pushed.

| Issue | Workstream | Task(s) | Primary Source Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|---|---|---|---|---|
| `#157` | B | T45-03 | `modes/sdd-assistant.yaml` | Tag `sdd-plan` as `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` preserving `[dual: <persona> / parent]` semantics (`C-20`) |
| `#158` | B, C | T45-03, T45-04, T45-05 | `modes/sdd-assistant.yaml`, `agent_personas/sdd-snapshot-agent.md`, `skills/sdd-rotate-phase/SKILL.md` | Option A: keep `[read, edit, skill]`; add cross-platform `branch` (`git branch --show-current`) to `Runner Input Derivation` for `phase/*` Step 1.5; mandate explicit `phase: "<NN>"` for `post-merge`/`chore/phase-<NN>-closeout` (`D-25`); add Mode A JSON halt contract; sync `sdd-rotate-phase/SKILL.md` headless inputs |
| `#159` | B, C | T45-03, T45-06 | `modes/sdd-assistant.yaml`, `scripts/tests/test_install_uninstall.sh` | Root-cause fix: switch `customInstructions: >-` & `whenToUse: >-` → `|-` (fixing Standalone Operations table + 7 other folded blocks across both `install.sh` & `install.ps1`); add installer YAML round-trip table regression test |
| `#160` | B, C | T45-03, T45-06 | `modes/sdd-assistant.yaml`, `scripts/tests/test_install_uninstall.sh` | Same root-cause fix (`customInstructions: |-` & `whenToUse: |-`) restoring multi-line Knowledge Capture STEP 1 & STEP 2 bullets across macOS/Linux & Windows; add installer YAML round-trip list regression test |
| `#161` | B | T45-03 | `modes/sdd-assistant.yaml` | Update Code Review Workflow STEP 3 to reference `` `blocking_findings` `` and `` `non_blocking_findings` `` matching `task-reviewer.md` |
| `#162` | A, B, C, D | T45-02, T45-03, T45-04, T45-05, T45-06, T45-07 | `specs/constitution.md`, `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md`, `skills/{git-workflows,task-merge,release-publish,sdd-status,sdd-rotate-phase}/`, `scripts/ci-lint.sh`, `docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md` | Replace all numbered `Gate`/`Gates 1–5` refs with named gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) preserving `C-15`–`C-19` IDs (incl. `D-15`, `constitution.md` `v1.27` per `D-21`, unnumbered mode gate list, `sdd-rotate-phase`, Mermaid labels); add `ci-lint.sh` Pass 5 `\bgates?\s*[1-5]\b` guard; single DRY old-to-new mapping in `CHANGELOG.md`/`decisions.md`/`docs/INSTALL.md` |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|---|---|---|---|
| Phase 45 governance baseline (`DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, `SPEC-261`–`SPEC-266` `Planned`), `specs/plan.md` check & 6-issue open baseline (`#157`–`#162`) | A | T45-01 | governance |
| `specs/constitution.md` (`v1.27` §2.6, §7.7, §9.2 per `D-21`) & `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`, `95` rules / Pass 4 green) (`#162`*) | A | T45-02 | fix |
| `modes/sdd-assistant.yaml` remediated for `#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`* (`whenToUse: \|-`, `customInstructions: \|-`, named gates, `sdd-plan`, `branch`, `blocking_findings`) | B | T45-03 | fix |
| `agent_personas/{sdd-snapshot-agent,git-workflows-runner}.md` updated (`#158`*, `#162`*) via `subagent-creator` (`D-09`) | B | T45-04 | fix |
| `skills/{sdd-rotate-phase,git-workflows,task-merge,release-publish,sdd-status}/` (`11` files) updated (`#158`, `#162`*) via `skill-creator` (`D-08`) keeping `SKILL.md <= 500L` | C | T45-05 | fix |
| CI regression guards added in `scripts/tests/test_install_uninstall.sh` (`#159`, `#160` round-trip multi-line assertions) and `scripts/ci-lint.sh` Pass 5 (`\bgates?\s*[1-5]\b` guard, `#162`*) | C | T45-06 | validation |
| All required governance files synchronized (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, `AGENTS.md` root + scoped, `specs/plan.md`, `specs/spec-index.md` `6/6 Implemented`) (`#162`) | D | T45-07 | governance |
| Full CI suite (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), `6/6` issue closure audit (`#157`–`#162`), zero stale `gates? [1-5]`, DRY/portability/OS-awareness & frozen-history audits | D | T45-08 | validation |
| Pre-tag gates `V45-01`–`V45-08` recorded, `RSK-P45-01`–`RSK-P45-05` mitigated, `VERSION` → `1.39.0`, `23` skills synced, `README.md`, `CHANGELOG.md` (with DRY gate mapping) & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.39.0` | E | T45-09 | release |
| Release PR merged (CI green), tag `v1.39.0` & GitHub Release published, `V45-09`–`V45-11` closed, Phase 45 frozen in place + 7-section `notes.md` via `chore/phase-45-closeout` | E | T45-10 | release |

---

### Workstreams

- **Workstream A — Governance Baseline, Constitution (`D-21`) & Rules (`T45-01`–`T45-02`):** Record `DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, and `SPEC-261`–`SPEC-266`; update `specs/constitution.md` (`v1.27`, maintainer `D-21` approval) and `rules/sdd-rules.md` (`#162`*).
- **Workstream B — Mode & Agent Personas Remediation (`T45-03`–`T45-04`):** Remediate `modes/sdd-assistant.yaml` (`#157`, `#158`*, `#159`*, `#160`*, `#161`, `#162`*) in parallel with `agent_personas/{sdd-snapshot-agent,git-workflows-runner}.md` (`#158`*, `#162`*, via `subagent-creator` per `D-09`).
- **Workstream C — Skills Remediation & CI Regression Guards (`T45-05`–`T45-06`):** Update `11` files across `5` skills (`#158`, `#162`*, via `skill-creator` per `D-08`, `SKILL.md <= 500L`), then lock in permanent CI guards in `scripts/tests/test_install_uninstall.sh` (`#159`, `#160`) and `scripts/ci-lint.sh` Pass 5 (`#162`*).
- **Workstream D — Governance Sync & Full Validation (`T45-07`–`T45-08`):** Synchronize all required governance/docs files (`#162`), then run full CI, `6/6` issue closure/label audit, OS-aware zero-stale-gate audit, DRY/portability/OS-awareness, line-limit, and frozen-history audits.
- **Workstream E — Release `v1.39.0` & Freeze-in-Place Closeout (`T45-09`–`T45-10`):** Record `V45-01`–`V45-08`, mitigate risks, bump `VERSION` → `1.39.0`, sync `23` skills, validate changelog/dry-run (`T45-09`), merge release PR, publish `v1.39.0`, close `V45-09`–`V45-11`, and freeze Phase 45 in place with 7-section `notes.md` via `chore/phase-45-closeout` (`T45-10`).

---

## Phase 45 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 45

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-44/`) or append-only historical records (`CHANGELOG.md` prior releases, prior `specs/decisions.md` ADRs, prior `specs/spec-index.md` / `specs/risk-register.md` / `specs/requirements.md` / `specs/plan.md` phase history bullets).**
- **No new skills, custom agent persona `.md` files, or `rules/sdd-rules.md` rule IDs** — net counts stay **23 skills**, **17 custom personas** (+ 2 built-in `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules: `50` always-on + `45` conditional), and **1 custom mode** (`sdd-assistant`).
- **No renumbering of `C-15`–`C-19` rule IDs or changes to what any confirmation gate guards.**
- **No legacy `Gate 1`–`Gate 5` mapping tables inside installed runtime assets** (`rules/`, `modes/`, `agent_personas/`, `skills/`); keep the single DRY mapping in `CHANGELOG.md`, `specs/decisions.md`, and `docs/INSTALL.md`.
- **No `execute` tool added to `agent_personas/sdd-snapshot-agent.md`** (preserves least-privilege `[read, edit, skill]`).
- **No committing untracked `.bob/` directories** to git; document OS-aware consumer re-install (`./install.sh` / `.\install.ps1`) in `docs/INSTALL.md` and `CHANGELOG.md`.

### Specs and Phase-Notes Update Tracker

| Document | Phase 45 Update | Task | Note |
|---|---|---|---|
| `specs/constitution.md` | `v1.27`: §2.6, §7.7 named gates + §9.2 history row (`D-21` approved) | T45-02 | Maintainer `D-21` approved |
| `specs/plan.md` | Roadmap row Phase 45 `🔵 In Progress` → `✅ Complete`; Phase 45 dependency bullet; `Architecture Overview` | planning, T45-07, T45-10 | Root roadmap |
| `specs/decisions.md` | Append `DEC-P45-01`–`DEC-P45-05` (incl. canonical old-to-new gate mapping) | T45-01 | Append-only |
| `specs/risk-register.md` | Add & mitigate `RSK-P45-01`–`RSK-P45-05` | T45-01, T45-09 | Living register |
| `specs/spec-index.md` | Register `SPEC-261`–`SPEC-266` (`Planned` → `Implemented`) | T45-01, T45-07 | Living index |
| `specs/phases/phase-45/{plan,tasks,validation}.md` | Phase 45 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T45-09, T45-10 | `plan`/`tasks <= 1000` lines |
| `specs/phases/phase-45/notes.md` | 7-section retrospective created at closeout | T45-10 | Freeze-in-place |
| `AGENTS.md` (root + scoped), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md` | Sync post-Phase-45 repo state, named gates, consumer re-install note & `Current Version` (`1.39.0` at `T45-09`) | T45-07, T45-09 | Governance sync |

### Dependencies

- **Phase 44 complete (`v1.38.0`, baseline `61ce4e3`):** All 13 Phase 44 issues closed and `phase-44/` frozen in place.
- **Inter-workstream ordering:** `T45-01` unlocks `T45-02` (`constitution.md` + `rules/sdd-rules.md`), which unlocks parallel `T45-03` (`modes/sdd-assistant.yaml`) and `T45-04` (`sdd-snapshot-agent.md`, `git-workflows-runner.md`). `T45-02` + `T45-04` unlock `T45-05` (`5` skills), and `T45-03` + `T45-04` + `T45-05` converge in `T45-06` (CI regression guards in `test_install_uninstall.sh` & `ci-lint.sh` Pass 5) → `T45-07` (governance/docs sync) → `T45-08` (full CI & audits) → `T45-09` (pre-tag release prep) → `T45-10` (`v1.39.0` publish & freeze-in-place closeout).
- **Governance & portability tools:** Activate `skill-creator` (`D-08`) before editing `skills/` and `subagent-creator` (`D-09`) before editing `agent_personas/`; run `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd` (`C-05`); pass `ci-lint.sh` Passes 1–5 (`95` rules, `0` Pass 5 leaks, `0` `\bgates?\s*[1-5]\b` hits) and `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`).

### Exit Criteria

- [x] **EC-45-A1:** `DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, and `SPEC-261`–`SPEC-266` recorded; `specs/plan.md`, label baseline & 6 open issues (`#157`–`#162`) verified (`V45-01`).
- [x] **EC-45-A2:** `specs/constitution.md` (`v1.27` per `D-21`) and `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`) updated to named gates while keeping `95` unchanged rule IDs and `ci-lint.sh` Pass 4 green (`V45-02`).
- [x] **EC-45-B1:** `modes/sdd-assistant.yaml` updated for `#157` (`sdd-plan` `[delegated: ...]`), `#158`* (`branch` derivation), `#159`*/`#160`* (`whenToUse: \|-` & `customInstructions: \|-`), `#161` (`blocking_findings`/`non_blocking_findings`), and `#162`* (all `50` gate refs + unnumbered list), passing `ci-validate-personas.sh` & `ci-lint.sh` (`V45-03`).
- [x] **EC-45-B2:** `agent_personas/sdd-snapshot-agent.md` (`#158`* Option A + Mode A halt) and `agent_personas/git-workflows-runner.md` (`#162`*) updated via `subagent-creator` (`D-09`), passing `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) (`V45-04`).
- [x] **EC-45-C1:** All `11` files across `skills/{sdd-rotate-phase,git-workflows,task-merge,release-publish,sdd-status}/` updated (`#158`, `#162`*) via `skill-creator` (`D-08`), all `SKILL.md <= 500L` (`S-23`) and `validate-skill.sh` PASS (`V45-05`).
- [x] **EC-45-C2:** `scripts/tests/test_install_uninstall.sh` verifies installed `custom_modes.yaml` multi-line table/list/header/trigger preservation (`#159`, `#160`) and `scripts/ci-lint.sh` Pass 5 blocks `\bgates?\s*[1-5]\b` across all `227` runtime/support files (`#162`*) (`V45-06`).
- [x] **EC-45-D1:** All required governance files (`docs/{ARCHITECTURE,INSTALL}.md`, `CONTRIBUTING.md`, `README.md`, scoped `AGENTS.md`, `specs/plan.md`, `specs/spec-index.md`) synchronized with zero active numbered-gate refs; `SPEC-261`–`SPEC-266` `6/6 Implemented` (`V45-07`).
- [x] **EC-45-D2:** Full CI (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`) green; `6/6` issues (`#157`–`#162`) closed citing SHAs (`0` active status/`in-progress` labels); OS-aware `\bgates?[[:space:]]*[1-5]\b` returns `0` stale active hits; `phase-45/{plan,tasks}.md <= 1,000L`, `23/23` `SKILL.md <= 500L`, frozen `phase-01`–`phase-44` unmodified vs `61ce4e3`, `0` open `🔴` risks (`V45-08`).
- [x] **EC-45-E1:** `VERSION` is `1.39.0` and all `23` `skills/*/SKILL.md` `metadata.version` equal `"1.39.0"` (`V45-09`).
- [x] **EC-45-E2:** `RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.39.0]` (including old-to-new gate mapping & consumer re-install callout), and `release.sh --dry-run 1.39.0` exits `0` (`V45-10`).
- [x] **EC-45-E3:** Release PR passes CI & merges; tag `v1.39.0` & GitHub Release published; Phase 45 frozen in place with 7-section `notes.md` via `chore/phase-45-closeout` (`V45-11`).

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|---|---|---|
| D1 | `#162` SemVer & `D-21` approval | Confirmed **`v1.39.0` (`1.38.0` → `1.39.0`, MINOR)** and explicit **`D-21` maintainer approval** granted (2026-12-31) to update `specs/constitution.md` §7.7 & §2.6 (`v1.27`). |
| D2 | `#162` Gate naming & mapping placement | Replace all numbered gates with `` `GATE-COMMIT` (`C-15`) ``, `` `GATE-PUSH` (`C-19`) ``, `` `GATE-PR` (`C-16`) ``, `` `GATE-MERGE` (`C-17`) ``, `` `GATE-RELEASE` (`C-18`) `` (incl. `D-15`, unnumbered mode list, `sdd-rotate-phase`, Mermaid labels); preserve `C-15`–`C-19` IDs and `C-03` verb; keep append-only/frozen history untouched; place single DRY mapping in `CHANGELOG.md`, `specs/decisions.md`, and `docs/INSTALL.md`; enforce `\bgates?\s*[1-5]\b` in `ci-lint.sh` Pass 5. |
| D3 | `#159` & `#160` YAML block scalars | Switch **both** `whenToUse: >-` and `customInstructions: >-` to literal `|-` in `modes/sdd-assistant.yaml` (keeping `description: >-` folded); verify round-trip multi-line preservation via `scripts/tests/test_install_uninstall.sh` (covers both `install.sh` and `install.ps1`). |
| D4 | `#158` `sdd-snapshot-agent` Step 1.5 | Confirmed **Option A**: retain least-privilege `[read, edit, skill]` (no `execute`), add cross-platform `branch` (`git branch --show-current`) to `Runner Input Derivation` for `phase/*` Step 1.5, require explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout` (`D-25`), add Mode A JSON halt contract, and sync `skills/sdd-rotate-phase/SKILL.md` headless inputs. |
| D5 | `#157` `sdd-plan` delegation tag | Keep `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]` so `[dual: <persona> / parent]` stays unambiguously reserved for persona+parent skills (`C-20`). |
| D6 | `#161` Code Review STEP 3 fields | Update `modes/sdd-assistant.yaml` STEP 3 to `` `blocking_findings` `` and `` `non_blocking_findings` `` matching `agent_personas/task-reviewer.md`. |
