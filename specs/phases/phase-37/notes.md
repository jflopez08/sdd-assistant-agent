# Phase 37 Retrospective and Snapshot Notes

**Phase:** 37 — `sdd-assistant` Issue Remediation (`#38`–`#50`), Built-In Subagent Support & Surgical Installer Uninstall  
**Version:** `v1.30.0` → `v1.31.0`  
**Closed On:** 2026-12-25  
**Release:** https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.31.0  
**Release PR:** https://github.com/jflopez08/sdd-assistant-agent/pull/52  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-37/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 37 resolved all **13 open GitHub issues (`#38`–`#50`)** end-to-end (tracked through
`in-progress` → closed citing resolving commit SHAs), added IBM Bob's built-in `explore` and
`general` agents to `modes/sdd-assistant.yaml` `allowedSubagents:` (`19` total = `17` custom
personas + `2` built-in agents) with persona-named `spawn_subagent` delegation and updated CI
Check 4 parity, reorganized `rules/sdd-rules.md` with a conditional 5th `## Skills-Repository
Rules` section (preserving all `95` rule IDs), standardized `release-notes/RELEASE_NOTES.md`,
3-step `<base-branch>` resolution (`D-22`), `none (<reason>)` reporting (`D-15`), and Step 4
missing-`specs/` fallback (`D-25`), and implemented surgical, offline-capable `-u` /
`--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) backed by an automated
`54/54` integration test suite wired into `scripts/ci-test.sh`. Net repository totals remain
**23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore` and
`general` in `allowedSubagents`), **1 rule file** (`95` normative rules), and **1 custom
mode** (`sdd-assistant`), publishing release **`v1.31.0`** (`cc6c5a8`).

All **14 tasks (`T37-01`–`T37-14`)**, **15 validation gates (`V37-01`–`V37-15`)**, and
**15 exit criteria (`EC-37-A1`–`EC-37-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-36/`) or
`phase-file-examples/`.

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Baseline, Constitution & Issue Setup | `T37-01`–`T37-02` | ✅ Complete | Recorded `DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, and `SPEC-203`–`SPEC-209` (zero historical deletions); verified `in-progress` label & `#38` AC; amended `specs/constitution.md` v1.21 → v1.22 (§1.4, §2.5, §2.6, §7.6) and updated `specs/requirements.md` (`eb596d7`, `b9108a8`) |
| B — Subagent & Skill Tool-Contract Fixes (`#38`–`#40`) | `T37-03`–`T37-04` | ✅ Complete | Added built-in `explore`/`general` to `allowedSubagents:` (`19` entries), switched all `43` named-stage `spawn_subagent` calls & `C-20`/`T-07` to `name: "<persona>"`, added `#39` delegation precedence, allow-listed built-ins in `ci-validate-personas.sh` Check 4, and converted all `use_skill` object examples to `skill_name: "<skill>"` + prose parameters; closed `#38`, `#39`, `#40` (`a336e3f`, `c2b0cfd`) |
| C — Paths, Release Alignment, Rule Scoping & Missing-`specs/` (`#41`–`#50`) | `T37-05`–`T37-07` | ✅ Complete | Fixed canonical `.bob/` rules lookup + missing-rules error (`#41`, `#42`), `release-notes/RELEASE_NOTES.md` (`#43`), aligned `release-prepare` prose (`#44`), `<base-branch>` (`#46`), 8-skill subset + grouped `AVAILABLE SKILLS` (`#47`), workflow-scope precedence + optional labels (`#49`), and missing-`specs/` precondition (`#50`) in `modes/sdd-assistant.yaml`; updated `skills/task-review/` & `agent_personas/{task-reviewer,release-preflight-checker}.md`; added conditional `## Skills-Repository Rules` 5th section (`95/95` rule IDs intact, zero undefined refs), `D-09`, `D-15` `none (<reason>)`, `D-22` 3-step `<base-branch>`, and `D-25` Step 4 in `rules/sdd-rules.md`; closed `#41`–`#50` (`91bd3ec`, `adf2941`, `c15b3b5`) |
| D — Surgical Installer Uninstall & Integration Tests | `T37-08`–`T37-10` | ✅ Complete | Implemented surgical, idempotent `-u`/`--uninstall` (`install.sh`) and `-Uninstall`/`-u` (`install.ps1`) with embedded `23`-skill / `17`-persona lists, `--workspace`/`-w`, `--dry-run`, `--clean`, env overrides, offline/piped execution, and `.bak.*` YAML round-trip removal; added 4-scenario `scripts/tests/test_install_uninstall.sh` (`54/54` assertions) wired into `scripts/ci-test.sh` and fixed post-clean empty `rules-sdd-assistant/` removal (`b72905c`, `347b33d`, `7079b4a`) |
| E — Governance Sync & Full Validation | `T37-11`–`T37-12` | ✅ Complete | Synced all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-203`–`SPEC-209` → `Implemented`, v6.3); full CI suite (`ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`) exit `0`; `13/13` issues (`#38`–`#50`) closed citing resolving SHAs (`0` open, `0` `in-progress`); `plan.md` `200L` / `tasks.md` `612L`; empty frozen diff vs `35a7597` (`9f1a3a9`, `3c6815b`) |
| F — Release `v1.31.0` & Freeze-in-Place Closeout | `T37-13`–`T37-14` | ✅ Complete | Recorded `V37-01`–`V37-12` `✅ PASS`, mitigated `RSK-P37-01`–`RSK-P37-05`, bumped `VERSION` & `README.md` to `1.31.0`, synced `23/23` `SKILL.md`, prepended `[v1.31.0]` to `CHANGELOG.md`, drafted `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK, `release.sh --dry-run 1.31.0` exit `0`); PR `#52` passed all 3 CI checks (`15s`, `1m3s` incl. `pwsh` AST, `1m42s`) and rebase-merged onto `main` (`eb596d7`..`cc6c5a8`); published tag `v1.31.0` (`cc6c5a8`) & GitHub Release; closed `V37-13`–`V37-15` (`15/15`), froze Phase 37 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06` |

---

## 3. Key Technical Achievements

- **Complete `sdd-assistant` tool-contract & mode remediation (`#38`–`#50`):** Every named workflow stage in `modes/sdd-assistant.yaml` and `rules/sdd-rules.md` (`C-20`, `T-07`) now delegates via `name: "<persona>"` with explicit precedence over generic inline defaults, while IBM Bob's built-in `explore` and `general` agents are explicitly permitted in `allowedSubagents:` (`19` entries, enforced by `ci-validate-personas.sh` Check 4) for ad-hoc exploration. All `use_skill` calls use `skill_name: "<skill>"` with prose parameters.
- **Portable, repository-agnostic rules & release contracts:** Reorganizing skills-repo-only rules into the conditional 5th `## Skills-Repository Rules` section lets consumer repositories skip irrelevant rules without renumbering or splitting `rules/sdd-rules.md` (`95/95` rule IDs preserved, `ci-lint.sh` Pass 4 green), while `D-09`, `D-15` (`none (<reason>)`), `D-22` (3-step `<base-branch>`), `D-25` (Step 4 missing-`specs/` fallback), and canonical `release-notes/RELEASE_NOTES.md` remove hardcoded `sdd-assistant-agent` and `main` assumptions.
- **Symmetric, offline-capable surgical uninstall with automated tests:** Both `install.sh` (`-u`/`--uninstall`) and `install.ps1` (`-Uninstall`/`-u`) remove only `sdd-assistant-agent`-owned artifacts (using embedded `23`-skill and `17`-persona lists merged with local discovery so piped/offline runs need zero tarball downloads), back up and round-trip validate `custom_modes.yaml`, preserve unrelated user customizations, support `--workspace`/`-w`, `--dry-run`, and `--clean`, and run idempotently.

---

## 4. Lessons Learned

- **Offline integration tests catch subtle edge cases immediately:** Writing the 4-scenario `scripts/tests/test_install_uninstall.sh` (`54/54` assertions) immediately caught a post-clean bug where an empty `rules-sdd-assistant/` directory remained behind during piped `--uninstall --clean` runs; fixing it in both `install.sh` and `install.ps1` during `T37-10` kept uninstall completely spotless before merge.
- **CI runners reliably cover missing local PowerShell runtimes:** Because `pwsh` is unavailable on the local Linux host, local checks relied on `bash -n` and static lexer/Python checks, whereas GitHub Actions `Skill Lint` executed and passed the native `pwsh` AST parse check on `install.ps1` in PR `#52` (`1m3s`).
- **Centralizing canonical rules prevents drift:** Defining workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` lookup (with global fallback and stop-and-install error) and 3-step `<base-branch>` resolution once and referencing them elsewhere kept `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, skills, and personas aligned.

---

## 5. Deviations from Initial Plan

- **Two-PR closeout flow:** Release PR `#52` carried `T37-01`–`T37-13` and was rebase-merged onto `main` (`eb596d7`..`cc6c5a8`) after all 3 GitHub Actions checks passed (`Agent Persona Lint` `15s`, `Skill Lint` `1m3s` incl. native `pwsh` AST check on `install.ps1`, `Skill Eval` `1m42s`) before tagging `v1.31.0`; freeze-in-place closeout (`T37-14`: `V37-13`–`V37-15`, `notes.md`, `specs/plan.md`, `specs/phases/README.md`, and `DEC-P37-06`) landed on follow-up branch `chore/freeze-phase-37`.
- **Commit SHA rewrite on rebase merge:** Feature-branch SHAs recorded in `T37-01`–`T37-13` evidence were rewritten when PR `#52` rebase-merged onto `main` as `eb596d7`..`cc6c5a8` (mapping recorded in `specs/phases/phase-37/validation.md`), with `cc6c5a8` tagged as `v1.31.0`.
- **Post-clean empty-directory fix folded into `T37-10`:** Rather than opening a separate follow-up task, the empty `rules-sdd-assistant/` post-clean fix caught by `test_install_uninstall.sh` scenario `T4` was patched directly in both `install.sh` and `install.ps1` inside `T37-10` (`7b59341` → `7079b4a`).

---

## 6. Risks

All five Phase 37 risks (`RSK-P37-01` through `RSK-P37-05`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P37-01` (CI Check 4 regression from built-in `explore`/`general` subagents) — 🟢 Mitigated (`BUILTIN_ALLOWED_SUBAGENTS` allow-list added in `scripts/ci-validate-personas.sh` Check 4; `19` entries = `17` custom personas + `2` built-ins verified locally and in PR `#52` `Agent Persona Lint`, `15s`).
- `RSK-P37-02` (accidental deletion of user skills/personas/modes during `--uninstall`) — 🟢 Mitigated (surgical ownership lists in `install.sh` and `install.ps1` with `.bak.*` YAML round-trip check; `scripts/tests/test_install_uninstall.sh` `54/54` assertions verify unrelated user assets survive untouched).
- `RSK-P37-03` (`ci-lint.sh` Pass 4 breakage from `rules/sdd-rules.md` reorganization) — 🟢 Mitigated (all `95` rule IDs and `- (Letter-##) ` leading-prefix format preserved; `ci-lint.sh` exit `0`).
- `RSK-P37-04` (missed `rules/sdd-rules.md` or `name: "general"` references in mode/skills/personas) — 🟢 Mitigated (targeted grep audits across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `skills/task-review/`, and `agent_personas/` all clean; full CI suite exit `0`).
- `RSK-P37-05` (incomplete GitHub issue lifecycle `#38`–`#50` or frozen-phase edits) — 🟢 Mitigated (`13/13` issues closed citing resolving commit SHAs with `0` open and `0` `in-progress`; `git diff --name-status 35a7597 -- specs/phases/phase-01 specs/phases/phase-36 phase-file-examples` returned empty).

Zero open `🔴` risks remain at Phase 37 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.31.0`):

1. **Windows runtime `install.ps1` uninstall smoke test:** Execute a live `-Uninstall` / `-u` (with `-Workspace`, `-DryRun`, `-Clean`, and surgical preservation assertions) smoke test on a Windows runner when available (AST syntax is already enforced in CI via `Skill Lint`).
2. **Phase 38 planning:** Use `sdd-plan` to create `specs/phases/phase-38/plan.md` directly at its permanent path (`<= 1,000` lines).
