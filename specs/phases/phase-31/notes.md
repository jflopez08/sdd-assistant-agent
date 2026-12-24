# Phase 31 Notes — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

> Snapshot created at phase close: 2026-12-23.

## Summary

Phase 31 decoupled all 20 skills under `skills/` from subagent delegation and companion-skill boilerplate so that every skill executes inline as a self-contained procedural workflow — aligning with official IBM Bob Skills and Custom Agents documentation. It removed `metadata.uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, bold mandatory subagent-offload rows in `## ⚠️ Mandatory Rules`, all 14 `skills/*/references/subagent-guide.md` files, all 20 `skills/*/references/companion-skills.md` files, and their 4 `templates/skills/` counterparts; updated `scripts/validate-skill.sh` (Checks 1–10) to enforce the subagent-free contract uniformly across all 20 `SKILL.md` files with zero exemptions; retired `scripts/ci-validate-openers.sh`; aligned `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-test.sh`, and `modes/sdd-workflower.yaml` while preserving `agent_personas/*.md` and `scripts/ci-validate-personas.sh`; refreshed governance (`specs/constitution.md` v1.15) and documentation; and prepared release `v1.25.0`. The phase comprised 12 tasks (`T31-01` through `T31-12`) across 5 workstreams (A through E).

## Key Deliverables by Workstream

- **Workstream A — Update `templates/skills/` (`T31-01`, `T31-02`):** Deleted `templates/skills/references/subagent-guide.md`, `subagent-guide.md.doc.md`, `companion-skills.md`, and `companion-skills.md.doc.md`. Updated all 4 `SKILL*.md` templates and `.doc.md` guides, `skill-quality-checklist.md*`, `README.md`, `references/troubleshooting.md*`, and `references/cross-skill-map.md*` to remove `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `spawn_subagent` examples, and obsolete reference links.
- **Workstream B — Clean All 20 `skills/` Directories (`T31-03`–`T31-07`):** Recorded `DEC-P31-01` through `DEC-P31-04` in `specs/decisions.md`. Deleted all 14 `skills/*/references/subagent-guide.md` files and all 20 `skills/*/references/companion-skills.md` files (34 files total). Updated `skills/skill-creator/` first (per the `constitution.md` §7.5 loop-prevention exception), then cleaned the 6 SDD lifecycle skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`), the 7 QA/release/verification skills (`go-qa`, `python-qa`, `rust-qa`, `quick-commit`, `release-prepare`, `release-publish`, `task-verify`), and the 6 remaining skills (`github-cli`, `git-workflows`, `subagent-creator`, `task-commit`, `task-implement`, `task-merge`). Kept `skills/subagent-creator/references/tooling-and-evals.md` as the sole home for Bob's built-in tool catalogue (including `spawn_subagent`) per `DEC-P31-03`. All 20 `SKILL.md` files stay ≤ 500 lines (max: 428 lines — `github-cli`).
- **Workstream C — Adapt `scripts/` & `.github/workflows/` Validation Gates (`T31-08`, `T31-09`):** Updated `scripts/validate-skill.sh` (Checks 1–10) to reject `metadata.uses_subagents`, `references/subagent-guide.md`, `references/companion-skills.md`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and `spawn_subagent` uniformly across all 20 `SKILL.md` files with zero exemptions. Retired and deleted `scripts/ci-validate-openers.sh` per `DEC-P31-02`. Updated `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh`; confirmed `scripts/ci-validate-personas.sh` and all 13 `agent_personas/*.md` files remain unaffected and pass.
- **Workstream D — Adapt `specs/`, Governance, Mode & Documentation (`T31-10`, `T31-11`):** Updated `specs/constitution.md` (v1.15), `modes/sdd-workflower.yaml` (removing the `uses_subagents` inspection clause per `DEC-P31-04` while keeping mode-level awareness of `agent_personas/`), and scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`). Refreshed `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md` (`SPEC-164`–`SPEC-167` promoted to `Implemented`; `SPEC-143`, `SPEC-144`, `SPEC-145`, `SPEC-154` marked `Superseded`; `SPEC-022` updated to Checks 1–10), and `specs/risk-register.md` (`R-23` closed/superseded; `R-30`–`R-33` mitigated with `V-R30`–`V-R33` evidence).
- **Workstream E — Pull Request, Release Rotation & `v1.25.0` Tag (`T31-12`):** Bumped `VERSION` to `1.25.0`, synchronized all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`, updated and validated `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (including explicit `R-34` `--clean` reinstall / stale reference removal note), promoted `SPEC-168` to `Implemented`, marked `R-34` mitigated (`V-R34` PASS), marked Phase 31 `✅ Complete` across `specs/plan.md`, `specs/tasks.md`, and `specs/validation.md`, archived frozen snapshot to `specs/phases/phase-31/`, and updated `specs/phases/README.md`. Phase 31 PR opening, CI verification (`skill-lint.yml`, `agent-persona-lint.yml`), merge to `main`, annotated tag `v1.25.0`, and `.github/workflows/release.yml` publication follow orchestrator handoff.

## Decisions Recorded

- **`DEC-P31-01` (Subagent-Free Skill Architecture):** Superseded `DEC-017`, `DEC-P29-01`, the subagent/companion portions of `DEC-P29-02`, and Phase 27–28 `subagent-guide.md` / `companion-skills.md` conventions. Universal structural invariants (`## Operating Assumptions`, `## ⚠️ Mandatory Rules` with `ask_followup_question`, ≤ 500-line cap, `README.md`, `references/troubleshooting.md`, `## Contents` TOCs) remain active. Custom agents under `agent_personas/*.md` remain independently invocable (`ASSUMPTION-P31-01`), and brief inline sibling-skill cross-references remain permitted (`ASSUMPTION-P31-02`).
- **`DEC-P31-02` (Retire `scripts/ci-validate-openers.sh`):** Resolved `DEC-NEEDED-P31-01` by deleting `scripts/ci-validate-openers.sh` and removing its workflow/documentation references rather than keeping a no-op stub.
- **`DEC-P31-03` (Uniform Zero-Exemption `spawn_subagent` Prohibition):** Resolved `DEC-NEEDED-P31-02` by keeping Bob's tool-catalogue listing (including `spawn_subagent`) exclusively in `skills/subagent-creator/references/tooling-and-evals.md` so `scripts/validate-skill.sh` enforces the prohibition uniformly across all 20 `SKILL.md` files with zero exemptions.
- **`DEC-P31-04` (Remove `uses_subagents` Clause from `modes/sdd-workflower.yaml`):** Resolved `DEC-NEEDED-P31-03` by removing the `uses_subagents` metadata inspection clause while preserving mode-level awareness of `agent_personas/` and `~/.bob/agents`.

## Deviations

- **Pre-merge handoff for PR/tag steps in `T31-12`:** Matching the Phase 30 precedent, local release preparation, snapshot archival, and the full validation sweep are completed prior to committing and opening the PR; remote PR creation, CI verification, merge to `main`, `v1.25.0` tag push, and `.github/workflows/release.yml` publication follow orchestrator handoff.
- **No planned tasks were dropped:** All 12 tasks (`T31-01` through `T31-12`) completed their local execution scopes cleanly.

## Lessons Learned

### What Went Well

- Locking `DEC-P31-01`–`DEC-P31-04` upfront (`T31-03`) eliminated ambiguity across template cleanup, all 20 skills, validator enforcement, and mode configuration.
- Keeping the `spawn_subagent` prohibition zero-exemption (`DEC-P31-03`) simplified `scripts/validate-skill.sh` to Checks 1–10 while preserving accurate Bob tool documentation in `skills/subagent-creator/references/tooling-and-evals.md`.
- Cleaning `templates/skills/` and `skills/skill-creator/` before the remaining 19 skills ensured authoring guidance matched the validator contract immediately.
- Removing delegation boilerplate substantially reduced `SKILL.md` line counts (max dropped from 456 lines in v1.24.0 to 428 lines in v1.25.0 — `github-cli`).

### What Could Improve

- Legacy `evals/evals.json` assertions in 6 skills (`sdd-rotate-phase`, `sdd-status`, `task-verify`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`) still contain pre-Phase-31 subagent/companion phrasing and were deferred out of `T31-05`/`T31-06` scope; updating eval fixtures alongside skill contract changes should be scoped explicitly in future phases.
- Running a targeted check for historical `persona-creator` wording in active risk entries (e.g., `R-07`) keeps older governance rows crisp.

### Technical Insights

- IBM Bob's native separation — self-contained procedural `skills/` and independently invocable `agent_personas/` that call `use_skill("<skill-name>")` — avoids bidirectional coupling and reduces drift across `SKILL.md`, reference guides, and agent definitions.
- Replacing presence checks with explicit forbid checks in `scripts/validate-skill.sh` prevents regressions from older templates or copy-pasted skill sections.

## Metrics

- Tasks completed: 12 (`T31-01` through `T31-12`)
- Workstreams: 5 (A, B, C, D, E)
- Files deleted: 39 total — 14 `skills/*/references/subagent-guide.md`, 20 `skills/*/references/companion-skills.md`, 4 `templates/skills/references/{subagent-guide,companion-skills}.md*`, and `scripts/ci-validate-openers.sh`
- Skills: 20 (all synchronized to `metadata.version: "1.25.0"`; 20/20 pass `validate-skill.sh` Checks 1–10 with zero exemptions; max `SKILL.md` length 428 lines — `github-cli`; total 5,248 lines across all 20 `SKILL.md` files)
- Reference files: 101 across `skills/*/references/*.md` (down from 135 in v1.24.0 after removing 34 obsolete guides)
- Agent personas: 13 (`agent_personas/*.md`, excluding `AGENTS.md`): unaffected; 13/13 pass `scripts/ci-validate-personas.sh` (parity PASS, schema 13/13, skill-group 13/13, 21/21 unit tests OK)
- Decisions recorded: 4 (`DEC-P31-01`, `DEC-P31-02`, `DEC-P31-03`, `DEC-P31-04`)
- Specs promoted to `Implemented`: `SPEC-164` through `SPEC-168` (`SPEC-143`, `SPEC-144`, `SPEC-145`, `SPEC-154` marked `Superseded`)
- Risks closed/mitigated: `R-23` closed/superseded; `R-30` through `R-34` mitigated (with `V-R30`–`V-R34` evidence)

## Follow-ups for Phase 32

- **Update legacy `evals/evals.json` assertions:** Refresh pre-Phase-31 subagent/companion assertions in `skills/sdd-rotate-phase/evals/evals.json`, `skills/sdd-status/evals/evals.json`, `skills/task-verify/evals/evals.json`, `skills/sdd-docs/evals/evals.json`, `skills/sdd-plan-next-phase/evals/evals.json`, and `skills/sdd-populate-tasks/evals/evals.json` to assert inline execution instead of `spawn_subagent` / `companion-skills`.
- **Clean up historical `R-07` `persona-creator` wording:** Review `specs/risk-register.md` row/section `R-07` to update legacy `agents/` and `persona-creator` phrasing if desired while retaining traceability to `DEC-008`.
- **Carried forward from Phase 30 (as still applicable):** Tighten JSON wording in `agent_personas/release-qa-reviewer.md` and `agent_personas/release-changelog-validator.md` `description:` fields; update legacy `## Canonical output schema` example lines in `skills/subagent-creator/references/schemas.md` (lines 117, 119); decide whether `release-qa-reviewer` should remain standalone/manual; and check deferred cleanup items (`skills/*/scripts/validate_skill.py` `REPO_ROOT`, `skills/git-workflows/reference/`, `templates/skills/` upstream wording, mode registry / `AGENTS.md` freshness checks).
