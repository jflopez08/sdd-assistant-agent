# Phase 36 Plan — Workspace-Scoped Installation, Apache 2.0 License Unification, `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand (v1.30.0)

**Project:** `sdd-workflower-agent` → `sdd-assistant-agent`  
**Phase:** 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand  
**Status:** 🔵 Active  
**Target Release:** Git tag `v1.30.0` (`1.29.0` → `1.30.0`, MINOR)  
**Planned On:** 2026-12-24  
**Baseline:** `VERSION` `1.29.0`; planning baseline commit `a15b783daa9a5eb0e8e3451287eebe5c68c6dc13` (`a15b783`); prior frozen phase `specs/phases/phase-35/`

> **Lifecycle notice:** This file lives permanently at `specs/phases/phase-36/plan.md` (`specs/constitution.md` §2.6). It is never moved on phase rotation — at Phase 36 close, its status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** this file must not exceed 1,000 lines (`wc -l <= 1000`).

---

## Phase 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand

### Objectives

1. **Goal 1 — Add Workspace-Scoped Installation (`--workspace` / `-Workspace`) & Clean Upgrade Migration:**
   - Extend `install.sh` (`--workspace <path>` / `-w <path>`) and `install.ps1` (`-Workspace <path>`) so users can install the full bundle either globally (`~/.bob/...`) or into a specific project workspace matching Bob's project-level `.bob/` layout:
     - Mode: `<workspace>/.bob/custom_modes.yaml` *(directly under `.bob/`, no `settings/` subdir)*
     - Skills: `<workspace>/.bob/skills/`
     - Agents: `<workspace>/.bob/agents/`
     - Rules (mode-scoped): `<workspace>/.bob/rules-sdd-assistant/` *(avoiding workspace-wide `.bob/rules/` leakage into non-SDD modes)*
   - Preserve explicit `SKILLS_DIR` / `AGENTS_DIR` / `RULES_DIR` / `MODES_DIR` env-var overrides, skip the global `~/.bob/` existence warning in workspace mode, and document workspace trust + backup/Git hygiene (`.bob/custom_modes.yaml.bak.*`).
   - Update `--clean` / `-Clean` (scoped to global or workspace target) to retire v1.30.0 migrated artifacts: `github-cli` skill directory (`→ gh-cli-workflows`), legacy `rules-sdd-workflower/` directory (`→ rules-sdd-assistant/`), and legacy `sdd-workflower` slug entry in `custom_modes.yaml` (`→ sdd-assistant`).

2. **Goal 2 — Unify Repository Under Apache License 2.0 (Retaining `skills/skill-creator/LICENSE.txt` Only):**
   - Add a canonical root `LICENSE` file (Apache License 2.0) covering the entire repository.
   - Remove the duplicate `skills/subagent-creator/LICENSE.txt` while retaining `skills/skill-creator/LICENSE.txt` only (preserving Apache 2.0 §4(a) standalone skill packaging compliance for `skill-creator`).
   - Document Apache 2.0 licensing in `README.md`, `CONTRIBUTING.md`, and root `AGENTS.md`.

3. **Goal 3 — Rename `github-cli` → `gh-cli-workflows` & Enhance Structure Following `git-workflows`:**
   - Rename `skills/github-cli/` → `skills/gh-cli-workflows/` (`name: gh-cli-workflows`, `display_name: GitHub CLI Workflows`) and restructure `SKILL.md` (`<= 500` lines, subagent-free per `DEC-P31-01`) and `README.md` to mirror `skills/git-workflows/` (`## Workflow Selection`, structured workflows, `## Reference Files`, `## Operating Assumptions`, `## ⚠️ Mandatory Rules`).
   - Add the companion directories and files matching `skills/git-workflows/`: `references/` (all files with `## Contents` TOCs, including releases/PR/issues/repos/workflows/troubleshooting), `templates/`, `scripts/` (executable helpers + `validate_skill.py` + offline unit test script executed by `ci-test.sh`), `evals/` (`evals.json`, `train.json`), and `eval-viewer/` (`generate_review.py`, `viewer.html`).
   - Migrate all references from `github-cli` to `gh-cli-workflows` across `agent_personas/gh-workflows-runner.md`, `modes/sdd-assistant.yaml`, active `skills/`, living `specs/`, `docs/`, `README.md`, and `skills/AGENTS.md`.

4. **Goal 4 — Rebrand Repository & Mode from `SDD Workflower` to `SDD Assistant` (`sdd-assistant` / `jflopez08/sdd-assistant-agent`) & Close Phase 35 Carryover:**
   - Rename `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`), update rule/agent path instructions to resolve **workspace-local first with global fallback** (`.bob/rules-sdd-assistant/sdd-rules.md` → `~/.bob/rules-sdd-assistant/sdd-rules.md`; `.bob/agents/` → `~/.bob/agents/`), and update `rules/sdd-rules.md` branding while preserving all 95 normative rule IDs and `- (Letter-##)` prefix formatting.
   - Update all active references across `install.sh`, `install.ps1` (`REPO=jflopez08/sdd-assistant-agent`), `scripts/` (`ci-validate-personas.sh`, `ci-test.sh`, `release.sh`, `cleanup.sh`), `.github/workflows/` (`skill-lint.yml`, `agent-persona-lint.yml`), `templates/modes/`, and active `skills/` while keeping frozen historical snapshots (`specs/phases/phase-01/`–`phase-35/`, `phase-file-examples/`, `phase-planning-prompts/`, historical `CHANGELOG.md`/`decisions.md` entries) strictly unmodified.
   - **Phase 35 Carryover #1:** Propagate `--dry-run` in `scripts/release.sh` `run_sync` whenever `DRY_RUN=true`.

5. **Goal 5 — Synchronize All Living Specs, Docs, `README.md`, `CONTRIBUTING.md`, and All 6 `AGENTS.md` Files, then Publish `v1.30.0`:**
   - Synchronize `specs/` (`constitution.md` v1.21, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md`), `docs/` (`INSTALL.md`, `ARCHITECTURE.md`), `README.md`, `CONTRIBUTING.md`, and all 6 scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`).
   - Net inventory remains **23 skills**, **17 agent personas**, **1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`), plus root `LICENSE`. Validate end-to-end and publish **`v1.30.0`**.

---

### Deliverables

| Deliverable | Workstream | Task | Work Type |
|-------------|-----------|------|-----------|
| `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, `SPEC-195`–`SPEC-202` recorded | A | T36-01 | governance |
| Root `LICENSE` (Apache 2.0) created; `skills/subagent-creator/LICENSE.txt` removed; `skills/skill-creator/LICENSE.txt` retained | A | T36-02 | governance |
| `specs/constitution.md` amended (v1.20 → v1.21) & `specs/requirements.md` updated for `SDD Assistant`, `gh-cli-workflows`, workspace install & `LICENSE` | A | T36-03 | governance |
| `skills/github-cli/` renamed to `skills/gh-cli-workflows/`; `SKILL.md` & `README.md` refactored following `git-workflows` format | B | T36-04 | refactor |
| `skills/gh-cli-workflows/` enhanced with `references/` TOCs, `templates/`, `scripts/` (+ offline tests), `evals/`, and `eval-viewer/` mirroring `git-workflows` | B | T36-05 | authoring |
| `agent_personas/gh-workflows-runner.md` & all active `skills/` migrated from `github-cli` to `gh-cli-workflows` | B | T36-06 | refactor |
| `modes/sdd-workflower.yaml` renamed to `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, workspace-first rule/agent resolution) & `rules/sdd-rules.md` rebranded | C | T36-07 | refactor |
| `scripts/`, `.github/workflows/`, `templates/modes/`, and remaining active `skills/` rebranded to `sdd-assistant` / `sdd-assistant-agent` + `release.sh` `run_sync --dry-run` fix | C | T36-08 | tooling |
| `install.sh` updated with `--workspace`/`-w`, `sdd-assistant-agent` & `rules-sdd-assistant` defaults, and `--clean` v1.30.0 migration | D | T36-09 | feature |
| `install.ps1` updated with `-Workspace`, `sdd-assistant-agent` & `rules-sdd-assistant` defaults, and `-Clean` v1.30.0 migration (parity with `install.sh`) | D | T36-10 | feature |
| All living `specs/`, `docs/`, `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files synchronized | D | T36-11 | governance |
| Full CI suite, end-to-end workspace install & `--clean` integration test, `release.sh --dry-run`, rename/license/line-count/frozen-history audits | E | T36-12 | validation |
| Pre-tag gates `V36-01`–`V36-12` recorded in `specs/phases/phase-36/validation.md`; `RSK-P36-01`–`RSK-P36-06` mitigated | E | T36-13 | validation |
| `VERSION` → `1.30.0`, 23 skills synced, `README.md`/`CHANGELOG.md` (`[v1.30.0]`) & `RELEASE_NOTES.md` validated, `./scripts/release.sh --dry-run 1.30.0` | F | T36-14 | release |
| Release PR merged (all CI checks green), tag `v1.30.0` & GitHub release published, `V36-13`–`V36-15` closed, Phase 36 frozen in place + 7-section `notes.md` | F | T36-15 | release |

---

### Workstreams

#### Workstream A — Governance Decisions, License Unification & Constitution (`T36-01`–`T36-03`)
- Record `DEC-P36-01` (workspace-scoped `.bob/` install & mode-scoped `.bob/rules-sdd-assistant/`), `DEC-P36-02` (Apache 2.0 root `LICENSE`, retaining `skills/skill-creator/LICENSE.txt` only), `DEC-P36-03` (`github-cli` → `gh-cli-workflows` rename & `git-workflows`-aligned enhancement), `DEC-P36-04` (`SDD Workflower` → `SDD Assistant` / `sdd-assistant-agent` / mode slug `sdd-assistant` rebrand + historical immutability + `--clean` migration), `DEC-P36-05` (`scripts/release.sh` `run_sync --dry-run` propagation), and `DEC-P36-06` (`MINOR` release `v1.30.0`).
- Record risks `RSK-P36-01`–`RSK-P36-06` in `specs/risk-register.md` and register `SPEC-195`–`SPEC-202` in `specs/spec-index.md`.
- Unify licensing (`T36-02`): add root `LICENSE` (Apache License 2.0), delete duplicate `skills/subagent-creator/LICENSE.txt`, keep `skills/skill-creator/LICENSE.txt` intact.
- Amend `specs/constitution.md` (v1.20 → v1.21) and update `specs/requirements.md` (`T36-03`) for `SDD Assistant` / `sdd-assistant-agent`, `gh-cli-workflows` (23 skills), workspace-scoped installation, `modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, and root `LICENSE`.

#### Workstream B — `github-cli` → `gh-cli-workflows` Rename & Enhancement (`T36-04`–`T36-06`)
- Consult `skill-creator` (§7.5) before creating/editing skills and `subagent-creator` (§7.6) before editing `agent_personas/gh-workflows-runner.md`.
- `T36-04`: `git mv skills/github-cli skills/gh-cli-workflows`; rewrite `SKILL.md` (`<= 500` lines, subagent-free per `DEC-P31-01`, `name: gh-cli-workflows`, `display_name: GitHub CLI Workflows`, `## Workflow Selection` table + 4 structured workflows for PRs, Issues, Actions/CI, and Releases/Repos) and `README.md` matching `skills/git-workflows/`.
- `T36-05`: Add `templates/` (`pr-body.md`, `pr-review-comment.md`, `issue-bug.md`, `issue-feature.md`, `release-notes.md`), `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `validate_skill.py`, and offline stubbed unit test `test_gh_scripts.sh`), `evals/` (`evals.json`, `train.json`), and `eval-viewer/` (`generate_review.py`, `viewer.html`), and ensure every `references/*.md` file (including `releases.md`) carries a `## Contents` TOC and zero legacy `github-cli` references.
- `T36-06`: Migrate `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`, fixing `reference/` → `references/`) and every active skill file referencing `github-cli` (`git-workflows`, `sdd-rotate-phase`, `task-merge`, and companion tables in `qa-*`, `release-*`, `sdd-status`, `task-{implement,verify}`).

#### Workstream C — `SDD Workflower` → `SDD Assistant` Rebrand & Carryover Fix (`T36-07`–`T36-08`)
- `T36-07`: `git mv modes/sdd-workflower.yaml modes/sdd-assistant.yaml`; update `slug: sdd-assistant`, `name: 🌱 SDD Assistant`, `github-cli` → `gh-cli-workflows`, and all `rules-sdd-workflower` paths to workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` (and `.bob/agents/` / `~/.bob/agents/`). Rebrand `rules/sdd-rules.md` header/intro while keeping all 95 normative rules and `- (Letter-##)` prefix format intact.
- `T36-08`: Update `scripts/ci-validate-personas.sh` (Check 4 → `modes/sdd-assistant.yaml`), `scripts/ci-test.sh`, `scripts/cleanup.sh`, `scripts/release.sh` (branding + Phase 35 Carryover #1: pass `--dry-run` inside `run_sync` when `DRY_RUN=true`), `.github/workflows/{skill-lint,agent-persona-lint}.yml` (`paths:` → `modes/sdd-assistant.yaml`), `templates/modes/mode-template.yaml.doc.md`, and remaining active `skills/` files referencing `sdd-workflower` (without touching frozen phases, `phase-file-examples/`, or historical `CHANGELOG.md`).

#### Workstream D — Workspace-Scoped Installation, `--clean` Migration & Full Docs Sync (`T36-09`–`T36-11`)
- `T36-09` (`install.sh`) & `T36-10` (`install.ps1`):
  - Update defaults to `REPO=jflopez08/sdd-assistant-agent`, `RULES_DIR=.../rules-sdd-assistant`, mode source `modes/sdd-assistant.yaml`, mode slug `sdd-assistant`, and `sdd-assistant agent for Bob` banners.
  - Add `--workspace <path>` / `-w <path>` (`install.sh`) and `-Workspace <path>` (`install.ps1`): validate target directory exists, resolve path, set `SKILLS_DIR=<ws>/.bob/skills`, `AGENTS_DIR=<ws>/.bob/agents`, `RULES_DIR=<ws>/.bob/rules-sdd-assistant`, `MODES_DIR=<ws>/.bob` (`<ws>/.bob/custom_modes.yaml`) unless overridden by explicit env vars, skip `~/.bob` warning in workspace mode, and emit workspace trust & `.gitignore`/backup guidance.
  - Extend `--clean` / `-Clean` to remove retired `github-cli` skill (`→ gh-cli-workflows`), legacy `rules-sdd-workflower/` directory (`→ rules-sdd-assistant/`), and legacy `sdd-workflower` mode entry in `custom_modes.yaml` (`→ sdd-assistant`).
- `T36-11`: Synchronize all 6 `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md`), `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, `CONTRIBUTING.md`, living `specs/plan.md`, and `specs/spec-index.md` (`SPEC-195`–`SPEC-202` → `Implemented`).

#### Workstream E — Validation & Quality Gates (`T36-12`–`T36-13`)
- Run full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`), execute end-to-end workspace install & `--clean` migration tests in a temporary directory, verify `./scripts/release.sh --dry-run 1.30.0`, confirm license & rename audits, verify line limits (`phase-36/{plan,tasks}.md <= 1000`), and verify empty frozen diff (`phase-01`..`phase-35`, `phase-file-examples/`).
- Record pre-tag gates `V36-01`–`V36-12` in `specs/phases/phase-36/validation.md` and mitigate `RSK-P36-01`–`RSK-P36-06`.

#### Workstream F — Release `v1.30.0` & Freeze-in-Place Closeout (`T36-14`–`T36-15`)
- Bump `VERSION` to `1.30.0`, sync all 23 skills via `scripts/sync-skill-versions.sh`, update `README.md`, `CHANGELOG.md` (`[v1.30.0]` with upgrade/migration notes), and `release-notes/RELEASE_NOTES.md`, validate via `scripts/validate-changelog.sh`, and rehearse `./scripts/release.sh --dry-run 1.30.0`.
- Merge release PR (all GitHub Actions checks incl. `pwsh` AST & `modes/sdd-assistant.yaml` parity green), publish tag `v1.30.0` & GitHub release, close `V36-13`–`V36-15`, freeze `specs/phases/phase-36/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-36/notes.md`, and update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P36-06`.

---

## Phase 36 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 36

- **No modification to historical frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-35/`), `phase-file-examples/`, `phase-planning-prompts/`, or historical entries in `CHANGELOG.md` and `specs/decisions.md`** — historical records intentionally preserve `sdd-workflower` / `github-cli` for their point in time.
- **No workspace-wide `.bob/rules/` default** — rules stay mode-scoped at `.bob/rules-sdd-assistant/` (and `~/.bob/rules-sdd-assistant/`) so non-SDD Bob modes remain unaffected (overridable via `RULES_DIR` if a user explicitly opts in).
- **No addition or deletion of skills or agent personas beyond the `github-cli` → `gh-cli-workflows` rename** — net counts stay **23 skills** and **17 agent personas**.
- **No re-introduction of subagent delegation inside `SKILL.md` files** (`DEC-P31-01` remains enforced across all 23 skills including `gh-cli-workflows`).
- **No removal of `GH_HOST` / `REPO` / `GH_TOKEN` / `SKILLS_DIR` / `AGENTS_DIR` / `RULES_DIR` / `MODES_DIR` override support** — enterprise GHE and custom install layouts remain supported.

### Specs and Phase-Notes Update Tracker

| Document | Phase 36 Update | Task | Note |
|----------|-----------------|------|------|
| `specs/constitution.md` | Identity → `sdd-assistant`; §1.3/§2.2/§7.5 `gh-cli-workflows`; §1.4 workspace install & `--clean`; §2.5 `rules-sdd-assistant/`; §7.6 `modes/sdd-assistant.yaml`; §9.3 `LICENSE` | T36-03 | Version 1.20 → 1.21 |
| `specs/requirements.md` | `SDD Assistant` identity, workspace install req, Apache 2.0 `LICENSE`, `gh-cli-workflows` | T36-03 | Living root spec |
| `specs/plan.md` | Roadmap row Phase 36 `🔵 In Progress` → `✅ Complete`; Architecture Overview updated | planning, T36-11, T36-15 | Root roadmap only |
| `specs/phases/phase-36/plan.md` | This file (`🔵 Active` → `🔒 Frozen` in place) | planning, T36-15 | `wc -l <= 1000` |
| `specs/phases/phase-36/tasks.md` | `T36-01`–`T36-15` (`🔵 Active` → `🔒 Frozen` in place) | planning, T36-15 | `wc -l <= 1000` |
| `specs/phases/phase-36/validation.md` | `V36-01`–`V36-15` (`🔵 Active` → `🔒 Frozen` in place) | planning, T36-13, T36-15 | Pre-tag vs. release |
| `specs/phases/phase-36/notes.md` | 7-section retrospective created at closeout | T36-15 | Matches `phase-file-examples/notes.md` |
| `specs/phases/README.md` | Register Phase 36 & document Phase 36 repo rename (`sdd-workflower-agent` → `sdd-assistant-agent`) | T36-15 | At closeout |
| `specs/decisions.md` | `DEC-P36-01`–`DEC-P36-06` appended | T36-01, T36-15 | Append-only |
| `specs/risk-register.md` | `RSK-P36-01`–`RSK-P36-06` added and mitigated | T36-01, T36-13 | Zero 🔴 at close |
| `specs/spec-index.md` | `SPEC-195`–`SPEC-202` added & marked Implemented; `SPEC-022` updated to `gh-cli-workflows` | T36-01, T36-11 | |
| All 6 `AGENTS.md` files | Root + `skills/`, `agent_personas/`, `rules/`, `scripts/`, `specs/` updated in same PR (§9.3) | T36-11 | Mandatory §9.3 |
| `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `CHANGELOG.md` | Synced to `SDD Assistant`, `jflopez08/sdd-assistant-agent`, workspace install, `LICENSE`, `gh-cli-workflows`, `[v1.30.0]` | T36-11, T36-14 | |

### Dependencies

- **Phase 35 complete (`v1.29.0`):** `23` skills, `17` personas, promoted CI parity gates (`ci-lint.sh` Pass 4, `ci-validate-personas.sh` Check 4, `ci-test.sh` & `.github/workflows/` `pwsh` AST check), public GitHub defaults, and `specs/phases/phase-35/` frozen baseline (`a15b783`).
- **Inter-workstream ordering:** `T36-01` unlocks parallel Tier 1 (`T36-02`, `T36-03`, `T36-04`); `T36-04` unlocks parallel Tier 2 (`T36-05`, `T36-06`, `T36-07`); `T36-06` + `T36-07` unlock `T36-08` while `T36-07` unlocks parallel `T36-09` and `T36-10` (Tier 3); `T36-02`, `T36-03`, `T36-05`, `T36-08`, `T36-09`, `T36-10` unlock `T36-11` (Tier 4), which unlocks sequential `T36-12`–`T36-15`.
- **Governance tools:** `skill-creator` (§7.5) mandatory for `skills/`; `subagent-creator` (§7.6) mandatory for `agent_personas/`; `python3 -m venv --system-site-packages` for `pyyaml`; `date +%Y-%m-%d` for dates (`C-05`).
- **External coordination note:** Before pushing tag `v1.30.0` (`T36-15`), ensure the GitHub repository is renamed on GitHub (`jflopez08/sdd-workflower-agent` → `jflopez08/sdd-assistant-agent`) so `raw.githubusercontent.com/jflopez08/sdd-assistant-agent/...` and release URLs resolve canonically (GitHub preserves automatic redirects from the old slug).

### Exit Criteria

- [x] **EC-36-A1:** `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, and `SPEC-195`–`SPEC-202` recorded in `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md` with zero historical deletions.
- [x] **EC-36-A2:** Canonical Apache 2.0 `LICENSE` exists at repository root, `skills/skill-creator/LICENSE.txt` is retained, and `skills/subagent-creator/LICENSE.txt` is removed (only those two license files exist in the repo).
- [x] **EC-36-A3:** `specs/constitution.md` amended to v1.21 and `specs/requirements.md` updated for `SDD Assistant` / `sdd-assistant-agent`, `gh-cli-workflows`, workspace-scoped installation, `modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, and root `LICENSE`.
- [x] **EC-36-B1:** `skills/github-cli/` renamed to `skills/gh-cli-workflows/` (`skills/github-cli/` removed) with `SKILL.md` (`<= 500` lines, subagent-free) and `README.md` refactored following `skills/git-workflows/` format.
- [ ] **EC-36-B2:** `skills/gh-cli-workflows/` enhanced with `references/` (`## Contents` TOCs), `templates/`, `scripts/` (incl. `validate_skill.py` & passing offline unit tests), `evals/`, and `eval-viewer/` mirroring `skills/git-workflows/`, and passes `scripts/validate-skill.sh`.
- [ ] **EC-36-B3:** `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`) and all active `skills/` migrated with zero stale `github-cli` references in active skills or personas.
- [ ] **EC-36-C1:** `modes/sdd-workflower.yaml` renamed to `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback, `23` skills, `17/17` `allowedSubagents:`) and `rules/sdd-rules.md` rebranded with all 95 `- (Letter-##)` rules intact.
- [ ] **EC-36-C2:** `scripts/`, `.github/workflows/`, `templates/modes/`, and remaining active `skills/` updated from `sdd-workflower` to `sdd-assistant` / `sdd-assistant-agent`, and `scripts/release.sh` `run_sync` propagates `--dry-run` when `DRY_RUN=true`.
- [ ] **EC-36-D1:** `install.sh` (`--workspace`/`-w`) and `install.ps1` (`-Workspace`) install into `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` (and global `~/.bob/...` by default with `jflopez08/sdd-assistant-agent`), and `--clean`/`-Clean` retires `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries.
- [ ] **EC-36-D2:** All living `specs/` (`plan.md`, `spec-index.md`), `docs/` (`INSTALL.md`, `ARCHITECTURE.md`), `README.md`, `CONTRIBUTING.md`, and all 6 `AGENTS.md` files synchronized to `SDD Assistant`, `gh-cli-workflows`, workspace installation, and Apache 2.0 `LICENSE`.
- [ ] **EC-36-E1:** Full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`) exits 0 (`23/23` skills, `17/17` personas, `95` rules, `modes/sdd-assistant.yaml` `Mode-parity: PASS`); end-to-end temp-workspace install + `--clean` migration and `./scripts/release.sh --dry-run 1.30.0` verified; zero stray active `github-cli`/`sdd-workflower` refs.
- [ ] **EC-36-E2:** `specs/phases/phase-36/plan.md` and `tasks.md` are both `<= 1000` lines; frozen `specs/phases/phase-01`–`phase-35` and `phase-file-examples/` unmodified; zero open `🔴` risks.
- [ ] **EC-36-F1:** `VERSION` is `1.30.0` and all 23 `skills/*/SKILL.md` `metadata.version` values equal `"1.30.0"`.
- [ ] **EC-36-F2:** `release-notes/RELEASE_NOTES.md` passes `scripts/validate-changelog.sh` and `CHANGELOG.md` contains `[v1.30.0]` with upgrade/migration notes.
- [ ] **EC-36-F3:** Release PR passes all GitHub Actions checks (including `pwsh` AST check on `install.ps1` and `modes/sdd-assistant.yaml` parity), tag `v1.30.0` & GitHub release published, and Phase 36 frozen in place with 7-section `specs/phases/phase-36/notes.md`.

### Maintainer Decisions Resolved (Planning)

| ID | Topic | Resolved Decision |
|----|-------|-------------------|
| D1 | Repository slug & brand rename | Rename brand from `SDD Workflower` to **`SDD Assistant`**, repository slug to **`jflopez08/sdd-assistant-agent`** (`sdd-assistant-agent`), mode file to **`modes/sdd-assistant.yaml`** with **`slug: sdd-assistant`** (`name: 🌱 SDD Assistant`), and rules directory to **`rules-sdd-assistant/`**. Preserve historical frozen snapshots untouched. |
| D2 | Workspace rules path & `--clean` migration | Use mode-scoped **`.bob/rules-sdd-assistant/`** (workspace) and **`~/.bob/rules-sdd-assistant/`** (global) so SDD rules do not leak into non-SDD modes, with workspace-first / global-fallback loading in `modes/sdd-assistant.yaml`. Extend `--clean` / `-Clean` to retire `github-cli`, legacy `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entry in `custom_modes.yaml`. |
| D3 | License unification | Unify repository under **Apache License 2.0** with a canonical root `LICENSE` file; retain `skills/skill-creator/LICENSE.txt` only (for upstream Apache 2.0 §4(a) standalone packaging) and remove duplicate `skills/subagent-creator/LICENSE.txt`. |
| D4 | `github-cli` rename & enhancement | Rename `skills/github-cli/` → `skills/gh-cli-workflows/` and add `templates/`, `scripts/` (+ offline unit tests), `evals/`, `eval-viewer/`, and TOC-compliant `references/` following `skills/git-workflows/`, updating all active references across personas, skills, mode, specs, and docs. |
| D5 | Phase 35 carryover & target release | Include Phase 35 Carryover #1 (`scripts/release.sh` `run_sync` passing `--dry-run` when `DRY_RUN=true`). Target **`MINOR` release `v1.30.0`** (`1.29.0` → `1.30.0`; net totals remain `23` skills, `17` personas, `1` rule file). |
