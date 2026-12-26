# Phase 40 Retrospective and Snapshot Notes

**Phase:** 40 — `sdd-assistant` Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment  
**Version:** `v1.33.0` → `v1.34.0`  
**Closed On:** 2026-12-25  
**Release:** https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.34.0  
**Release PR:** https://github.com/jflopez08/sdd-assistant-agent/pull/96  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-40/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 40 resolved all **9 open GitHub issues (`#86`–`#94`)** end-to-end (tracked through
`in-progress` → closed citing resolving commit SHAs; `0` open, `0` lingering `in-progress`
labels), relocated all **18 source-repository-only rules** under the single canonical
`## Skills-Repository Rules (Conditional)` trigger in `rules/sdd-rules.md` (**55 always-on** +
**40 conditional** = **95 unchanged rule IDs**), consolidated `<base-branch>` resolution into
one canonical **5-step `D-22` ladder**, granted owner-approved allow-listed OS-aware
`execute` to `sdd-spec-validator`, established single ownership for `CHANGELOG.md` (**Stage 1**)
and task `[x]` sync (**Stage 3**), made the release pipeline truly repo-agnostic, closed
residual `--force-with-lease` (`#86`), installed rules-path (`#92`), and `S-25` branch-prefix
(`#94`) gaps, hardened `scripts/ci-lint.sh` Pass 5 (`rules/sdd-rules.md` guard across **226
files**), and wired `skills/git-workflows/scripts/test_clean_branches.sh` (`10/10`) into
`scripts/ci-test.sh`. Net repository totals remain **23 skills**, **17 custom agent
personas** (+ **2** built-in Bob agents `explore` and `general` = **19** `allowedSubagents`),
**1 rule file** (`95` normative rules), and **1 custom mode** (`sdd-assistant`), publishing
release **`v1.34.0`** (`3be1031`).

All **14 tasks (`T40-01`–`T40-14`)**, **16 validation gates (`V40-01`–`V40-16`)**, and
**16 exit criteria (`EC-40-A1`–`EC-40-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-39/`).

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Baseline, Constitution & Issue Setup | `T40-01`–`T40-02` | ✅ Complete | Recorded `DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, and `SPEC-225`–`SPEC-232` (zero historical deletions); verified `in-progress` label & `#86`–`#94` baseline; amended `specs/constitution.md` v1.24 → v1.25 (§1.2, §2.5, §6.3, §7.6 per `D-21`/`#90`, §9.2 row `1.25`) and updated `specs/requirements.md` (`876d7fd`, `41e1aa7`) |
| B — Rules & Mode Remediation | `T40-03`–`T40-04` | ✅ Complete | Relocated all `18` source-repo rules under `## Skills-Repository Rules (Conditional)` in `rules/sdd-rules.md` (`55` always-on + `40` conditional = `95` unchanged IDs, `S-15` `set -uo pipefail` aggregator exception + PowerShell strict mode, canonical 5-step `D-22`, `S-25` unchanged); updated `modes/sdd-assistant.yaml` DRYly with Stage 3 parent `[x]` `C-20` exception (`#93`), 6 simplified `sdd-spec-validator` spawns (`#90`), and Stage 1/4 release validation alignment (`#87`/`#88`) (`17db747`, `7ad3260`) |
| C — Agent Personas Remediation | `T40-05`–`T40-06` | ✅ Complete | Granted `execute` with OS-aware read-only allow-list (Unix + PowerShell) to `sdd-spec-validator.md` (`#90`); extended `release-changelog-validator.md` to dual-file `RELEASE_NOTES.md` + `CHANGELOG.md` validation removing the `"training knowledge"` fallback (`#88`); aligned `task-implementer.md` Stage 1 `update_task_checkbox` unset (`#93`) and replaced bespoke base-branch ladders in `task-reviewer.md` and `release-preflight-checker.md` with DRY `D-22` pointers (`#89`) (`5dd44e4`, `31eb9e1`) |
| D — Skills, Bundled Scripts & CI Guard Remediation | `T40-07`–`T40-10` | ✅ Complete | Updated `task-merge`, `git-workflows`, `gh-cli-workflows`, and `task-review` for `#86` (canonical Gate 5/`C-02` section removing `--force` loophole + evals), `#89` (`D-22` pointers + Bash/PS), `#92` (4 `.bob/rules-sdd-assistant/sdd-rules.md` paths), `#93` (confirm `[x]`), and `#94` (`Scope` column + `release/v<X.Y.Z>`/`chore/phase-<NN>-closeout`); generalized `release-prepare`/`release-publish` + `changelog-format.md` with DRY Optional Scripts & Fallbacks tables, `S-04` 3-part semver fix, and idempotent `scripts/cleanup.sh` (`#87`/`#88`); updated `sdd-status` (`#90`), `sdd-tasks` (`#93`), and upgraded `git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` to `set -euo pipefail` (fixing `bad substitution` in `clean_branches.sh`, `#91`); hardened `scripts/ci-lint.sh` Pass 5 (`rules/sdd-rules.md` guard across `226` files, `#92`) and wired `test_clean_branches.sh` (`10/10`) into `scripts/ci-test.sh` (`#91`) (`2b21ba8`, `e3e07f7`, `d2927ae`, `5d883fb`) |
| E — Governance Sync & Full Validation | `T40-11`–`T40-12` | ✅ Complete | Synced all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md` (`Architecture Overview`), and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` → `Implemented`, `v6.9`); full CI suite exit `0`; `9/9` issues (`#86`–`#94`) closed citing resolving SHAs (`0` open, `0` `in-progress`); DRY/portability/OS-awareness audit clean; `plan.md` `171L` / `tasks.md` `610L`; empty frozen diff vs `4060c17` (`a8cc97c`, `257ece0`) |
| F — Release `v1.34.0` & Freeze-in-Place Closeout | `T40-13`–`T40-14` | ✅ Complete | Recorded `V40-01`–`V40-13` `✅ PASS`, mitigated `RSK-P40-01`–`RSK-P40-05`, bumped `VERSION` & `README.md` to `1.34.0`, synced `23/23` `SKILL.md`, prepended `[v1.34.0]` to `CHANGELOG.md`, drafted `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK, `release.sh --dry-run 1.34.0` exit `0`, full CI exit `0`); PR `#96` passed all 3 CI checks (`16s`, `1m16s`, `1m30s` incl. `pwsh` AST check & hardened Pass 5) and rebase-merged onto `main` (`876d7fd`..`3be1031`); published tag `v1.34.0` (`3be1031`) & GitHub Release; closed `V40-14`–`V40-16` (`16/16`), froze Phase 40 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P40-06` via `chore/phase-40-closeout` |

---

## 3. Key Technical Achievements

- **Clean consumer-repo rule scoping & canonical `D-22`:** Relocating all `18` source-repository-only rules under `## Skills-Repository Rules (Conditional)` leaves `55` clean always-on SDD rules for consumer workspaces while keeping all `95` rule IDs intact and `D-08` adjacent to `D-09`. Five duplicated `<base-branch>` ladders were collapsed into one canonical 5-step `D-22` order (explicit → PR `baseRefName` → constitution → `symbolic-ref`/defaults → halt & ask or block).
- **Clear single-owner contracts across specs, tasks, and releases:** `sdd-spec-validator` now runs an explicit OS-aware read-only `execute` allow-list directly (removing duplicated `wc -l`/`Measure-Object -Line` pre-computation from 6 mode spawns). Task `[x]` + dated `**Task record:**` sync belongs solely to the parent orchestrator in Stage 3 (`C-20` scoped exception on `sdd-tasks`), and `CHANGELOG.md` belongs solely to Stage 1 (`release-prepare`) while `release-publish` verifies the head entry and cleans artifacts via OS-aware commands (`rm -rf` / `Remove-Item`).
- **Repo-agnostic release pipeline & hardened CI guards:** `release-prepare`/`release-publish` work in any consumer repo with DRY Optional Scripts & Fallbacks tables (Bash + PowerShell), `S-04` 3-part quoted semver, idempotent `scripts/cleanup.sh`, and a coherent dual-file `release-changelog-validator` (zero `"training knowledge"` fallback). Pass 5 in `scripts/ci-lint.sh` now blocks unguarded `rules/sdd-rules.md` paths across all 3 classes (`226` files), and `scripts/ci-test.sh` executes `test_clean_branches.sh` (`10/10`) automatically alongside `test_validate_commit.sh` (`24/24`).

---

## 4. Lessons Learned

- **Strict mode (`set -euo pipefail`) exposes latent parameter-expansion bugs:** Upgrading `skills/git-workflows/scripts/clean_branches.sh` from `set -u` to `set -euo pipefail` during `T40-09` immediately caught a `bad substitution` bug; pairing strict-mode upgrades with CI-wired regression tests (`test_clean_branches.sh`, `10/10`) locks the fix in permanently.
- **Explicit single-owner tables eliminate drift across skills, modes, and personas:** Several Phase 40 issues (`#87`, `#89`, `#93`) stemmed from subtle ownership overlap across mode prompts, personas, and skill docs; designating one authoritative location per concern and using concise DRY pointers everywhere else prevents future divergence.
- **Re-using existing guard helpers keeps Pass 5 maintainable:** Reusing `agent_personas_guard_re` for the unguarded `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` check added only 5 lines to `scripts/ci-lint.sh` while blocking regressions across all 226 scanned files with zero false positives.

---

## 5. Deviations from Initial Plan

- **`clean_branches.sh` bug fix inside `T40-09`:** Upgrading `skills/git-workflows/scripts/clean_branches.sh` to `set -euo pipefail` uncovered a `bad substitution` bug, which was fixed in place alongside the strict-mode upgrade and verified by `test_clean_branches.sh` (`10/10`) and `setup_hooks.sh` edge cases.
- **Two-PR closeout flow via `chore/phase-40-closeout`:** Release PR `#96` (`phase/40-issue-remediation-alignment`) carried `T40-01`–`T40-13` and rebase-merged onto `main` (`876d7fd`..`3be1031`) after all 3 GitHub Actions checks passed (`Agent Persona Lint/lint` `16s`, `Skill Eval/Validate changed skill directories` `1m16s`, `Skill Lint/lint` `1m30s`) before tagging `v1.34.0`; freeze-in-place closeout (`T40-14`: `V40-14`–`V40-16`, `notes.md`, `specs/plan.md`, `specs/phases/README.md`, and `DEC-P40-06`) landed via `chore/phase-40-closeout` per `S-25`.
- **Commit SHA rewrite on rebase merge:** Feature-branch SHAs recorded in `T40-01`–`T40-13` evidence were rewritten when PR `#96` rebase-merged onto `main` as `876d7fd`..`3be1031` (full mapping recorded in `specs/phases/phase-40/validation.md`), with `3be1031` tagged as `v1.34.0`.

---

## 6. Risks

All five Phase 40 risks (`RSK-P40-01` through `RSK-P40-05`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P40-01` (18-rule relocation or `D-21` Pass 4 format breakage) — 🟢 Mitigated (`T40-02` `constitution.md` v1.25 per `D-21`; `T40-03` preserved exact `95` rule IDs in `- (Letter-##)` format + `ci-lint.sh` Pass 4; `T40-12` full CI audit; `V40-02`, `V40-03`, `V40-12`).
- `RSK-P40-02` (`sdd-spec-validator` `execute` scope creep beyond read-only allow-list) — 🟢 Mitigated (`T40-05` explicit OS-aware read-only allow-list [Unix + PowerShell] retaining strict prohibition on edits & mutating git; `V40-05`, `V40-12`).
- `RSK-P40-03` (`set -euo pipefail` breaking edge cases in `git-workflows` utility scripts) — 🟢 Mitigated (`T40-09` guarded probes + fixed `clean_branches.sh` `bad substitution` bug, `test_clean_branches.sh` `10/10`, `test_validate_commit.sh` `24/24`, `setup_hooks.sh` 6 edge cases; `T40-10` wired `test_clean_branches.sh` into `ci-test.sh`; `V40-09`, `V40-10`, `V40-12`).
- `RSK-P40-04` (Pass 5 `rules/sdd-rules.md` regex false positives on guarded source-repo notes) — 🟢 Mitigated (`T40-10` reused `agent_personas_guard_re` with `(?<!rules-sdd-assistant/)rules/sdd-rules\.md`, isolated negative test `4/4` PASS across `226` files; `T40-12` full CI suite; `V40-10`, `V40-12`).
- `RSK-P40-05` (incomplete `#86`–`#94` GitHub issue lifecycle or accidental edits to frozen historical phases) — 🟢 Mitigated (`9/9` issues closed citing resolving commit SHAs with `0` open and `0` `in-progress`; `git diff --name-status 4060c17 -- specs/phases/phase-01 specs/phases/phase-39` returned empty; `V40-12`, `V40-13`).

Zero open `🔴` risks remain at Phase 40 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.34.0`):

1. **Minor `T40-12` wording observations (3 files):** Restate Gate 5 (`C-19`) / `C-02` guard wording inline in `skills/task-merge/references/troubleshooting.md:46-68`, `skills/git-workflows/references/pull-requests.md:360-367`, and `skills/git-workflows/references/troubleshooting.md:170` where blanket wording could be clearer.
2. **Pre-existing support-file portability cleanup (30 skill support files, carried over from Phase 39):** Clean legacy `phase-file-examples`, `DEC-P*`, `§2.6`, `DEC-021`, and `§7.[56]` references surfaced across `30` skill support files when scoping Pass 5 in Phase 39, then tighten `support_file_patterns` in `scripts/ci-lint.sh` accordingly.
3. **Minor `skills/subagent-creator/SKILL.md` consistency note (carried over from Phase 39):** Align minor frontmatter/shorthand `~/.bob/agents/` wording with the dual-OS path phrasing used elsewhere (`$HOME\.bob\agents\` on Windows) in a future polish pass (currently `420L`, `80L` below `S-23`).
4. **Windows runtime `install.ps1` uninstall smoke test (carried over from Phases 37–39):** Execute a live `-Uninstall` / `-u` (with `-Workspace`, `-DryRun`, `-Clean`, and surgical global-fallback preservation assertions) smoke test on a Windows runner when available.
5. **Phase 41 planning:** Use `sdd-plan` to create `specs/phases/phase-41/plan.md` directly at its permanent path (`<= 1,000` lines per universal `D-24`).
