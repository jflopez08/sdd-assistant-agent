# SDD Assistant Agent for Bob — Specification Index

This document is the top-level index of implemented and planned capability areas for the
**SDD Assistant agent for Bob** (`sdd-assistant-agent`, `jflopez08/sdd-assistant-agent`) — a
coherent bundle of a custom mode, a skills collection, and agent personas for subagents.

It provides a durable map between:
- project goals in [`requirements.md`](requirements.md)
- roadmap direction in [`plan.md`](plan.md)
- permanent per-phase execution, validation, and retrospective artifacts in [`phases/`](phases/)

---

## Purpose

Use this file to quickly answer:

- What capability areas exist today?
- Which phase introduced them?
- Are they implemented, maintained, or only planned?
- Which documents define and validate them?

---

## Status Legend

- **Implemented** — Delivered and part of the current repository
- **Maintained** — Implemented and currently operational
- **Planned** — Identified for future phase work
- **Deferred** — Explicitly postponed pending future prioritization

---

## Capability Index

| ID | Capability Area | Status | Introduced In | Primary Docs |
|----|-----------------|--------|---------------|--------------|
| SPEC-001 | SDD documentation creation and rotation | Superseded (Phase 32, DEC-P32-01) | Phase 1 (v1.0.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-002 | Phase snapshot and rotation workflow | Maintained | Phase 1 (v1.0.0) | [`sdd-rotate-phase/SKILL.md`](../skills/sdd-rotate-phase/SKILL.md) |
| SPEC-003 | Project status update and commit | Maintained | Phase 1 (v1.0.0) | [`sdd-status/SKILL.md`](../skills/sdd-status/SKILL.md) |
| SPEC-004 | Task implementation workflow | Maintained | Phase 1 (v1.0.0) | [`task-implement/SKILL.md`](../skills/task-implement/SKILL.md) |
| SPEC-005 | Task verification workflow | Maintained | Phase 1 (v1.0.0) | [`task-verify/SKILL.md`](../skills/task-verify/SKILL.md) |
| SPEC-006 | Task commit and PR creation | Superseded (Phase 33, DEC-P33-05) | Phase 1 (v1.0.0) | [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-007 | Task merge workflow | Maintained | Phase 1 (v1.0.0) | [`task-merge/SKILL.md`](../skills/task-merge/SKILL.md) |
| SPEC-008 | Full end-to-end task pipeline | Removed | Phase 1 (v1.0.0) | [`decisions.md DEC-043`](decisions.md) |
| SPEC-009 | Release preparation and version proposal | Maintained | Phase 1 (v1.0.0) | [`release-prepare/SKILL.md`](../skills/release-prepare/SKILL.md) |
| SPEC-010 | Release publishing and git tagging | Maintained | Phase 1 (v1.0.0) | [`release-publish/SKILL.md`](../skills/release-publish/SKILL.md) |
| SPEC-011 | Full end-to-end release pipeline | Removed | Phase 1 (v1.0.0) | [`decisions.md DEC-043`](decisions.md) |
| SPEC-012 | GitHub CLI workflow guidance | Removed | Phase 1 (v1.0.0) | ~~`gh-workflows/`~~ (directory deleted) |
| SPEC-013 | Git workflow guidance | Maintained | Phase 1 (v1.0.0) | [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md) |
| SPEC-014 | Go quality assurance | Maintained | Phase 1 (v1.0.0) | [`go-qa/SKILL.md`](../skills/go-qa/SKILL.md) |
| SPEC-015 | Python quality assurance | Maintained | Phase 1 (v1.0.0) | [`python-qa/SKILL.md`](../skills/python-qa/SKILL.md) |
| SPEC-016 | Rust quality assurance | Maintained | Phase 1 (v1.0.0) | [`rust-qa/SKILL.md`](../skills/rust-qa/SKILL.md) |
| SPEC-017 | Skill metadata completeness enforcement | Implemented | Phase 1 (v1.1.0) | [`phases/phase-01/tasks.md`](phases/phase-01/tasks.md), [`validation.md`](validation.md) |
| SPEC-018 | Automated skill version synchronization | Implemented | Phase 1 (v1.1.0) | [`phases/phase-01/tasks.md`](phases/phase-01/tasks.md), [`plan.md`](plan.md) |
| SPEC-019 | CI/CD metadata lint gate (`ci-lint.sh`, GitHub Actions) | Implemented | Phase 2 (v1.2.0) | [`phases/phase-02/tasks.md`](phases/phase-02/tasks.md), [`plan.md`](plan.md) |
| SPEC-020 | One-command install scripts (`install.sh`, `install.ps1`) | Implemented | Phase 2 (v1.2.0) | [`phases/phase-02/tasks.md`](phases/phase-02/tasks.md) |
| SPEC-021 | Automated release pipeline (`ci-release.sh`) | Implemented | Phase 2 (v1.2.0) | [`phases/phase-02/tasks.md`](phases/phase-02/tasks.md), [`plan.md`](plan.md) |
| SPEC-022 | Skill-creator consultation for managed skill directories | Maintained | Phase 1 (v1.1.0) | [`constitution.md §7.5`](constitution.md), [`decisions.md DEC-007`](decisions.md) |
| SPEC-023 | Subagent-creator consultation for `agent_personas/` directory | Maintained | Phase 1 (v1.1.0) | [`constitution.md §7.6`](constitution.md), [`decisions.md DEC-008`](decisions.md) |
| SPEC-024 | Modular script suite (`cleanup.sh`, `ci-validate.sh`) | Implemented | Phase 3 (v1.3.0) | [`phases/phase-03/tasks.md`](phases/phase-03/tasks.md), [`plan.md`](plan.md) |
| SPEC-025 | SDD skill enhancement (references/, templates/, ≤500 lines) | Implemented | Phase 3 (v1.3.0) | [`phases/phase-03/tasks.md`](phases/phase-03/tasks.md), [`plan.md`](plan.md) |
| SPEC-026 | Agent persona stubs (`sdd-snapshot-agent`, `sdd-status-analyzer`) | Superseded (Phase 34, DEC-P34-02) | Phase 3 (v1.3.0) | [`phases/phase-03/tasks.md`](phases/phase-03/tasks.md), [`agent_personas/sdd-spec-validator.md`](../agent_personas/sdd-spec-validator.md), [`decisions.md DEC-P34-02`](decisions.md) |
| SPEC-027 | Skill eval sets and grading script (`grade-skill-evals.py`, `validate-skill.sh`) | Implemented | Phase 4 (v1.4.0) | [`plan.md §Phase 4`](plan.md), [`phases/phase-04/tasks.md`](phases/phase-04/tasks.md) |
| SPEC-028 | Eval-loop reference docs per SDD skill (`testing-workflow.md`, `eval-schemas.md`) | Implemented | Phase 4 (v1.4.0) | [`phases/phase-04/tasks.md`](phases/phase-04/tasks.md) |
| SPEC-029 | Per-skill eval runner scripts (`scripts/validate_skill.py`) | Implemented | Phase 4 (v1.4.0) | [`phases/phase-04/tasks.md`](phases/phase-04/tasks.md) |
| SPEC-030 | Shared eval-viewer (`scripts/eval-viewer/`) | Implemented | Phase 4 (v1.4.0) | [`phases/phase-04/tasks.md`](phases/phase-04/tasks.md), [`decisions.md DEC-015`](decisions.md) |
| SPEC-031 | CI eval gate (`.github/workflows/skill-eval.yml`, `ci-validate.sh` integration) | Implemented | Phase 4 (v1.4.0) | [`phases/phase-04/tasks.md`](phases/phase-04/tasks.md) |
| SPEC-032 | New SDD skills (`sdd-validate`, `sdd-plan-next-phase`) | Superseded (Phase 32, DEC-P32-01) | Phase 5 (v1.5.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-033 | Subagent integration for sdd-rotate-phase and sdd-status | Superseded (Phase 31, DEC-P31-01; Phase 34, DEC-P34-02) | Phase 5 (v1.5.0) | [`sdd-rotate-phase/SKILL.md`](../skills/sdd-rotate-phase/SKILL.md), [`sdd-status/SKILL.md`](../skills/sdd-status/SKILL.md), [`decisions.md DEC-P31-01`](decisions.md), [`DEC-P34-02`](decisions.md) |
| SPEC-035 | `release-prepare` enhancement (references/, adaptive Step 0, project detection) | Planned | Phase 6 (v1.6.0) | [`tasks.md T6-01–T6-03`](tasks.md), [`plan.md §Phase 6`](plan.md) |
| SPEC-036 | `release-publish` enhancement (references/, corrected cleanup, language-agnostic paths) | Planned | Phase 6 (v1.6.0) | [`tasks.md T6-04–T6-05`](tasks.md), [`plan.md §Phase 6`](plan.md) |
| SPEC-037 | `release-run` enhancement (references/, project-type context passing to subagents) | Planned | Phase 6 (v1.6.0) | [`tasks.md T6-06–T6-07`](tasks.md), [`plan.md §Phase 6`](plan.md) |
| SPEC-038 | CHANGELOG format reference (`changelog-format.md`) | Planned | Phase 7 (v1.7.0) | [`plan.md §Phase 7 Workstream A`](plan.md) |
| SPEC-039 | CHANGELOG validation script (`validate-changelog.sh`) | Planned | Phase 7 (v1.7.0) | [`plan.md §Phase 7 Workstream A`](plan.md) |
| SPEC-040 | Release skill eval sets (`evals.json` + `train.json`, all three skills) | Planned | Phase 7 (v1.7.0) | [`plan.md §Phase 7 Workstream B`](plan.md) |
| SPEC-041 | Release skill eval infrastructure (`eval-viewer/`, `validate_skill.py`) | Planned | Phase 7 (v1.7.0) | [`plan.md §Phase 7 Workstream B`](plan.md) |
| SPEC-042 | Release skill eval reference docs (`testing-workflow.md`, `eval-schemas.md`) | Planned | Phase 7 (v1.7.0) | [`plan.md §Phase 7 Workstream C`](plan.md) |
| SPEC-043 | Subagent persona disposition framework (DEC-019) | Planned | Phase 8 (v1.8.0) | [`plan.md §Phase 8 Workstream A`](plan.md), [`decisions.md DEC-019`](decisions.md) |
| SPEC-044 | `sdd-populate-tasks` skill | Superseded (Phase 32, DEC-P32-01) | Phase 8 (v1.8.0) | [`sdd-tasks/SKILL.md`](../skills/sdd-tasks/SKILL.md), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-045 | `sdd-populate-tasks` eval set | Superseded (Phase 32, DEC-P32-01) | Phase 8 (v1.8.0) | [`sdd-tasks/evals/evals.json`](../skills/sdd-tasks/evals/evals.json), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-046 | Deferred candidate re-evaluation (Phase 8) | Planned | Phase 8 (v1.8.0) | [`plan.md §Phase 8 Workstream C`](plan.md), [`new-skill-candidates.md`](new-skill-candidates.md) |
| SPEC-047 | Subagent guide reference docs (Phase 8) | Planned | Phase 8 (v1.8.0) | [`plan.md §Phase 8 Workstream A`](plan.md), [`sdd-rotate-phase/references/subagent-guide.md`](../skills/sdd-rotate-phase/references/subagent-guide.md) |
| SPEC-048 | `quick-commit` SKILL.md rewrite (any-branch, ≤500 lines) | Superseded (Phase 33, DEC-P33-05) | Phase 9 (v1.9.0) | [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-049 | `quick-commit` reference files (`branch-strategy.md`, `conventional-commits.md`) | Superseded (Phase 33, DEC-P33-05) | Phase 9 (v1.9.0) | [`git-workflows/references/`](../skills/git-workflows/references/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-050 | `quick-commit/scripts/validate_commit.py` — conventional commit validator | Superseded (Phase 33, DEC-P33-05) | Phase 9 (v1.9.0) | [`git-workflows/scripts/validate_commit.py`](../skills/git-workflows/scripts/validate_commit.py), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-051 | `agents/quick-commit-agent.md` — headless commit delegate persona | Superseded (Phase 33, DEC-P33-05) | Phase 9 (v1.9.0) | [`agent_personas/git-workflows-runner.md`](../agent_personas/git-workflows-runner.md), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-052 | `quick-commit` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 33, DEC-P33-05) | Phase 9 (v1.9.0) | [`phases/phase-09/`](phases/phase-09/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-053 | `go-qa/SKILL.md` rewrite (≤ 500 lines, version 1.10.0) | Implemented | Phase 10 (v1.10.0) | [`plan.md §Phase 10 Workstream A`](plan.md), [`go-qa/SKILL.md`](../skills/go-qa/SKILL.md) |
| SPEC-054 | `go-qa` reference files (`testing-patterns.md`, `linting-config.md`, `ci-templates.md`) | Implemented | Phase 10 (v1.10.0) | [`plan.md §Phase 10 Workstream B`](plan.md), [`go-qa/references/`](../skills/go-qa/references/) |
| SPEC-055 | `go-qa` templates (`table_test.go`, `.golangci.yml`, `Makefile`) | Implemented | Phase 10 (v1.10.0) | [`plan.md §Phase 10 Workstream C`](plan.md), [`go-qa/templates/`](../skills/go-qa/templates/) |
| SPEC-056 | `go-qa` scripts (`bootstrap_qa.sh`, `run_checks.sh`) | Implemented | Phase 10 (v1.10.0) | [`plan.md §Phase 10 Workstream D`](plan.md), [`go-qa/scripts/`](../skills/go-qa/scripts/) |
| SPEC-057 | `go-qa-runner` agent persona and eval infrastructure | Implemented | Phase 10 (v1.10.0) | [`plan.md §Phase 10 Workstreams E+F`](plan.md), [`agents/go-qa-runner.md`](../agents/go-qa-runner.md), [`go-qa/evals/`](../skills/go-qa/evals/), [`decisions.md DEC-023`](decisions.md) |
| SPEC-058 | `rust-qa/SKILL.md` rewrite (≤ 500 lines, version 1.11.0) | Implemented | Phase 11 (v1.11.0) | [`plan.md §Phase 11 Workstream A`](plan.md), [`rust-qa/SKILL.md`](../skills/rust-qa/SKILL.md) |
| SPEC-059 | `rust-qa` reference files (`testing-patterns.md`, `linting-config.md`, `ci-templates.md`, `unsafe-guidelines.md`) | Implemented | Phase 11 (v1.11.0) | [`plan.md §Phase 11 Workstream B`](plan.md), [`rust-qa/references/`](../skills/rust-qa/references/) |
| SPEC-060 | `rust-qa` templates (`unit_test.rs`, `clippy.toml`, `rustfmt.toml`, `criterion_bench.rs`) | Implemented | Phase 11 (v1.11.0) | [`plan.md §Phase 11 Workstream C`](plan.md), [`rust-qa/templates/`](../skills/rust-qa/templates/) |
| SPEC-061 | `rust-qa` scripts (`bootstrap_qa.sh`, `run_checks.sh`) | Implemented | Phase 11 (v1.11.0) | [`plan.md §Phase 11 Workstream D`](plan.md), [`rust-qa/scripts/`](../skills/rust-qa/scripts/) |
| SPEC-062 | `rust-qa-runner` agent persona and eval infrastructure | Implemented | Phase 11 (v1.11.0) | [`plan.md §Phase 11 Workstreams E+F`](plan.md), [`agents/rust-qa-runner.md`](../agents/rust-qa-runner.md), [`rust-qa/evals/`](../skills/rust-qa/evals/), [`decisions.md DEC-024`](decisions.md) |
| SPEC-063 | `python-qa/SKILL.md` rewrite (≤ 500 lines, version 1.12.0) | Implemented | Phase 12 (v1.12.0) | [`plan.md §Phase 12 Workstream A`](plan.md), [`python-qa/SKILL.md`](../skills/python-qa/SKILL.md) |
| SPEC-064 | `python-qa` reference files (`testing-patterns.md`, `linting-config.md`, `ci-templates.md`, `type-annotation-guide.md`) | Implemented | Phase 12 (v1.12.0) | [`plan.md §Phase 12 Workstream B`](plan.md), [`python-qa/references/`](../skills/python-qa/references/) |
| SPEC-065 | `python-qa` templates (`test_module.py`, `ruff.toml`, `mypy.ini`, `pre-commit-config.yaml`) | Implemented | Phase 12 (v1.12.0) | [`plan.md §Phase 12 Workstream C`](plan.md), [`python-qa/templates/`](../skills/python-qa/templates/) |
| SPEC-066 | `python-qa` scripts (`bootstrap_qa.sh`, `run_checks.sh`) | Implemented | Phase 12 (v1.12.0) | [`plan.md §Phase 12 Workstream D`](plan.md), [`python-qa/scripts/`](../skills/python-qa/scripts/) |
| SPEC-067 | `python-qa-runner` agent persona and eval infrastructure | Implemented | Phase 12 (v1.12.0) | [`plan.md §Phase 12 Workstreams E+F`](plan.md), [`agents/python-qa-runner.md`](../agents/python-qa-runner.md), [`python-qa/evals/`](../skills/python-qa/evals/), [`decisions.md DEC-025`](decisions.md) |
| SPEC-068 | `git-workflows/SKILL.md` rewrite (≤ 500 lines, version 1.13.0) | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream A`](plan.md), [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md) |
| SPEC-069 | `git-workflows` reference files (`branching.md`, `commits.md`, `pull-requests.md`, `troubleshooting.md`) | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream B`](plan.md), [`git-workflows/reference/`](../skills/git-workflows/reference/) |
| SPEC-070 | `git-workflows` templates (`commit-message.txt`, `pr-description.md`, `.gitmessage`) | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream C`](plan.md), [`git-workflows/templates/`](../skills/git-workflows/templates/) |
| SPEC-071 | `git-workflows` scripts (`setup_hooks.sh`, `validate_commit.sh`, `clean_branches.sh`) | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream D`](plan.md), [`git-workflows/scripts/`](../skills/git-workflows/scripts/) |
| SPEC-072 | `git-workflows-runner` and `gh-workflows-runner` agent personas | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream E`](plan.md), [`agents/git-workflows-runner.md`](../agents/git-workflows-runner.md), [`agents/gh-workflows-runner.md`](../agents/gh-workflows-runner.md), [`decisions.md DEC-026`](decisions.md) |
| SPEC-073 | `git-workflows` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Implemented | Phase 13 (v1.13.0) | [`plan.md §Phase 13 Workstream F`](plan.md), [`git-workflows/evals/`](../skills/git-workflows/evals/), [`git-workflows/eval-viewer/`](../skills/git-workflows/eval-viewer/) |
| SPEC-074 | `quick-commit` integration updates (cross-references, `validate_commit.py` alignment, template and subagent-guide updates) | Superseded (Phase 33, DEC-P33-05) | Phase 13 (v1.13.0) | [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-075 | `task-run/SKILL.md` rewrite (≤ 500 lines, version 1.14.0, companion skills section) | Implemented | Phase 14 (v1.14.0) | [`plan.md §Phase 14 Workstream A`](plan.md), [`task-run/SKILL.md`](../skills/task-run/SKILL.md) |
| SPEC-076 | `task-run` reference files (`pipeline-overview.md`, `companion-skills.md`, `verify-phase-guide.md`, `troubleshooting.md`) | Implemented | Phase 14 (v1.14.0) | [`plan.md §Phase 14 Workstream B`](plan.md), [`task-run/references/`](../skills/task-run/references/) |
| SPEC-077 | `task-run` templates (`confirmation-pause.md`, `final-report.md`) | Implemented | Phase 14 (v1.14.0) | [`plan.md §Phase 14 Workstream C`](plan.md), [`task-run/templates/`](../skills/task-run/templates/) |
| SPEC-078 | `task-run` agent persona evaluation and optional `task-run-orchestrator` persona (DEC-028) | Implemented | Phase 14 (v1.14.0) | [`plan.md §Phase 14 Workstream D`](plan.md), [`decisions.md DEC-028`](decisions.md) |
| SPEC-079 | `task-run` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Implemented | Phase 14 (v1.14.0) | [`plan.md §Phase 14 Workstream E`](plan.md), [`task-run/evals/`](../skills/task-run/evals/) |
| SPEC-080 | `task-merge/SKILL.md` rewrite (≤ 500 lines, version 1.15.0, companion skills section, post-merge branch-cleanup fix) | Implemented | Phase 15 (v1.15.0) | [`plan.md §Phase 15 Workstream A`](plan.md), [`task-merge/SKILL.md`](../skills/task-merge/SKILL.md) |
| SPEC-081 | `task-merge` reference files (`review-checklist.md`, `merge-strategies.md`, `companion-skills.md`, `troubleshooting.md`) | Implemented | Phase 15 (v1.15.0) | [`plan.md §Phase 15 Workstream B`](plan.md), [`task-merge/references/`](../skills/task-merge/references/) |
| SPEC-082 | `task-merge` templates (`review-report.md`, `final-report.md`) | Implemented | Phase 15 (v1.15.0) | [`plan.md §Phase 15 Workstream C`](plan.md), [`task-merge/templates/`](../skills/task-merge/templates/) |
| SPEC-083 | `task-merge` agent persona evaluation and optional `task-merge-reviewer` persona (DEC-029) | Implemented | Phase 15 (v1.15.0) | [`plan.md §Phase 15 Workstream D`](plan.md), [`decisions.md DEC-029`](decisions.md) |
| SPEC-084 | `task-merge` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Implemented | Phase 15 (v1.15.0) | [`plan.md §Phase 15 Workstream E`](plan.md), [`task-merge/evals/`](../skills/task-merge/evals/) |
| SPEC-085 | `task-commit/SKILL.md` rewrite (≤ 500 lines, version 1.16.0, companion skills section) | Superseded (Phase 33, DEC-P33-05) | Phase 16 (v1.16.0) | [`git-workflows/SKILL.md`](../skills/git-workflows/SKILL.md), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-086 | `task-commit` reference files (`commit-message-guide.md`, `pr-creation-guide.md`, `companion-skills.md`, `troubleshooting.md`) | Superseded (Phase 33, DEC-P33-05) | Phase 16 (v1.16.0) | [`git-workflows/references/`](../skills/git-workflows/references/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-087 | `task-commit` templates (`commit-message.md`, `pr-body.md`) | Superseded (Phase 33, DEC-P33-05) | Phase 16 (v1.16.0) | [`git-workflows/templates/`](../skills/git-workflows/templates/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-088 | `task-commit` agent persona evaluation and optional `task-commit-agent` persona (DEC-030) | Superseded (Phase 33, DEC-P33-05) | Phase 16 (v1.16.0) | [`phases/phase-16/`](phases/phase-16/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-089 | `task-commit` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 33, DEC-P33-05) | Phase 16 (v1.16.0) | [`phases/phase-16/`](phases/phase-16/), [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-090 | `task-implement/SKILL.md` rewrite (≤ 500 lines, version 1.17.0, companion skills section) | Implemented | Phase 17 (v1.17.0) | [`plan.md §Phase 17 Workstream A`](plan.md), [`task-implement/SKILL.md`](../skills/task-implement/SKILL.md) |
| SPEC-091 | `task-implement` reference files (`implementation-guide.md`, `dependency-checking.md`, `companion-skills.md`, `troubleshooting.md`) | Implemented | Phase 17 (v1.17.0) | [`plan.md §Phase 17 Workstream B`](plan.md), [`task-implement/references/`](../skills/task-implement/references/) |
| SPEC-092 | `task-implement` templates (`todo-list.md`, `completion-report.md`) | Implemented | Phase 17 (v1.17.0) | [`plan.md §Phase 17 Workstream C`](plan.md), [`task-implement/templates/`](../skills/task-implement/templates/) |
| SPEC-093 | `task-implement` agent persona evaluation and optional `task-implement-assistant` persona (DEC-031) | Implemented | Phase 17 (v1.17.0) | [`plan.md §Phase 17 Workstream D`](plan.md), [`decisions.md DEC-031`](decisions.md) |
| SPEC-094 | `task-implement` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Implemented | Phase 17 (v1.17.0) | [`plan.md §Phase 17 Workstream E`](plan.md), [`task-implement/evals/`](../skills/task-implement/evals/) |
| SPEC-095 | `task-verify/SKILL.md` rewrite (≤ 500 lines, version 1.18.0, companion skills section) | Implemented | Phase 18 (v1.18.0) | [`plan.md §Phase 18 Workstream A`](plan.md), [`task-verify/SKILL.md`](../skills/task-verify/SKILL.md) |
| SPEC-096 | `task-verify` reference files (`toolchain-detection.md`, `parallel-verification.md`, `companion-skills.md`, `troubleshooting.md`) | Implemented | Phase 18 (v1.18.0) | [`plan.md §Phase 18 Workstream B`](plan.md), [`task-verify/references/`](../skills/task-verify/references/) |
| SPEC-097 | `task-verify` templates (`verification-report.md`) | Implemented | Phase 18 (v1.18.0) | [`plan.md §Phase 18 Workstream C`](plan.md), [`task-verify/templates/`](../skills/task-verify/templates/) |
| SPEC-098 | `task-verify` agent persona evaluation and optional `task-verify-coordinator` persona (DEC-032) | Implemented | Phase 18 (v1.18.0) | [`plan.md §Phase 18 Workstream D`](plan.md), [`decisions.md DEC-032`](decisions.md) |
| SPEC-099 | `task-verify` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Implemented | Phase 18 (v1.18.0) | [`plan.md §Phase 18 Workstream E`](plan.md), [`task-verify/evals/`](../skills/task-verify/evals/) |
| SPEC-100 | `sdd-docs/SKILL.md` update (companion skills section, task ordering rule, version 1.18.1) | Superseded (Phase 32, DEC-P32-01) | Phase 19 (v1.18.1) | [`phases/phase-19/`](phases/phase-19/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-101 | `sdd-docs` reference files (`task-ordering-guide.md`, `companion-skills.md`, `troubleshooting.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 19 (v1.18.1) | [`phases/phase-19/`](phases/phase-19/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-102 | `sdd-docs` templates (`tasks-ordered.md`, `phase-notes.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 19 (v1.18.1) | [`phases/phase-19/`](phases/phase-19/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-103 | `sdd-docs` agent persona evaluation and optional new persona (DEC-033) | Superseded (Phase 32, DEC-P32-01) | Phase 19 (v1.18.1) | [`phases/phase-19/`](phases/phase-19/), [`decisions.md DEC-033`](decisions.md) |
| SPEC-104 | `sdd-docs` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 32, DEC-P32-01) | Phase 19 (v1.18.1) | [`phases/phase-19/`](phases/phase-19/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-105 | `sdd-plan-next-phase/SKILL.md` update (companion skills section, version 1.18.2) | Superseded (Phase 32, DEC-P32-01) | Phase 20 (v1.18.2) | [`phases/phase-20/`](phases/phase-20/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-106 | `sdd-plan-next-phase` reference files (`companion-skills.md`, `phase-structure-guide.md`, `troubleshooting.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 20 (v1.18.2) | [`phases/phase-20/`](phases/phase-20/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-107 | `sdd-plan-next-phase` templates (`phase-section.md`, `exit-criteria-checklist.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 20 (v1.18.2) | [`phases/phase-20/`](phases/phase-20/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-108 | `sdd-plan-next-phase` agent persona evaluation and optional new persona (DEC-034) | Superseded (Phase 32, DEC-P32-01) | Phase 20 (v1.18.2) | [`phases/phase-20/`](phases/phase-20/), [`decisions.md DEC-034`](decisions.md) |
| SPEC-109 | `sdd-plan-next-phase` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 32, DEC-P32-01) | Phase 20 (v1.18.2) | [`phases/phase-20/`](phases/phase-20/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-110 | `sdd-populate-tasks/SKILL.md` update (companion skills section, task ordering rule, version 1.18.3) | Superseded (Phase 32, DEC-P32-01) | Phase 21 (v1.18.3) | [`phases/phase-21/`](phases/phase-21/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-111 | `sdd-populate-tasks` reference files (`task-ordering-guide.md`, `companion-skills.md`, `troubleshooting.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 21 (v1.18.3) | [`phases/phase-21/`](phases/phase-21/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-112 | `sdd-populate-tasks` templates (`task-block.md`, `tasks-populated.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 21 (v1.18.3) | [`phases/phase-21/`](phases/phase-21/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-113 | `sdd-populate-tasks` agent persona evaluation and optional new persona (DEC-035) | Superseded (Phase 32, DEC-P32-01) | Phase 21 (v1.18.3) | [`phases/phase-21/`](phases/phase-21/), [`decisions.md DEC-035`](decisions.md) |
| SPEC-114 | `sdd-populate-tasks` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 32, DEC-P32-01) | Phase 21 (v1.18.3) | [`phases/phase-21/`](phases/phase-21/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-115 | `sdd-validate/SKILL.md` update (companion skills section, version 1.18.4) | Superseded (Phase 32, DEC-P32-01) | Phase 22 (v1.18.4) | [`phases/phase-22/`](phases/phase-22/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-116 | `sdd-validate` reference files (`companion-skills.md`, `validation-rules.md`, `troubleshooting.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 22 (v1.18.4) | [`phases/phase-22/`](phases/phase-22/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-117 | `sdd-validate` templates (`validation-report.md`, `fix-checklist.md`) | Superseded (Phase 32, DEC-P32-01) | Phase 22 (v1.18.4) | [`phases/phase-22/`](phases/phase-22/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-118 | `sdd-validate` agent persona evaluation and optional new persona (DEC-036) | Superseded (Phase 32, DEC-P32-01) | Phase 22 (v1.18.4) | [`phases/phase-22/`](phases/phase-22/), [`decisions.md DEC-036`](decisions.md) |
| SPEC-119 | `sdd-validate` eval infrastructure (`evals.json`, `train.json`, `eval-viewer/`, `validate_skill.py`) | Superseded (Phase 32, DEC-P32-01) | Phase 22 (v1.18.4) | [`phases/phase-22/`](phases/phase-22/), [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-120 | `status-sdd` → `sdd-status` directory rename and SKILL.md `name` field update (DEC-037) | Implemented | Phase 23 (v1.18.5) | [`plan.md §Phase 23 Workstream A`](plan.md), [`decisions.md DEC-037`](decisions.md) |
| SPEC-121 | `sdd-status/SKILL.md` update (companion skills section, version 1.18.5) | Implemented | Phase 23 (v1.18.5) | [`plan.md §Phase 23 Workstream B`](plan.md), [`sdd-status/SKILL.md`](../skills/sdd-status/SKILL.md) |
| SPEC-122 | `sdd-status` reference files (`companion-skills.md`, `status-commit-guide.md`, `troubleshooting.md`) | Implemented | Phase 23 (v1.18.5) | [`plan.md §Phase 23 Workstream C`](plan.md), [`sdd-status/references/`](../skills/sdd-status/references/) |
| SPEC-123 | `sdd-status` templates (`status-commit-message.md`, `status-report.md`) | Implemented | Phase 23 (v1.18.5) | [`plan.md §Phase 23 Workstream D`](plan.md), [`sdd-status/templates/`](../skills/sdd-status/templates/) |
| SPEC-124 | `sdd-status` agent persona evaluation, optional new persona (DEC-038), and eval infrastructure | Implemented | Phase 23 (v1.18.5) | [`plan.md §Phase 23 Workstreams E+F`](plan.md), [`decisions.md DEC-038`](decisions.md) |
| SPEC-125 | `rotate-phase-sdd` → `sdd-rotate-phase` directory rename and SKILL.md `name` field update (DEC-039) | Implemented | Phase 24 (v1.18.6) | [`plan.md §Phase 24 Workstream A`](plan.md), [`decisions.md DEC-039`](decisions.md) |
| SPEC-126 | `sdd-rotate-phase/SKILL.md` update (companion skills section, phase plan.md snapshot format rule, root plan.md trimming rule, version 1.18.6) | Implemented | Phase 24 (v1.18.6) | [`plan.md §Phase 24 Workstream B`](plan.md), [`sdd-rotate-phase/SKILL.md`](../skills/sdd-rotate-phase/SKILL.md) |
| SPEC-127 | `sdd-rotate-phase` reference files (`companion-skills.md`, `rotation-checklist.md`, `troubleshooting.md`, `plan-md-trimming-guide.md`) | Implemented | Phase 24 (v1.18.6) | [`plan.md §Phase 24 Workstream C`](plan.md), [`sdd-rotate-phase/references/`](../skills/sdd-rotate-phase/references/) |
| SPEC-128 | `sdd-rotate-phase` templates (`rotation-commit-message.md`, `phase-snapshot-manifest.md`, `plan-snapshot.md`) | Implemented | Phase 24 (v1.18.6) | [`plan.md §Phase 24 Workstream D`](plan.md), [`sdd-rotate-phase/templates/`](../skills/sdd-rotate-phase/templates/) |
| SPEC-129 | `sdd-rotate-phase` agent persona evaluation, optional new persona (DEC-040), and eval infrastructure | Implemented | Phase 24 (v1.18.6) | [`plan.md §Phase 24 Workstreams E+F`](plan.md), [`decisions.md DEC-040`](decisions.md) |
| SPEC-130 | Repository rename to `sdd-workflower-agent` (DEC-041) | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 1`](plan.md), [`decisions.md DEC-041`](decisions.md) |
| SPEC-131 | `agents/` → `agent_personas/` directory rename (DEC-042) | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 2`](plan.md), [`decisions.md DEC-042`](decisions.md), [`agent_personas/`](../agent_personas/) |
| SPEC-132 | Skills consolidation under root `skills/` directory; all path references updated | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 3`](plan.md) |
| SPEC-133 | `docs/ARCHITECTURE.md` — complete workflow and skill/persona inventory | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 4`](plan.md), [`docs/ARCHITECTURE.md`](../docs/ARCHITECTURE.md) |
| SPEC-134 | `modes/sdd-workflower.yaml` — Bob mode orchestrating the full SDD workflow | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 5`](plan.md), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml) |
| SPEC-135 | Deprecation and removal of `task-run` and `release-run` skills (DEC-043) | Implemented | Phase 25 (v1.19.0) | [`plan.md §Phase 25 Goal 6`](plan.md), [`decisions.md DEC-043`](decisions.md) |
| SPEC-136 | `sdd-workflower` Agent identity and terminology alignment across files | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md), [`decisions.md DEC-044`](decisions.md) |
| SPEC-137 | `sdd-workflower` Custom mode project-neutral scope generalization | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md) |
| SPEC-138 | `docs/ARCHITECTURE.md` reconciliation and mode-level pipelines update | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md), [`docs/ARCHITECTURE.md`](../docs/ARCHITECTURE.md) |
| SPEC-139 | Multi-workflow custom mode schema enhancement in `sdd-workflower.yaml` | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml) |
| SPEC-140 | Extracted topic-based reusable rules in `rules/` with strict formatting | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md), [`rules/`](../rules/) |
| SPEC-141 | Complete 10 tool-groups permission list integration | Implemented | Phase 26 (v1.20.0) | [`phases/phase-26/tasks.md`](phases/phase-26/tasks.md), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml) |
| SPEC-142 | Rule file renaming to zero-padded prefixed names (`01-critical.md` … `04-documentation.md`) | Superseded (Phase 33, DEC-P33-04) | Phase 28 (v1.22.0) | [`rules/sdd-rules.md`](../rules/sdd-rules.md), [`decisions.md DEC-P33-04`](decisions.md) |
| SPEC-143 | `uses_subagents` boolean field in all 17 `SKILL.md` frontmatter blocks | Superseded (Phase 31, DEC-P31-01) | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-D`](plan.md), [`specs/constitution.md §1.1`](constitution.md) |
| SPEC-144 | `validate-skill.sh` enforcement of `uses_subagents` field and type | Superseded (Phase 31, DEC-P31-01) | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-D`](plan.md), [`scripts/validate-skill.sh`](../scripts/validate-skill.sh) |
| SPEC-145 | Canonical subagent opener convention and `ci-validate-openers.sh` with fixtures | Superseded (Phase 31, DEC-P31-01) | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-E`](plan.md), [`decisions.md DEC-P31-02`](decisions.md) |
| SPEC-146 | `README.md` for all 12 skills previously missing one | Implemented | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-F`](plan.md), [`skills/*/README.md`](../skills/) |
| SPEC-147 | `sdd-workflower.yaml` SDD lifecycle agent personas section and mandatory opener instruction | Superseded (Phase 34, DEC-P34-05) | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-G+H`](plan.md), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml), [`decisions.md DEC-P34-05`](decisions.md) |
| SPEC-148 | Redesigned `install.sh` and `install.ps1` with dynamic discovery, mode installation, and new flags | Implemented | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-I`](plan.md), [`install.sh`](../install.sh), [`install.ps1`](../install.ps1), [`docs/INSTALL.md`](../docs/INSTALL.md) |
| SPEC-149 | Documentation refresh: `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/constitution.md`, `specs/spec-index.md` updated for post-Phase-28 state | Implemented | Phase 28 (v1.22.0) | [`plan.md §Phase 28 WS-K`](plan.md) |
| SPEC-150 | `modes/sdd-workflower.yaml` rule file references corrected to numbered filenames (`01-critical.md` … `04-documentation.md`) | Superseded (Phase 33, DEC-P33-04) | Patch (v1.22.2) | [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml), [`rules/sdd-rules.md`](../rules/sdd-rules.md), [`decisions.md DEC-P33-04`](decisions.md) |
| SPEC-151 | Canonical skill and mode authoring templates (`templates/skills/`, `templates/modes/`) | Implemented | Post-Phase 28 (`main`) | [`templates/skills/README.md`](../templates/skills/README.md), [`templates/modes/README.md`](../templates/modes/README.md) |
| SPEC-152 | Newly added authoring and GitHub CLI skills (`github-cli`, `subagent-creator` [formerly `persona-creator`], `skill-creator`) expanding collection to 20 skills | Implemented | Post-Phase 28 (`main`) | [`github-cli/SKILL.md`](../skills/github-cli/SKILL.md), [`subagent-creator/SKILL.md`](../skills/subagent-creator/SKILL.md), [`skill-creator/SKILL.md`](../skills/skill-creator/SKILL.md) |
| SPEC-153 | Full 20-skill audit & gap matrix against `templates/skills/` (`specs/t29-01-skill-template-audit.md`) | Implemented | Phase 29 (v1.23.0) | [`plan.md §Phase 29 WS-A`](plan.md), [`tasks.md T29-01–T29-02`](tasks.md) |
| SPEC-154 | Mandatory Rules (`## ⚠️ Mandatory Rules` with `ask_followup_question` & bold `spawn_subagent` offload) and `## Subagent Delegation` standardization | Superseded (Phase 31, DEC-P31-01) | Phase 29 (v1.23.0) | [`plan.md §Phase 29 WS-B`](plan.md), [`tasks.md T29-03–T29-05`](tasks.md) |
| SPEC-155 | `SKILL.md` frontmatter order, body structure, portability, and ≤ 500-line budget alignment with `templates/skills/` | Implemented | Phase 29 (v1.23.0) | [`plan.md §Phase 29 WS-C`](plan.md), [`tasks.md T29-06–T29-07`](tasks.md) |
| SPEC-156 | `skills/*/references/` template alignment (`subagent-guide.md`, `companion-skills.md`, `troubleshooting.md`, `file-output.md`, `## Contents` TOCs) and missing skill `README.md` completion | Implemented | Phase 29 (v1.23.0) | [`plan.md §Phase 29 WS-D`](plan.md), [`tasks.md T29-08–T29-10`](tasks.md) |
| SPEC-157 | Skill validation script alignment (`validate-skill.sh`, `ci-lint.sh`) and Phase 29 documentation/governance refresh | Implemented | Phase 29 (v1.23.0) | [`plan.md §Phase 29 WS-E+F`](plan.md), [`tasks.md T29-11–T29-14`](tasks.md) |
| SPEC-158 | `skills/persona-creator` → `skills/subagent-creator` rename and active repository reference migration | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-A`](plan.md), [`tasks.md T30-01–T30-02`](tasks.md) |
| SPEC-159 | `skills/subagent-creator` alignment with official IBM Bob custom-agent documentation (`groups:`, 10 tool groups, 7 optional fields, `core-concepts/tools`, `## Output Constraints`) | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-B`](plan.md), [`tasks.md T30-03–T30-05`](tasks.md) |
| SPEC-160 | All 13 `agent_personas/*.md` migrated to Bob `groups:` schema with `skill` group and explicit `use_skill(...)` body guidance for skill-leveraging personas | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-C`](plan.md), [`tasks.md T30-06–T30-08`](tasks.md) |
| SPEC-161 | Bob custom-agent schema validator (`scripts/validate_agent.py` parity, `scripts/tests/test_validate_agent.py`, `scripts/ci-validate-personas.sh`, `ci-test.sh` integration) | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-D`](plan.md), [`tasks.md T30-09–T30-10`](tasks.md) |
| SPEC-162 | Automated agent persona PR CI workflow (`.github/workflows/agent-persona-lint.yml`) | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-D`](plan.md), [`tasks.md T30-11`](tasks.md) |
| SPEC-163 | Phase 30 governance & documentation refresh (`constitution.md`, scoped `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`) and `v1.24.0` release | Implemented | Phase 30 (v1.24.0) | [`plan.md §Phase 30 WS-E+F`](plan.md), [`tasks.md T30-12–T30-14`](tasks.md) |
| SPEC-164 | Subagent-free skill authoring templates in `templates/skills/` (removal of `uses_subagents`, `subagent-guide.md*`, `companion-skills.md*`, and delegation/companion boilerplate) | Implemented | Phase 31 (v1.25.0) | [`plan.md §Phase 31 WS-A`](plan.md), [`tasks.md T31-01–T31-02`](tasks.md) |
| SPEC-165 | Subagent-free cleanup across all 20 `skills/` directories (removal of `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `spawn_subagent` calls, 14 `subagent-guide.md` and 20 `companion-skills.md` files) | Implemented | Phase 31 (v1.25.0) | [`plan.md §Phase 31 WS-B`](plan.md), [`tasks.md T31-03–T31-07`](tasks.md) |
| SPEC-166 | Subagent-free skill validator enforcement in `scripts/validate-skill.sh`, retirement of `scripts/ci-validate-openers.sh`, and CI script/workflow alignment (`skill-lint.yml`, `ci-lint.sh`, `ci-validate.sh`, `ci-test.sh`) | Implemented | Phase 31 (v1.25.0) | [`plan.md §Phase 31 WS-C`](plan.md), [`tasks.md T31-08–T31-09`](tasks.md) |
| SPEC-167 | Phase 31 governance, mode & documentation alignment (`constitution.md`, `decisions.md`, `requirements.md`, `risk-register.md`, `modes/sdd-workflower.yaml`, scoped `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`) | Implemented | Phase 31 (v1.25.0) | [`plan.md §Phase 31 WS-D`](plan.md), [`tasks.md T31-10–T31-11`](tasks.md) |
| SPEC-168 | Phase 31 snapshot (`specs/phases/phase-31/`), PR verification/merge, and `v1.25.0` release | Implemented | Phase 31 (v1.25.0) | [`plan.md §Phase 31 WS-E`](plan.md), [`tasks.md T31-12`](tasks.md) |
| SPEC-169 | Five core SDD spec skills (`sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`) | Implemented | Phase 32 (v1.26.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-03–T32-07, [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-170 | `sdd-governance` skill owning `decisions.md`, `risk-register.md`, and `spec-index.md` | Implemented | Phase 32 (v1.26.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-08, [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-171 | Consolidated `sdd-status` (absorbing `sdd-validate`) and freeze-in-place `sdd-rotate-phase` (7-section `notes.md`) | Implemented | Phase 32 (v1.26.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-09–T32-10, [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-172 | Deprecation and removal of 4 legacy SDD skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) | Implemented | Phase 32 (v1.26.0) | [`phases/phase-32/plan.md`](phases/phase-32/plan.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-11, [`decisions.md DEC-P32-01`](decisions.md) |
| SPEC-173 | Permanent `specs/phases/phase-<NN>/` freeze-in-place layout, `phase-file-examples/` schema & 3-step phase resolution | Implemented | Phase 32 (v1.26.0) | [`constitution.md §2.6`](constitution.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-05–T32-07, T32-10, T32-12, [`decisions.md DEC-P32-02`](decisions.md), [`DEC-P32-03`](decisions.md) |
| SPEC-174 | Mandatory ≤ 1,000-line ceiling on Phase 32+ `specs/phases/phase-<NN>/{plan,tasks}.md` with CI enforcement | Implemented | Phase 32 (v1.26.0) | [`constitution.md §2.6`](constitution.md), [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-05–T32-06, T32-09, T32-14, [`decisions.md DEC-P32-04`](decisions.md) |
| SPEC-175 | SDD spec subagent personas (`sdd-spec-author`, `sdd-phase-planner`, `sdd-spec-validator`) & aligned mode/installers | Implemented | Phase 32 (v1.26.0) | [`phases/phase-32/tasks.md`](phases/phase-32/tasks.md) T32-02, T32-13, [`agent_personas/`](../agent_personas/), [`modes/sdd-workflower.yaml`](../modes/sdd-workflower.yaml), [`decisions.md DEC-P32-05`](decisions.md) |
| SPEC-176 | Branch-per-phase execution (`phase/<NN>-<slug>` / `feature/phase-<NN>`), configurable `--base <branch>`, and `--strategy rebase\|squash\|merge` | Implemented | Phase 33 (v1.27.0) | [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-04, T33-06, [`decisions.md DEC-P33-01`](decisions.md) |
| SPEC-177 | Branch-per-phase conflict-avoidance guardrails & `git worktree` recipes | Implemented | Phase 33 (v1.27.0) | [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-02–T33-04, T33-07, [`decisions.md DEC-P33-03`](decisions.md) |
| SPEC-178 | Branch-name phase inference (Step 1.5) & two-stage `sdd-rotate-phase` closeout (`--stage phase-branch` / `--stage post-merge`) | Implemented | Phase 33 (v1.27.0) | [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-07–T33-08, [`decisions.md DEC-P33-02`](decisions.md) |
| SPEC-179 | Consolidated single `rules/sdd-rules.md` rule file (amending `specs/constitution.md` §2.5) | Implemented | Phase 33 (v1.27.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-02–T33-03, [`decisions.md DEC-P33-04`](decisions.md) |
| SPEC-180 | Unified `skills/git-workflows/` skill (absorbing `quick-commit` and `task-commit`, retiring `quick-commit-agent.md`) | Implemented | Phase 33 (v1.27.0) | [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-04–T33-05, [`decisions.md DEC-P33-05`](decisions.md) |
| SPEC-181 | Installer `--clean` / `-Clean` retired-asset removal (rules, skills, persona) & Phase 32 venv/`$pyExe` fixes | Implemented | Phase 33 (v1.27.0) | [`phases/phase-33/plan.md`](phases/phase-33/plan.md), [`phases/phase-33/tasks.md`](phases/phase-33/tasks.md) T33-09, T33-11, [`decisions.md DEC-P33-06`](decisions.md) |
| SPEC-182 | Narrowed `sdd-phase-planner.md` & unified `sdd-spec-validator.md` (`scope: "status-only"` + Step 1.5; retiring `sdd-status-analyzer.md`) | Implemented | Phase 34 (v1.28.0) | [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-03, [`decisions.md DEC-P34-01`](decisions.md), [`DEC-P34-02`](decisions.md) |
| SPEC-183 | Consolidated language-agnostic `release-preflight-checker.md` (retiring 3 legacy `release-preflight-*.md` personas) | Implemented | Phase 34 (v1.28.0) | [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-04, [`decisions.md DEC-P34-03`](decisions.md) |
| SPEC-184 | Task lifecycle personas (`task-reviewer.md`, `task-verifier.md`, `task-implementer.md`) | Implemented | Phase 34 (v1.28.0) | [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-05–T34-07, [`decisions.md DEC-P34-04`](decisions.md) |
| SPEC-185 | Mode-to-rules consolidation (`C-20`, `D-24`–`D-26` = 95 rules) & canonical `- (Letter-##)` prefix rule format in `rules/sdd-rules.md` | Implemented | Phase 34 (v1.28.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-02, T34-08, [`decisions.md DEC-P34-06`](decisions.md) |
| SPEC-186 | `modes/sdd-workflower.yaml` critical-rules trim, IBM Bob `allowedSubagents:` flat list & mandatory per-workflow subagent delegation | Implemented | Phase 34 (v1.28.0) | [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-02, T34-09, [`decisions.md DEC-P34-05`](decisions.md) |
| SPEC-187 | Installer `--clean` / `-Clean` retired-persona removal (`4` personas) & Phase 34 governance/docs synchronization | Implemented | Phase 34 (v1.28.0) | [`phases/phase-34/plan.md`](phases/phase-34/plan.md), [`phases/phase-34/tasks.md`](phases/phase-34/tasks.md) T34-09–T34-10, T34-13–T34-14, [`decisions.md DEC-P34-05`](decisions.md) |
| SPEC-188 | `skills/task-review/` & `agent_personas/task-reviewer.md` alignment (read-only 5-dimension PR/diff review & phase-PR gate) | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-03, [`decisions.md DEC-P35-01`](decisions.md) |
| SPEC-189 | Merge-only `skills/task-merge/` with lightweight pre-merge guardrails | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-04, [`decisions.md DEC-P35-01`](decisions.md) |
| SPEC-190 | `skills/qa-bash/` & `agent_personas/qa-runner-bash.md` (`bash -n`, `shellcheck`, `shfmt`, `bats`) | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-05, T35-07, [`decisions.md DEC-P35-02`](decisions.md), [`DEC-P35-03`](decisions.md) |
| SPEC-191 | `skills/qa-powershell/` & `agent_personas/qa-runner-powershell.md` (AST parser, `PSScriptAnalyzer`, `Pester` v5) | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-06, T35-08, [`decisions.md DEC-P35-02`](decisions.md), [`DEC-P35-03`](decisions.md) |
| SPEC-192 | Public GitHub default alignment (`github.com/jflopez08/sdd-workflower-agent`) & `scripts/release.sh --dry-run` | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-09, T35-12, [`decisions.md DEC-P35-04`](decisions.md) |
| SPEC-193 | Promoted CI parity gates (`ci-lint.sh`, `ci-validate-personas.sh`, `ci-test.sh` & `.github/workflows/` `pwsh` AST check) | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-02, T35-11, [`decisions.md DEC-P35-05`](decisions.md) |
| SPEC-194 | Phase 35 governance, mode (`23` skills, `17` `allowedSubagents:`), docs/`AGENTS.md` sync & `v1.29.0` release | Implemented | Phase 35 (v1.29.0) | [`phases/phase-35/plan.md`](phases/phase-35/plan.md), [`phases/phase-35/tasks.md`](phases/phase-35/tasks.md) T35-02, T35-10, T35-12, T35-15–T35-16, [`decisions.md DEC-P35-06`](decisions.md) |
| SPEC-195 | Workspace-scoped installation (`--workspace`/`-w` in `install.sh`, `-Workspace` in `install.ps1`) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-09–T36-10, [`decisions.md DEC-P36-01`](decisions.md) |
| SPEC-196 | `--clean`/`-Clean` v1.30.0 migration (`github-cli`, `rules-sdd-workflower/`, `sdd-workflower` mode entry) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-09–T36-10, T36-12, [`decisions.md DEC-P36-04`](decisions.md) |
| SPEC-197 | Apache License 2.0 root `LICENSE` unification (keeping `skills/skill-creator/LICENSE.txt` only) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-02, [`decisions.md DEC-P36-02`](decisions.md) |
| SPEC-198 | `skills/gh-cli-workflows/` rename & `SKILL.md`/`README.md` refactor following `git-workflows` | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-04, T36-06, [`decisions.md DEC-P36-03`](decisions.md) |
| SPEC-199 | `skills/gh-cli-workflows/` companion tooling (`references/` TOCs, `templates/`, `scripts/` + offline tests, `evals/`, `eval-viewer/`) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-05, [`decisions.md DEC-P36-03`](decisions.md) |
| SPEC-200 | `SDD Assistant` / `sdd-assistant-agent` rebrand (`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, workspace-first resolution) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-03, T36-07–T36-08, [`decisions.md DEC-P36-04`](decisions.md) |
| SPEC-201 | `scripts/release.sh` `run_sync --dry-run` propagation (Phase 35 Carryover #1) | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-08, T36-12, [`decisions.md DEC-P36-05`](decisions.md) |
| SPEC-202 | Phase 36 governance, living specs, docs, 6 `AGENTS.md` sync & `v1.30.0` release | Implemented | Phase 36 (v1.30.0) | [`phases/phase-36/plan.md`](phases/phase-36/plan.md), [`phases/phase-36/tasks.md`](phases/phase-36/tasks.md) T36-01, T36-03, T36-11–T36-15, [`decisions.md DEC-P36-06`](decisions.md) |
| SPEC-203 | Built-in `explore`/`general` in `allowedSubagents`, persona-named `spawn_subagent` calls, delegation precedence & CI Check 4 allow-list (`#38`, `#39`) | Implemented | Phase 37 (v1.31.0) | [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-03, [`decisions.md DEC-P37-01`](decisions.md) |
| SPEC-204 | Valid `use_skill(skill_name: ...)` prose-parameter contract in `modes/sdd-assistant.yaml` (`#40`) | Implemented | Phase 37 (v1.31.0) | [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-04, [`decisions.md DEC-P37-01`](decisions.md) |
| SPEC-205 | Canonical rules lookup, installed `.bob/` runtime paths, `release-notes/RELEASE_NOTES.md`, and aligned `release-prepare` / `<base-branch>` handling (`#41`, `#42`, `#43`, `#44`, `#46`) | Implemented | Phase 37 (v1.31.0) | [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-05–T37-06, [`decisions.md DEC-P37-02`](decisions.md), [`DEC-P37-04`](decisions.md) |
| SPEC-206 | Conditional 5th `Skills-Repository Rules` section in `rules/sdd-rules.md` (`95` rules preserved, undefined refs generalized) (`#45`) | Implemented | Phase 37 (v1.31.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-02, T37-07, [`decisions.md DEC-P37-03`](decisions.md) |
| SPEC-207 | Skill taxonomy grouping, `D-15` `none (<reason>)` reporting, workflow-scope precedence, and missing-`specs/` Step 4 fallback (`#47`, `#48`, `#49`, `#50`) | Implemented | Phase 37 (v1.31.0) | [`constitution.md §2.6`](constitution.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-02, T37-05, T37-07, [`decisions.md DEC-P37-04`](decisions.md) |
| SPEC-208 | Surgical `-u`/`--uninstall` (`install.sh`), `-Uninstall`/`-u` (`install.ps1`), and automated uninstall integration test suite (`scripts/tests/test_install_uninstall.sh`) | Implemented | Phase 37 (v1.31.0) | [`constitution.md §1.4`](constitution.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-02, T37-08–T37-10, [`decisions.md DEC-P37-05`](decisions.md) |
| SPEC-209 | Phase 37 governance synchronization (`AGENTS.md`, docs, living specs), GitHub issue lifecycle audit (`#38`–`#50`), and `v1.31.0` release | Implemented | Phase 37 (v1.31.0) | [`phases/phase-37/plan.md`](phases/phase-37/plan.md), [`phases/phase-37/tasks.md`](phases/phase-37/tasks.md) T37-01, T37-11–T37-14, [`decisions.md DEC-P37-06`](decisions.md) |
| SPEC-210 | DRY consolidation of `SUBAGENT DELEGATION` (`C-20`), `NORMATIVE RULES` (context-injection guard & install commands), and `#55` residual ADR (`#55`, `#56`, `#65`, `#66`) | Implemented | Phase 38 (v1.32.0) | [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-04, [`decisions.md DEC-P38-01`](decisions.md) |
| SPEC-211 | Inline 3-tier + meta execution-tier tagging of all 23 `AVAILABLE SKILLS`, count-free `D-25` references, 4-state `D-25` Step 4 preconditions & `C-14` tool update (`#57`, `#58`, `#64`, `#70`) | Implemented | Phase 38 (v1.32.0) | [`constitution.md §2.6`](constitution.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-02–T38-04, T38-08, [`decisions.md DEC-P38-01`](decisions.md), [`DEC-P38-02`](decisions.md) |
| SPEC-212 | Task Execution pre-commit lint handoff (`commit_message`), ordered Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`), and post-gate failure re-open rule (`#62`, `#67`, `#69`) | Implemented | Phase 38 (v1.32.0) | [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-05, T38-07, [`decisions.md DEC-P38-03`](decisions.md) |
| SPEC-213 | Canonical `S-25` non-task branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), compact Shared Stage 0 + landing pointers, `post-merge` closeout & repo-agnostic Two-Phase Release Pipeline (`#59`, `#60`, `#61`) | Implemented | Phase 38 (v1.32.0) | [`constitution.md §2.6`](constitution.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-02–T38-03, T38-06–T38-08, [`decisions.md DEC-P38-03`](decisions.md) |
| SPEC-214 | `agent_personas/` remediation (`git-workflows-runner`, `task-implementer`, `release-preflight-checker`, `sdd-snapshot-agent`, `sdd-phase-planner`, `sdd-spec-validator`) & Portability Correction #3 (`#59`, `#61`, `#67`, `#68`) | Implemented | Phase 38 (v1.32.0) | [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-07, [`decisions.md DEC-P38-03`](decisions.md), [`DEC-P38-05`](decisions.md) |
| SPEC-215 | Universal `<= 1,000`-line ceiling on active/new phases (Option 1 frozen exemption), post-install portability invariant across all 4 asset classes, and `scripts/ci-lint.sh` Pass 3 & Pass 5 enforcement (`#63`) | Implemented | Phase 38 (v1.32.0) | [`constitution.md §2.5`](constitution.md), [`constitution.md §2.6`](constitution.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-02–T38-04, T38-07–T38-09, [`decisions.md DEC-P38-04`](decisions.md), [`DEC-P38-05`](decisions.md) |
| SPEC-216 | Phase 38 governance synchronization (6 `AGENTS.md`, docs, living specs), GitHub issue lifecycle audit (`#55`–`#70`), and `v1.32.0` release | Implemented | Phase 38 (v1.32.0) | [`phases/phase-38/plan.md`](phases/phase-38/plan.md), [`phases/phase-38/tasks.md`](phases/phase-38/tasks.md) T38-01, T38-10–T38-13, [`decisions.md DEC-P38-06`](decisions.md) |
| SPEC-217 | Portable 1-sentence delegation acceptance in `modes/sdd-assistant.yaml` `description:` preserving `DEC-P38-01` source record (`#74`) | Implemented | Phase 39 (v1.33.0) | [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-05, [`decisions.md DEC-P39-01`](decisions.md) |
| SPEC-218 | Workspace+global fallback `sdd-rules.md` installation, `--workspace --uninstall` / `-Workspace -Uninstall` isolation & regression tests (`install.sh`, `install.ps1`, `test_install_uninstall.sh`, `#75`) | Implemented | Phase 39 (v1.33.0) | [`constitution.md §1.4`](constitution.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-02, T39-04–T39-05, T39-07–T39-08, [`decisions.md DEC-P39-01`](decisions.md) |
| SPEC-219 | Amended `C-02` (`--force-with-lease` behind Gate 5 `C-19`, never on `<base-branch>`) & 11-type `S-26` Conventional Commits alignment with CI-wired `test_validate_commit.sh` (`#77`, `#80`) | Implemented | Phase 39 (v1.33.0) | [`constitution.md §7`](constitution.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-02–T39-03, T39-05–T39-06, T39-08, T39-10, [`decisions.md DEC-P39-01`](decisions.md), [`DEC-P39-02`](decisions.md) |
| SPEC-220 | Read-only `sdd-spec-validator` caller-supplied `line_counts` handoff (`#79`), single-source Skills-Repository trigger, always-on `D-08` next to `D-09` (`95` rules preserved) & hardened `T-05`/`T-06` (`#81`) | Implemented | Phase 39 (v1.33.0) | [`constitution.md §2.5`](constitution.md), [`constitution.md §7.6`](constitution.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-02–T39-03, T39-05–T39-06, [`decisions.md DEC-P39-02`](decisions.md) |
| SPEC-221 | Unified 5-runner QA script discovery (`#78`), 13-file `"Phase 32+"` + `plan-snapshot.md` `§2.6` cleanup (`#76`) & source-repo path relabeling across 7+ skill READMEs/references (`#82`) | Implemented | Phase 39 (v1.33.0) | [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-06, T39-08, [`decisions.md DEC-P39-03`](decisions.md) |
| SPEC-222 | DRY cross-platform OS-awareness parity (Linux/macOS + Windows/PowerShell equivalents) across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md` & 16 Unix-command `skills/*/SKILL.md` (`<= 500` lines per `S-23`) | Implemented | Phase 39 (v1.33.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-02–T39-03, T39-05–T39-07, T39-09, [`decisions.md DEC-P39-04`](decisions.md) |
| SPEC-223 | Extended `scripts/ci-lint.sh` Pass 5 scanning installed skill support files (`README.md`, `references/`, `templates/`, `evals/`) blocking `"Phase 32+"` and unguarded source-repo leaks (`#76`, `#82`) | Implemented | Phase 39 (v1.33.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-02, T39-10, [`decisions.md DEC-P39-03`](decisions.md) |
| SPEC-224 | Phase 39 governance synchronization (6 `AGENTS.md`, docs, living specs), GitHub issue lifecycle audit (`#74`–`#82`), and `v1.33.0` release | Implemented | Phase 39 (v1.33.0) | [`phases/phase-39/plan.md`](phases/phase-39/plan.md), [`phases/phase-39/tasks.md`](phases/phase-39/tasks.md) T39-01, T39-11–T39-14, [`decisions.md DEC-P39-06`](decisions.md) |
| SPEC-225 | 18 source-repository rules relocated under `## Skills-Repository Rules (Conditional)` (`40` conditional + `55` always-on = `95` rules preserved), `S-15` aggregator exception + PowerShell parity, 3 `git-workflows` utility scripts upgraded to `set -euo pipefail` & `test_clean_branches.sh` wired into `scripts/ci-test.sh` (`#91`) | Implemented | Phase 40 (v1.34.0) | [`constitution.md §1.2`](constitution.md), [`constitution.md §2.5`](constitution.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-02–T40-03, T40-09–T40-10, [`decisions.md DEC-P40-01`](decisions.md) |
| SPEC-226 | Single canonical 5-step `D-22` `<base-branch>` resolution ladder (explicit → PR `baseRefName` → constitution → `symbolic-ref`/defaults → halt/ask or block) with DRY pointers across `task-reviewer`, `release-preflight-checker`, `git-workflows`, `task-review` & `task-merge` (`#89`) | Implemented | Phase 40 (v1.34.0) | [`constitution.md §6.3`](constitution.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-02–T40-03, T40-06–T40-07, [`decisions.md DEC-P40-01`](decisions.md) |
| SPEC-227 | Owner-selected Option 1: `sdd-spec-validator.md` granted `execute` with explicit OS-aware read-only allow-list (Bash + PowerShell), simplified 6 mode spawns (optional `line_counts`) & `sdd-status/SKILL.md` alignment (`#90`) | Implemented | Phase 40 (v1.34.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-02, T40-04–T40-05, T40-09, [`decisions.md DEC-P40-02`](decisions.md) |
| SPEC-228 | Single task `[x]` ownership: parent orchestrator Stage 3 inline `[x]` + dated `**Task record:**` sync via explicit `C-20` scoped exception on `sdd-tasks`, `task-implementer` Stage 1 `update_task_checkbox` unset, `git-workflows` Step 2 confirmation & `sdd-tasks` Workflow 2 alignment (`#93`) | Implemented | Phase 40 (v1.34.0) | [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-04, T40-06–T40-07, T40-09, [`decisions.md DEC-P40-02`](decisions.md) |
| SPEC-229 | Stage 1 single-owner `CHANGELOG.md` (`release-prepare`), `release-publish` post-publish verification & OS-aware artifact cleanup (removing duplicated format block) & idempotent `scripts/cleanup.sh` (`#87`) | Implemented | Phase 40 (v1.34.0) | [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-04, T40-08, [`decisions.md DEC-P40-03`](decisions.md) |
| SPEC-230 | Repo-agnostic release pipeline: generic `# Changelog` header in `changelog-format.md`, DRY Optional Scripts & Consumer-Repo Fallbacks table (Bash + PowerShell) + `S-04` three-part semver fix & dual-file `release-changelog-validator.md` without `"training knowledge"` fallback (`#88`) | Implemented | Phase 40 (v1.34.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-04–T40-05, T40-08, [`decisions.md DEC-P40-03`](decisions.md) |
| SPEC-231 | Canonical Gate 5/`C-02` section in `merge-strategies.md` + uniform pointers & evals (`#86`), 4 `.bob/rules-sdd-assistant/sdd-rules.md` path fixes + Pass 5 unguarded `rules/sdd-rules.md` regression guard (`#92`) & strict `S-25` with `Scope` column in `branching.md` (`#94`) | Implemented | Phase 40 (v1.34.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-07, T40-10, [`decisions.md DEC-P40-04`](decisions.md) |
| SPEC-232 | Phase 40 constitution amendment (`v1.24` → `v1.25` per `D-21`), governance synchronization (6 `AGENTS.md`, docs, living specs), GitHub issue lifecycle audit (`#86`–`#94`) & `v1.34.0` release | Implemented | Phase 40 (v1.34.0) | [`phases/phase-40/plan.md`](phases/phase-40/plan.md), [`phases/phase-40/tasks.md`](phases/phase-40/tasks.md) T40-01–T40-02, T40-11–T40-14, [`decisions.md DEC-P40-05`](decisions.md), [`DEC-P40-06`](decisions.md) |
| SPEC-233 | Caller-supplied `date` contract on least-privilege `sdd-spec-author` & `sdd-snapshot-agent` (keep `execute` omitted; halt if dated content requested without `date`) (`#98`) and strict single `CHANGELOG.md` writer (`release-prepare` only; removed from `sdd-rotate-phase`, `sdd-snapshot-agent`, `sdd-status --sync`, mode Example 5) (`#99`) | Implemented | Phase 41 (v1.35.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04–T41-05, T41-10, [`decisions.md DEC-P41-01`](decisions.md) |
| SPEC-234 | Publish-only `release-publish` (`VERSION`/clean-tree OS-aware verification, zero `git commit`/`--amend`, post-publish QA delegated to `release-qa-reviewer` under mode) & optional `README.md` `Current Version` row in `release-prepare` (`#100`) | Implemented | Phase 41 (v1.35.0) | [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04, T41-09, [`decisions.md DEC-P41-01`](decisions.md) |
| SPEC-235 | Parent-owned Gates 1–5 with DRY Gate Pre-Approval Handoff & payload-change invalidation (`#101`) and DRY Runner Input Derivation with explicit named inputs (`scope: "pre-merge"`/`"all"`, `run_full_suite: true`) & JSON failure fields (`#104`) | Implemented | Phase 41 (v1.35.0) | [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04, T41-08–T41-10, [`decisions.md DEC-P41-02`](decisions.md) |
| SPEC-236 | OS-aware `D-06` concurrent-phase root deferral pre-check in Task Planning + `defer_root_edits` persona guard on `sdd-spec-author` (`#107`) and single canonical Headless Delegated Execution rule across mode & all 10 delegated skills (`#108`) | Implemented | Phase 41 (v1.35.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04–T41-05, T41-08, T41-10–T41-11, [`decisions.md DEC-P41-02`](decisions.md) |
| SPEC-237 | Unified 5 review dimension titles, lossless verdict mapping (`approve`=all `pass`, `comment`=`NEEDS CHANGES`/incomplete halt, `request-changes`=`BLOCKED`; single table in `review-checklist.md`) (`#102`) and 5-input `task-reviewer`/`task-review` (`paths`, `diff_range`, full-file & no-`specs/` fallback) (`#103`) | Implemented | Phase 41 (v1.35.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04, T41-06, T41-08, [`decisions.md DEC-P41-03`](decisions.md) |
| SPEC-238 | Removal of hardcoded `default: main` in Release Pipeline/Example 4/`D-03`/`branching.md:74` & DRY `D-22` pointers (`#105`, `#110`), plus all-5 `S-25` branch classification in `git-workflows` Workflow 1/`task-merge` & dynamic protected `<base-branch> ∪ {main, master, develop}` (`#106`) | Implemented | Phase 41 (v1.35.0) | [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-03–T41-04, T41-06, T41-08, [`decisions.md DEC-P41-03`](decisions.md) |
| SPEC-239 | Standardized `Validation` block (legacy parse fallback only), `sdd-tasks`-aligned `task-verifier` `suggested_task_record`, DRY `D-25` Step 1.5, standalone `task-implement:117` qualifier & `S-20`–`S-24` relocated conditional (`50` always-on + `45` conditional = `95` unchanged IDs) (`#109`) | Implemented | Phase 41 (v1.35.0) | [`constitution.md §2.5`](constitution.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-02–T41-03, T41-06, T41-11, [`decisions.md DEC-P41-04`](decisions.md) |
| SPEC-240 | `gh-cli-workflows` OS-aware single/multi-issue reading, codebase-grounded ambiguity classification, portable `templates/issue-remediation-plan.md`, `references/issues.md`, `evals/evals.json`, `gh-workflows-runner` `issue_numbers` & `modes/sdd-assistant.yaml` **GitHub Issue-to-Plan** integration | Implemented | Phase 41 (v1.35.0) | [`constitution.md §7.6`](constitution.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-04–T41-05, T41-07, [`decisions.md DEC-P41-05`](decisions.md) |
| SPEC-241 | Phase 41 `specs/constitution.md` amendment (`v1.25` → `v1.26`, §2.5 & §7.6 per `D-21`) and `specs/requirements.md` alignment for `#98`–`#110` & GitHub Issue-to-Plan | Implemented | Phase 41 (v1.35.0) | [`constitution.md`](constitution.md), [`requirements.md`](requirements.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-02, [`decisions.md DEC-P41-06`](decisions.md) |
| SPEC-242 | Phase 41 governance synchronization (6 `AGENTS.md`, docs, living specs), `ci-lint.sh` Pass 5 across `227` files, GitHub issue lifecycle audit (`#98`–`#110`, `13/13` closed with SHAs) & `v1.35.0` release | Implemented | Phase 41 (v1.35.0) | [`phases/phase-41/plan.md`](phases/phase-41/plan.md), [`phases/phase-41/tasks.md`](phases/phase-41/tasks.md) T41-01, T41-12–T41-15, [`decisions.md DEC-P41-07`](decisions.md) |
| SPEC-243 | Split `task-verifier` (`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null` / failing findings) fail-fast & completion criteria (`#116`, zero persona schema churn) and conditional Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase` (`#119`) in `modes/sdd-assistant.yaml` | Implemented | Phase 42 (v1.36.0) | [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-02, T42-07, [`decisions.md DEC-P42-01`](decisions.md) |
| SPEC-244 | Optional `scaffold_next` in `sdd-snapshot-agent.md` (`full`/`post-merge` only, no-overwrite guard, `files_written` reuse, no invented date) (`#118`) and optional/self-discovered `project context` in `release-qa-reviewer.md` (`#120`) | Implemented | Phase 42 (v1.36.0) | [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-03, T42-07, [`decisions.md DEC-P42-02`](decisions.md) |
| SPEC-245 | `D-22` alignment in both `pr-body.md` templates (`git-workflows`, `gh-cli-workflows`), script-level `D-22` fallback in `clean_branches.sh` (remote-only refs, exit `1` `--base` hint, no `specs/constitution.md` parsing, `test_clean_branches.sh`), and aligned `git-workflows-runner.md` (`#117`) | Implemented | Phase 42 (v1.36.0) | [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-03–T42-04, T42-07, [`decisions.md DEC-P42-03`](decisions.md) |
| SPEC-246 | Secondary-doc/template/eval `CHANGELOG.md` single-writer cleanup across `sdd-rotate-phase` and `sdd-status` incl. `evals/train.json`, `commit-patterns.md:122`, and `troubleshooting.md` §9 (retaining `rotation-checklist.md:181` guard) (`#114`), plus `"Architecture & Maintainability"` rename across `skills/task-review/` (`#115`) | Implemented | Phase 42 (v1.36.0) | [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-04–T42-05, T42-07, [`decisions.md DEC-P42-04`](decisions.md) |
| SPEC-247 | Phase 42 governance synchronization (relevant `AGENTS.md`, docs, living specs), `ci-lint.sh` Pass 5 across `227` files, GitHub issue lifecycle audit (`#114`–`#120`, `7/7` closed with SHAs), frozen-history audit & `v1.36.0` release | Implemented | Phase 42 (v1.36.0) | [`phases/phase-42/plan.md`](phases/phase-42/plan.md), [`phases/phase-42/tasks.md`](phases/phase-42/tasks.md) T42-01, T42-06–T42-09, [`decisions.md DEC-P42-05`](decisions.md) |
| SPEC-248 | `rules/sdd-rules.md` header lookup table, conditional boundary & `###` sub-headings (`#136`), bounded `C-20` exception (`#124`*), `D-25` Step 1.5 note (`#125`*), and numeric `T<NN>-<XX>` / `D-03` `T02-01` (`#126`*) | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-02, [`decisions.md DEC-P43-01`](decisions.md) |
| SPEC-249 | `modes/sdd-assistant.yaml` Task Execution pipeline & `C-20` parity (`#124`, `#126`*, `#127`, `#132`, `#133`) | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-03, [`decisions.md DEC-P43-02`](decisions.md) |
| SPEC-250 | `modes/sdd-assistant.yaml` Release Pipeline Gate 5 & phase/rotation order, Purpose wording, Standalone Operations table, Knowledge Capture owners & Examples alignment (`#128`–`#131`, `#134`, `#135`) | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-05, [`decisions.md DEC-P43-03`](decisions.md), [`DEC-P43-04`](decisions.md) |
| SPEC-251 | Cross-persona & cross-skill `D-25` Step 1 explicit `--phase <NN>` notes preserving `task-review`/`task-merge` regex (`#125`) | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-04, T43-06, [`decisions.md DEC-P43-05`](decisions.md) |
| SPEC-252 | Canonical numeric zero-padded `T<NN>-<XX>` unification across persona (`task-verifier.md`) and 6 remaining skills (`19` files, `21` total incl. mode) (`#126`) | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-04, T43-07, [`decisions.md DEC-P43-05`](decisions.md) |
| SPEC-253 | Phase 43 governance sync, full CI (`95` rules, `227` portable files), `#124`–`#136` (`13/13`) lifecycle audit, frozen-history audit & `v1.37.0` release | Implemented | Phase 43 (v1.37.0) | [`phases/phase-43/plan.md`](phases/phase-43/plan.md), [`phases/phase-43/tasks.md`](phases/phase-43/tasks.md) T43-01, T43-08–T43-11, [`decisions.md DEC-P43-06`](decisions.md) |
| SPEC-254 | Agent personas (`gh-workflows-runner`, `sdd-phase-planner`, `task-reviewer`) updates for milestone/`updatedAt`/label summarization, active-phase `Insert-Task` intake, and read-only Dimension 1 closing-keyword audit preserving JSON/headless boundaries (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-02, [`decisions.md DEC-P44-01`](decisions.md), [`DEC-P44-02`](decisions.md), [`DEC-P44-03`](decisions.md), [`DEC-P44-04`](decisions.md) |
| SPEC-255 | Portable stdlib-only read-only Python triage CLI `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, offline fixture tests in `test_gh_scripts.sh`, and `scripts/ci-test.sh` `py_compile` syntax check (`#147`*) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-03, [`decisions.md DEC-P44-01`](decisions.md) |
| SPEC-256 | Unified DRY `skills/gh-cli-workflows/` references (`issues.md`), `templates/{issue-remediation-plan,pr-body}.md`, and `SKILL.md` for milestone ingestion, Issue Form extraction, `status:*`/`type:*` taxonomy, post-merge cleanup, reverse promotion, and `issue_triage_summary.py` (`#138`*–`#143`*, `#147`, `#148`*, `#149`*) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-04, [`decisions.md DEC-P44-01`](decisions.md)–[`DEC-P44-05`](decisions.md) |
| SPEC-257 | Harmonized `## Related Issues` PR closing keywords & `--body-file` parity in `skills/git-workflows/` (`#141`), read-only closing-keyword/multi-task audit in `skills/task-review/` (`#152`, `#149`*), and confirmation-gated post-merge reconciliation in `skills/task-merge/` (`#148`) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-05, T44-06, [`decisions.md DEC-P44-03`](decisions.md) |
| SPEC-258 | SDD lifecycle skill updates: `sdd-plan` (`D-24` budget formula), `sdd-tasks` (`Insert-Task`), `sdd-validation` (`V<NN>-<max+1>` + 6-col `VR-VAL-05`), `sdd-governance` (`DEC-P<NN>-<XX>`), `sdd-status` (`--with-issues`), `sdd-rotate-phase` (closeout audit + carryover pointer), and `release-prepare` (`D-25` Step 2) (`#138`*, `#139`, `#142`*, `#143`*, `#149`*, `#150`*, `#151`*) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-07, T44-08, [`decisions.md DEC-P44-01`](decisions.md), [`DEC-P44-02`](decisions.md), [`DEC-P44-04`](decisions.md), [`DEC-P44-05`](decisions.md) |
| SPEC-259 | `modes/sdd-assistant.yaml` orchestration (`#138`, `#140` + `whenToUse` issue-create/label/assign triggers, `#142`, `#143`, `#149`, `#150`, `#151`) and 5-skill `evals/evals.json` suites + automated `skills/*/evals/*.json` validation in `scripts/ci-test.sh` (`#146`) | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-09, T44-10, [`decisions.md DEC-P44-05`](decisions.md) |
| SPEC-260 | Phase 44 governance sync (`AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, `specs/spec-index.md`), full CI (`95` rules, Pass 5 portable files), `#138`–`#143` & `#146`–`#152` (`13/13`) lifecycle audit, frozen-history audit & `v1.38.0` release | Planned | Phase 44 (v1.38.0) | [`phases/phase-44/plan.md`](phases/phase-44/plan.md), [`phases/phase-44/tasks.md`](phases/phase-44/tasks.md) T44-01, T44-11–T44-14, [`decisions.md DEC-P44-06`](decisions.md) |

---

## Detailed Capability Notes

### SPEC-001: SDD documentation creation and rotation

- **Status:** Superseded (Phase 32, DEC-P32-01)
- **Summary:** Core skill for creating and maintaining the five SDD documents
  (`requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`) and the
  optional governance documents (`decisions.md`, `risk-register.md`, `spec-index.md`).
  Includes the canonical `specs/` layout and phase rotation procedure.
- **Current State:** Superseded in Phase 32 (`v1.26.0`) by `sdd-constitution`,
  `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, and `sdd-governance`.

---

### SPEC-002: Phase snapshot and rotation workflow

- **Status:** Maintained
- **Summary:** Skill that guides the end-of-phase snapshot procedure: copy executed
  tasks/validation/plan into `specs/phases/phase-xx/`, clear root files, update
  CHANGELOG.md, and mark phase complete in `plan.md`.
- **Current State:** Implemented in v1.0.0. Active skill.

---

### SPEC-017: Skill metadata completeness enforcement

- **Status:** Planned (Phase 1, v1.1.0)
- **Summary:** Agent-assisted audit of all SKILL.md files to identify missing or malformed
  required metadata fields, followed by targeted patches.
- **Current State:** Planned. Execution begins in Phase 1 Workstream A (T1-01 through T1-13).
- **Execution State:** [`tasks.md`](tasks.md)

---

### SPEC-018: Automated skill version synchronization

- **Status:** Planned (Phase 1, v1.1.0)
- **Summary:** `scripts/sync-skill-versions.sh` — reads the VERSION file and patches
  `metadata.version` in every SKILL.md. Called by `release-publish` on each release.
- **Current State:** Planned. Execution begins in Phase 1 Workstream B (T1-14 through T1-17).
- **Execution State:** [`tasks.md`](tasks.md), [`plan.md`](plan.md)

---

## Traceability Map

### Living Governance and Scope
- Rules and standards: [`constitution.md`](constitution.md)
- Product and operational scope: [`requirements.md`](requirements.md)
- Multi-phase roadmap: [`plan.md`](plan.md)
- Durable decision history: [`decisions.md`](decisions.md)
- Risk tracking: [`risk-register.md`](risk-register.md)

### Phase Execution & History
- Permanent per-phase `plan.md`, `tasks.md`, `validation.md`, and `notes.md`: [`phases/`](phases/) ([`phases/README.md`](phases/README.md))

---

## Maintenance Rules

Update this file when:

- A new capability area is implemented.
- A planned capability becomes active work.
- A capability is deprecated, deferred, or superseded.
- A new phase introduces a distinct functional area.

This file should remain concise and index-oriented. Detailed design belongs in linked documents.

---

### SPEC-022: Skill-creator consultation for managed skill directories

- **Status:** Maintained
- **Summary:** Any agent or human contributor editing, creating, or enhancing files in the
  managed skill directories must activate the `skill-creator` skill before applying changes.
  This procedural control prevents metadata schema drift in the 23 managed skill directories
  (with a self-referential loop-prevention exception when editing `skills/skill-creator/`
  itself, which is edited directly and validated with `scripts/validate-skill.sh skills/skill-creator`
  plus `skill-quality-checklist.md`). Defined by DEC-007 and codified in
  `constitution.md` §7.5. Enforced at review time via the §6.2 PR checklist item and
  supplemented by automated CI validation (`scripts/validate-skill.sh` Checks 1–10).
- **Current State:** Active procedural rule backed by automated Checks 1–10 in `scripts/validate-skill.sh`.
- **Managed directories (23):**
  `gh-cli-workflows`, `git-workflows`, `qa-bash`, `qa-go`, `qa-powershell`, `qa-python`, `qa-rust`,
  `release-prepare`, `release-publish`, `sdd-constitution`, `sdd-governance`, `sdd-plan`,
  `sdd-requirements`, `sdd-rotate-phase`, `sdd-status`, `sdd-tasks`, `sdd-validation`,
  `skill-creator`, `subagent-creator`, `task-implement`, `task-merge`, `task-review`, `task-verify`

> **Note:** `gh-workflows/`, `github-cli/`, `task-run/`, `release-run/`, `release-notes/`, `sdd-docs/`,
> `sdd-plan-next-phase/`, `sdd-populate-tasks/`, `sdd-validate/`, `quick-commit/`, and
> `task-commit/` are not active skill directories in `skills/` and are no longer managed
> directories.

---

### SPEC-021: Phase 1 v1.1.0 tag release

- **Status:** Planned (Phase 1, v1.1.0)
- **Summary:** Task T1-22 — bump `VERSION` to `1.1.0`, run `sync-skill-versions.sh`, commit,
  tag `v1.1.0`, and publish a GitHub release. This is the final Phase 1 exit gate and proves
  the full release pipeline end-to-end with the sync step included.
- **Current State:** Planned. Follows phase snapshot completion.
- **Execution State:** [`tasks.md T1-22`](tasks.md), [`decisions.md DEC-006`](decisions.md)

---

### SPEC-023: Subagent-creator consultation for `agent_personas/` directory

- **Status:** Maintained
- **Summary:** Any agent or human contributor creating or modifying a custom-agent Markdown (`.md`) file in
  `agent_personas/` must activate the `subagent-creator` skill before applying changes. The
  `agent_personas/` directory is the canonical location for custom-agent Markdown (`.md`) files used by
  skills in this repository that leverage subagents. This procedural control ensures
  personas are well-defined, with correct identity design, system prompts, minimal `groups:`
  selection, `## Output Constraints`, and behavior constraints. Defined by DEC-008 and
  codified in `constitution.md` §7.6.
- **Current State:** Active procedural rule backed by `scripts/ci-validate-personas.sh` and
  `.github/workflows/agent-persona-lint.yml`. The `agent_personas/` directory holds all current
  custom-agent Markdown (`.md`) files; the rule applies whenever any skill introduces a new persona file.
- **Risk coverage:** R-07 in `risk-register.md`.

---

### SPEC-032: New SDD skills (`sdd-validate`, `sdd-plan-next-phase`)

- **Status:** Superseded (Phase 32, DEC-P32-01)
- **Summary:** Two new skills identified during the Phase 4 gap analysis (`specs/new-skill-candidates.md`)
  and delivered in Phase 5:
  - **`sdd-validate`** — validates all SDD documents in a `specs/` folder against the structural
    rules in `specs/constitution.md`; reports missing required sections, gap entries, and policy
    violations in a structured checklist.
  - **`sdd-plan-next-phase`** — guides the user through drafting the next-phase section in
    `specs/plan.md` by reading the current phase's exit status from `specs/tasks.md` and
    `specs/validation.md`, then scaffolding objectives, deliverables, and exit criteria.
- **Current State:** Both skills delivered in Phase 5 (v1.5.0). Each lives in its own
  managed directory with a `references/quick-reference.md` companion file.
- **Scope decision:** DEC-018 records why both skills are scoped to `specs/` path inspection
  and structured scaffolding output rather than acting as general-purpose validators or planners.

---

### SPEC-033: Subagent integration for `sdd-rotate-phase` and `sdd-status`

- **Status:** Superseded (Phase 31, DEC-P31-01; Phase 34, DEC-P34-02)
- **Summary:** Two existing SDD skills upgraded in Phase 5 to issue real `spawn_subagent`
  calls using the agent personas drafted in Phase 3:
  - **`sdd-rotate-phase`** — delegates parallel snapshot file creation to `sdd-snapshot-agent`,
    reducing sequential I/O in the phase-rotation workflow.
  - **`sdd-status`** — delegates large task list progress analysis to `sdd-status-analyzer`,
    returning a structured summary (completed / in-progress / blocked counts).
- **Current State:** Superseded — skill-level `spawn_subagent` delegation and `subagent-guide.md`
  files were retired in Phase 31 (`DEC-P31-01`, subagent-free skills), and `sdd-status-analyzer.md`
  was merged into `sdd-spec-validator.md` (`scope: "status-only"` + Step 1.5) in Phase 34
  (`DEC-P34-02`), with mode-level delegation governed by `modes/sdd-workflower.yaml`
  `allowedSubagents:` (`DEC-P34-05`).
- **Architecture decision:** DEC-017 (superseded by DEC-P31-01 and DEC-P34-02).

---

## Version History

- **v1.0** (Phase 1 baseline): Initial specification index for `sdd-workflower-agent` repository.
- **v1.1** (Phase 1 amendment): Added SPEC-021 (v1.1.0 tag release), documented pyyaml
  venv requirement (DEC-005), and added DEC-006 (phase-1 tag release decision).
- **v1.2** (Phase 1 amendment): Added SPEC-022 (skill-creator consultation for managed skill
  directories), reflecting DEC-007 and `constitution.md` §7.5.
- **v1.3** (Phase 1 amendment): Added SPEC-023 (persona-creator consultation for `agents/`
  directory), reflecting DEC-008 and `constitution.md` §7.6.
- **v1.4** (post-Phase 1): Marked SPEC-012 (`gh-workflows`) as Removed following deletion
  of the `gh-workflows/` directory. Removed `gh-workflows` from the managed directories
  list in SPEC-022.
- **v1.5** (Phase 2 close): Promoted SPEC-017–021 to Implemented (Phase 2 complete, v1.2.0).
  Updated SPEC-019–021 descriptions to reflect delivered artifacts.
- **v1.6** (Phase 3 baseline): Added SPEC-024 (modular scripts, Active), SPEC-025 (skill
  enhancement, Planned), SPEC-026 (agent personas, Planned), SPEC-027 (eval infrastructure,
  Planned), SPEC-028 (new SDD skills, Planned), SPEC-029 (subagent integration, Planned).
- **v1.7** (Phase 4 close): Promoted SPEC-027 to Implemented with expanded scope description.
  Added SPEC-028 (eval-loop reference docs, Implemented), SPEC-029 (per-skill eval runner
  scripts, Implemented), SPEC-030 (shared eval-viewer, Implemented), SPEC-031 (CI eval gate,
  Implemented). Renumbered former SPEC-028/SPEC-029 (Phase 5 planned items) to SPEC-032/SPEC-033.
- **v1.8** (Phase 5 close): Promoted SPEC-032 and SPEC-033 from Planned to Implemented
  (Phase 5 complete, v1.5.0). Updated primary doc links; added detailed notes for both.
  Added DEC-017 (subagent delegation strategy) and DEC-018 (new SDD skill scope boundaries)
  to `decisions.md`.
- **v1.9** (Phase 5/6 baseline): Corrected SPEC-024 (Active → Implemented), SPEC-025
  (Planned → Implemented), SPEC-026 (Planned → Implemented) — all were Phase 3 deliverables
  already shipped. Updated primary doc links for SPEC-027–031 to point at archived phase
  snapshots. Roadmap Overview table updated to reflect Phase 5 Complete and Phase 6 Active.
- **v2.0** (Phase 6 baseline): Replaced placeholder SPEC-034 with SPEC-035, SPEC-036,
  SPEC-037 (release skill enhancements — Planned, Phase 6 v1.6.0). Each maps to the
  three workstreams in `plan.md §Phase 6`.
- **v2.1** (Phase 7 baseline): Added SPEC-038 (CHANGELOG format reference), SPEC-039
  (CHANGELOG validation script), SPEC-040 (release skill eval sets), SPEC-041 (release
  skill eval infrastructure), SPEC-042 (release skill eval reference docs) as Planned
  Phase 7 items. Added SPEC-043 (deferred skill candidate re-evaluation) as a Planned
  Phase 8 item.
- **v2.2** (Phase 8 baseline): Updated SPEC-043 description to reflect subagent persona
  disposition framework (DEC-019). Added SPEC-044 (`sdd-populate-tasks` skill), SPEC-045
  (`sdd-populate-tasks` eval set), SPEC-046 (deferred candidate re-evaluation, Phase 8),
  and SPEC-047 (subagent guide reference docs, Phase 8) as Planned Phase 8 items.
- **v2.3** (Phase 9 baseline): Added SPEC-048 (`quick-commit` SKILL.md rewrite), SPEC-049
  (reference files), SPEC-050 (`validate_commit.py`), SPEC-051 (`quick-commit-agent.yaml`),
  and SPEC-052 (eval infrastructure) as Planned Phase 9 items. Added DEC-021 and DEC-022 to
  `decisions.md`. Added R-08 and R-09 to `risk-register.md`.
- **v2.4** (Phase 9 close, T9-12): Marked SPEC-048–SPEC-052 as Implemented. Updated R-08
  and R-09 validation gates with delivery evidence. Updated R-08 status to Mitigated.
- **v2.5** (Phase 10 close, T10-16): Added SPEC-053 (`go-qa/SKILL.md` rewrite), SPEC-054
  (reference files), SPEC-055 (templates), SPEC-056 (scripts), SPEC-057 (`go-qa-runner`
  persona + eval infrastructure) as Implemented Phase 10 items. Added R-11 and R-12 to
  `risk-register.md`. DEC-023 (`go-qa-runner`) already recorded in `decisions.md`.
- **v2.6** (Phase 11 close, T11-18): Added SPEC-058 (`rust-qa/SKILL.md` rewrite), SPEC-059
  (reference files), SPEC-060 (templates), SPEC-061 (scripts), SPEC-062 (`rust-qa-runner`
  persona + eval infrastructure) as Implemented Phase 11 items. Added R-13 and R-14 to
  `risk-register.md`. DEC-024 (`rust-qa-runner`) recorded in `decisions.md`.
- **v2.7** (Phase 12 close, T12-18): Added SPEC-063 (`python-qa/SKILL.md` rewrite), SPEC-064
  (reference files), SPEC-065 (templates), SPEC-066 (scripts), SPEC-067 (`python-qa-runner`
  persona + eval infrastructure) as Implemented Phase 12 items. Added R-15 and R-16 to
  `risk-register.md`. DEC-025 (`python-qa-runner`) recorded in `decisions.md`.
- **v2.8** (Phase 13 close, T13-18): Added SPEC-068 (`git-workflows/SKILL.md` rewrite),
  SPEC-069 (reference files), SPEC-070 (templates), SPEC-071 (scripts), SPEC-072
  (`git-workflows-runner` + `gh-workflows-runner` personas), SPEC-073 (eval infrastructure),
  SPEC-074 (`quick-commit` integration updates) as Implemented Phase 13 items. DEC-026
  (`git-workflows-runner` / `gh-workflows-runner`) and DEC-027 (`quick-commit` delegation)
  recorded in `decisions.md`.
- **v2.9** (Phase 14 close, T14-15): Marked SPEC-075 (`task-run/SKILL.md` rewrite),
  SPEC-076 (reference files), SPEC-077 (templates), SPEC-078 (persona evaluation, DEC-028,
  T14-09 N/A), and SPEC-079 (eval infrastructure) as Implemented Phase 14 items.
  DEC-028 (`task-run` persona reuse evaluation) recorded in `decisions.md`.
- **v3.0** (Phase 15 close): Marked SPEC-080 (`task-merge/SKILL.md` rewrite), SPEC-081
  (reference files), SPEC-082 (templates), SPEC-083 (persona evaluation, DEC-029), and
  SPEC-084 (eval infrastructure) as Implemented Phase 15 items.
- **v3.1** (Phase 16 close): Marked SPEC-085 (`task-commit/SKILL.md` rewrite), SPEC-086
  (reference files), SPEC-087 (templates), SPEC-088 (persona evaluation, DEC-030), and
  SPEC-089 (eval infrastructure) as Implemented Phase 16 items.
- **v3.2** (Phase 17 close): Marked SPEC-090 (`task-implement/SKILL.md` rewrite), SPEC-091
  (reference files), SPEC-092 (templates), SPEC-093 (persona evaluation, DEC-031), and
  SPEC-094 (eval infrastructure) as Implemented Phase 17 items.
- **v3.3** (Phase 18 close, T18-17): Marked five `task-verify` specs (SKILL.md rewrite,
  reference files, templates, persona evaluation DEC-032, and eval infrastructure) as
  Implemented Phase 18 items. T18-15 recorded as N/A.
- **v3.4** (Phase 19 close, T19-17): Marked SPEC-100 (`sdd-docs/SKILL.md` rewrite),
  SPEC-101 (reference files), SPEC-102 (templates), SPEC-103 (persona evaluation, DEC-033),
  and SPEC-104 (eval infrastructure) as Implemented Phase 19 items.
- **v3.5** (Phase 21 close, T21-17): Marked SPEC-105 (`sdd-plan-next-phase/SKILL.md` update),
  SPEC-106 (reference files), SPEC-107 (templates), SPEC-108 (persona evaluation, DEC-034),
  and SPEC-109 (eval infrastructure) as Implemented Phase 20 items. Marked SPEC-110
  (`sdd-populate-tasks/SKILL.md` update), SPEC-111 (reference files), SPEC-112 (templates),
  SPEC-113 (persona evaluation, DEC-035 N/A), and SPEC-114 (eval infrastructure) as
  Implemented Phase 21 items.
- **v3.6** (Phase 22 close, T22-17): Marked SPEC-115 (`sdd-validate/SKILL.md` update),
  SPEC-116 (reference files), SPEC-117 (templates), SPEC-118 (persona evaluation, DEC-036 N/A),
  and SPEC-119 (eval infrastructure) as Implemented Phase 22 items.
- **v3.7** (Phase 23 close, T23-17): Marked SPEC-120 (`status-sdd` → `sdd-status` rename, DEC-037),
  SPEC-121 (`sdd-status/SKILL.md` update), SPEC-122 (reference files), SPEC-123 (templates),
  and SPEC-124 (persona evaluation DEC-038 N/A and eval infrastructure) as Implemented Phase 23 items.
- **v3.8** (Phase 24 close, T24-20): Marked SPEC-125 (`rotate-phase-sdd` → `sdd-rotate-phase` rename, DEC-039),
  SPEC-126 (`sdd-rotate-phase/SKILL.md` rewrite), SPEC-127 (reference files), SPEC-128 (templates),
  and SPEC-129 (persona evaluation DEC-040 N/A and eval infrastructure) as Implemented Phase 24 items.
  Verified SPEC-002 references `sdd-rotate-phase/`.
- **v3.9** (Phase 25 baseline): Added SPEC-130 (repository rename DEC-041), SPEC-131
  (`agents/` → `agent_personas/` rename DEC-042), SPEC-132 (skills consolidation under
  `skills/`), SPEC-133 (`docs/ARCHITECTURE.md`), SPEC-134 (`modes/sdd-workflower.yaml`),
  and SPEC-135 (deprecation of `task-run` and `release-run`, DEC-043) as Planned Phase 25
  items. Architecture Overview in `plan.md` updated with target post-Phase-25 layout.
- **v4.0** (Phase 25, T25-12): Updated SPEC-023 description and detail notes to reference
  `agent_personas/` directory following the rename decision DEC-042.
- **v4.1** (Phase 26 baseline): Promoted SPEC-130–SPEC-135 (Phase 25 deliverables) to `Implemented`. Added SPEC-136–SPEC-141 (Phase 26 deliverables) as `Planned`.
- **v4.2** (Phase 26, T26-05): Updated document title and introductory description to canonical "sdd-workflower agent for Bob" bundle identity (DEC-044).
- **v4.3** (Phase 28, T28-15): Added SPEC-142 (rule file prefixed naming), SPEC-143 (`uses_subagents` frontmatter field), SPEC-144 (`validate-skill.sh` enforcement), SPEC-145 (opener convention + `ci-validate-openers.sh`), SPEC-146 (skill `README.md` files), SPEC-147 (`sdd-workflower.yaml` agent personas section), SPEC-148 (installer redesign), and SPEC-149 (documentation refresh) as Implemented Phase 28 items.
- **v4.4** (Patch v1.22.2): Added SPEC-150 (`modes/sdd-workflower.yaml` rule file references corrected to numbered filenames) as Implemented.
- **v4.5** (Phase 29 baseline): Registered SPEC-151 (`templates/skills/` and `templates/modes/`) and SPEC-152 (`github-cli`, `persona-creator`, `skill-creator`) as Implemented post-Phase-28 additions on `main`. Added SPEC-153–SPEC-157 (Phase 29 skill template audit, mandatory rules & subagent delegation standardization, `SKILL.md` structure/line-budget alignment, `references/` & `README.md` alignment, and CI/documentation refresh) as Planned Phase 29 (`v1.23.0`) items.
- **v4.6** (Phase 29 close — v1.23.0): Promoted SPEC-153–SPEC-157 from Planned to Implemented. Updated SPEC-022 managed directories list to all 20 active skills (removed stale `release-notes`, `release-run`, `task-run` and documented the `skill-creator` loop-prevention exception).
- **v4.7** (Phase 30 baseline — v1.24.0 target): Registered SPEC-158 (`persona-creator` → `subagent-creator` rename), SPEC-159 (`subagent-creator` alignment with official Bob custom-agent docs), SPEC-160 (13 `agent_personas/*.md` migration to `groups:` + `skill` group & `use_skill(...)` clarification), SPEC-161 (`validate_agent.py` parity, unit tests, `ci-validate-personas.sh`), SPEC-162 (`.github/workflows/agent-persona-lint.yml`), and SPEC-163 (Phase 30 governance/docs refresh & `v1.24.0` release) as Planned Phase 30 items.
- **v4.8** (Phase 30 close — v1.24.0): Promoted SPEC-158–SPEC-163 from Planned to Implemented following completion of `T30-01`–`T30-13` (release bump and notes handled in `T30-14`). Updated SPEC-023 wording from legacy YAML file references to custom-agent Markdown (`.md`) files aligned with `subagent-creator` and automated persona CI checks.
- **v4.9** (Phase 31 baseline — v1.25.0 target): Registered SPEC-164 (subagent-free `templates/skills/`), SPEC-165 (subagent-free cleanup across all 20 `skills/` directories), SPEC-166 (`validate-skill.sh` forbid checks, `ci-validate-openers.sh` retirement, and CI workflow/script alignment), SPEC-167 (Phase 31 governance, mode & documentation alignment), and SPEC-168 (Phase 31 snapshot & `v1.25.0` release) as Planned Phase 31 items.
- **v5.0** (Phase 31 execution — T31-11): Promoted SPEC-164–SPEC-167 to Implemented; moved SPEC-168 to In Progress (for `T31-12` release & snapshot). Annotated SPEC-143, SPEC-144, SPEC-145, and SPEC-154 as `Superseded (Phase 31, DEC-P31-01)`. Updated SPEC-022 check count from Checks 1–13 to Checks 1–10.
- **v5.1** (Phase 31 close — v1.25.0, T31-12): Promoted SPEC-168 from In Progress to Implemented following `v1.25.0` release preparation, changelog validation, and `specs/phases/phase-31/` snapshot archival (PR merge and `v1.25.0` tag follow orchestrator handoff).
- **v5.2** (Phase 32 baseline — v1.26.0 target, T32-01): Registered SPEC-169–SPEC-175 as Planned covering the 5 core SDD spec skills, `sdd-governance`, consolidated `sdd-status` & freeze-in-place `sdd-rotate-phase`, removal of 4 legacy skills, permanent `specs/phases/phase-<NN>/` layout & 3-step resolution, ≤ 1,000-line ceiling with CI enforcement, and SDD spec subagent personas with aligned mode/installers.
- **v5.3** (2026-12-23, Phase 32 — T32-14): Promoted SPEC-169–SPEC-175 from Planned to Implemented. Marked retired legacy SDD specs (`SPEC-001`, `SPEC-032`, `SPEC-044`, `SPEC-045`, `SPEC-100`–`SPEC-119`) as `Superseded (Phase 32, DEC-P32-01)`. Updated top-of-file and Traceability Map links from removed root `specs/tasks.md` / `specs/validation.md` to `phases/`. Updated SPEC-022 managed directory count and list from 20 to 22 active skills.
- **v5.4** (2026-12-24, Phase 33 baseline — v1.27.0 target, T33-01): Registered SPEC-176–SPEC-181 as Planned covering branch-per-phase execution & configurable `--base`/`--strategy`, conflict-avoidance guardrails & `git worktree` recipes, Step 1.5 branch-name phase inference & two-stage `sdd-rotate-phase` closeout, single `rules/sdd-rules.md` consolidation, unified `skills/git-workflows/` skill (retiring `quick-commit`, `task-commit`, `quick-commit-agent.md`), and installer `--clean`/`-Clean` retired-asset removal with Phase 32 venv/`$pyExe` fixes.
- **v5.5** (2026-12-24, Phase 33 — T33-10): Promoted SPEC-176–SPEC-181 from Planned to Implemented. Marked superseded numbered-rule specs (`SPEC-142`, `SPEC-150`) as `Superseded (Phase 33, DEC-P33-04)` and superseded `quick-commit` / `task-commit` / `quick-commit-agent.md` specs (`SPEC-006`, `SPEC-048`–`SPEC-052`, `SPEC-074`, `SPEC-085`–`SPEC-089`) as `Superseded (Phase 33, DEC-P33-05)`. Updated SPEC-022 managed directory count and list from 22 to 20 active skills.
- **v5.6** (2026-12-24, Phase 34 baseline — v1.28.0 target, T34-01): Registered SPEC-182–SPEC-187 as Planned covering narrowed `sdd-phase-planner.md` & unified `sdd-spec-validator.md` (`scope: "status-only"` + Step 1.5; retiring `sdd-status-analyzer.md`), consolidated language-agnostic `release-preflight-checker.md` (retiring 3 legacy `release-preflight-*.md` personas), task lifecycle personas (`task-reviewer.md`, `task-verifier.md`, `task-implementer.md`), mode-to-rules consolidation (`C-20`, `D-24`–`D-26` = 95 rules) & canonical `- (Letter-##)` prefix rule format in `rules/sdd-rules.md`, `modes/sdd-workflower.yaml` critical-rules trim with IBM Bob `allowedSubagents:` flat list & mandatory per-workflow subagent delegation, and installer `--clean`/`-Clean` retired-persona removal (`4` personas) with Phase 34 governance/docs synchronization.
- **v5.7** (2026-12-24, Phase 34 — T34-10): Promoted SPEC-182–SPEC-187 from Planned to Implemented. Annotated superseded persona and mode-section specs (`SPEC-026`, `SPEC-033`, `SPEC-147`) as `Superseded` per Phase 34 (`DEC-P34-02`, `DEC-P34-05`; `SPEC-033` also notes `DEC-P31-01`).
- **v5.8** (2026-12-24, Phase 35 baseline — v1.29.0 target, T35-01): Registered SPEC-188–SPEC-194 as Planned covering `skills/task-review/` & `agent_personas/task-reviewer.md` alignment, merge-only `skills/task-merge/` with lightweight pre-merge guardrails, `skills/qa-bash/` & `agent_personas/qa-runner-bash.md`, `skills/qa-powershell/` & `agent_personas/qa-runner-powershell.md`, public GitHub default alignment (`github.com/jflopez08/sdd-workflower-agent`) & `scripts/release.sh --dry-run`, promoted CI parity gates (`ci-lint.sh`, `ci-validate-personas.sh`, `ci-test.sh` & `.github/workflows/` `pwsh` AST check), and Phase 35 governance, mode (`23` skills, `17` `allowedSubagents:`), docs/`AGENTS.md` sync & `v1.29.0` release.
- **v5.9** (2026-12-24, Phase 35 — T35-12): Promoted `SPEC-188`–`SPEC-194` from Planned to Implemented. Updated `SPEC-022` managed directory count and list from `20` to `23` active skills (adding `qa-bash`, `qa-powershell`, `task-review`). Synchronized `AGENTS.md`, scoped `AGENTS.md` files, `README.md`, `docs/INSTALL.md`, and `docs/ARCHITECTURE.md`.
- **v6.0** (2026-12-24, Phase 36 baseline — v1.30.0 target, T36-01): Registered `SPEC-195`–`SPEC-202` as Planned covering workspace-scoped installation (`--workspace`/`-w` in `install.sh`, `-Workspace` in `install.ps1`), `--clean`/`-Clean` v1.30.0 migration (`github-cli`, `rules-sdd-workflower/`, `sdd-workflower` mode entry), Apache License 2.0 root `LICENSE` unification, `skills/gh-cli-workflows/` rename & companion tooling parity with `git-workflows`, `SDD Assistant` / `sdd-assistant-agent` rebrand (`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`, workspace-first resolution), `scripts/release.sh` `run_sync --dry-run` propagation (Phase 35 Carryover #1), and Phase 36 governance, living specs, docs, 6 `AGENTS.md` sync & `v1.30.0` release.
- **v6.1** (2026-12-24, Phase 36 — T36-11): Promoted `SPEC-195`–`SPEC-202` from Planned to Implemented. Updated `SPEC-022` managed directory list (`github-cli` → `gh-cli-workflows`, 23 active skills). Synced document title/identity to `SDD Assistant` / `sdd-assistant-agent` (`jflopez08/sdd-assistant-agent`) alongside all 6 `AGENTS.md` files, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, `CONTRIBUTING.md`, and `specs/plan.md`.
- **v6.2** (2026-12-25, Phase 37 baseline — v1.31.0 target, T37-01): Registered `SPEC-203`–`SPEC-209` as Planned covering built-in `explore`/`general` in `allowedSubagents`, persona-named `spawn_subagent` calls, delegation precedence & CI Check 4 allow-list (`#38`, `#39`), valid `use_skill(skill_name: ...)` prose-parameter contract (`#40`), canonical rules lookup, `.bob/` runtime paths, `release-notes/RELEASE_NOTES.md` & `<base-branch>` handling (`#41`, `#42`, `#43`, `#44`, `#46`), conditional 5th `Skills-Repository Rules` section in `rules/sdd-rules.md` (`95` rules preserved, undefined refs generalized, `#45`), skill taxonomy grouping, `D-15` `none (<reason>)` reporting, workflow-scope precedence & missing-`specs/` Step 4 fallback (`#47`, `#48`, `#49`, `#50`), surgical `-u`/`--uninstall` (`install.sh`), `-Uninstall`/`-u` (`install.ps1`) & `scripts/tests/test_install_uninstall.sh`, and Phase 37 governance sync, `#38`–`#50` issue lifecycle audit & `v1.31.0` release.
- **v6.3** (2026-12-25, Phase 37 — T37-11): Promoted `SPEC-203`–`SPEC-209` from Planned to Implemented. Synchronized root and scoped `AGENTS.md` files (6 total), `README.md` (keeping `Current Version` at `1.30.0` until `T37-13`), `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section) with the final Phase 37 codebase state (19 `allowedSubagents:` entries = 17 custom + `explore`/`general`, `use_skill(skill_name: ...)` contract, conditional 5th `Skills-Repository Rules` section preserving 95 rules, surgical `--uninstall`/`-u` & `-Uninstall`/`-u`, and `scripts/tests/test_install_uninstall.sh` wired into `ci-test.sh`).
- **v6.4** (2026-12-25, Phase 38 baseline — v1.32.0 target, T38-01): Registered `SPEC-210`–`SPEC-216` as Planned covering DRY consolidation of `SUBAGENT DELEGATION` (`C-20`), `NORMATIVE RULES` (with context-injection guard & install commands) & `#55` residual ADR (`#55`, `#56`, `#65`, `#66`), inline 3-tier + meta execution-tier tagging of all 23 `AVAILABLE SKILLS`, count-free `D-25` references, 4-state `D-25` Step 4 preconditions & `C-14` tool update (`#57`, `#58`, `#64`, `#70`), Task Execution pre-commit lint handoff (`commit_message`), Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`) & gate re-open rule (`#62`, `#67`, `#69`), canonical `S-25` non-task branches, compact Shared Stage 0 + landing pointers, `chore/phase-<NN>-closeout` post-merge & repo-agnostic Two-Phase Release Pipeline (`#59`, `#60`, `#61`), `agent_personas/` remediation & Portability Correction #3 (`#59`, `#61`, `#67`, `#68`), universal `<= 1,000`-line active/new phase ceiling (Option 1 frozen exemption), post-install portability invariant & `scripts/ci-lint.sh` Pass 3/Pass 5 enforcement (`#63`), and Phase 38 governance sync, `#55`–`#70` issue lifecycle audit & `v1.32.0` release.
- **v6.5** (2026-12-25, Phase 38 — T38-10): Promoted `SPEC-210`–`SPEC-216` from Planned to Implemented. Synchronized all 6 `AGENTS.md` files (removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md` (keeping `Current Version` at `1.31.0` until `T38-12`), `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section) with the post-Phase-38 codebase state (DRY mode consolidation, inline 3-tier + meta `AVAILABLE SKILLS`, `S-25` non-task branches, universal `D-24` line cap, 4-state `D-25` Step 4, Task Execution pre-commit lint & Gate 1 → Gate 5 → conditional Gate 2, repo-agnostic Two-Phase Release Pipeline, persona fixes, and `scripts/ci-lint.sh` Passes 1–5 incl. Pass 5 post-install portability scan across 42 runtime assets).
- **v6.6** (2026-12-25, Phase 39 baseline — v1.33.0 target, T39-01): Registered `SPEC-217`–`SPEC-224` as Planned covering portable delegation residual in `modes/sdd-assistant.yaml` `description:` (`#74`), workspace+global fallback `sdd-rules.md` installation & `--workspace --uninstall` isolation (`#75`), amended `C-02` `--force-with-lease` behind Gate 5 & 11-type `S-26` with CI-wired `test_validate_commit.sh` (`#77`, `#80`), read-only `sdd-spec-validator` caller-supplied `line_counts` (`#79`) & single-source Skills-Repository trigger with always-on `D-08` and hardened `T-05`/`T-06` (`#81`), unified 5-runner QA script discovery (`#78`), 13-file `"Phase 32+"` + `plan-snapshot.md` cleanup (`#76`) & source-repo path relabeling (`#82`), DRY cross-platform OS-awareness parity across all 4 installed runtime asset classes, extended `scripts/ci-lint.sh` Pass 5 across installed skill support files, and Phase 39 governance sync, `#74`–`#82` issue lifecycle audit & `v1.33.0` release.
- **v6.7** (2026-12-25, Phase 39 — T39-11): Promoted `SPEC-217`–`SPEC-224` from Planned to Implemented. Synchronized all 6 `AGENTS.md` files, `README.md` (keeping `Current Version` at `1.32.0` until `T39-13`), `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section; keeping Phase 39 Roadmap row `🔵 In Progress` until `T39-14`) with the post-Phase-39 codebase state (`#74`–`#82`, `C-02` `--force-with-lease` behind Gate 5 `C-19`, 11-type `S-26` + CI-wired `test_validate_commit.sh` `24/24`, workspace+global fallback `sdd-rules.md` install & uninstall isolation `74/74`, always-on `D-08` + 22-rule `Skills-Repository Rules (Conditional)` preserving 95 rules, unified 5-runner QA discovery, read-only `sdd-spec-validator` `line_counts` handoff, DRY cross-platform OS-awareness parity, and 3-class `scripts/ci-lint.sh` Pass 5 across 226 files).
- **v6.8** (2026-12-25, Phase 40 baseline — v1.34.0 target, T40-01): Registered `SPEC-225`–`SPEC-232` as Planned covering 18-rule conditional relocation under `## Skills-Repository Rules (Conditional)` (`95` rules preserved), `S-15` aggregator exception + PowerShell parity, 3 `git-workflows` scripts upgraded to `set -euo pipefail` & CI-wired `test_clean_branches.sh` (`#91`), single canonical 5-step `D-22` `<base-branch>` resolution ladder with DRY pointers (`#89`), `sdd-spec-validator.md` Option 1 allow-listed OS-aware `execute` & simplified 6 mode spawns (`#90`), single Stage 3 parent task `[x]` ownership with `C-20` exception on `sdd-tasks` (`#93`), Stage 1 single-owner `CHANGELOG.md` & idempotent `scripts/cleanup.sh` (`#87`), repo-agnostic release pipeline with dual-file `release-changelog-validator.md` (`#88`), canonical Gate 5/`C-02` `merge-strategies.md` & evals (`#86`), 4 `.bob/rules-sdd-assistant/sdd-rules.md` fixes + Pass 5 regression guard (`#92`), strict `S-25` with `Scope` column in `branching.md` (`#94`), and Phase 40 `constitution.md` v1.25 amendment, governance sync, `#86`–`#94` audit & `v1.34.0` release.
- **v6.9** (2026-12-25, Phase 40 — T40-11): Promoted `SPEC-225`–`SPEC-232` from Planned to Implemented. Synchronized all 6 `AGENTS.md` files, `README.md` (keeping `Current Version` at `1.33.0` until `T40-13`), `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section only; keeping Phase 40 Roadmap row `🔵 In Progress` until `T40-14`) with the post-Phase-40 codebase state (`#86`–`#94`, `constitution.md` `v1.25`, `55` always-on + `40` conditional rules = `95`, `S-15` aggregator/PowerShell parity, canonical 5-step `D-22`, `sdd-spec-validator` allow-listed OS-aware `execute` & simplified 6 mode spawns, Stage 3 parent `[x]` `C-20` exception, Stage 1 `CHANGELOG.md` ownership & dual-file `release-changelog-validator`, idempotent `scripts/cleanup.sh`, canonical Gate 5/`C-02` `merge-strategies.md`, `branching.md` `Scope` column, Pass 5 unguarded `rules/sdd-rules.md` guard across `226` files, and `test_clean_branches.sh` `10/10` wired into `scripts/ci-test.sh`).
- **v6.10** (2026-12-29, Phase 41 baseline — v1.35.0 target, T41-01): Registered `SPEC-233`–`SPEC-242` as Planned covering caller-supplied `date` on `sdd-spec-author`/`sdd-snapshot-agent` (`#98`), strict single `CHANGELOG.md` writer (`release-prepare` only, `#99`), publish-only `release-publish` with OS-aware verify & delegated post-publish QA (`#100`), parent-owned Gates 1–5 Gate Pre-Approval Handoff (`#101`), DRY Runner Input Derivation & JSON failure fields (`#104`), OS-aware `D-06` concurrency pre-check + `defer_root_edits` guard (`#107`), single canonical Headless Delegated Execution rule across 10 delegated skills (`#108`), unified 5 review dimension titles & lossless verdict mapping (`#102`), 5-input `task-reviewer`/`task-review` (`paths`, `diff_range`, `#103`), DRY `D-22` alignment & removed `default: main` (`#105`, `#110`), all-5 `S-25` branch families & dynamic protected `<base-branch> ∪ {main, master, develop}` (`#106`), standardized `Validation` block / `task-verifier` `suggested_task_record` / `D-25` Step 1.5 / conditional `S-20`–`S-24` (`50/45 = 95`, `#109`), `gh-cli-workflows` single/multi-issue reading, ambiguity classification & `templates/issue-remediation-plan.md` + `gh-workflows-runner` `issue_numbers` + mode **GitHub Issue-to-Plan** integration, Phase 41 `constitution.md` v1.26 amendment, governance sync, Pass 5 across `227` files, `#98`–`#110` lifecycle audit & `v1.35.0` release.
- **v6.11** (2026-12-29, Phase 41 — T41-12): Promoted `SPEC-233`–`SPEC-242` from Planned to Implemented. Synchronized all 6 `AGENTS.md` files, `README.md` (keeping `Current Version` at `1.34.0` until `T41-14`), `CONTRIBUTING.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section only; keeping Phase 41 Roadmap row `🔵 In Progress` until `T41-15`) with the post-Phase-41 codebase state (`#98`–`#110`, `constitution.md` `v1.26`, `50 always-on` + `45 conditional` = `95` unchanged rule IDs with `S-20`–`S-24` conditional & `S-22` advisory, `T-10` `Validation block`, `D-03` `(resolved per D-22)`, DRY **Gate Pre-Approval Handoff** / **Runner Input Derivation** / **Headless Delegated Execution**, caller-supplied `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns, OS-aware `D-06` concurrency pre-check & `defer_root_edits`, zero hardcoded `default: main` in Release Pipeline, 5-input Code Review & lossless verdict mapping, **GitHub Issue-to-Plan** workflow with `gh-cli-workflows` `templates/issue-remediation-plan.md` & `gh-workflows-runner` `issue_numbers`, sole `CHANGELOG.md` writer `release-prepare`, verify-only `release-publish`, and `ci-lint.sh` Pass 5 across `227` files = `42` primary runtime + `185` skill support).
- **v6.12** (2026-12-29, Phase 42 baseline — v1.36.0 target, T42-01): Registered `SPEC-243`–`SPEC-247` as Planned covering split `task-verifier` vs. `qa-runner-*` fail-fast/completion criteria (`#116`) and conditional Gate 5 (`C-19`) paired with Gate 3 (`C-17`) for `--strategy rebase` (`#119`) in `modes/sdd-assistant.yaml`, optional `scaffold_next` in `sdd-snapshot-agent.md` (`#118`) and optional/self-discovered `project context` in `release-qa-reviewer.md` (`#120`), `D-22` alignment in both `pr-body.md` templates, script-level `D-22` fallback in `clean_branches.sh` (`#117`) and `git-workflows-runner.md`, secondary-doc/template/eval `CHANGELOG.md` cleanup incl. `evals/train.json`, `commit-patterns.md:122`, and `troubleshooting.md` §9 (`#114`), `"Architecture & Maintainability"` rename in `skills/task-review/` (`#115`), Phase 42 governance sync, Pass 5 across `227` files, `#114`–`#120` lifecycle audit & `v1.36.0` release.
- **v6.13** (2026-12-29, Phase 42 — T42-06): Promoted `SPEC-243`–`SPEC-247` from Planned to Implemented. Synchronized `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md` (keeping `Current Version` at `1.35.0` until `T42-08`), `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section only; keeping Phase 42 Roadmap row `🔵 In Progress` until `T42-09`) with the post-Phase-42 codebase state (`test_clean_branches.sh` `14/14`, `clean_branches.sh` script-level `D-22` fallback, `D-22` `pr-body.md` templates, `sdd-snapshot-agent` optional `scaffold_next`, `release-qa-reviewer` optional/self-discovered `project context`, `modes/sdd-assistant.yaml` split `task-verifier`/`qa-runner-*` fail-fast & conditional Gate 5 `C-19` for `--strategy rebase`, and `task-review` `"Architecture & Maintainability"` rename). Audited `rules/AGENTS.md`, `specs/AGENTS.md`, and `docs/INSTALL.md` with no changes needed.
- **v6.14** (2026-12-29, Phase 43 baseline — v1.37.0 target, T43-01): Registered `SPEC-248`–`SPEC-253` as Planned covering `rules/sdd-rules.md` header lookup table, `D-08`/`D-09` vs. `D-01`/`D-02` boundary & `###` conditional sub-headings (`#136`), bounded `C-20` exception (`#124`*), `D-25` Step 1.5 explicit `--phase <NN>` note (`#125`*), and numeric `T<NN>-<XX>` / `D-03` `T02-01` (`#126`*), `modes/sdd-assistant.yaml` Task Execution pipeline contracts (`#124`, `#126`*, `#127`, `#132`, `#133`), Release Pipeline conditional Gate 5 `C-19` & optional `phase`/ordering (`#130`, `#131`), Purpose wording (`#135`), Standalone Operations 5-row dispatch table (`#128`), Knowledge Capture owners (`#129`) & Examples 1/2/4 alignment (`#134`), minimal 4-file `D-25` Step 1 persona/skill notes preserving `task-review`/`task-merge` regex (`#125`), full 21-file numeric zero-padded `T<NN>-<XX>` unification (`#126`), Phase 43 governance sync, full CI (`95` rules, `227` portable files), `#124`–`#136` (`13/13`) lifecycle audit, frozen-history audit & `v1.37.0` release.
- **v6.15** (2026-12-29, Phase 43 — T43-08): Promoted `SPEC-248`–`SPEC-253` from Planned to Implemented (`6/6`). Synchronized `AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md` (keeping `Current Version` at `1.36.0` until `T43-10`), `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, and `specs/plan.md` (`Architecture Overview` section only; keeping Phase 43 Roadmap row `🔵 In Progress` until `T43-11`) with the post-Phase-43 codebase state (`rules/sdd-rules.md` `155` lines with 4-row prefix lookup table, `D-08`/`D-09` vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary, 3 `###` conditional sub-headings, bounded `C-20`, `D-25` Step 1.5 explicit `--phase <NN>`, and numeric `T<NN>-<XX>` / `D-03` `T02-01`; `modes/sdd-assistant.yaml` `874` lines with bounded `C-20`, numeric `T03-01`, `--no-pr`/`--base` Inputs & Stage 5 `diff_range`, Stage 3 `scope: "commit-lint"` Gate 1 block, Stage 2 `run_full_suite: false` + `qa-runner-*` fallback, 5-row `STANDALONE OPERATIONS` quick-dispatch table, Knowledge Capture owners incl. `D-21` & OS-aware `sdd-rules.md` sync, Release Stage 2 conditional Gate 5 `C-19` for `--strategy rebase`, optional `phase`/active-frozen-no-`specs/` prerequisites & conflict-free orderings, `Abbreviated walkthroughs` banner + Examples 1/2/4, Bootstrap/Release Purpose wording; `sdd-snapshot-agent`/`sdd-spec-validator`/`sdd-rotate-phase`/`sdd-plan` `D-25` Step 1/1.5 `--phase <NN>` notes; and `task-verifier.md` + 6-skill canonical numeric `T<NN>-<XX>` unification). Audited `scripts/AGENTS.md`, `specs/AGENTS.md`, and `docs/INSTALL.md` with no changes needed.
- **v6.16** (2026-12-29, Phase 44 baseline — v1.38.0 target, T44-01): Registered `SPEC-254`–`SPEC-260` as Planned covering updated personas (`gh-workflows-runner`, `sdd-phase-planner`, `task-reviewer`) preserving read-only/JSON boundaries (`#138`*, `#140`*, `#142`*, `#150`*, `#152`*), portable stdlib-only `skills/gh-cli-workflows/scripts/issue_triage_summary.py` with offline fixture tests and `ci-test.sh` `py_compile` syntax check (`#147`*), unified DRY `skills/gh-cli-workflows/` references/templates/`SKILL.md` (`#138`*–`#143`*, `#147`, `#148`*, `#149`*), harmonized `## Related Issues` PR closing keywords & `--body-file` parity in `git-workflows` (`#141`), read-only `task-review` closing-keyword/multi-task audit (`#152`, `#149`*) & confirmation-gated `task-merge` post-merge reconciliation (`#148`), SDD lifecycle skill updates (`sdd-plan`, `sdd-tasks` `Insert-Task`, `sdd-validation` `V<NN>-<max+1>` + 6-col `VR-VAL-05`, `sdd-governance` `DEC-P<NN>-<XX>`, `sdd-status` `--with-issues`, `sdd-rotate-phase` closeout audit & carryover pointer, `release-prepare` `D-25` Step 2), `modes/sdd-assistant.yaml` orchestration incl. `whenToUse` issue-create/label/assign triggers (`#138`, `#140`, `#142`, `#143`, `#149`–`#151`), 5-skill `evals/evals.json` suites + automated `scripts/ci-test.sh` JSON/schema validation (`#146`), and Phase 44 governance sync, full CI (`95` rules, Pass 5 portable files), `#138`–`#143` & `#146`–`#152` (`13/13`) lifecycle audit, frozen-history audit & `v1.38.0` release.
