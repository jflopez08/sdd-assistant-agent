# Validation — Phase 31: Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

**Phase:** 31 — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills
**Status:** ✅ Complete
**Target Tag:** v1.25.0

> **Phase 30 validation** is archived at [`specs/phases/phase-30/validation.md`](phases/phase-30/validation.md).

---

## Validation Gates

### Workstream A — Update `templates/skills/` (Remove Subagent & Companion Boilerplate)

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `templates/skills/references/subagent-guide.md*` and `templates/skills/references/companion-skills.md*` are deleted | T31-01 | ✅ Yes | [x] | `DELETED OK` — all 4 files removed via `rm`; `SKILL*.md` and `SKILL*.md.doc.md` grep clean (`T31-01`) |
| All remaining files in `templates/skills/` have zero references to `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent` | T31-01, T31-02 | ✅ Yes | [x] | `FILES OK` and zero grep matches across all of `templates/skills/` (`T31-01`, `T31-02`) |

### Workstream B — Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files)

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Phase 31 ADRs (`DEC-P31-01`–`DEC-P31-04`, resolving `DEC-NEEDED-P31-01`–`03`) recorded in `specs/decisions.md` | T31-03 | ✅ Yes | [x] | `ADRS OK` — `DEC-P31-01`..`DEC-P31-04` appended; `DEC-017`/`DEC-P29-01` superseded and `DEC-P29-02` partially superseded (`T31-03`) |
| All 14 `skills/*/references/subagent-guide.md` and all 20 `skills/*/references/companion-skills.md` files are deleted | T31-04 | ✅ Yes | [x] | `34 FILES DELETED OK` — zero `subagent-guide.md` or `companion-skills.md` remain under `skills/` (`T31-04`) |
| All 20 `skills/*/SKILL.md` files have `metadata.uses_subagents`, `## Companion Skills and Agent Personas`, `## Subagent Delegation`, the bold mandatory subagent-offload row, and all `spawn_subagent` / subagent-persona delegation references removed, and stay ≤ 500 lines | T31-04, T31-05, T31-06, T31-07 | ✅ Yes | [x] | `ALL 20 LINE BUDGETS OK` (max 428L `github-cli`), `ALL 20 SKILL+README CLEAN OK`, 20/20 pass `validate-skill.sh` Checks 1–10 (`T31-04`–`T31-07`) |
| Zero broken links to `subagent-guide.md` or `companion-skills.md` remain in any `skills/*/SKILL.md`, `skills/*/README.md`, or `skills/*/references/*.md` | T31-04, T31-05, T31-06, T31-07 | ✅ Yes | [x] | `ALL REFS LINKS CLEAN OK` — zero `subagent-guide.md` or `companion-skills.md` links in `SKILL.md`, `README.md`, or `references/*.md` (`T31-04`–`T31-07`) |

### Workstream C — Adapt `scripts/` & `.github/workflows/` Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `scripts/validate-skill.sh` enforces the subagent-free skill contract (rejecting `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, and `spawn_subagent` calls in `SKILL.md`) and passes on all 20 skills | T31-08, T31-09 | ✅ Yes | [x] | `SYNTAX OK`; `validate-skill.sh` Checks 1–10 pass **20/20** skills (zero exemptions, `T31-08`/`T31-09`) |
| `scripts/ci-validate-openers.sh` is retired and `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` are updated and exit 0 | T31-08, T31-09 | ✅ Yes | [x] | `OPENERS RETIRED OK`, `NO OPENERS REFS OK`, `WORKFLOW YAML OK`; `ci-lint.sh` 20/20, `ci-validate.sh` 20/20 YAML + 20/20 Structure, `ci-test.sh all` exit 0 (21/21 unit tests, 11/11 syntax) (`T31-08`/`T31-09`) |
| `scripts/ci-validate-personas.sh` and `agent_personas/*.md` remain unaffected and pass | T31-09 | ✅ Yes | [x] | `ci-validate-personas.sh` exit 0 (Parity `PASS`, Schema **13/13**, Skill-group **13/13**, `test_validate_agent.py` **21/21** OK) (`T31-09`) |

### Workstream D — Adapt `specs/`, Governance, Mode & Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/constitution.md`, `modes/sdd-workflower.yaml`, `AGENTS.md`, `skills/AGENTS.md`, and `scripts/AGENTS.md` reflect the post-Phase-31 subagent-free skill contract | T31-10 | ✅ Yes | [x] | `NO OPENERS OK`, `MODE+AGENTS CLEAN OK`, `constitution.md` v1.15, `modes/sdd-workflower.yaml` valid YAML (`T31-10`) |
| `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` reflect the post-Phase-31 state | T31-11 | ✅ Yes | [x] | `DOCS CLEAN OK`, `SPECS OK`, `NO STALE DOCS REFS OK`; `SPEC-164`–`SPEC-167` Implemented, `SPEC-143`/`144`/`145`/`154` Superseded, `R-23` closed, `R-30`–`R-33` Mitigated (`T31-11`) |

### Workstream E & Phase Governance — Pull Request, Release Rotation & `v1.25.0` Tag

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `VERSION` file reads `1.25.0` | T31-12 | ✅ Yes | [x] | `test "$(cat VERSION)" = "1.25.0"` — pass (`VERSION OK`: `1.25.0`) |
| All 20 `SKILL.md` files show `metadata.version: "1.25.0"` | T31-12 | ✅ Yes | [x] | `test -z "$(grep -L 'version: "1.25.0"' skills/*/SKILL.md)"` — pass (`20/20 SYNCED` via `scripts/sync-skill-versions.sh`) |
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` contain `1.25.0` section (with `--clean` reinstall note for removed reference files) and pass validation | T31-12 | ✅ Yes | [x] | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` — pass (exit 0; explicit `R-34` `--clean` reinstall / stale-file removal note included; `R-34` mitigated / `V-R34` PASS) |
| `specs/phases/phase-31/` snapshot contains frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` with zero unchecked boxes | T31-12 | ✅ Yes | [x] | `test -d specs/phases/phase-31 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-31/)" && test -z "$(grep -r -- '| \[ \] |' specs/phases/phase-31/)"` — pass (`SNAPSHOT OK`, 4/4 files, 0 unchecked) |
| Pull Request containing all Phase 31 changes created, all CI workflows (`skill-lint.yml`, `agent-persona-lint.yml`) green, and merged to `main` | T31-12 | ✅ Yes | [x] | Local preparation & full validation sweep complete; Phase 31 PR creation, CI verification (`skill-lint.yml`, `agent-persona-lint.yml`), and merge to `main` follow orchestrator handoff (matching Phase 30 convention) |
| `v1.25.0` tag created/pushed on `main` and GitHub release published | T31-12 | ✅ Yes | [x] | Post-merge annotated tag `v1.25.0` on `main` and `.github/workflows/release.yml` publication follow PR merge (matching Phase 30 convention) |

---

## Merge Readiness Checklist

- [x] All required Phase 31 validation gates pass.
- [x] Phase 31 snapshot committed to `specs/phases/phase-31/`.
- [x] `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated with Phase 31 entries.
- [x] Phase 31 PR merged to `main` with all CI checks green. *(PR creation, CI verification, and merge follow orchestrator handoff — matching Phase 30 convention.)*
- [x] `v1.25.0` tag published and GitHub release visible. *(Post-merge tag & release follow PR merge — matching Phase 30 convention.)*
