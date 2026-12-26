# Phase 39 Plan — `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability (`v1.33.0`)

**Project:** `sdd-assistant-agent`  
**Phase:** 39 — `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.33.0` (`1.32.0` → `1.33.0`, MINOR)  
**Planned On:** 2026-12-25  
**Baseline:** `VERSION` `1.32.0`; planning baseline commit `da6a6af` (`main`); prior frozen phase `specs/phases/phase-38/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-39/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 39 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 39 — `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability

### Objectives

1. **Goal 1 — Resolve Rules, Installer & Mode Issues DRYly (`#74`, `#75`, `#77`, `#79`, `#80`, `#81`):**
   - **#74 (delegation residual):** Keep the single canonical override sentence in `modes/sdd-assistant.yaml` `roleDefinition` (`SUBAGENT DELEGATION — MANDATORY (C-20)`) and add one concise, repo-agnostic sentence to `description:` acknowledging that named-persona delegation overrides generic inline defaults (zero `DEC-P*` or `specs/` citations; `DEC-P38-01` remains the source-repo ADR).
   - **#75 (global rules fallback — owner-selected Option 1):** Update `install.sh` (`--workspace` / `-w`) and `install.ps1` (`-Workspace`) to also install `sdd-rules.md` to the global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) unless `RULES_DIR` overrides it, while ensuring `--workspace --uninstall` removes only the workspace copy so sibling workspaces stay intact; cover in `scripts/tests/test_install_uninstall.sh` and align fallback paths across mode, `task-implementer`, `task-reviewer`, and `task-review`.
   - **#77 (`C-02` `--force-with-lease` — owner-selected Option 1):** Amend `C-02` in `rules/sdd-rules.md` (and `specs/constitution.md` §7 per `D-21`) to forbid `--force`/`-f` while allowing `--force-with-lease` on personal task or phase branches only after explicit Gate 5 (`C-19`) approval naming the branch (never on `<base-branch>`); align `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md`, `skills/task-merge/SKILL.md`, and `skills/git-workflows/references/pull-requests.md` (removing/guarding any gate-bypassing `gpf` alias).
   - **#79 (read-only `sdd-spec-validator` `wc -l` audit — Option 1):** Keep `agent_personas/sdd-spec-validator.md` strictly read-only (`groups: [read, skill]`); add caller-supplied `line_counts` input (obtained via `wc -l` on macOS/Linux or `(Get-Content <file> | Measure-Object -Line).Lines` on Windows PowerShell) passed by `modes/sdd-assistant.yaml` for `scope: "full"` / `"phase-only"`, with a `warnings` fallback when omitted in interactive Mode B.
   - **#80 (`S-26` commit types — Option 1):** Extend `S-26` in `rules/sdd-rules.md` to all 11 standard Conventional Commits types (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`) already enforced by `validate_commit.{py,sh}` and `commits.md`; expand `skills/git-workflows/scripts/test_validate_commit.sh` (allowed + rejected types) and wire it into `scripts/ci-test.sh`.
   - **#81 (Skills-Repository trigger & `D-08`/`D-09` symmetry):** Define the conditional Skills-Repository trigger **once** in `rules/sdd-rules.md` (`## Skills-Repository Rules`) as owning `SKILL.md` files **outside** installed tool directories (`.bob/`, `~/.bob/`, `$HOME\.bob\`), e.g. `skills/*/SKILL.md`, or explicit `specs/constitution.md` declaration, with concise pointers in the rules header, `C-00`, and `modes/sdd-assistant.yaml`; move `D-08` (`skill-creator`) next to `D-09` (`subagent-creator`) in always-on `## Documentation & Process Rules` (preserving all `95` rule IDs) with portable `.bob/skills/` + source-repo wording; add `-not -path './.bob/*'` to `T-05` & `T-06`.

2. **Goal 2 — Fix QA Runner Search Order, Stale `"Phase 32+"` Refs & Source-Repo Path Leaks (`#76`, `#78`, `#82`) + Extended CI Portability Guard:**
   - **#78 (QA runner script discovery):** Standardize all 5 `qa-runner-{bash,go,python,rust,powershell}.md` personas on one identical search order: `use_skill("qa-<lang>")` reported path → `.bob/skills/qa-<lang>/scripts/...` → `~/.bob/skills/qa-<lang>/scripts/...` (`$HOME\.bob\...` on Windows) → `skills/qa-<lang>/scripts/...` (source repo) → `scripts/...`.
   - **#76 (`"Phase 32+"` cleanup):** Replace remaining `"Phase 32+"` wording with universal active/new phase scope (frozen legacy phases exempt) across all **13** affected skill files (`sdd-plan`, `sdd-tasks`, `sdd-status`, `sdd-rotate-phase`, `sdd-governance` — READMEs, references, templates, evals) and remove the `specs/constitution.md §2.6` leak in `skills/sdd-rotate-phase/templates/plan-snapshot.md`.
   - **#82 (source-repo-only paths in installed docs):** Replace unguarded `agent_personas/<name>.md` links with `.bob/agents/<name>.md` (noting `agent_personas/` only as source-repo origin) in `task-review`, `git-workflows`, and `gh-cli-workflows` READMEs; relabel `"this repository's root"` / `scripts/` / `install.sh` / `install.ps1` as source-repository references in `release-publish/SKILL.md`, `release-publish/references/{install-script-guide,troubleshooting}.md`, and `release-prepare/references/script-reference.md`.
   - **Extended CI Pass 5:** Extend `scripts/ci-lint.sh` Pass 5 beyond `SKILL.md` to also scan installed skill support files (`skills/*/{README.md,references/*.md,templates/*.md,evals/*.json}`) and block `"Phase 32+"` and unguarded source-repo path leaks.

3. **Goal 3 — Achieve DRY Cross-Platform OS-Awareness (Linux/macOS + Windows/PowerShell) Across All 4 Installed Runtime Asset Classes:**
   - Ensure every instruction in `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md` (12 Unix-command personas), and `skills/*/SKILL.md` (16 Unix-command skills + companion refs) that specifies a Linux/macOS shell command or `~/.bob/` path pairs it cleanly with its Windows/PowerShell equivalent (`Get-Date -Format yyyy-MM-dd`, `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`, `Get-Content`, `Get-ChildItem`, `py -3 -m venv` / `.venv\Scripts\python.exe`, `pwsh` / Git Bash fallback for `.sh` scripts, `$HOME\.bob\...`).
   - Maintain strict **DRYness** and **post-install portability**: define canonical OS-aware equivalents once in `rules/sdd-rules.md` and `modes/sdd-assistant.yaml` `roleDefinition`, use concise inline pairs elsewhere, keep every `SKILL.md <= 500` lines (`S-23`), and introduce zero repo-only references.

4. **Goal 4 — Track Every GitHub Issue Active → Closed With Commit SHA, Synchronize All Governance Files & Publish `v1.33.0`:**
   - Move every GitHub issue (`#74`–`#82`) to active (`gh issue edit <N> --add-assignee @me --add-label in-progress`) before starting its work, and close each issue once resolved and verified removing `in-progress` with a comment citing the resolving commit SHA(s).
   - Synchronize all required governance files at phase end: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, and living `specs/` (`constitution.md` v1.23 → v1.24, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`, `specs/phases/README.md`, `specs/phases/phase-39/{plan,tasks,validation,notes}.md`).
   - Run full CI validation, bump `VERSION` → `1.33.0`, sync all 23 skills, validate `CHANGELOG.md` & `release-notes/RELEASE_NOTES.md`, rehearse `./scripts/release.sh --dry-run 1.33.0`, merge PR, publish tag `v1.33.0`, and freeze Phase 39 in place via `chore/phase-39-closeout`.

---

### GitHub Issues Resolution Matrix (`#74`–`#82`)

Every issue follows the mandatory lifecycle: **open** → **`in-progress` + assigned `@me`** when work begins → **closed (remove `in-progress`) citing the resolving commit SHA(s)** once verified.

| Issue | Workstream | Task(s) | Primary Files Affected | Resolution Summary (DRY, Portable & OS-Aware) |
|-------|-----------|---------|------------------------|-----------------------------------------------|
| `#74` | A, B | T39-01, T39-05 | `modes/sdd-assistant.yaml`, `specs/decisions.md` | Keep single override in `roleDefinition`; add 1 portable sentence in `description:` (zero `DEC-P*`/`specs/` refs); cite `DEC-P38-01` in closure comment |
| `#75` | B, C, D | T39-04, T39-05, T39-07, T39-08 | `install.sh`, `install.ps1`, `scripts/tests/test_install_uninstall.sh`, `modes/sdd-assistant.yaml`, `agent_personas/task-{implementer,reviewer}.md`, `skills/task-review/SKILL.md` | Owner-selected Option 1: `--workspace`/`-Workspace` installs global rules fallback (`~/.bob/...` / `$HOME\.bob\...`); `--workspace --uninstall` preserves global copy; align path across mode, personas & skill |
| `#76` | D | T39-08, T39-10 | 13 files across `skills/sdd-{plan,tasks,status,rotate-phase,governance}/`, `scripts/ci-lint.sh` | Replace all remaining `"Phase 32+"` with universal active/new phase scope (frozen legacy exempt); remove `plan-snapshot.md` `§2.6` leak; block `"Phase 32+"` in Pass 5 |
| `#77` | A, B, C, D | T39-02, T39-03, T39-05, T39-06, T39-08 | `specs/constitution.md`, `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/git-workflows-runner.md`, `skills/task-merge/SKILL.md`, `skills/git-workflows/references/pull-requests.md` | Owner-selected Option 1: amend `C-02` to forbid `--force`/`-f` and allow `--force-with-lease` on personal task/phase branches only after Gate 5 (`C-19`), never on `<base-branch>`; align runner, `task-merge`, and `pull-requests.md` |
| `#78` | C | T39-06 | `agent_personas/qa-runner-{bash,go,python,rust,powershell}.md` | Unify search order across all 5 runners (`use_skill` → `.bob/skills/...` → `~/.bob/skills/...` / `$HOME\.bob\...` → `skills/...` → `scripts/...`) + Windows/PowerShell execution equivalents |
| `#79` | B, C | T39-05, T39-06 | `modes/sdd-assistant.yaml`, `agent_personas/sdd-spec-validator.md` | Option 1: keep `sdd-spec-validator` strictly `[read, skill]`; parent passes `wc -l` / PowerShell line counts for `full`/`phase-only` audits; `warnings` fallback if omitted |
| `#80` | B, D | T39-03, T39-08, T39-10 | `rules/sdd-rules.md`, `skills/git-workflows/scripts/test_validate_commit.sh`, `scripts/ci-test.sh` | Option 1: extend `S-26` to all 11 standard Conventional Commits types matching `validate_commit.{py,sh}` & `commits.md`; add allowed/rejected tests & wire into `ci-test.sh` |
| `#81` | B | T39-03, T39-05 | `rules/sdd-rules.md`, `modes/sdd-assistant.yaml` | Single canonical Skills-Repo trigger excluding `.bob/`/`~/.bob/`/`$HOME\.bob\`; move `D-08` next to `D-09` in always-on section (95 rules intact); harden `T-05`/`T-06` `find`; concise pointers elsewhere |
| `#82` | D | T39-08, T39-10 | `skills/{task-review,git-workflows,gh-cli-workflows}/README.md`, `skills/release-publish/{SKILL.md,references/{install-script-guide,troubleshooting}.md}`, `skills/release-prepare/references/script-reference.md`, `scripts/ci-lint.sh` | Replace unguarded `agent_personas/` with `.bob/agents/`; label source-repo-only installer/scripts paths explicitly; enforce across skill support files in Pass 5 |

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| Phase 39 governance baseline (`DEC-P39-01`–`DEC-P39-06`, `RSK-P39-01`–`RSK-P39-05`, `SPEC-217`–`SPEC-224`), `specs/plan.md` verified, `in-progress` label & `#74`–`#82` baseline | A | T39-01 | governance |
| `specs/constitution.md` amended (v1.23 → v1.24 per `D-21`) & `specs/requirements.md` updated (workspace+global rules fallback, `C-02`/`S-26`/`D-08`, OS-awareness invariant, extended Pass 5) | A | T39-02 | governance |
| `rules/sdd-rules.md` updated (`95` rules preserved): `C-02` (`#77`), 11-type `S-26` (`#80`), Skills-Repo trigger + always-on `D-08` + hardened `T-05`/`T-06` (`#81`), Windows/PowerShell equivalents | B | T39-03 | fix |
| `install.sh` (`--workspace`), `install.ps1` (`-Workspace`), and `scripts/tests/test_install_uninstall.sh` updated for global rules fallback + uninstall isolation (`#75`) | B | T39-04 | feat |
| `modes/sdd-assistant.yaml` updated DRYly: portable `#74` `description:`, `#75`/`#77`/`#81` pointers, `#79` parent line-count handoff, canonical OS-aware command equivalents | B | T39-05 | fix |
| `agent_personas/` issue fixes: 5 `qa-runner-*.md` (`#78` + OS awareness), `git-workflows-runner.md` (`#77`), `sdd-spec-validator.md` (`#79` caller-supplied `line_counts`) | C | T39-06 | fix |
| `agent_personas/` OS-awareness & `#75` fallback alignment across remaining 8 OS-affected personas (`task-*`, `sdd-phase-planner`, `sdd-snapshot-agent`, `release-*`, `gh-workflows-runner`) | C | T39-07 | feat |
| `skills/` issue remediation: `#75` (`task-review`), `#76` (all 13 `"Phase 32+"` files + `plan-snapshot.md`), `#77` (`task-merge`, `pull-requests.md`), `#80` (`test_validate_commit.sh`), `#82` (7+ READMEs/refs) | D | T39-08 | fix |
| `skills/` DRY Windows/PowerShell equivalents across all 16 Unix-command `SKILL.md` files (preserving `<= 500` lines per `S-23` and post-install portability) | D | T39-09 | feat |
| Extended `scripts/ci-lint.sh` Pass 5 (scanning skill support files + blocking `"Phase 32+"` & unguarded source-repo leaks) & `scripts/ci-test.sh` wiring for `test_validate_commit.sh` | D | T39-10 | testing |
| All required governance files synchronized: all 6 `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md` (`SPEC-217`–`SPEC-224` → `Implemented`) | E | T39-11 | governance |
| Full CI suite, GitHub issue lifecycle audit (`#74`–`#82` all closed with SHAs), OS-awareness & DRY/portability audit, line-limit (`<= 1,000` & `SKILL.md <= 500`) & frozen-history audits | E | T39-12 | validation |
| Pre-tag gates `V39-01`–`V39-13` recorded, `RSK-P39-01`–`RSK-P39-05` mitigated, `VERSION` → `1.33.0`, 23 skills synced, `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md` validated, `release.sh --dry-run 1.33.0` | F | T39-13 | release |
| Release PR merged (all CI green), tag `v1.33.0` & GitHub release published, `V39-14`–`V39-16` closed, Phase 39 frozen in place + 7-section `notes.md` via `chore/phase-39-closeout` | F | T39-14 | release |

---

### Workstreams

#### Workstream A — Governance Baseline, Constitution & Issue Setup (`T39-01`–`T39-02`)
- Record `DEC-P39-01`–`DEC-P39-06` in `specs/decisions.md`, `RSK-P39-01`–`RSK-P39-05` in `specs/risk-register.md`, and `SPEC-217`–`SPEC-224` (`Planned`) in `specs/spec-index.md`.
- Amend `specs/constitution.md` (v1.23 → v1.24, respecting `D-21` approval on §7) and `specs/requirements.md` to codify workspace+global rules fallback (§1.4), `C-02` `--force-with-lease` behind Gate 5, 11-type `S-26`, always-on `D-08` & source-repo Skills-Repository trigger, DRY cross-platform OS-awareness invariant, `sdd-spec-validator` caller-supplied `line_counts`, and extended Pass 5 portability coverage across skill support files.

#### Workstream B — Rules, Installer & Mode Remediation (`T39-03`–`T39-05`)
- `T39-03`: Update `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format: `C-02` (`#77`), `S-26` (`#80`), single-source Skills-Repository trigger + move `D-08` next to `D-09` + harden `T-05`/`T-06` (`#81`), and Windows/PowerShell command/path equivalents (`C-05`, `D-24`, `D-08`/`D-09`, `S-16`, `S-30`, `T-05`/`T-06`).
- `T39-04`: Update `install.sh` (`--workspace`), `install.ps1` (`-Workspace`), and `scripts/tests/test_install_uninstall.sh` to install `sdd-rules.md` globally as fallback during workspace installs while keeping `--workspace --uninstall` scoped strictly to the workspace copy (`#75`).
- `T39-05`: Update `modes/sdd-assistant.yaml` DRYly: portable `#74` acceptance sentence in `description:`, `#75`/`#77`/`#81` pointers, `#79` parent line-count handoff to `sdd-spec-validator`, and canonical OS-aware command guidance (`date`, `wc -l`, `~/.bob/` vs `$HOME\.bob\`).

#### Workstream C — Agent Personas Remediation & OS-Awareness (`T39-06`–`T39-07`)
- Activate `subagent-creator` (`D-09` / `specs/constitution.md` §7.6) before editing `agent_personas/`.
- `T39-06`: Remediate all 5 `qa-runner-*.md` personas (`#78` unified installed search order + Windows/PowerShell execution), `git-workflows-runner.md` (`#77` `--force-with-lease` alignment), and `sdd-spec-validator.md` (`#79` caller-supplied `line_counts` input while remaining `[read, skill]`).
- `T39-07`: Add DRY Windows/PowerShell command/path equivalents and `#75` fallback alignment across the remaining 8 OS-affected personas (`task-implementer`, `task-reviewer`, `task-verifier`, `sdd-phase-planner`, `sdd-snapshot-agent`, `release-preflight-checker`, `release-qa-reviewer`, `gh-workflows-runner`).

#### Workstream D — Skills Remediation, OS-Awareness & Extended CI Guards (`T39-08`–`T39-10`)
- Activate `skill-creator` (`D-08` / `specs/constitution.md` §7.5) before editing `skills/`.
- `T39-08`: Remediate `#75` (`task-review`), `#76` (all 13 files with `"Phase 32+"` + `plan-snapshot.md` `§2.6`), `#77` (`task-merge`, `git-workflows/references/pull-requests.md`), `#80` (`test_validate_commit.sh`), and `#82` (7+ skill READMEs/references).
- `T39-09`: Add DRY Windows/PowerShell equivalents across all 16 Unix-command `skills/*/SKILL.md` files (using concise inline pairs and `references/` tables where dense, keeping every `SKILL.md <= 500` lines per `S-23`).
- `T39-10`: Extend `scripts/ci-lint.sh` Pass 5 to scan `skills/*/{README.md,references/*.md,templates/*.md,evals/*.json}` and block `"Phase 32+"` + unguarded source-repo leaks; wire `skills/git-workflows/scripts/test_validate_commit.sh` into `scripts/ci-test.sh`.

#### Workstream E — Governance Synchronization & Full Validation (`T39-11`–`T39-12`)
- `T39-11`: Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-217`–`SPEC-224` → `Implemented`).
- `T39-12`: Run full CI validation (`ci-lint.sh` Passes 1–5, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-test.sh all`), audit GitHub issue closure (`#74`–`#82` all closed citing resolving commit SHAs, `0` `in-progress`), audit OS-awareness & DRY/portability parity, verify `phase-39/{plan,tasks}.md <= 1,000` lines and all 23 `SKILL.md <= 500` lines, and verify zero diff on frozen `phase-01`..`phase-38`.

#### Workstream F — Release `v1.33.0` & Freeze-in-Place Closeout (`T39-13`–`T39-14`)
- `T39-13`: Record pre-tag gates `V39-01`–`V39-13`, mitigate `RSK-P39-01`–`RSK-P39-05`, bump `VERSION` → `1.33.0`, sync 23 skills via `scripts/sync-skill-versions.sh`, update `README.md`, `CHANGELOG.md` (`[v1.33.0]`), and `release-notes/RELEASE_NOTES.md`, validate changelog, and rehearse `./scripts/release.sh --dry-run 1.33.0`.
- `T39-14`: Merge release PR (all CI green), publish tag `v1.33.0` & GitHub Release, close `V39-14`–`V39-16`, freeze `specs/phases/phase-39/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-39/notes.md`, and land living-doc closeout (`specs/plan.md`, `specs/phases/README.md`, `DEC-P39-06`) via `chore/phase-39-closeout`.

---

## Phase 39 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 39

- **No modification to frozen historical snapshots (`specs/phases/phase-01/`–`phase-38/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries).**
- **No adding, deleting, or renumbering any of the `95` rule IDs** in `rules/sdd-rules.md` (moving `D-08` between sections preserves all 95 IDs intact).
- **No new skills or custom agent persona `.md` files** — net repository counts stay **23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents `explore`/`general` = `19` `allowedSubagents`), **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).
- **No granting `execute` group to `sdd-spec-validator.md`** (`#79` keeps it strictly `[read, skill]`).
- **No porting Bash CI/helper scripts in `scripts/` into duplicate PowerShell implementations** — OS-awareness applies to runtime instructions in `modes/`, `rules/`, `agent_personas/`, and `skills/` (paired with native PowerShell commands or explicit `pwsh`/Git Bash guidance where `.sh` helpers exist).

### Specs and Governance Update Tracker

| Document | Phase 39 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | §1.4 workspace+global fallback, §2.5 OS-awareness & extended Pass 5, §7 `C-02`/`S-26`/`D-08`, §7.6 `sdd-spec-validator` `line_counts` | T39-02 | Version 1.23 → 1.24 (`D-21`) |
| `specs/requirements.md` | OS-awareness invariant, global rules fallback, 11-type `S-26`, `--force-with-lease` policy, extended Pass 5 | T39-02 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 39 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | planning, T39-11, T39-14 | Root roadmap |
| `specs/phases/phase-39/{plan,tasks,validation}.md` | Phase 39 specs (`🔵 Active` → `🔒 Frozen` in place) | planning, T39-13, T39-14 | `plan`/`tasks` `<= 1000` lines |
| `specs/phases/phase-39/notes.md` | 7-section retrospective created at closeout | T39-14 | Freeze-in-place |
| `specs/phases/README.md` | Register Phase 39 (`v1.33.0`) | T39-14 | Via `chore/phase-39-closeout` |
| `specs/decisions.md` | `DEC-P39-01`–`DEC-P39-06` appended | T39-01, T39-14 | Append-only |
| `specs/risk-register.md` | `RSK-P39-01`–`RSK-P39-05` added and mitigated | T39-01, T39-13 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-217`–`SPEC-224` added & promoted to `Implemented` | T39-01, T39-11 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` synced (§9.3) | T39-11 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `CHANGELOG.md` | Synced to `#74`–`#82`, OS-awareness, extended Pass 5 & `[v1.33.0]` | T39-11, T39-13 | |

### Dependencies

- **Phase 38 complete (`v1.32.0`, baseline `da6a6af`):** `23` skills, `17` custom personas (`19` `allowedSubagents`), `95` rules in `rules/sdd-rules.md`, `ci-lint.sh` Passes 1–5, `chore/phase-<NN>-closeout` closeout convention.
- **Inter-workstream ordering:** `T39-01` → `T39-02` unlocks parallel `T39-03` (`rules/`) and `T39-04` (`install.{sh,ps1}` + tests); `T39-03` unlocks `T39-06` (`agent_personas/` issue fixes); `T39-03` + `T39-04` unlock parallel `T39-05` (`modes/sdd-assistant.yaml`), `T39-07` (after `T39-06`, remaining personas), and `T39-08` → `T39-09` (`skills/`); `T39-05` + `T39-07` + `T39-09` unlock `T39-10` (extended `ci-lint.sh` Pass 5 & `ci-test.sh`), which converges in `T39-11` → `T39-12` → `T39-13` → `T39-14`.
- **Governance tools:** `skill-creator` (§7.5) before editing `skills/`; `subagent-creator` (§7.6) before editing `agent_personas/`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) for dated entries (`C-05`).

### Exit Criteria

- [x] **EC-39-A1:** `DEC-P39-01`–`DEC-P39-06`, `RSK-P39-01`–`RSK-P39-05`, and `SPEC-217`–`SPEC-224` recorded with zero historical deletions; `specs/plan.md`, `in-progress` label & `#74`–`#82` open baseline verified.
- [x] **EC-39-A2:** `specs/constitution.md` amended to v1.24 (with `D-21` approval on §7) and `specs/requirements.md` updated (workspace+global fallback, `C-02`/`S-26`/`D-08`, OS-awareness invariant, extended Pass 5).
- [x] **EC-39-B1:** `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with updated `C-02` (`#77`), 11-type `S-26` (`#80`), single-source Skills-Repo trigger + always-on `D-08` + hardened `T-05`/`T-06` (`#81`), and Windows/PowerShell equivalents.
- [x] **EC-39-B2:** `install.sh` (`--workspace`) and `install.ps1` (`-Workspace`) install `sdd-rules.md` to global fallback while `--workspace --uninstall` leaves global fallback intact (`#75`); `scripts/tests/test_install_uninstall.sh` and `pwsh` AST check pass.
- [x] **EC-39-B3:** `modes/sdd-assistant.yaml` includes portable `#74` acceptance sentence in `description:`, DRY `#75`/`#77`/`#81` pointers, `#79` parent line-count handoff to `sdd-spec-validator`, and canonical OS-aware equivalents; `ci-validate-personas.sh` passes.
- [x] **EC-39-C1:** All 5 `qa-runner-*.md` personas use the unified installed `run_checks.sh` search order + Windows/PS execution (`#78`), `git-workflows-runner.md` aligns with `C-02` (`#77`), and `sdd-spec-validator.md` accepts caller-supplied `line_counts` while staying `[read, skill]` (`#79`).
- [x] **EC-39-C2:** Remaining 8 OS-affected `agent_personas/*.md` include DRY Windows/PowerShell equivalents and `#75` fallback alignment; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`).
- [x] **EC-39-D1:** Skills remediated for `#75` (`task-review`), `#76` (all 13 `"Phase 32+"` files + `plan-snapshot.md` `§2.6`), `#77` (`task-merge`, `pull-requests.md`), `#80` (`test_validate_commit.sh`), and `#82` (all 7+ READMEs/references).
- [x] **EC-39-D2:** All 16 Unix-command `skills/*/SKILL.md` files include DRY Windows/PowerShell equivalents, stay `<= 500` lines (`S-23`), and pass `validate-skill.sh`.
- [x] **EC-39-D3:** `scripts/ci-lint.sh` Pass 5 scans installed skill support files (`README.md`, `references/`, `templates/`, `evals/`) and blocks `"Phase 32+"` + unguarded source-repo leaks; `scripts/ci-test.sh` runs `skills/git-workflows/scripts/test_validate_commit.sh`.
- [x] **EC-39-E1:** All required governance files synchronized: all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-217`–`SPEC-224` `Implemented`).
- [ ] **EC-39-E2:** All 9 GitHub issues (`#74`–`#82`) moved through `in-progress` and closed citing resolving commit SHAs (`0` open, `0` `in-progress`); full CI suite and OS-awareness/portability audit pass.
- [ ] **EC-39-E3:** `specs/phases/phase-39/{plan,tasks}.md` `<= 1,000` lines; all 23 `skills/*/SKILL.md` `<= 500` lines; frozen `specs/phases/phase-01`–`phase-38` unmodified vs `da6a6af`; `RSK-P39-01`–`RSK-P39-05` mitigated (`0` open `🔴` risks).
- [ ] **EC-39-F1:** `VERSION` is `1.33.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.33.0"`.
- [ ] **EC-39-F2:** `release-notes/RELEASE_NOTES.md` passes `validate-changelog.sh`, `CHANGELOG.md` contains `[v1.33.0]`, and `./scripts/release.sh --dry-run 1.33.0` exits `0`.
- [ ] **EC-39-F3:** Release PR passes all GitHub Actions checks, tag `v1.33.0` & GitHub Release published, Phase 39 frozen in place with 7-section `specs/phases/phase-39/notes.md`, and post-merge closeout landed via `chore/phase-39-closeout`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Owner-selected options (`#75`, `#77`) | `#75` Option 1 (`--workspace`/`-Workspace` installers also install global fallback `sdd-rules.md`, preserved on `--workspace --uninstall`); `#77` Option 1 (amend `C-02` to permit `--force-with-lease` on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`). |
| D2 | Refined resolutions for ambiguous issues (`#74`, `#79`, `#80`, `#81`) | `#74`: 1 portable acceptance sentence in `modes/sdd-assistant.yaml` `description:` + `DEC-P38-01` source record; `#79`: keep `sdd-spec-validator` strictly `[read, skill]` with parent-passed `line_counts`; `#80`: expand `S-26` to all 11 Conventional Commits types + CI-wired unit tests; `#81`: single canonical Skills-Repo trigger excluding `.bob/`/`~/.bob/`/`$HOME\.bob\`, move `D-08` to always-on alongside `D-09` (95 rules intact), harden `T-05`/`T-06`. |
| D3 | Extended portability guard (`#76`, `#82`) | Clean all 13 skill files with `"Phase 32+"` (+ `plan-snapshot.md` `§2.6`), relabel all 7+ source-repo path leaks, and extend `scripts/ci-lint.sh` Pass 5 to scan installed skill support files (`README.md`, `references/`, `templates/`, `evals/`). |
| D4 | Cross-platform OS-awareness (DRY + portable) | Pair every Linux/macOS command and `~/.bob/` path in `rules/`, `modes/`, `agent_personas/`, and `skills/` with its Windows/PowerShell equivalent while keeping `SKILL.md <= 500` lines (`S-23`) and zero repo-only leaks. |
| D5 | GitHub issue lifecycle & `v1.33.0` release | Move each issue (`#74`–`#82`) to active (`in-progress` + `@me`) before starting work, close removing `in-progress` citing resolving commit SHA(s) once verified, sync all governance/docs/specs, and target **`MINOR` release `v1.33.0`**. |
