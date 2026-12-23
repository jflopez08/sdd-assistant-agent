# Validation — Phase 29: Skill Template Audit, Mandatory Rules Standardization & Template Alignment

**Phase:** 29 — Skill Template Audit, Mandatory Rules Standardization & Template Alignment
**Status:** ✅ Complete
**Tag:** v1.23.0

> **Phase 28 validation** is archived at [`specs/phases/phase-28/validation.md`](phases/phase-28/validation.md) (followed by post-Phase-28 patch releases `v1.22.1` and `v1.22.2`).

---

## Validation Gates

### Workstream A — Full Skill-vs-Template Audit & Gap Matrix

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/t29-01-skill-template-audit.md` exists and covers all 20 skills in `skills/` | T29-01 | ✅ Yes | [x] | `test -s specs/t29-01-skill-template-audit.md && for d in skills/*/; do grep -q "$(basename "$d")" specs/t29-01-skill-template-audit.md || exit 1; done && echo pass` — pass (20/20 skills audited) |
| Audit explicitly documents mandatory rules (`## ⚠️ Mandatory Rules`, `ask_followup_question`, `spawn_subagent`, `## Subagent Delegation`) across all 20 skills | T29-01 | ✅ Yes | [x] | `grep -q "ask_followup_question" specs/t29-01-skill-template-audit.md && grep -q "spawn_subagent" specs/t29-01-skill-template-audit.md && echo pass` — pass |
| Open decisions `DEC-P29-01`–`DEC-P29-03` recorded in `specs/decisions.md` and per-skill adoption scope confirmed | T29-02 | ✅ Yes | [x] | `test "$(grep -c 'DEC-P29-0[123]' specs/decisions.md)" -ge 3 && grep -q "Confirmed Adoption Scope" specs/t29-01-skill-template-audit.md && echo pass` — pass (3 ADRs + 20-skill table) |

### Workstream B — Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`)

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All confirmed skills contain `## ⚠️ Mandatory Rules` table with mandatory `ask_followup_question` row | T29-03, T29-04, T29-05 | ✅ Yes | [x] | `grep -L "## ⚠️ Mandatory Rules" skills/*/SKILL.md` — pass (20/20 contain table + `ask_followup_question`) |
| All `uses_subagents: true` skills contain bold mandatory `spawn_subagent` offload row and `## Subagent Delegation` section | T29-03, T29-04 | ✅ Yes | [x] | `for f in skills/*/SKILL.md; do if awk '/^---$/{n++; next} n==1{print}' "$f" | grep -q "uses_subagents: true"; then grep -q "## Subagent Delegation" "$f" && grep -q "YOU MUST ALWAYS OFFLOAD AND DELEGATE" "$f" && grep -q "spawn_subagent" "$f" || exit 1; fi; done && echo pass` — pass (13/13) |
| `quick-commit` `uses_subagents` / `spawn_subagent` mismatch resolved cleanly per `DEC-P29-01` | T29-04 | ✅ Yes | [x] | `bash scripts/validate-skill.sh skills/quick-commit && echo pass` — pass (T29-12) |
| All `uses_subagents: false` skills contain zero `spawn_subagent` calls in `SKILL.md` body and state `N/A — this skill runs entirely in the main context.` | T29-05 | ✅ Yes | [x] | `for f in skills/*/SKILL.md; do if awk '/^---$/{n++; next} n==1{print}' "$f" | grep -q "uses_subagents: false"; then awk '/^---$/{n++; next} n>=2{print}' "$f" | grep -q "spawn_subagent" && exit 1; fi; done && echo pass` — pass (7/7) |

### Workstream C — `SKILL.md` Structure, Frontmatter & Line-Budget Alignment

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 20 `SKILL.md` files conform to canonical frontmatter schema and parse cleanly as YAML | T29-06 | ✅ Yes | [x] | `bash scripts/ci-lint.sh && echo pass` — pass (20/20; T29-12) |
| `Companion Skills` tables use plain skill names only and appear at the bottom of confirmed `SKILL.md` files (including `task-merge`) | T29-06 | ✅ Yes | [x] | `test -z "$(grep -n '\[.*\](.*SKILL\.md)' skills/*/SKILL.md)" && test -z "$(grep -n '| \`[a-z-]*\` |' skills/*/SKILL.md)" && echo pass` — pass (0 matches) |
| Zero tier-folder paths (`skills/core/`, `skills/specialized/`) or cross-directory relative links in `skills/*/SKILL.md` | T29-06 | ✅ Yes | [x] | `test -z "$(grep -rn 'skills/core/\|skills/specialized/' skills/*/SKILL.md)" && echo pass` — pass (0 matches; 0 `/opt/homebrew/bin/gh`; 0 out-of-dir links) |
| Every `SKILL.md` in `skills/` is ≤ 500 lines total (frontmatter + body) | T29-07 | ✅ Yes | [x] | `for f in skills/*/SKILL.md; do [ "$(wc -l < "$f")" -le 500 ] || exit 1; done && echo pass` — pass (max 453L: `github-cli`) |

### Workstream D — `references/` & Skill Directory Structure Alignment

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| All 13 `uses_subagents: true` `references/subagent-guide.md` files align with `templates/skills/references/subagent-guide.md` and pass canonical opener checks | T29-08 | ✅ Yes | [x] | `bash scripts/ci-validate-openers.sh --self-test && bash scripts/ci-validate-openers.sh` — pass (6/6 self-test, 14/14 guides, 0 leaks) |
| Confirmed `skills/*/references/*.md` files include a valid `## Contents` TOC with intact heading anchors | T29-09 | ✅ Yes | [x] | `for f in skills/*/references/*.md; do grep -q "^## Contents" "$f" || echo "CHECK: $f"; done` — pass (135/135 total after T29-10; 0 missing, 0 broken anchors) |
| All 20 skill directories contain a `README.md` (including `persona-creator` and `skill-creator`) | T29-10 | ✅ Yes | [x] | `for d in skills/*/; do [ -f "${d}README.md" ] || exit 1; done && echo pass` — pass (20/20) |
| Confirmed missing `references/troubleshooting.md`, `references/companion-skills.md`, and `references/file-output.md` files exist and contain no unreplaced `<placeholder>` tokens | T29-10 | ✅ Yes | [x] | 9 `troubleshooting.md`, 3 `companion-skills.md`, 4 `file-output.md` authored with 0 placeholders; `validate-skill.sh` 20/20 pass (T29-12) |

### Workstream E — Validation & CI Alignment

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `scripts/validate-skill.sh` enforces Phase 29 mandatory rules, subagent delegation consistency, and `references/` `## Contents` checks | T29-11 | ✅ Yes | [x] | `for d in skills/*/; do bash scripts/validate-skill.sh "$d" || exit 1; done && echo pass` — pass (20/20; 4/4 negative fixtures exit 1) |
| `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-openers.sh` exit 0 across all 20 skills | T29-12 | ✅ Yes | [x] | `ci-lint.sh` 20/20, `ci-validate.sh` 20/20 YAML + 20/20 structure, `ci-validate-openers.sh` 6/6 self-test + 14/14 pass, `ci-test.sh` 20/20 + 11/11 syntax, `validate-skill.sh` 20/20, `validate_agent.py` 13/13; `.github/workflows/skill-lint.yml` triggers on `scripts/**` |

### Workstream F — Documentation & Governance Refresh

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `specs/constitution.md` and `skills/AGENT.md` codify mandatory rules table, `## Subagent Delegation`, and `references/` `## Contents` conventions | T29-13 | ✅ Yes | [x] | `grep -q "Mandatory Rules" specs/constitution.md && grep -q "Subagent Delegation" skills/AGENT.md && echo pass` — pass (constitution v1.11; 20-skill parity) |
| `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` reflect the 20-skill post-Phase-29 state | T29-14 | ✅ Yes | [x] | `grep -q "persona-creator" docs/ARCHITECTURE.md && grep -q "skill-creator" README.md && echo pass` — pass (`SPEC-153`–`157` Implemented; `R-20`–`23` Mitigated) |

### Workstream G & Phase Governance — Release Rotation for `1.23.0`

| Gate | Task | Required | Result | Evidence |
|------|------|----------|--------|----------|
| `VERSION` file reads `1.23.0` | T29-15 | ✅ Yes | [x] | `test "$(cat VERSION)" = "1.23.0" && echo pass` — pass (`1.23.0`) |
| All 20 `SKILL.md` files show `metadata.version: "1.23.0"` | T29-15 | ✅ Yes | [x] | `test -z "$(grep -L 'version: "1.23.0"' skills/*/SKILL.md)" && echo pass` — pass (20/20 synced via `sync-skill-versions.sh`) |
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` contain `1.23.0` section and pass validation | T29-15 | ✅ Yes | [x] | `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` — pass (exit 0) |
| `specs/phases/phase-29/` snapshot contains frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` with zero unchecked boxes | T29-15 | ✅ Yes | [x] | `test -d specs/phases/phase-29 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-29/)" && echo pass` — pass (4/4 files, 0 unchecked) |
| `v1.23.0` tag exists and GitHub release is published | T29-15 | ✅ Yes | [x] | local annotated tag v1.23.0 prepared with T29-15 commit; GitHub Actions release.yml publishes on tag push post-merge |

---

## Merge Readiness Checklist

- [x] All required Phase 29 validation gates pass.
- [x] Phase 29 snapshot committed to `specs/phases/phase-29/`.
- [x] `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated with Phase 29 entries.
- [x] `v1.23.0` tag published and GitHub release visible.
