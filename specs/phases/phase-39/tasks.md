# Current Tasks — sdd-assistant-agent

**Phase:** 39 — `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability

**Version:** 1.32.0 → 1.33.0

**Target Release:** `v1.33.0`

**Status:** 🔒 Frozen

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-39/tasks.md` and is never moved on phase rotation. At Phase 39 close, its
> status transitions from `🔵 Active` to `🔒 Frozen` in place. **Hard limit:** must not exceed
> 1,000 lines (`wc -l <= 1000`).
>
> **Prior phase tasks** are frozen under `specs/phases/phase-01/tasks.md` through
> [`specs/phases/phase-38/tasks.md`](../phase-38/tasks.md). Never modify frozen phase directories.

---

## Phase 39 — `sdd-assistant` Issue Remediation (`#74`–`#82`), OS-Aware Command Parity, DRY Consolidation & Extended Portability

### Overview

Phase 39 resolves all 9 open GitHub issues (`#74`–`#82`) with DRY consolidation and post-install
portability, adds Windows/PowerShell equivalents alongside every Linux/macOS shell command and
`~/.bob/` path across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md`,
and `skills/*/SKILL.md` (preserving `SKILL.md <= 500` lines per `S-23`), extends
`scripts/ci-lint.sh` Pass 5 to scan installed skill support files (`README.md`, `references/`,
`templates/`, `evals/`), wires `test_validate_commit.sh` into `scripts/ci-test.sh`, tracks every
issue from `in-progress` through closure citing resolving commit SHAs, synchronizes all required
governance files (`AGENTS.md` + 5 scoped `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`,
`specs/`), and targets **`v1.33.0`** (`1.32.0` → `1.33.0`, MINOR). Net repository totals remain
**23 skills**, **17 custom agent personas** (+ 2 built-in Bob agents = `19` `allowedSubagents`),
**1 rule file** (`95` rules), and **1 custom mode** (`sdd-assistant`).

**Workstreams:**
- **A — Governance Baseline, Constitution & Issue Setup:** 2 tasks (`T39-01`–`T39-02`)
- **B — Rules, Installer & Mode Remediation:** 3 tasks (`T39-03`–`T39-05`)
- **C — Agent Personas Remediation & OS-Awareness:** 2 tasks (`T39-06`–`T39-07`)
- **D — Skills Remediation, OS-Awareness & Extended CI Guards:** 3 tasks (`T39-08`–`T39-10`)
- **E — Governance Synchronization & Full Validation:** 2 tasks (`T39-11`–`T39-12`)
- **F — Release `v1.33.0` & Freeze-in-Place Closeout:** 2 tasks (`T39-13`–`T39-14`)

### Task Index

Tasks are ordered strictly by dependency tier (no task depends on a task appearing below it).
Mark `[x]` only after implementation and the task's Validation block pass (Rule `C-12`).

| Task ID | Title | Workstream | Issues | Dependencies | Done |
|---------|-------|------------|--------|--------------|------|
| T39-01 | Record `DEC-P39-01`–`DEC-P39-06`, `RSK-P39-01`–`RSK-P39-05`, `SPEC-217`–`SPEC-224`, verify `specs/plan.md`, `in-progress` label & `#74`–`#82` baseline | A | `#74`* | — | [x] |
| T39-02 | Amend `specs/constitution.md` (v1.23 → v1.24 per `D-21`) and update `specs/requirements.md` (workspace+global fallback, `C-02`/`S-26`/`D-08`, OS-awareness invariant, extended Pass 5) | A | `#77`* | T39-01 | [x] |
| T39-03 | Update `rules/sdd-rules.md` (`95` rules preserved): `C-02` (`#77`), 11-type `S-26` (`#80`), single-source Skills-Repo trigger + always-on `D-08` + hardened `T-05`/`T-06` (`#81`), Windows/PowerShell equivalents | B | `#77`*, `#80`*, `#81`* | T39-02 | [x] |
| T39-04 | Update `install.sh` (`--workspace`), `install.ps1` (`-Workspace`), and `scripts/tests/test_install_uninstall.sh` for global rules fallback & uninstall isolation (`#75`) | B | `#75`* | T39-02 | [x] |
| T39-05 | Update `modes/sdd-assistant.yaml` DRYly: portable `#74` `description:`, `#75`/`#77`/`#81` pointers, `#79` parent line-count handoff, and canonical OS-aware equivalents | B | `#74`, `#75`*, `#77`*, `#79`*, `#81` | T39-03, T39-04 | [x] |
| T39-06 | Update `agent_personas/` for `#78` (5 `qa-runner-*.md` unified search order + Windows/PS execution), `#77` (`git-workflows-runner.md`), and `#79` (`sdd-spec-validator.md` caller-supplied `line_counts`) | C | `#77`*, `#78`, `#79` | T39-03 | [x] |
| T39-07 | Add DRY Windows/PowerShell equivalents & `#75` fallback alignment across remaining 8 OS-affected `agent_personas/*.md` | C | `#75`* | T39-03, T39-04, T39-06 | [x] |
| T39-08 | Remediate `skills/` for `#75` (`task-review`), `#76` (all 13 `"Phase 32+"` files + `plan-snapshot.md`), `#77` (`task-merge`, `pull-requests.md`), `#80` (`test_validate_commit.sh`), and `#82` (7+ READMEs/refs) | D | `#75`, `#76`*, `#77`, `#80`*, `#82`* | T39-03, T39-04 | [x] |
| T39-09 | Add DRY Windows/PowerShell command & path equivalents across all 16 Unix-command `skills/*/SKILL.md` files (preserving `<= 500` lines per `S-23`) | D | — | T39-08 | [x] |
| T39-10 | Extend `scripts/ci-lint.sh` Pass 5 to scan installed skill support files + block `"Phase 32+"` & unguarded source-repo leaks; wire `test_validate_commit.sh` into `scripts/ci-test.sh` | D | `#76`, `#80`, `#82` | T39-05, T39-07, T39-09 | [x] |
| T39-11 | Synchronize all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-217`–`SPEC-224` → `Implemented`) | E | — | T39-10 | [x] |
| T39-12 | Run full CI suite, GitHub issue lifecycle audit (`#74`–`#82` all closed with SHAs), OS-awareness & DRY/portability audit, line-limit & frozen-history audits | E | `#74`–`#82` (audit) | T39-11 | [x] |
| T39-13 | Record pre-tag gates `V39-01`–`V39-13`, mitigate `RSK-P39-*`, bump `VERSION` → `1.33.0`, sync 23 skills, update `README.md`, `CHANGELOG.md` & `RELEASE_NOTES.md`, dry-run release | F | — | T39-12 | [x] |
| T39-14 | Merge release PR, publish tag `v1.33.0` & GitHub Release, close `V39-14`–`V39-16`, freeze Phase 39 in place & write 7-section `notes.md` via `chore/phase-39-closeout` | F | — | T39-13 | [x] |

*\*Partial multi-task issue work: `#74`, `#75`, `#76`, `#77`, `#79`, `#80`, `#81`, `#82` span multiple tasks. Move each issue to active (`in-progress` + `@me`) on its first task, and close it only once its final task is committed and pushed, citing every resolving commit SHA.*

**Parallel opportunities:** After `T39-02`, `T39-03` (`rules/`) and `T39-04` (`install.{sh,ps1}`) can run in parallel. After `T39-03` + `T39-04`, `T39-05` (`modes/`), `T39-06` → `T39-07` (`agent_personas/`), and `T39-08` → `T39-09` (`skills/`) have disjoint file ownership and can run in parallel.

**Conventions for every task:**
- Branch: `phase/39-issue-remediation-os-awareness` (from `main` baseline `da6a6af`) or per-task `feature/t39-<NN>`.
- **GitHub issue lifecycle (mandatory):** Before starting work on any issue `#<N>`, move it to active:
  `gh issue edit <N> --add-assignee @me --add-label in-progress`
  Once resolved, verified, and committed (with commit pushed to the branch), close it removing `in-progress` and highlighting the resolving commit SHA(s):
  `gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && gh issue edit <N> --remove-label in-progress`
- Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
- Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file under `agent_personas/`.
- Keep `specs/phases/phase-39/plan.md` and `tasks.md` `<= 1,000` lines (`D-24`) and every `skills/*/SKILL.md <= 500` lines (`S-23`); never modify frozen `specs/phases/phase-01/`–`phase-38/` or historical `CHANGELOG.md` / `specs/decisions.md` entries.
- Run `date +%Y-%m-%d` (Windows PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated content (Rule `C-05`); use `python3 -m venv --system-site-packages` for `pyyaml`.
- Record evidence in a `**Task record:**` line below each task's **Gate** line once verified.

---

## Workstream A — Governance Baseline, Constitution & Issue Setup

### T39-01 — Record Phase 39 Decisions, Risks, Spec Index & Issue Baseline

- [x] **Complete**

**Objective:** Lock Phase 39 architectural decisions (including refined resolutions for `#74`, `#75`, `#77`, `#79`, `#80`, `#81`, extended Pass 5, and OS-awareness), risks, and capability specs in governance registers, verify `specs/plan.md`, and confirm the GitHub `in-progress` label and `#74`–`#82` baseline.

**Expected changes:**
- `specs/decisions.md` (modified — append `DEC-P39-01` through `DEC-P39-06`)
- `specs/risk-register.md` (modified — add `RSK-P39-01` through `RSK-P39-05`)
- `specs/spec-index.md` (modified — add `SPEC-217` through `SPEC-224` as `Planned`)

**Dependencies:** None

**Implementation Steps:**
1. Move `#74` to active: `gh issue edit 74 --add-assignee @me --add-label in-progress`.
2. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append `DEC-P39-01`–`DEC-P39-06` to `specs/decisions.md` (append-only):
   - `DEC-P39-01`: `#74` portable 1-sentence delegation acceptance in `modes/sdd-assistant.yaml` `description:` (preserving `DEC-P38-01` source record without repo-only refs), `#75` owner-selected Option 1 (workspace installer also populates global rules fallback; `--workspace --uninstall` preserves global copy), and `#77` owner-selected Option 1 (`C-02` permits `--force-with-lease` on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`).
   - `DEC-P39-02`: `#79` Option 1 (keep `sdd-spec-validator` strictly `[read, skill]` with parent-passed `line_counts`), `#80` Option 1 (extend `S-26` to all 11 standard Conventional Commits types + CI-wired unit tests), and `#81` (single canonical Skills-Repository trigger excluding `.bob/`/`~/.bob/`/`$HOME\.bob\`, move `D-08` next to `D-09` in always-on section preserving 95 rule IDs, harden `T-05`/`T-06`).
   - `DEC-P39-03`: Complete `#76` cleanup across all 13 `"Phase 32+"` skill files (+ `plan-snapshot.md` `§2.6`), `#78` unified 5-runner `run_checks.sh` search order, `#82` source-repo path relabeling across 7+ READMEs/references, and extended `scripts/ci-lint.sh` Pass 5 scanning installed skill support files.
   - `DEC-P39-04`: DRY cross-platform OS-awareness standard across `rules/`, `modes/`, `agent_personas/`, and `skills/` pairing every Linux/macOS command and `~/.bob/` path with its Windows/PowerShell equivalent while keeping `SKILL.md <= 500` lines (`S-23`) and zero repo-only leaks.
   - `DEC-P39-05`: `specs/constitution.md` amendment v1.23 → v1.24 (§1.4, §2.5, §7 per `D-21`, §7.6).
   - `DEC-P39-06`: `MINOR` release `v1.33.0` (`1.32.0` → `1.33.0`; `23` skills, `17` custom personas + `2` built-ins = `19` `allowedSubagents`, `1` rule file with `95` rules, `1` mode `sdd-assistant`).
3. Add `RSK-P39-01`–`RSK-P39-05` to `specs/risk-register.md` (`C-02`/`D-08` Pass 4 or `D-21` breakage; `--workspace --uninstall` deleting shared global fallback; OS-awareness bloat exceeding `S-23` 500-line cap; extended Pass 5 false positives on guarded source-repo notes; incomplete `#74`–`#82` issue lifecycle or frozen-phase edits).
4. Register `SPEC-217`–`SPEC-224` as `Planned` in `specs/spec-index.md`.
5. Confirm `specs/plan.md` lists Phase 39 (`🔵 In Progress`), `gh label list` contains `in-progress`, and `#74`–`#82` are open on GitHub.

**Validation:**
```bash
grep -c "^## DEC-P39-" specs/decisions.md
grep -c "^| RSK-P39-" specs/risk-register.md
grep -cE "^\| SPEC-2(1[7-9]|2[0-4]) " specs/spec-index.md
grep -q "Phase 39" specs/plan.md
gh label list | grep -q "in-progress"
```
Expected: `6`, `5`, `8`, exit `0` on `plan.md` and `in-progress` label checks (zero historical deletions).

**Gate:** `V39-01` (`EC-39-A1`)

**Task record:** Completed 2026-12-25 (`DEC-P39-01`–`DEC-P39-06` = `6`, `RSK-P39-01`–`RSK-P39-05` = `5` + `V-RSK-P39-01..05`, `SPEC-217`–`SPEC-224` = `8`, `specs/spec-index.md` `v6.6`, `specs/risk-register.md` `v2.6`; `specs/plan.md` lists Phase 39 `🔵 In Progress`; `in-progress` label verified; `#74` moved to `in-progress` + assigned `@me`; `#74`–`#82` open baseline confirmed).

---

### T39-02 — Amend `specs/constitution.md` (v1.23 → v1.24) & Update `specs/requirements.md`

- [x] **Complete**

**Objective:** Codify workspace+global rules fallback installation, `C-02` `--force-with-lease` behind Gate 5 (`D-21`), 11-type `S-26`, always-on `D-08` and source-repo Skills-Repository trigger, DRY OS-awareness invariant, `sdd-spec-validator` caller-supplied `line_counts`, and extended Pass 5 portability scope in the constitution and requirements.

**Expected changes:**
- `specs/constitution.md` (modified — §1.4, §2.5, §7, §7.6, Version History `1.24`; §7 change approved per `D-21`)
- `specs/requirements.md` (modified — global rules fallback, OS-awareness invariant, extended Pass 5 portability, `#77`/`#79`/`#80`/`#81` requirements)

**Dependencies:** `T39-01`

**Implementation Steps:**
1. Move `#77` to active: `gh issue edit 77 --add-assignee @me --add-label in-progress`.
2. Read `specs/constitution.md` and update:
   - §1.4: codify that `--workspace`/`-w`/`-Workspace` also installs `sdd-rules.md` to global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) unless `RULES_DIR` overrides it, while `--workspace --uninstall` removes only the workspace copy.
   - §2.5: expand Pass 5 portability invariant to cover installed skill support files (`README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`); add DRY cross-platform OS-awareness invariant (every Unix/macOS command or `~/.bob/` path in runtime assets pairs a Windows/PowerShell equivalent); update Skills-Repository section trigger (excluding `.bob/`/`~/.bob/`/`$HOME\.bob\`) and note `D-08` resides alongside `D-09` in always-on rules (`95` rule IDs unchanged).
   - §7 (per `D-21`, referencing maintainer approval on `#77`): align `C-02` (`--force-with-lease` on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`) and `S-26` (all 11 standard Conventional Commits types).
   - §7.6: record `sdd-spec-validator` strictly read-only `[read, skill]` with caller-supplied `line_counts` handoff (`#79`) and OS-aware persona instructions.
   - Run `date +%Y-%m-%d` and append Version History row `1.24` (`Phase 39 — v1.33.0`).
3. Update `specs/requirements.md` to record OS-awareness, global rules fallback, extended Pass 5 portability, and `#77`/`#79`/`#80`/`#81` requirements.

**Validation:**
```bash
grep -q "1.24" specs/constitution.md
grep -q "force-with-lease" specs/constitution.md specs/requirements.md
grep -qE "PowerShell|OS-aware" specs/constitution.md specs/requirements.md
```
Expected: exit `0` on all checks.

**Gate:** `V39-02` (`EC-39-A2`)

**Task record:** Completed 2026-12-25 (`specs/constitution.md` amended v1.23 → v1.24, `890L`: §1.4 workspace+global fallback & uninstall isolation, §2.5 extended Pass 5 + OS-awareness invariant + source-repo Skills-Repo trigger & always-on `D-08`, §7.6 `sdd-spec-validator` caller-supplied `line_counts` & OS-aware personas, §7.7 `C-02` `--force-with-lease` & 11-type `S-26` per `D-21`/`#77`, §9.2 row `1.24`; `specs/requirements.md` updated `346L`; `#77` moved to `in-progress`).

---

## Workstream B — Rules, Installer & Mode Remediation

### T39-03 — Update `rules/sdd-rules.md` (`#77`, `#80`, `#81` & OS-Aware Equivalents)

- [x] **Complete**

**Objective:** Remediate `C-02`, `S-26`, Skills-Repository trigger, `D-08` placement, and `T-05`/`T-06` in `rules/sdd-rules.md` while adding DRY Windows/PowerShell equivalents and preserving all `95` rule IDs.

**Expected changes:**
- `rules/sdd-rules.md` (modified — header prose, `C-00`, `C-02`, `C-05`, `S-16`, `S-26`, `S-30`, `D-08`, `D-09`, `D-24`, `## Skills-Repository Rules` header, `T-05`, `T-06`; preserves exact `95` rules in `- (Letter-##)` format)

**Dependencies:** `T39-02`

**Implementation Steps:**
1. Move `#80` and `#81` to active: `gh issue edit 80 81 --add-assignee @me --add-label in-progress` (`#77` already `in-progress`).
2. In `rules/sdd-rules.md`:
   - **`C-02` (`#77` Option 1):** amend to `"Never force-push (--force, -f). --force-with-lease on a personal task or phase branch is allowed only after explicit Gate 5 (C-19) approval naming the branch; never on <base-branch>. If git push fails due to non-fast-forward without approved rebase, stop and report to the user."`
   - **`S-26` (`#80` Option 1):** extend to all 11 standard Conventional Commits types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
   - **Skills-Repository trigger & `D-08` (`#81`):**
     - Define the trigger canonically **once** under `## Skills-Repository Rules`: applies **only** when the target repository owns `SKILL.md` files **outside** installed tool directories (`.bob/`, `~/.bob/`, `$HOME\.bob\`), e.g. `skills/*/SKILL.md`, or when `specs/constitution.md` declares a skills repository.
     - Update header prose and `C-00` to reference `"conditional Skills-Repository Rules (when applicable per the section trigger below)"` (DRY, zero duplicated trigger logic).
     - Move `D-08` from `## Skills-Repository Rules` into `## Documentation & Process Rules` right before `D-09`, using portable wording symmetric with `D-09`: `.bob/skills/` (or `~/.bob/skills/` / `$HOME\.bob\skills\` global fallback; `skills/` in a skills source repository; except when editing `skill-creator` itself).
     - Add `-not -path './.bob/*'` to `T-05` and `T-06` `find` commands.
   - **OS-awareness (Windows/PowerShell equivalents):**
     - `C-05`: pair `date +%Y-%m-%d` (macOS/Linux) with `Get-Date -Format yyyy-MM-dd` (Windows PowerShell).
     - `D-24`: pair `wc -l <= 1000` with `(Get-Content <path> | Measure-Object -Line).Lines -le 1000` (Windows PowerShell).
     - `D-09`: include `$HOME\.bob\agents\` alongside `~/.bob/agents/`.
     - `S-16`: note `chmod +x` (macOS/Linux; not required on Windows PowerShell).
     - `S-30`: include Windows venv pattern (`py -3 -m venv` / `.venv\Scripts\python.exe`).
     - `T-05`/`T-06`: add concise PowerShell equivalents (`Get-ChildItem -Recurse -Filter SKILL.md | Where-Object { $_.FullName -notmatch '(\\|/)(\.git|\.bob)(\\|/)' } | Where-Object { -not (Select-String -Path $_.FullName -Pattern '<field>' -Quiet) }`).
3. Verify `ci-lint.sh` Pass 4 (`95` rules, `0` malformed, `0` trailing suffixes) and Pass 5 (`0` leaks).

**Validation:**
```bash
test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95
grep -q 'force-with-lease' rules/sdd-rules.md
grep -q 'revert' rules/sdd-rules.md
grep -q 'Get-Date -Format yyyy-MM-dd' rules/sdd-rules.md
grep -q 'Measure-Object -Line' rules/sdd-rules.md
grep -q "\-not -path '\./\.bob/\*'" rules/sdd-rules.md
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V39-03` (`EC-39-B1`)

**Task record:** Completed 2026-12-25 (`rules/sdd-rules.md` updated keeping exact `95` rule IDs and `- (Letter-##)` prefix format: `C-02` `--force-with-lease` behind Gate 5 `C-19`, 11-type `S-26`, single-source Skills-Repo trigger + always-on `D-08` + hardened `T-05`/`T-06` with `-not -path './.bob/*'`, and Windows/PowerShell equivalents on `C-05`/`S-16`/`S-30`/`D-08`/`D-09`/`D-17`/`D-24`/`T-05`/`T-06`; `./scripts/ci-lint.sh` exit `0` — `23/23` skills, `17/17` phase specs, `95` rules, `42/42` portable assets).

---

### T39-04 — Add Global Fallback Rules Install on Workspace Installs in `install.sh` & `install.ps1` (`#75`)

- [x] **Complete**

**Objective:** Ensure `--workspace` / `-w` (`install.sh`) and `-Workspace` (`install.ps1`) also populate `~/.bob/rules-sdd-assistant/sdd-rules.md` (`$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) as global fallback while `--workspace --uninstall` preserves the global copy, with automated test coverage.

**Expected changes:**
- `install.sh` (modified — `--workspace` also installs `sdd-rules.md` to global fallback unless `RULES_DIR` env override is set; `--dry-run` reports both; `--workspace --uninstall` leaves global fallback intact; usage/summary updated)
- `install.ps1` (modified — symmetric `-Workspace` global fallback install, `-DryRun` reporting, and `-Workspace -Uninstall` isolation)
- `scripts/tests/test_install_uninstall.sh` (modified — add integration tests asserting workspace install populates both workspace & global fallback rules, `--dry-run` makes no writes, and `--workspace --uninstall` removes workspace copy while keeping global fallback intact)

**Dependencies:** `T39-02`

**Implementation Steps:**
1. Move `#75` to active: `gh issue edit 75 --add-assignee @me --add-label in-progress`.
2. Update `install.sh`: when `--workspace` is active (and `_ENV_RULES_DIR` is unset), install `rules/sdd-rules.md` to both `<workspace>/.bob/rules-sdd-assistant/sdd-rules.md` and `${HOME}/.bob/rules-sdd-assistant/sdd-rules.md` (respecting `--dry-run` and printing both paths in the completion summary per `D-20`). During `--workspace --uninstall`, surgically remove only the workspace copy and preserve `${HOME}/.bob/rules-sdd-assistant/sdd-rules.md` (printing a note that global `--uninstall` removes the global copy).
3. Update `install.ps1` with exact feature parity (`$env:RULES_DIR` override respected, `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` populated on `-Workspace`, `-DryRun` safe, `-Workspace -Uninstall` preserves global copy).
4. Add regression tests to `scripts/tests/test_install_uninstall.sh` covering workspace+global fallback install, idempotency (`T-02`), `--dry-run` (`T-01`), and `--workspace --uninstall` isolation.
5. Run `bash -n install.sh scripts/tests/test_install_uninstall.sh`, `bash scripts/tests/test_install_uninstall.sh`, and `pwsh` AST check on `install.ps1` (when `pwsh` is available).

**Validation:**
```bash
bash -n install.sh scripts/tests/test_install_uninstall.sh
bash scripts/tests/test_install_uninstall.sh
./scripts/ci-test.sh syntax
```
Expected: exit `0` on all checks; new fallback install & uninstall-isolation tests pass.

**Gate:** `V39-04` (`EC-39-B2`)

**Task record:** Completed 2026-12-25 (`install.sh`, `install.ps1`, and `scripts/tests/test_install_uninstall.sh` updated for `#75` Option 1: `--workspace`/`-Workspace` installs `sdd-rules.md` to global fallback unless `RULES_DIR` overrides it, `--dry-run`/`-DryRun` safe, `--workspace --uninstall`/`-Workspace -Uninstall` preserves global copy; `bash -n`, `test_install_uninstall.sh` `74/74` passed, and `./scripts/ci-test.sh syntax` `16/16` OK; `pwsh` AST check skipped locally — enforced in CI).

---

### T39-05 — Update `modes/sdd-assistant.yaml` (`#74`, `#75`*, `#77`*, `#79`*, `#81` & DRY OS-Awareness)

- [x] **Complete**

**Objective:** Apply portable, DRY mode updates for `#74`, `#75`, `#77`, `#79`, and `#81`, and add canonical Windows/PowerShell command & path equivalents without bloating `modes/sdd-assistant.yaml`.

**Expected changes:**
- `modes/sdd-assistant.yaml` (modified — `description:`, `NORMATIVE RULES`, `TIMESTAMP & NO-FABRICATION GUARD`, compact OS-aware command note, `CRITICAL ORCHESTRATOR RULES`, `sdd-spec-validator` spawn handoffs, `C-02` summary)

**Dependencies:** `T39-03`, `T39-04`

**Implementation Steps:**
1. Move `#79` to active: `gh issue edit 79 --add-assignee @me --add-label in-progress` (`#74`, `#75`, `#77`, `#81` already `in-progress`).
2. **`#74`:** Append one concise, repo-agnostic sentence to `description:` acknowledging that mandatory named-persona delegation overrides generic inline defaults for defined workflow stages (keep the full override rule once in `roleDefinition` `SUBAGENT DELEGATION`; zero `DEC-P*`/`specs/` refs).
3. **`#75` + OS-awareness in `NORMATIVE RULES — MANDATORY LOADING (C-00)`:** Show global fallback for both OSes (`~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux, `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows) and note in the stop message that both global and `--workspace`/`-Workspace` installs populate the global fallback.
4. **`#77`:** Align inline `C-02` summary (`CRITICAL ORCHESTRATOR RULES` & Task/Release error recovery) with amended `C-02` (`--force-with-lease` on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`).
5. **`#81`:** Replace the two stale `"only when SKILL.md files exist per D-22"` mentions (`roleDefinition` & `customInstructions`) with concise pointers to `sdd-rules.md`'s source-repo trigger (`SKILL.md` files owned outside `.bob/` / `~/.bob/` / `$HOME\.bob\`).
6. **`#79`:** Where `modes/sdd-assistant.yaml` spawns `sdd-spec-validator` for `full` / `phase-only` audits, instruct the parent to compute exact line counts via `wc -l specs/phases/phase-<NN>/{plan,tasks}.md` (Windows PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines`) and pass them in `spawn_subagent` `description` alongside the current branch name.
7. **DRY OS-awareness:** Update `TIMESTAMP & NO-FABRICATION GUARD` to pair `date +%Y-%m-%d` (macOS/Linux) with `Get-Date -Format yyyy-MM-dd` (Windows PowerShell), and pair any remaining Unix commands in `modes/sdd-assistant.yaml` (`wc -l`, `bash`, `~/` paths) concisely with PowerShell equivalents.
8. Validate with `./scripts/ci-validate-personas.sh` and `./scripts/ci-lint.sh`; commit, push, and close `#74` (citing `DEC-P38-01` + resolving commit SHA) and `#81` (citing `T39-03` + `T39-05` SHAs) removing `in-progress`.

**Validation:**
```bash
! grep -q 'SKILL\.md files exist per' modes/sdd-assistant.yaml
grep -q 'Get-Date -Format yyyy-MM-dd' modes/sdd-assistant.yaml
grep -q 'Measure-Object -Line' modes/sdd-assistant.yaml
grep -q '\$HOME\\\.bob\\rules-sdd-assistant\\sdd-rules\.md' modes/sdd-assistant.yaml
test "$(grep -c 'overrides the generic' modes/sdd-assistant.yaml)" -eq 1
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V39-05` (`EC-39-B3`)

**Task record:** Completed 2026-12-25 (`modes/sdd-assistant.yaml` `757L`: portable `#74` `description:` sentence keeping single `overrides the generic`, `#75` dual-OS global fallback + stop note, `#77` `C-02` `--force-with-lease` alignment across all 3 mentions, `#81` source-repo trigger pointers replacing both stale mentions, `#79` caller-supplied `line_counts` at all 6 `full`/`phase-only` `sdd-spec-validator` spawns, and DRY `date`/`wc -l`/`$HOME\.bob\agents\` OS-awareness; all greps, `./scripts/ci-validate-personas.sh` & `./scripts/ci-lint.sh` passed).

---

## Workstream C — Agent Personas Remediation & OS-Awareness

### T39-06 — Remediate QA Runners (`#78`), `git-workflows-runner` (`#77`) & `sdd-spec-validator` (`#79`)

- [x] **Complete**

**Objective:** Fix installed `run_checks.sh` discovery + Windows/PowerShell execution across all 5 QA runners, align `git-workflows-runner` with amended `C-02`, and add caller-supplied `line_counts` support to strictly read-only `sdd-spec-validator`.

**Expected changes:**
- `agent_personas/qa-runner-{bash,go,python,rust,powershell}.md` (modified — unified search order starting with `use_skill("qa-<lang>")`, then `.bob/skills/...`, `~/.bob/skills/...` / `$HOME\.bob\skills\...`, `skills/...`, `scripts/...`; Windows/PowerShell execution equivalents)
- `agent_personas/git-workflows-runner.md` (modified — align line 43 with amended `C-02` + Windows/PowerShell script execution note)
- `agent_personas/sdd-spec-validator.md` (modified — keep `groups: [read, skill]`; add caller-supplied `line_counts` input for `scope: "full"`/`"phase-only"` from parent's `wc -l` / PowerShell `Measure-Object -Line`, with `warnings` fallback when omitted)

**Dependencies:** `T39-03`

**Implementation Steps:**
1. Move `#78` to active: `gh issue edit 78 --add-assignee @me --add-label in-progress` (`#77`, `#79` already `in-progress`).
2. Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`) before editing any file in `agent_personas/`.
3. Update all 5 `agent_personas/qa-runner-{bash,go,python,rust,powershell}.md` (`#78` + OS awareness):
   - Use the skill directory returned by `use_skill("qa-<lang>")` first; otherwise search in identical order across all 5 personas: `.bob/skills/qa-<lang>/scripts/run_checks.sh` → `~/.bob/skills/qa-<lang>/scripts/run_checks.sh` (`$HOME\.bob\skills\qa-<lang>\scripts\run_checks.sh` on Windows) → `skills/qa-<lang>/scripts/run_checks.sh` (source repository) → `scripts/run_checks.sh` (and `.ps1` where applicable for `qa-runner-powershell`).
   - Add Windows/PowerShell execution instructions alongside `bash <run_checks_path>` (Git Bash / WSL `bash <run_checks_path>`, or `pwsh -File` / native toolchain fallback when `bash` is unavailable).
4. Update `agent_personas/git-workflows-runner.md` (`#77` + OS awareness): align behaviour rule line 43 with `C-02` (never `--force`/`-f`; runner stays read-only and never pushes; note `--force-with-lease` belongs strictly to parent mode behind Gate 5 `C-19`, never on `<base-branch>`) and add Windows/PowerShell equivalents for running `validate_commit.{sh,py}` / `clean_branches.sh` / `setup_hooks.sh` (prefer `python` / `py -3` for `validate_commit.py` and Git Bash for `.sh` helpers on Windows).
5. Update `agent_personas/sdd-spec-validator.md` (`#79` Option 1): keep `groups: [read, skill]` and `"Never execute shell commands"`; document optional caller-supplied `line_counts` (`plan.md`, `tasks.md` from parent's `wc -l` or PowerShell `(Get-Content <file> | Measure-Object -Line).Lines`; required when spawned by the mode for `full`/`phase-only`), using it authoritatively for `line_counts`/`within_limit` (`1000` pass, `1001` fail) and emitting a `warnings` note if omitted in interactive Mode B.
6. Validate with `./scripts/ci-validate-personas.sh`; commit, push, and close `#78` and `#79` (citing `T39-05` + `T39-06` SHAs for `#79`) removing `in-progress`.

**Validation:**
```bash
for lang in bash go python rust powershell; do
  grep -q "\.bob/skills/qa-${lang}/scripts/" "agent_personas/qa-runner-${lang}.md"
  grep -q '\$HOME\\\.bob\\skills\\' "agent_personas/qa-runner-${lang}.md"
done
grep -q 'force-with-lease' agent_personas/git-workflows-runner.md
grep -q 'Measure-Object -Line' agent_personas/sdd-spec-validator.md
! grep -q '^  - execute$' agent_personas/sdd-spec-validator.md
./scripts/ci-validate-personas.sh
```
Expected: exit `0` on all checks.

**Gate:** `V39-06` (`EC-39-C1`)

**Task record:** Completed 2026-12-25 (`subagent-creator` read per `D-09`; 7 `agent_personas/*.md` updated: 5 `qa-runner-{bash,go,python,rust,powershell}.md` unified search order + Windows/PS execution `#78`, `git-workflows-runner.md` `C-02` + Windows/PS `#77`, `sdd-spec-validator.md` strictly `[read, skill]` with caller-supplied `line_counts` `#79`; all checks & `./scripts/ci-validate-personas.sh` passed — `17/17` + `19` `allowedSubagents`).

---

### T39-07 — Add DRY Windows/PowerShell Equivalents & `#75` Alignment Across Remaining Personas

- [x] **Complete**

**Objective:** Add concise Windows/PowerShell command and path equivalents (plus `#75` fallback path parity) across all remaining OS-affected custom agent personas while maintaining post-install portability.

**Expected changes:**
- `agent_personas/task-implementer.md` & `agent_personas/task-reviewer.md` (modified — align `#75` global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`; pair `date +%Y-%m-%d` with `Get-Date -Format yyyy-MM-dd`)
- `agent_personas/task-verifier.md`, `agent_personas/sdd-phase-planner.md`, `agent_personas/sdd-snapshot-agent.md` (modified — pair `date +%Y-%m-%d` with `Get-Date -Format yyyy-MM-dd`; pair `wc -l` in `sdd-phase-planner.md` with `(Get-Content <file> | Measure-Object -Line).Lines`)
- `agent_personas/release-preflight-checker.md`, `agent_personas/release-qa-reviewer.md`, `agent_personas/gh-workflows-runner.md` (modified — pair `bash` / `grep` / `cat` / `python3` invocations with Windows/PowerShell equivalents: `Select-String`, `Get-Content`, `py -3`/`python`, Git Bash / `pwsh` where `.sh` scripts are invoked)

**Dependencies:** `T39-03`, `T39-04`, `T39-06`

**Implementation Steps:**
1. Activate `subagent-creator` (`specs/constitution.md` §7.6 / `D-09`).
2. Update the 8 personas listed above with concise, DRY inline Windows/PowerShell equivalents for every Linux/macOS command and `~/.bob/` path (zero repo-only citations; keep `task-implementer.md` & `task-reviewer.md` aligned with `#75` fallback paths).
3. Audit all 17 files under `agent_personas/*.md` (excluding `AGENTS.md`) to confirm every persona containing `date +%Y-%m-%d`, `wc -l`, `grep`, `bash`, or `~/.bob/` includes its Windows/PowerShell equivalent.
4. Validate with `./scripts/ci-validate-personas.sh` and `./scripts/ci-lint.sh`.

**Validation:**
```bash
grep -q '\$HOME\\\.bob\\rules-sdd-assistant\\sdd-rules\.md' agent_personas/task-implementer.md agent_personas/task-reviewer.md
grep -q 'Get-Date -Format yyyy-MM-dd' agent_personas/sdd-phase-planner.md agent_personas/sdd-snapshot-agent.md agent_personas/task-implementer.md agent_personas/task-verifier.md
grep -q 'Measure-Object -Line' agent_personas/sdd-phase-planner.md
grep -q 'Select-String' agent_personas/release-qa-reviewer.md
./scripts/ci-validate-personas.sh && ./scripts/ci-lint.sh
```
Expected: exit `0` on all checks.

**Gate:** `V39-07` (`EC-39-C2`)

**Task record:** Completed 2026-12-25 (`subagent-creator` read per `D-09`; 8 remaining OS-affected `agent_personas/*.md` updated with Windows/PowerShell equivalents + `#75` dual-OS fallback paths in `task-implementer.md` & `task-reviewer.md`; 17-persona read-only OS-awareness audit found zero remaining gaps; all greps, `./scripts/ci-validate-personas.sh` & `./scripts/ci-lint.sh` passed).

---

## Workstream D — Skills Remediation, OS-Awareness & Extended CI Guards

### T39-08 — Remediate Skills for `#75`, `#76` (All 13 Files), `#77`, `#80` & `#82`

- [x] **Complete**

**Objective:** Resolve all skill-layer issues (`#75` fallback parity, `#76` all 13 `"Phase 32+"` files + `plan-snapshot.md` `§2.6`, `#77` `--force-with-lease` alignment, `#80` commit-type linter tests, and `#82` source-repo path relabeling).

**Expected changes:**
- `skills/task-review/SKILL.md` (modified — align `#75` global rules fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`)
- `skills/sdd-plan/{README.md,evals/evals.json}`, `skills/sdd-tasks/{README.md,evals/evals.json}`, `skills/sdd-status/{README.md,evals/evals.json,references/troubleshooting.md,templates/status-validation-report.md}`, `skills/sdd-rotate-phase/{README.md,evals/evals.json,references/{phase-rotation-patterns,rotation-checklist,troubleshooting}.md,templates/plan-snapshot.md}`, `skills/sdd-governance/references/troubleshooting.md` (modified — remove all `"Phase 32+"` wording and `plan-snapshot.md` `§2.6` leak for `#76`)
- `skills/task-merge/SKILL.md` & `skills/git-workflows/references/pull-requests.md` (modified — align `--force-with-lease` behind Gate 5 `C-19`, never on `<base-branch>`, and remove/guard gate-bypassing `gpf` alias for `#77`)
- `skills/git-workflows/scripts/test_validate_commit.sh` (modified — add tests covering extended allowed types e.g. `test:`, `ci:` and a rejected type e.g. `wip:` against both `validate_commit.sh` and `validate_commit.py` for `#80`)
- `skills/{task-review,git-workflows,gh-cli-workflows}/README.md`, `skills/release-publish/{SKILL.md,references/{install-script-guide,troubleshooting}.md}`, `skills/release-prepare/references/script-reference.md` (modified — replace unguarded `agent_personas/` with `.bob/agents/` and label source-repository-only installer/scripts paths explicitly for `#82`)

**Dependencies:** `T39-03`, `T39-04`

**Implementation Steps:**
1. Move `#76` and `#82` to active: `gh issue edit 76 82 --add-assignee @me --add-label in-progress` (`#75`, `#77`, `#80` already `in-progress`).
2. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`) before editing any file under `skills/`.
3. Apply `#75` fallback alignment in `skills/task-review/SKILL.md`.
4. Apply `#76` cleanup across all 13 `"Phase 32+"` skill files (replacing `"Phase 32+"` with `"active and new phases (frozen legacy phases exempt)"` per `D-24`, updating `sdd-plan`/`sdd-tasks`/`sdd-status`/`sdd-rotate-phase` eval expectations, and replacing `specs/constitution.md §2.6` in `skills/sdd-rotate-phase/templates/plan-snapshot.md` with `D-24`).
5. Apply `#77` alignment in `skills/task-merge/SKILL.md` (lines 73, 82, 245–250, 328: `--force-with-lease` permitted on personal task/phase branches only after Gate 5 `C-19`, never on `<base-branch>`) and `skills/git-workflows/references/pull-requests.md` (lines 356–411, 596: gate `--force-with-lease` behind Gate 5 and remove/guard the `gpf` alias).
6. Expand `skills/git-workflows/scripts/test_validate_commit.sh` (`#80`) to assert both an extended allowed type (`test:`, `ci:`) and a rejected type (`wip:`) pass/fail consistently across `validate_commit.sh` and `validate_commit.py`; run `bash skills/git-workflows/scripts/test_validate_commit.sh`.
7. Apply `#82` fixes in `task-review`, `git-workflows`, and `gh-cli-workflows` READMEs (`.bob/agents/<name>.md`, mentioning `agent_personas/` only as source-repository location) and in `release-publish/SKILL.md`, `release-publish/references/{install-script-guide,troubleshooting}.md`, and `release-prepare/references/script-reference.md` (labelling `"the sdd-assistant-agent source repository root (not present in installed workspaces)"`).
8. Validate edited skills with `./scripts/validate-skill.sh` and `./scripts/ci-lint.sh`; commit, push, and close `#75` (citing `T39-04` + `T39-05` + `T39-07` + `T39-08` SHAs) and `#77` (citing `T39-02` + `T39-03` + `T39-05` + `T39-06` + `T39-08` SHAs) removing `in-progress` (`#76`, `#80`, `#82` close after `T39-10` CI enforcement).

**Validation:**
```bash
! grep -rn 'Phase 32+' skills/ --exclude='AGENTS.md'
! grep -q 'specs/constitution\.md.*§' skills/sdd-rotate-phase/templates/plan-snapshot.md
bash skills/git-workflows/scripts/test_validate_commit.sh
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks (`23/23` skills pass).

**Gate:** `V39-08` (`EC-39-D1`)

**Task record:** Completed 2026-12-25 (`skill-creator` read per `D-08`; `27` skill files updated: `task-review/SKILL.md` `#75`, `15` files across `sdd-{plan,tasks,status,rotate-phase,governance}` `#76` incl. `plan-snapshot.md`, `task-merge/SKILL.md` + `git-workflows/references/pull-requests.md` `#77`, `test_validate_commit.sh` dual-validator `#80` `24/24` passed, and `8` READMEs/evals/refs `#82`; `0` `Phase 32+` hits, all `evals.json` valid JSON, `./scripts/ci-lint.sh` exit `0`).

---

### T39-09 — Add DRY Windows/PowerShell Equivalents Across All 16 Unix-Command `skills/*/SKILL.md`

- [x] **Complete**

**Objective:** Give every skill that invokes Linux/macOS commands or `~/.bob/` paths concise, portable Windows/PowerShell equivalents while keeping every `SKILL.md <= 500` lines (`S-23`).

**Expected changes:**
- `skills/{sdd-constitution,sdd-governance,sdd-plan,sdd-tasks,sdd-validation,sdd-status,sdd-rotate-phase}/SKILL.md` (modified — pair `date +%Y-%m-%d`, `wc -l`, and `grep` with `Get-Date -Format yyyy-MM-dd`, `(Get-Content <file> | Measure-Object -Line).Lines`, and `Select-String`)
- `skills/{git-workflows,gh-cli-workflows,release-prepare,release-publish}/SKILL.md` (modified — pair `bash`/`./scripts/*.sh`, `cat`, `find`, `grep` with Windows PowerShell equivalents: `Get-Content`, `Get-ChildItem`, `Select-String`, `py -3`/`python`, and Git Bash / `pwsh` note for `.sh` helpers; move verbose cross-OS command tables to `references/` if needed to preserve `S-23`)
- `skills/{qa-bash,qa-powershell,skill-creator,subagent-creator,task-review}/SKILL.md` (modified — pair `chmod +x`, `mktemp`/`rm -rf`, `bash`, and `~/.bob/` paths with Windows/PowerShell equivalents: `New-TemporaryFile`/`Remove-Item -Recurse -Force`, `pwsh`/Git Bash, `$HOME\.bob\...`)

**Dependencies:** `T39-08`

**Implementation Steps:**
1. Activate `skill-creator` (`specs/constitution.md` §7.5 / `D-08`).
2. Update all 16 Unix-command `skills/*/SKILL.md` files with concise, DRY inline Windows/PowerShell equivalents (and compact `references/` tables for dense script-heavy skills like `release-prepare`/`release-publish` so every `SKILL.md` stays comfortably `<= 500` lines per `S-23` with zero repo-only references).
3. Verify all 23 `skills/*/SKILL.md` files pass `wc -l <= 500`, `./scripts/validate-skill.sh`, and `./scripts/ci-lint.sh`.

**Validation:**
```bash
awk 'ENDFILE{if(FNR>500){print FILENAME": "FNR; exit 1}}' skills/*/SKILL.md
for s in sdd-constitution sdd-governance sdd-plan sdd-tasks sdd-validation sdd-status sdd-rotate-phase; do
  grep -q 'Get-Date -Format yyyy-MM-dd' "skills/${s}/SKILL.md"
done
for s in skill-creator subagent-creator task-review; do
  grep -q '\$HOME\\\.bob\\' "skills/${s}/SKILL.md"
done
./scripts/ci-lint.sh
```
Expected: exit `0` on all checks; every `SKILL.md <= 500` lines; `23/23` skills pass.

**Gate:** `V39-09` (`EC-39-D2`)

**Task record:** Completed 2026-12-25 (`skill-creator` read per `D-08`; `16` Unix-command `skills/*/SKILL.md` + `task-{implement,merge,verify}/SKILL.md` updated with DRY Windows/PowerShell equivalents, plus `release-publish/references/script-reference.md` and `release-prepare/references/changelog-format.md` labeled as source-repo refs per `#82`; all `23` `SKILL.md <= 500L` [max `subagent-creator` `420L`]; all grep checks & `./scripts/ci-lint.sh` passed).

---

### T39-10 — Extend `scripts/ci-lint.sh` Pass 5 & Wire `test_validate_commit.sh` in `scripts/ci-test.sh`

- [x] **Complete**

**Objective:** Close the CI blind spot that allowed `#76` and `#82` to escape Pass 5 by scanning installed skill support files (`README.md`, `references/`, `templates/`, `evals/`), and run `test_validate_commit.sh` automatically inside `ci-test.sh`.

**Expected changes:**
- `scripts/ci-lint.sh` (modified — extend Pass 5 target list to include `skills/*/README.md`, `skills/*/references/*.md`, `skills/*/templates/*.md`, and `skills/*/evals/*.json`; add `"Phase 32+"` to prohibited patterns and catch unguarded source-repo leaks without false positives on explicitly guarded source-repo notes)
- `scripts/ci-test.sh` (modified — execute `skills/git-workflows/scripts/test_validate_commit.sh` in `validate` alongside `test_gh_scripts.sh` and `test_install_uninstall.sh`, and include `skills/git-workflows/scripts/*.sh` in `syntax` `bash -n`)

**Dependencies:** `T39-05`, `T39-07`, `T39-09`

**Implementation Steps:**
1. Extend `scripts/ci-lint.sh` Pass 5:
   - Scan `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md` (excluding `AGENTS.md`), `skills/*/SKILL.md`, AND installed skill support files (`skills/*/README.md`, `skills/*/references/*.md`, `skills/*/templates/*.md`, `skills/*/evals/*.json`).
   - Add `"Phase 32+"` to `common_patterns`, and add targeted checks for unguarded `agent_personas/` or `"this repository's root"` leaks (allowing explicitly guarded `"source repository"` mentions per `#82` and preserving `sdd-governance` illustrative `DEC-0*` exemption).
2. Update `scripts/ci-test.sh` `validate` to run `skills/git-workflows/scripts/test_validate_commit.sh` and `syntax` to check `skills/git-workflows/scripts/*.sh`.
3. Verify `bash -n scripts/ci-lint.sh scripts/ci-test.sh`, `./scripts/ci-lint.sh`, and `./scripts/ci-test.sh all`; commit, push, and close `#76`, `#80`, and `#82` (citing all resolving commit SHAs) removing `in-progress`.

**Validation:**
```bash
bash -n scripts/ci-lint.sh scripts/ci-test.sh
grep -q 'Phase 32+' scripts/ci-lint.sh
grep -q 'test_validate_commit.sh' scripts/ci-test.sh
./scripts/ci-lint.sh && ./scripts/ci-test.sh all
```
Expected: exit `0`; Pass 5 scans all runtime + skill support files with `0` leaks; `ci-test.sh all` runs `test_validate_commit.sh` and passes.

**Gate:** `V39-10` (`EC-39-D3`)

**Task record:** Completed 2026-12-25 (`scripts/ci-lint.sh` Pass 5 extended with 3-class scoping across `226` files [`42` primary + `184` skill support], blocking `Phase 32+`, `specs/root-files-conventions.md`, unguarded `agent_personas/`, and unguarded `this repository('s)? root`; `scripts/ci-test.sh` wired to run `test_validate_commit.sh` `24/24` + syntax-check `skills/git-workflows/scripts/*.sh`; negative test caught `4/4` injected leaks & allowed `3/3` guarded mentions; `bash -n`, `ci-lint.sh`, and `ci-test.sh all` exit `0`).

---

## Workstream E — Governance Synchronization & Full Validation

### T39-11 — Synchronize All Governance Files (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/`, `specs/`)

- [x] **Complete**

**Objective:** Synchronize all required governance, architecture, installation, and living specification documents with the exact post-Phase-39 codebase.

**Expected changes:**
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `scripts/AGENTS.md`, `specs/AGENTS.md` (modified — reflect `#74`–`#82` changes: 11-type `S-26`, `C-02` `--force-with-lease`, always-on `D-08` & source-repo Skills-Repo trigger, workspace+global fallback install, OS-awareness standard, extended Pass 5 & `test_validate_commit.sh` in `ci-test.sh`)
- `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md` (modified — reflect workspace+global fallback install & uninstall isolation, OS-aware command parity, `sdd-spec-validator` `line_counts` handoff, extended Pass 5; keep `README.md` `Current Version` at `1.32.0` until `T39-13`)
- `specs/plan.md` & `specs/spec-index.md` (modified — update Architecture Overview component descriptions and promote `SPEC-217`–`SPEC-224` → `Implemented`)

**Dependencies:** `T39-10`

**Implementation Steps:**
1. Update all 6 `AGENTS.md` files (`specs/constitution.md` §9.3) to accurately describe Phase 39 updates (`C-02`, 11-type `S-26`, always-on `D-08`, workspace+global fallback rules, OS-awareness, extended Pass 5, and `test_validate_commit.sh` in `ci-test.sh`).
2. Update `README.md`, `CONTRIBUTING.md`, `docs/INSTALL.md`, and `docs/ARCHITECTURE.md` to reflect Phase 39 behavior.
3. Update `specs/plan.md` Architecture Overview (keep Phase 39 Roadmap row `🔵 In Progress` until `T39-14`) and promote `SPEC-217`–`SPEC-224` to `Implemented` in `specs/spec-index.md`.

**Validation:**
```bash
grep -q 'force-with-lease' AGENTS.md rules/AGENTS.md
grep -q 'test_validate_commit.sh' scripts/AGENTS.md docs/ARCHITECTURE.md
grep -q 'global fallback' docs/INSTALL.md
test "$(grep -cE '^\| SPEC-2(1[7-9]|2[0-4]) .*Implemented' specs/spec-index.md)" -eq 8
```
Expected: exit `0` on all checks.

**Gate:** `V39-11` (`EC-39-E1`)

**Task record:** Completed 2026-12-25 (all 6 `AGENTS.md` files, `README.md` [keeping `Current Version` `1.32.0` until `T39-13`], `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` [`Architecture Overview`], and `specs/spec-index.md` [`SPEC-217`–`SPEC-224` → `Implemented`, `v6.7`] synchronized; all 4 validation checks exit `0`).

---

### T39-12 — Full CI Suite, GitHub Issue Closure (`#74`–`#82`), OS-Awareness, Line-Limit & Frozen-History Audits

- [x] **Complete**

**Objective:** Verify end-to-end repository quality, confirm all 9 GitHub issues (`#74`–`#82`) are closed citing resolving commit SHAs with zero `in-progress` labels, confirm cross-platform OS-awareness parity, and verify line-limit and frozen-history invariants.

**Expected changes:**
- No source mutations expected (audit-only task; fix any defects before marking complete)

**Dependencies:** `T39-11`

**Implementation Steps:**
1. Run full CI suite: `./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all`.
2. Audit GitHub issues `#74`–`#82`: confirm `0` open issues in `#74`–`#82`, `0` issues retaining `in-progress`, and every closed issue has a closure comment citing its resolving commit SHA(s).
3. Run OS-awareness audit across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md` confirming every file using Unix/macOS commands or `~/.bob/` paths includes its Windows/PowerShell equivalent.
4. Verify `specs/phases/phase-39/plan.md` and `tasks.md` are `<= 1,000` lines (`wc -l`), all 23 `skills/*/SKILL.md` are `<= 500` lines (`S-23`), and frozen historical phases `specs/phases/phase-01/` through `specs/phases/phase-38/` have zero diff against planning baseline `da6a6af`.

**Validation:**
```bash
./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh && ./scripts/ci-test.sh all
gh issue list --state open --json number --jq '[.[] | select(.number >= 74 and .number <= 82)] | length'
gh issue list --state all --label in-progress --json number --jq 'length'
wc -l specs/phases/phase-39/plan.md specs/phases/phase-39/tasks.md
git diff --name-status da6a6af -- specs/phases/phase-01 specs/phases/phase-38
```
Expected: CI exits `0`; open issues in `#74`–`#82` = `0`; `in-progress` count = `0`; both phase files `<= 1000` lines; frozen diff empty.

**Gate:** `V39-12`, `V39-13` (`EC-39-E2`, `EC-39-E3`)

**Task record:** Completed 2026-12-25 (full CI suite exit `0`: `ci-lint.sh` `23/23` skills, `17/17` phase specs, `95` rules, `226` portable files [`42` primary + `184` support]; `ci-validate.sh` `23/23`; `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`; `ci-test.sh all`: `13/13` `gh-cli-workflows`, `24/24` `test_validate_commit.sh`, `74/74` `test_install_uninstall.sh`, `21/21` `validate_agent.py`, `21/21` `.sh` syntax [`pwsh` skipped locally]; GitHub audit: `0` open in `#74`–`#82`, `0` `in-progress`, `9/9` closed with SHAs; OS-awareness audit `0` gaps; `plan.md` `173L`, `tasks.md` `615L`, max `SKILL.md` `420L`; frozen diff vs `da6a6af` empty).

---

## Workstream F — Release `v1.33.0` & Freeze-in-Place Closeout

### T39-13 — Record Pre-Tag Gates, Mitigate Risks, Bump `VERSION` → `1.33.0`, Sync Skills & Dry-Run Release

- [x] **Complete**

**Objective:** Close all pre-tag gates (`V39-01`–`V39-13`), mitigate all Phase 39 risks, bump version to `1.33.0` across `VERSION`, 23 skills, `README.md`, `CHANGELOG.md`, and `release-notes/RELEASE_NOTES.md`, and rehearse release dry-run.

**Expected changes:**
- `specs/phases/phase-39/validation.md` (modified — record `V39-01`–`V39-13` `✅ PASS` with dated evidence)
- `specs/risk-register.md` (modified — transition `RSK-P39-01`–`RSK-P39-05` to `🟢 Mitigated`)
- `VERSION` (modified — `1.32.0` → `1.33.0`)
- `skills/*/SKILL.md` (modified — 23 files synced to `"1.33.0"` via `scripts/sync-skill-versions.sh`)
- `README.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` (modified — `[v1.33.0]` dated via `date +%Y-%m-%d`)

**Dependencies:** `T39-12`

**Implementation Steps:**
1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and record `V39-01`–`V39-13` `✅ PASS` in `specs/phases/phase-39/validation.md`; transition `RSK-P39-01`–`RSK-P39-05` to `🟢 Mitigated` in `specs/risk-register.md`.
2. Update `VERSION` to `1.33.0`, run `./scripts/sync-skill-versions.sh`, and update `README.md` current version row to `1.33.0`.
3. Draft `release-notes/RELEASE_NOTES.md` and prepend `[v1.33.0]` to `CHANGELOG.md` using `date +%Y-%m-%d`; validate with `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`.
4. Commit release prep changes (behind Gate 1) and rehearse `./scripts/release.sh --dry-run 1.33.0`.

**Validation:**
```bash
test "$(cat VERSION)" = "1.33.0"
grep -h '^  version:' skills/*/SKILL.md | sort | uniq -c
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
grep -c "\[v1.33.0\]" CHANGELOG.md
grep -c "^| RSK-.*🔴 Open" specs/risk-register.md
./scripts/release.sh --dry-run 1.33.0
```
Expected: `1.33.0`, `23   version: "1.33.0"`, changelog OK, `1`, `0` open `🔴` risks, dry-run exits `0`.

**Gate:** `V39-13`, `V39-14`, `V39-15` (`EC-39-E3`, `EC-39-F1`, `EC-39-F2`)

**Task record:** Completed 2026-12-25 (`V39-01`–`V39-13` `✅ PASS` in `validation.md` [`13/16`]; `RSK-P39-01`–`RSK-P39-05` `🟢 Mitigated` + `V-RSK-P39-01..05` `✅ PASS` [`0` open `🔴` risks]; `VERSION` & `README.md` `Current Version` → `1.33.0`; `23/23` `SKILL.md` synced to `"1.33.0"`; `CHANGELOG.md` `[v1.33.0]` = `1`; `validate-changelog.sh` OK; full CI suite exit `0`; `./scripts/release.sh --dry-run 1.33.0` run post-commit exit `0`).

---

### T39-14 — Merge Release PR, Publish `v1.33.0`, Close `V39-14`–`V39-16` & Freeze Phase 39 in Place

- [x] **Complete**

**Objective:** Merge the release PR with all CI checks green, publish annotated tag `v1.33.0` and GitHub Release, close release gates, freeze Phase 39 in place, and land post-merge closeout via `chore/phase-39-closeout`.

**Expected changes:**
- `specs/phases/phase-39/{plan,tasks,validation}.md` (modified — `Status: 🔒 Frozen` in place; `V39-14`–`V39-16` `✅ PASS`)
- `specs/phases/phase-39/notes.md` (created — 7-section retrospective dated via `date +%Y-%m-%d`)
- `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md` (modified — Phase 39 `✅ Complete`, registered in Phase History, `DEC-P39-06` gates checked)

**Dependencies:** `T39-13`

**Implementation Steps:**
1. Open and merge the Phase 39 release PR into `main` behind Gates 2 & 3 (verifying all GitHub Actions checks pass, including extended `ci-lint.sh` Pass 5 and `ci-validate-personas.sh`).
2. On clean updated `main`, confirm Gate 4 (`C-18`) + Gate 5 (`C-19`), create & push annotated tag `v1.33.0`, and publish GitHub Release `v1.33.0` with `release-notes/RELEASE_NOTES.md`.
3. Cut `chore/phase-39-closeout` from `main` (per `S-25`), record `V39-14`–`V39-16` `✅ PASS`, freeze `specs/phases/phase-39/{plan,tasks,validation}.md` in place (`Status: 🔒 Frozen`), write 7-section `specs/phases/phase-39/notes.md` (`date +%Y-%m-%d`), update `specs/plan.md`, `specs/phases/README.md`, and `DEC-P39-06`, and merge the closeout PR into `main`.

**Validation:**
```bash
git tag -l v1.33.0
gh release view v1.33.0 --json tagName --jq '.tagName'
test -s specs/phases/phase-39/notes.md
grep -c "Status:.*🔒 Frozen" specs/phases/phase-39/plan.md specs/phases/phase-39/tasks.md specs/phases/phase-39/validation.md
grep -E "^\| V39-" specs/phases/phase-39/validation.md | grep -vc "✅ PAS[S]"
```
Expected: `v1.33.0` (tag & release), non-empty `notes.md`, `1` frozen header per file, `0` pending gates.

**Gate:** `V39-14`, `V39-15`, `V39-16` (`EC-39-F1`, `EC-39-F2`, `EC-39-F3`)

**Task record:** Completed 2026-12-25 (PR `#84` passed all 3 GitHub Actions checks on first run [`18s`, `1m23s` incl. `pwsh` AST check, `1m43s`] and rebase-merged onto `main` [`244f384`..`411a1ba`]; annotated tag `v1.33.0` [`411a1ba`] & GitHub Release published; `V39-14`–`V39-16` `✅ PASS` [`16/16`]; Phase 39 frozen in place [`Status: 🔒 Frozen`], 7-section `notes.md` written, and `specs/plan.md`, `specs/phases/README.md`, and `DEC-P39-06` updated on `chore/phase-39-closeout`).
