# Validation — sdd-workflower-agent

**Phase:** 34 — Agent Persona Consolidation, Task Execution Personas, `allowedSubagents` Mode Configuration & Rule Consolidation

**Status:** 🔵 Active — 10 of 14 gates passed (10 pre-tag passed, 1 pre-tag pending, 3 release pending)

---

> **Lifecycle notice**
>
> **Permanent path (`specs/constitution.md` §2.6):** This file lives permanently at
> `specs/phases/phase-34/validation.md` and is never moved on phase rotation. At Phase 34 close,
> its status transitions from `🔵 Active` to `🔒 Frozen` in place.
>
> **Prior phase validation** is frozen under `specs/phases/phase-01/validation.md` through
> [`specs/phases/phase-33/validation.md`](../phase-33/validation.md).

---

## Introduction

This document tracks the acceptance-criteria evidence and gate sign-offs for Phase 34
(Agent Persona Consolidation, Task Execution Personas, `allowedSubagents` Mode Configuration &
Rule Consolidation; Release `v1.28.0`). Every gate `V34-01` through `V34-14` maps directly to an
`EC-34-*` exit criterion in [`specs/phases/phase-34/plan.md`](plan.md).

**Baseline ref:** Planning baseline commit `b2db00c96605475524650b32f5ec0f1eebf7a8cc` (`b2db00c`,
`VERSION` `1.27.0`, planned on `2026-12-24`).

**Two marking points:**
- **Pre-tag gates (`V34-01` to `V34-11`):** marked `✅ PASS` by `T34-12` after each evidence
  command has run; the annotated tag `v1.28.0` may be created only after all 11 pre-tag gates
  show `✅ PASS`.
- **Release gates (`V34-12` to `V34-14`):** marked `✅ PASS` by `T34-14` after release
  publication and freeze-in-place closeout.

**Evidence labelling:** Each gate section below is labelled either **re-run** (executed during
the closing task) or **cited** (captured in an earlier task's `**Task record:**`). Gate status
checks use the bracket form `"✅ PAS[S]"` so a gate row never self-matches its own grep.

---

## Phase 34 Gate Tables

### Pre-tag Gates (V34-01 to V34-11)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V34-01 | `DEC-P34-01`–`DEC-P34-06`, `RSK-P34-01`–`RSK-P34-06`, and `SPEC-182`–`SPEC-187` recorded with zero historical deletions | `grep -c "^## DEC-P34-" specs/decisions.md` (`6`); `grep -c "^\| RSK-P34-" specs/risk-register.md` (`6`); `grep -cE "^\| SPEC-18[2-7] " specs/spec-index.md` (`6`) | ✅ PASS (2026-12-24) | T34-01 | EC-34-A1 |
| V34-02 | `specs/constitution.md` amended to v1.19 (§2.5 prefix rule format & ID ranges; §7.6 updated 15-persona roster & `allowedSubagents`) | `grep -q "1.19" specs/constitution.md && grep -q "allowedSubagents" specs/constitution.md && grep -q "C-20" specs/constitution.md && grep -q "D-26" specs/constitution.md` | ✅ PASS (2026-12-24) | T34-02 | EC-34-A2 |
| V34-03 | `sdd-phase-planner.md` narrowed (`create \| update`, zero `freeze`/`notes.md`/`sdd-rotate-phase`); `sdd-spec-validator.md` adds `scope: "status-only"` & Step 1.5; `sdd-status-analyzer.md` removed | `test ! -f agent_personas/sdd-status-analyzer.md && ! grep -qi "sdd-rotate-phase\|notes\.md" agent_personas/sdd-phase-planner.md && grep -q "status-only" agent_personas/sdd-spec-validator.md && grep -q "Step 1.5" agent_personas/sdd-spec-validator.md` | ✅ PASS (2026-12-24) | T34-03 | EC-34-B1 |
| V34-04 | `release-preflight-checker.md` created (language-agnostic, no hardcoded `go test ./...`); 3 legacy `release-preflight-*.md` files removed | `test -f agent_personas/release-preflight-checker.md && test ! -f agent_personas/release-preflight-clean-tree.md && test ! -f agent_personas/release-preflight-tag-check.md && test ! -f agent_personas/release-preflight-test-suite.md` | ✅ PASS (2026-12-24) | T34-04 | EC-34-B2 |
| V34-05 | `task-reviewer.md` and `task-verifier.md` created, aligned with `task-merge` / `task-verify`, and pass `ci-validate-personas.sh` | `test -f agent_personas/task-reviewer.md && test -f agent_personas/task-verifier.md && ./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-24) | T34-05, T34-06 | EC-34-C1 |
| V34-06 | `task-implementer.md` created with `groups:` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`), excluding `mode`/`subagent`/`subtask`/`workflow`, and passes `ci-validate-personas.sh` | Group check loop + `./scripts/ci-validate-personas.sh` | ✅ PASS (2026-12-24) | T34-07 | EC-34-C2 |
| V34-07 | `rules/sdd-rules.md` consolidates non-critical mode rules (`C-20`, `D-24`–`D-26` = 95 rules), formats 100% of bullets as `- (Letter-##) <Rule-definition>` (0 trailing suffixes), and updates `rules/AGENTS.md` | `test "$(grep -cE '^- \([CSTD]-[0-9]{2}\) ' rules/sdd-rules.md)" -eq 95 && ! grep -qE ' \([CSTD]-[0-9]{2}\)$' rules/sdd-rules.md && grep -q "95 rules" rules/AGENTS.md` | ✅ PASS (2026-12-24) | T34-08 | EC-34-D1 |
| V34-08 | `modes/sdd-workflower.yaml` retains only critical inline rules, removes prose persona list, declares `allowedSubagents:` (15 personas), adopts `mode-template.yaml` mandatory delegation, assigns all 15 personas across `customInstructions` workflows, and parses cleanly; `install.sh`/`install.ps1` `--clean` removes 4 retired personas | PyYAML `allowedSubagents` + `customInstructions` coverage assertion (`15/15` exact match); `grep -q "SUBAGENT DELEGATION — MANDATORY" modes/sdd-workflower.yaml`; `bash -n install.sh`; `grep -q "sdd-status-analyzer.md" install.sh install.ps1` | ✅ PASS (2026-12-24) | T34-09 | EC-34-D2 |
| V34-09 | `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` synced with zero dangling active refs | Grep checks for new personas, `allowedSubagents`, and updated rule ranges across docs; zero dangling retired refs | ✅ PASS (2026-12-24) | T34-10 | EC-34-D3 |
| V34-10 | Full CI suite passes (`20` skills, `15` personas); `install.sh --dry-run` (`20/15/1`) & seeded `--clean --dry-run` flags all 4 newly retired personas | `./scripts/ci-test.sh all && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-validate-personas.sh`; installer dry-run checks | ✅ PASS (2026-12-24) | T34-11 | EC-34-E1 |
| V34-11 | Phase 34 `plan.md` & `tasks.md` `<= 1000` lines; `phase-01`..`phase-33` & `phase-file-examples/` unmodified; zero open `🔴` risks | `wc -l specs/phases/phase-34/plan.md specs/phases/phase-34/tasks.md` (both `<= 1000`); `git diff --name-status b2db00c -- specs/phases/phase-01 specs/phases/phase-33 phase-file-examples` (empty); `grep -c "🔴 Open" specs/risk-register.md` (`0`) | ⬜ PENDING | T34-11, T34-12 | EC-34-E2 |

### Release Gates (V34-12 to V34-14)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V34-12 | `VERSION` is `1.28.0` and all 20 `skills/*/SKILL.md` `metadata.version` values equal `"1.28.0"` | `cat VERSION`; `grep -h "  version:" skills/*/SKILL.md \| sort \| uniq -c` (`20   version: "1.28.0"`) | ⬜ PENDING | T34-13, T34-14 | EC-34-F1 |
| V34-13 | Release notes validate cleanly and `CHANGELOG.md` contains `[v1.28.0]` | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.28.0\]" CHANGELOG.md` (`1`) | ⬜ PENDING | T34-13, T34-14 | EC-34-F2 |
| V34-14 | Tag `v1.28.0` and GitHub release published; Phase 34 frozen in place with 7-section `specs/phases/phase-34/notes.md` | `git tag -l v1.28.0`; `test -s specs/phases/phase-34/notes.md`; `grep -c "Status:.*🔒 Frozen" specs/phases/phase-34/plan.md specs/phases/phase-34/tasks.md specs/phases/phase-34/validation.md` | ⬜ PENDING | T34-14 | EC-34-F3 |

---

## Evidence Section

<!-- Populated by T34-12 (pre-tag gates V34-01..V34-11) and T34-14 (release gates V34-12..V34-14).
     Label every entry as either "re-run" or "cited". -->

### V34-01 to V34-11 — Pre-tag Gates

_Pending `T34-12` sign-off._

### V34-12 to V34-14 — Release Gates

_Pending `T34-14` sign-off._

---

## Gate Coverage Summary

| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |
|------------|-------|-------|---------|-----------|
| A — Governance & Constitution | V34-01, V34-02 | pre-tag | 2 | 0 |
| B — SDD & Release Persona Consolidation | V34-03, V34-04 | pre-tag | 2 | 0 |
| C — New Task Execution & Review Personas | V34-05, V34-06 | pre-tag | 2 | 0 |
| D — Rules Consolidation, Mode `allowedSubagents`, Installers & Docs | V34-07, V34-08, V34-09 | pre-tag | 3 | 0 |
| E — Validation & Audit | V34-10, V34-11 | pre-tag | 1 | 1 |
| F — Release `v1.28.0` | V34-12, V34-13, V34-14 | release | 0 | 3 |
| **Total** | **14** | — | **10** | **4** |
