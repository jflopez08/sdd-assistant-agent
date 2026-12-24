# Validation — Phase 31: Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

**Phase:** 31 — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills
**Status:** 🔵 Active
**Target Tag:** v1.25.0

> **Phase 30 validation** is archived at [`specs/phases/phase-30/validation.md`](phases/phase-30/validation.md).

---

## Validation Gates

### Workstream A — Update `templates/skills/` (Remove Subagent & Companion Boilerplate)

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `templates/skills/references/subagent-guide.md*` and `templates/skills/references/companion-skills.md*` are deleted | T31-01 | ✅ Yes | [ ] | `test ! -e templates/skills/references/subagent-guide.md && test ! -e templates/skills/references/subagent-guide.md.doc.md && test ! -e templates/skills/references/companion-skills.md && test ! -e templates/skills/references/companion-skills.md.doc.md` |
| All remaining files in `templates/skills/` have zero references to `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent` | T31-01, T31-02 | ✅ Yes | [ ] | `test -z "$(grep -rn 'uses_subagents\|subagent-guide\|companion-skills\|Companion Skills and Agent Personas\|Subagent Delegation\|spawn_subagent' templates/skills/)"` |

### Workstream B — Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files)

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Phase 31 ADRs (`DEC-P31-01`–`DEC-P31-04`, resolving `DEC-NEEDED-P31-01`–`03`) recorded in `specs/decisions.md` | T31-03 | ✅ Yes | [ ] | `test "$(grep -c 'DEC-P31-0[1-4]' specs/decisions.md)" -ge 4` |
| All 14 `skills/*/references/subagent-guide.md` and all 20 `skills/*/references/companion-skills.md` files are deleted | T31-04 | ✅ Yes | [ ] | `test -z "$(find skills/ -name 'subagent-guide.md' -o -name 'companion-skills.md')"` |
| All 20 `skills/*/SKILL.md` files have `metadata.uses_subagents`, `## Companion Skills and Agent Personas`, `## Subagent Delegation`, the bold mandatory subagent-offload row, and all `spawn_subagent` / subagent-persona delegation references removed, and stay ≤ 500 lines | T31-04, T31-05, T31-06, T31-07 | ✅ Yes | [ ] | `for s in skills/*/; do test "$(wc -l < "${s}SKILL.md")" -le 500 || exit 1; done && test -z "$(grep -rn 'uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent\|YOU MUST ALWAYS OFFLOAD AND DELEGATE' skills/*/SKILL.md)"` |
| Zero broken links to `subagent-guide.md` or `companion-skills.md` remain in any `skills/*/SKILL.md`, `skills/*/README.md`, or `skills/*/references/*.md` | T31-04, T31-05, T31-06, T31-07 | ✅ Yes | [ ] | `test -z "$(grep -rn 'subagent-guide\|companion-skills' skills/*/SKILL.md skills/*/README.md skills/*/references/)"` |

### Workstream C — Adapt `scripts/` & `.github/workflows/` Validation Gates

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `scripts/validate-skill.sh` enforces the subagent-free skill contract (rejecting `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, and `spawn_subagent` calls in `SKILL.md`) and passes on all 20 skills | T31-08, T31-09 | ✅ Yes | [ ] | `bash -n scripts/validate-skill.sh && for s in skills/*/; do ./scripts/validate-skill.sh "$s" || exit 1; done` |
| `scripts/ci-validate-openers.sh` is retired and `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` are updated and exit 0 | T31-08, T31-09 | ✅ Yes | [ ] | `test ! -e scripts/ci-validate-openers.sh && test -z "$(grep -rn 'ci-validate-openers' scripts/ .github/workflows/)" && ./scripts/ci-lint.sh && ./scripts/ci-validate.sh && ./scripts/ci-test.sh all` |
| `scripts/ci-validate-personas.sh` and `agent_personas/*.md` remain unaffected and pass | T31-09 | ✅ Yes | [ ] | `./scripts/ci-validate-personas.sh` exits 0 across all 13 personas |

### Workstream D — Adapt `specs/`, Governance, Mode & Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/constitution.md`, `modes/sdd-workflower.yaml`, `AGENTS.md`, `skills/AGENTS.md`, and `scripts/AGENTS.md` reflect the post-Phase-31 subagent-free skill contract | T31-10 | ✅ Yes | [ ] | `test -z "$(grep -rn 'ci-validate-openers' specs/constitution.md modes/sdd-workflower.yaml AGENTS.md skills/AGENTS.md scripts/AGENTS.md)"` and `uses_subagents` removed from `modes/sdd-workflower.yaml` and normative frontmatter rules |
| `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` reflect the post-Phase-31 state | T31-11 | ✅ Yes | [ ] | `test -z "$(grep -rn 'ci-validate-openers\|uses_subagents' README.md docs/ARCHITECTURE.md)"` and `SPEC-164`–`SPEC-168` / `R-30`–`R-34` updated |

### Workstream E & Phase Governance — Pull Request, Release Rotation & `v1.25.0` Tag

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `VERSION` file reads `1.25.0` | T31-12 | ✅ Yes | [ ] | `test "$(cat VERSION)" = "1.25.0"` |
| All 20 `SKILL.md` files show `metadata.version: "1.25.0"` | T31-12 | ✅ Yes | [ ] | `test -z "$(grep -L 'version: "1.25.0"' skills/*/SKILL.md)"` |
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` contain `1.25.0` section (with `--clean` reinstall note for removed reference files) and pass validation | T31-12 | ✅ Yes | [ ] | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` |
| `specs/phases/phase-31/` snapshot contains frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` with zero unchecked boxes | T31-12 | ✅ Yes | [ ] | `test -d specs/phases/phase-31 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-31/)" && test -z "$(grep -r -- '| \[ \] |' specs/phases/phase-31/)"` |
| Pull Request containing all Phase 31 changes created, all CI workflows (`skill-lint.yml`, `agent-persona-lint.yml`) green, and merged to `main` | T31-12 | ✅ Yes | [ ] | PR URL, CI run status, and merge commit SHA recorded at close |
| `v1.25.0` tag created/pushed on `main` and GitHub release published | T31-12 | ✅ Yes | [ ] | Annotated tag `v1.25.0` and `.github/workflows/release.yml` release URL recorded at close |

---

## Merge Readiness Checklist

- [ ] All required Phase 31 validation gates pass.
- [ ] Phase 31 snapshot committed to `specs/phases/phase-31/`.
- [ ] `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated with Phase 31 entries.
- [ ] Phase 31 PR merged to `main` with all CI checks green.
- [ ] `v1.25.0` tag published and GitHub release visible.
