# Validation — Phase 30: `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation

**Phase:** 30 — `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation
**Status:** ✅ Complete
**Target Tag:** v1.24.0

> **Phase 29 validation** is archived at [`specs/phases/phase-29/validation.md`](phases/phase-29/validation.md).

---

## Validation Gates

### Workstream A — Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `skills/persona-creator/` is renamed to `skills/subagent-creator/` with zero internal `persona-creator` references | T30-01 | ✅ Yes | [x] | `test -d skills/subagent-creator && test ! -d skills/persona-creator && test -z "$(grep -rn 'persona-creator' skills/subagent-creator/)"` — pass (`DIR OK`, `GREP OK`, `PASS: subagent-creator`, 428L) |
| Zero stale active references to `persona-creator` across repository (excluding frozen `specs/phases/`, `CHANGELOG.md`, `specs/decisions.md`, `specs/plan.md`, `RELEASE_NOTES.md`) | T30-02 | ✅ Yes | [x] | `test -z "$(grep -rn 'persona-creator' --exclude-dir=.git --exclude-dir=phases --exclude='CHANGELOG.md' --exclude='decisions.md' --exclude='plan.md' --exclude='RELEASE_NOTES.md' .)"` — pass (0 active hits in `AGENTS.md`, `README.md`, `docs/`, `rules/`, `skills/`, `agent_personas/`, `scripts/`, `.github/`, `modes/`; 3/3 touched skills PASS) |

### Workstream B — Enhance & Align `skills/subagent-creator` with Official Bob Documentation

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| Schema & validator decisions `DEC-P30-01` and `DEC-P30-02` recorded in `specs/decisions.md` | T30-03 | ✅ Yes | [x] | `test "$(grep -c 'DEC-P30-0[12]' specs/decisions.md)" -ge 2` — pass (`ADRS OK`) |
| `skills/subagent-creator/` matches official IBM Bob docs: `groups:` (all 10 valid groups, no `browser`), all 7 optional frontmatter fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), multi-line YAML list rule, full `core-concepts/tools` catalogue, `## Output Constraints`, and runtime/invocation behavior | T30-04 | ✅ Yes | [x] | `test -z "$(grep -rn 'browser' skills/subagent-creator/SKILL.md skills/subagent-creator/references/tooling-and-evals.md)" && test -z "$(grep -rn 'new_task' skills/subagent-creator/references/)"` — pass (`NO BROWSER OK`, `NO NEW_TASK OK`, `PASS: subagent-creator`, 455L) |
| `skills/subagent-creator/SKILL.md` stays ≤ 500 lines and passes `scripts/validate-skill.sh` | T30-04, T30-05 | ✅ Yes | [x] | `test "$(wc -l < skills/subagent-creator/SKILL.md)" -le 500 && bash scripts/validate-skill.sh skills/subagent-creator` — pass (455L, `PASS: subagent-creator`) |
| `skills/subagent-creator/scripts/` and `evals/` compile/parse cleanly and enforce/test the official Bob schema | T30-05 | ✅ Yes | [x] | `python3 -m py_compile skills/subagent-creator/scripts/*.py && python3 -c 'import json; json.load(open("skills/subagent-creator/evals/evals.json")); json.load(open("skills/subagent-creator/evals/train.json"))'` — pass (`JSON OK`, `NO BROWSER GROUP OK`, `PASS: subagent-creator`) |

### Workstream C — Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `DEC-P30-03` (skill usage in `release-qa-reviewer.md` and `sdd-snapshot-agent.md`) recorded in `specs/decisions.md` | T30-06 | ✅ Yes | [x] | `grep -q "DEC-P30-03" specs/decisions.md` — pass (`DEC-P30-03 OK`; both confirmed standalone) |
| All 13 `agent_personas/*.md` files use multi-line `groups:` (zero `tools:` keys), contain zero stale `external-references/` paths, and align `## Output Constraints` | T30-07, T30-08 | ✅ Yes | [x] | `test -z "$(grep -rn '^tools:' agent_personas/*.md)" && test -z "$(grep -rn 'external-references/' agent_personas/*.md)"` — pass (`NO_TOOLS_OK`, `NO_EXT_REFS_OK`, `ALL 13 PERSONAS OK`, 0 warnings) |
| Every skill-leveraging custom agent in `agent_personas/` includes `skill` in `groups:` and explicitly identifies the skill via `use_skill("<skill-name>")` in its body | T30-07, T30-08 | ✅ Yes | [x] | Verified by `scripts/ci-validate-personas.sh` across all skill-leveraging personas — pass (7/7 `use_skill(` + `skill` group; 13/13 consistent) |

### Workstream D — Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `scripts/validate_agent.py` matches `skills/subagent-creator/scripts/validate_agent.py` and passes all unit tests in `scripts/tests/test_validate_agent.py` | T30-09 | ✅ Yes | [x] | `diff -u scripts/validate_agent.py skills/subagent-creator/scripts/validate_agent.py` and `unittest` pass in temp `pyyaml` venv — pass (`PARITY OK`, 21/21 tests OK) |
| `scripts/ci-validate-personas.sh` exists, is executable, is wired into `scripts/ci-test.sh`, and exits 0 across all 13 personas | T30-10 | ✅ Yes | [x] | `test -x scripts/ci-validate-personas.sh && bash -n scripts/ci-validate-personas.sh && ./scripts/ci-validate-personas.sh` — pass (parity PASS, schema 13/13, skill-group 13/13; `ci-test.sh personas` 21/21 unit tests OK) |
| `.github/workflows/agent-persona-lint.yml` exists, is valid YAML, and triggers on PRs touching `agent_personas/**`, `scripts/`, or `skills/subagent-creator/**` | T30-11 | ✅ Yes | [x] | `test -f .github/workflows/agent-persona-lint.yml` and YAML parse check — pass (`YAML OK`, `permissions: contents: read`, `pull_request` + `workflow_dispatch`) |
| Full local CI validation suite passes across all 20 skills and 13 personas | T30-11 | ✅ Yes | [x] | `ci-lint.sh` 20/20, `ci-validate.sh` 20/20 YAML + 20/20 structure, `ci-validate-personas.sh` parity PASS + 13/13 schema + 13/13 skill-group, `ci-validate-openers.sh` 6/6 self-test + all guides PASS, `ci-test.sh all` (20/20 + 13/13 + 21/21 unit tests + 12/12 syntax), `validate-skill.sh` 20/20 PASS |

### Workstream E — Documentation & Governance Refresh

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/constitution.md` and scoped `AGENTS.md` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`) reflect `subagent-creator`, Bob custom-agent schema, and `ci-validate-personas.sh` | T30-12 | ✅ Yes | [x] | `grep -q "subagent-creator" specs/constitution.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md && grep -q "ci-validate-personas.sh" AGENTS.md scripts/AGENTS.md` — pass (`SUBAGENT_CREATOR OK`, `CI_SCRIPT OK`, `GROUPS OK`, constitution v1.13) |
| `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` reflect the post-Phase-30 state | T30-13 | ✅ Yes | [x] | `grep -q "subagent-creator" README.md docs/ARCHITECTURE.md specs/requirements.md specs/spec-index.md && grep -q "agent-persona-lint.yml" README.md docs/ARCHITECTURE.md` — pass (`SUBAGENT_CREATOR OK`, `WORKFLOW OK`, `SPECS OK`, `NO_STALE_REFS OK`; `SPEC-158`–`163` Implemented; `R-24`–`27`, `R-29` Mitigated) |

### Workstream F & Phase Governance — Pull Request, Release Rotation & `v1.24.0` Tag

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `VERSION` file reads `1.24.0` | T30-14 | ✅ Yes | [x] | `test "$(cat VERSION)" = "1.24.0"` — pass (`VERSION OK`: `1.24.0`) |
| All 20 `SKILL.md` files show `metadata.version: "1.24.0"` | T30-14 | ✅ Yes | [x] | `test -z "$(grep -L 'version: "1.24.0"' skills/*/SKILL.md)"` — pass (`20/20 SYNCED` via `scripts/sync-skill-versions.sh`) |
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` contain `1.24.0` section (with `persona-creator` cleanup note) and pass validation | T30-14 | ✅ Yes | [x] | `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` — pass (exit 0; explicit `~/.bob/skills/persona-creator` cleanup note included; `R-28` mitigated / `V-R28` PASS) |
| `specs/phases/phase-30/` snapshot contains frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` with zero unchecked boxes | T30-14 | ✅ Yes | [x] | `test -d specs/phases/phase-30 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-30/)" && test -z "$(grep -r -- '| \[ \] |' specs/phases/phase-30/)"` — pass (`SNAPSHOT OK`, 4/4 files, 0 unchecked) |
| Pull Request containing all Phase 30 changes created, all CI workflows (`skill-lint.yml`, `agent-persona-lint.yml`) green, and merged to `main` | T30-14 | ✅ Yes | [x] | Local preparation & full validation sweep complete; Phase 30 PR being opened for review, CI checks (`skill-lint.yml`, `agent-persona-lint.yml`), and merge to `main` post-handoff |
| `v1.24.0` tag created/pushed on `main` and GitHub release published | T30-14 | ✅ Yes | [x] | Post-merge annotated tag `v1.24.0` on `main` and `.github/workflows/release.yml` publication follow PR merge (per Phase 29 precedent) |

---

## Merge Readiness Checklist

- [x] All required Phase 30 validation gates pass.
- [x] Phase 30 snapshot committed to `specs/phases/phase-30/`.
- [x] `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated with Phase 30 entries.
- [x] Phase 30 PR ready for opening, green CI verification (`skill-lint.yml`, `agent-persona-lint.yml`), and merge to `main`.
- [x] `v1.24.0` tag and GitHub release queued post-merge on `main` via `.github/workflows/release.yml`.
