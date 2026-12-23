# T29-01 — Skill-vs-Template Audit & Gap Matrix

**Task:** `T29-01` (Phase 29, Workstream A)
**Date:** 2026-12-23
**Status:** Draft — Pending `T29-02` Confirmation (`DEC-NEEDED-P29-01` through `DEC-NEEDED-P29-03`)
**Scope:** All 20 skills under `skills/` audited read-only against `templates/skills/`
**Target Release:** `v1.23.0` (current `VERSION`: `1.22.2`)

> **Read-only audit guarantee:** No files under `skills/`, `templates/`, or other `specs/` files were modified during this audit.

---

## Executive Summary

All **20 skill directories** under `skills/` were inspected programmatically and verified line-by-line against the canonical templates and 47-item review checklist in `templates/skills/` (baseline snapshot: `v1.22.2`).

### Headline Counts

| Metric | Compliant / Present | Gap / Missing | Notes |
|---|---:|---:|---|
| Total skills audited | 20 / 20 | 0 | 17 Phase 28 skills + `github-cli`, `persona-creator`, `skill-creator` |
| Frontmatter YAML valid (`yaml.safe_load`) | 20 / 20 | 0 | All use `"Product Excellence Office"`, quoted `"1.22.2"`, native boolean `uses_subagents`, `short_description` ending in `.` |
| Exact `metadata` field order | 16 / 20 | 4 | `quick-commit`, `release-publish`, `sdd-rotate-phase`, `sdd-status` place optional fields before `author` |
| `example_prompts` count in 3–5 range | 18 / 20 | 2 | `quick-commit` (6), `sdd-rotate-phase` (7) |
| Trailing newline in `SKILL.md` | 18 / 20 | 2 | `github-cli`, `skill-creator` lack trailing `\n` (`wc -l` is 1 less than line count) |
| `SKILL.md` ≤ 500-line budget | 20 / 20 | 0 | 3 skills near cap: `persona-creator` (498), `skill-creator` (483), `rust-qa` (475) |
| Canonical `## ⚠️ Mandatory Rules` table | **0 / 20** | **20** | 3 have ad-hoc mandatory/critical headings (`sdd-docs`, `sdd-rotate-phase`, `skill-creator`) |
| `ask_followup_question` in `SKILL.md` | **3 / 20** | **17** | Present only in `persona-creator`, `release-prepare`, `release-publish` |
| Bold mandatory `spawn_subagent` offload row (`uses_subagents: true`) | **0 / 13** | **13** | Required by `templates/skills/SKILL.md` when `uses_subagents: true` |
| Dedicated `## Subagent Delegation` section (`uses_subagents: true`) | **0 / 13** | **13** | Inline-prohibition + canonical call block + failure-fallback contract missing in all 13 |
| Body `spawn_subagent` agrees with `uses_subagents: true` | 12 / 13 | **1** | **`quick-commit` mismatch:** `uses_subagents: true` + `subagent-guide.md`, zero `spawn_subagent` in body |
| `### Subagent Usage Patterns` consistent with `uses_subagents: true` | 8 / 13 | **5** | `quick-commit`, `sdd-validate`, `go-qa`, `python-qa`, `rust-qa` all say `N/A — ... runs inline` |
| `## Operating Assumptions` section | 4 / 20 | 16 | Present only in `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate` |
| Variant-specific sections (`Position`/`Hand-off` or `Use When`/`Do Not`/`Routed`) | **0 / 20** | **20** | None of the 12 core-fit or 5 specialized-fit skills carry these headings yet |
| `## Companion Skills and Agent Personas` present & bottom-placed | 16 / 20 | 4 | Top-placed in `task-merge` (L34/247); absent in `github-cli`, `persona-creator`, `skill-creator` |
| Skill `README.md` present | 18 / 20 | 2 | Missing in `persona-creator` and `skill-creator` |
| `references/companion-skills.md` present | 17 / 20 | 3 | Missing in `github-cli`, `persona-creator`, `skill-creator` |
| `references/troubleshooting.md` present | 11 / 20 | 9 | Missing in `github-cli`, `go-qa`, `persona-creator`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `skill-creator` |
| `references/subagent-guide.md` present (`uses_subagents: true`) | 13 / 13 | 0 | Plus 1 N/A guide in `git-workflows` (21 lines). **All 14 pass `ci-validate-openers.sh`.** |
| `references/subagent-guide.md` template-section aligned | **0 / 13** | **13** | 0/13 have `## Contents`, `## Persona inventory`, `## Required opener format`, `## Validation`, mandatory `When to Spawn`, or max-2-attempts fallback |
| `references/file-output.md` present | 0 / 20 | — | Optional; 4–6 file-writing skills are candidates (requires repo-scoped adaptation) |
| `references/*.md` files with `^## Contents` TOC | **23 / 114** | **91** | 0 stubs (`Not applicable` one-liners); 91 exact paths listed below |
| Untagged fenced code blocks in `SKILL.md` | — | **34** | Spread across 11 skills |
| Broken relative links in `SKILL.md` | — | **11** | 9 in `github-cli`, 2 in `sdd-rotate-phase` |
| Outside-directory relative links in `SKILL.md` | — | **4** | 2 in `release-publish` (`../../install.*`), 2 in `sdd-rotate-phase` (`../specs/...`) |
| Non-portable absolute paths in `SKILL.md` | — | **3** | `/opt/homebrew/bin/gh` ×3 in `task-merge` (`/etc/apt/...` in `github-cli` is benign) |

### Key Structural & Risk Findings

1. **Universal Mandatory Rules gap:** 0 of 20 skills have the canonical `## ⚠️ Mandatory Rules` two-column table (`Rule | ❌ Never do this`); 17 of 20 omit `ask_followup_question`; 0 of 13 `uses_subagents: true` skills have the bold `spawn_subagent` offload row or `## Subagent Delegation`.
2. **Subagent posture contradictions (5 skills):**
   - `quick-commit` declares `uses_subagents: true` and has a 216-line `references/subagent-guide.md` (with 6 non-compliant `agent_personas/` path refs), yet its `SKILL.md` never mentions `spawn_subagent` and states `N/A — this skill runs entirely in the main context.`
   - `sdd-validate` declares `uses_subagents: true` and mentions `spawn_subagent` in `### Delegatable Agent Personas` (L269), yet `### Subagent Usage Patterns` (L275) says `N/A — sdd-validate itself reads file content and produces a report...`.
   - `go-qa`, `python-qa`, and `rust-qa` declare `uses_subagents: true` only because *orchestrating skills* spawn `*-qa-runner`; their `### Subagent Usage Patterns` sections say `N/A — <skill> runs inline in the main context...`.
3. **Broken/non-portable links & paths:** `github-cli` has 9 broken `references/*.md` links; `sdd-rotate-phase` has 2 broken `../specs/phases/phase-17/plan.md` links; `release-publish` links outside the skill dir to `../../install.sh` and `../../install.ps1`; `task-merge` hardcodes `/opt/homebrew/bin/gh` three times and puts `## Companion Skills and Agent Personas` at the top (line 34 of 247).
4. **Duplicate directory in `git-workflows`:** `skills/git-workflows/reference/` (singular) holds **4 byte-for-byte identical copies** of `branching.md` (298), `commits.md` (604), `pull-requests.md` (508), and `troubleshooting.md` (464) from `skills/git-workflows/references/` (plural), and `skills/git-workflows/SKILL.md` links to `reference/` (singular) **16 times** vs `references/` (plural) **2 times**.
5. **Line-budget pressure before edits:** Adding `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, and `## Operating Assumptions` (~35–70 lines) will push `persona-creator` (498), `skill-creator` (483), and `rust-qa` (475) over 500 lines unless excess prose is extracted into `references/`. `python-qa` (434), `go-qa` (416), and `github-cli` (401) also warrant careful tracking.
6. **Table-cell backtick check nuance:** All 17 existing `## Companion Skills` tables use **plain skill names** (0 backticked skill-name cells). However, `grep -c '| \`[a-z-]*\` |' skills/*/SKILL.md` still matches **51 cells across 6 skills** in *technical* tables (flags, linters, tool names, project types) — so `T29-06` validation must scope that check to Companion Skills tables rather than running a blanket grep.

---

## Template Rubric Summary

Source directory: `templates/skills/` (11 canonical template files + `README.md` + 11 `.doc.md` authoring-aid files).

### Provenance & Layout Adaptation

- **Upstream provenance:** `templates/skills/README.md` and the companion `.doc.md` files originate from the upstream `support-troubleshooter-agent` repository (referencing `external-references/`, `DEC-P09`, `DEC-14-11`, `DEC-15-02`, `DEC-15-07`, tiered `skills/<tier>/<name>/` layout with `core/` and `specialized/`, and support-domain example personas such as `support-atlassian-analyst` and `~/support/<output-folder>/` file outputs).
- **This repository's layout:** `sdd-workflower-agent` uses a **flat `skills/<skill-name>/` layout** (`ASSUMPTION-P29-01`). All template variants (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`) are applied as **structural and content blueprints** without migrating directories into `skills/core/` or `skills/specialized/`.
- **`.doc.md` rule:** Companion `.doc.md` files are authoring aids only and are never copied into skill directories or referenced from `SKILL.md`.

### Canonical Template Inventory

| Template | Intended Fit | Key Additions Beyond Base `SKILL.md` |
|---|---|---|
| `SKILL.md` (base, 258 lines) | Standalone / general skills | Full frontmatter, intro links, `Operating Assumptions`, `⚠️ Mandatory Rules`, `Workflow`, optional sections (`Templates`, `Input Format`, `Output Location`, `Output Format`, `Worked Example`), conditional `Subagent Delegation`, bottom `Companion Skills and Agent Personas` |
| `SKILL.core.md` (231 lines) | Workflow-stage pipeline skills | Adds `## Position in the Workflow`, `## Hand-off`, and `## Companion Skills` |
| `SKILL.specialized.md` (241 lines) | Scenario-triggered skills where mis-routing is a risk | Adds `## Use When`, `## Do Not Use When`, and `## Routed From` |
| `SKILL.minimal.md` (79 lines) | Short single-purpose skills (`uses_subagents: false` only) | Omits `Operating Assumptions`, optional sections, `Companion Skills`, and all subagent blocks; uses `references/.gitkeep` if empty |
| `skill-quality-checklist.md` (86 lines) | Review gate (not copied into skills) | Exactly **47 `- [ ]` items** across 10 sections (frontmatter, triggers, body/line budget, mandatory rules, `uses_subagents`, output contract, portability, `references/`, companions, tier items) |
| `install-test-report.md.template` (111 lines) | Multi-platform install report | Not a per-skill requirement; out of scope for individual `skills/<name>/` directories |
| `references/subagent-guide.md` (244 lines) | Required when `uses_subagents: true` | `## Contents`, `## Persona inventory` (name only, no `agent_personas/` paths), `## Required opener format`, `## Validation`, per-persona `### When to Spawn` (mandatory wording + max-2-attempts fallback), `### Call Pattern` (JSON return schema with `"warnings": []`), `### Variables`, `### Verification`, `### Failure Modes` |
| `references/companion-skills.md` (99 lines) | Recommended when listing companions | `## Contents`, `## Companion linkage rules`, Core & Specialized companion tables (name only), `## Quick Reference` |
| `references/troubleshooting.md` (172 lines) | Recommended for recurring failures | `## Contents`, ≥ 3 `## Failure Mode N — <Title>` sections (`**Symptom**`, `**Diagnosis**` with bash command, `**Remediation**`), `## See Also` |
| `references/cross-skill-map.md` (92 lines) | Recommended for core skills with 3+ companions | `## Contents`, linkage rules, Part 1 core lifecycle, Part 2 specialized skills, text-art matrix, quick reference |
| `references/file-output.md` (276 lines) | Optional for skills that persist files | `## Contents`, output location, OS detection, case-id sanitisation, naming, timestamp, size limit, collision `-2`, write failure, redaction, user data, git-ignore, hand-off *(upstream template is support-case specific: `~/support/`, `CON-case`, `unknown-case` — adapt concepts only for repo-scoped SDD/release skills)* |

### Core Checklist Rules Checked in This Audit

1. **Frontmatter (§1, §2):** Exact key order `name` → `description` → `metadata` (`author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`, `uses_subagents`). Optional fields (`argument-hint`, `user-invocable`, `disable-model-invocation`) may appear **only after `uses_subagents`**. `author: "Product Excellence Office"`, quoted three-part semver `version`, `short_description` one sentence ending with `.`, 3–5 `example_prompts`, native YAML boolean `uses_subagents`, no tabs.
2. **Body & line budget (§3):** Total `SKILL.md` ≤ 500 lines; lines under 100 chars where practical; language identifiers on all fenced code blocks; `##`/`###` heading hierarchy.
3. **Mandatory Rules (§4):** `## ⚠️ Mandatory Rules` table with Row 1 mandating `ask_followup_question`. When `uses_subagents: true`, Row 2 must be the bold mandatory delegation row (`**YOU MUST ALWAYS OFFLOAD AND DELEGATE ...**`).
4. **`uses_subagents` consistency (§5):** When `true`, `references/subagent-guide.md` exists, `## Subagent Delegation` is present (inline prohibition, canonical `spawn_subagent` call block, persona existence check, output verification, max-2-attempts fallback), and `### Subagent Usage Patterns` describes active delegation. When `false`, zero `spawn_subagent` in body, no `## Subagent Delegation`, and `### Subagent Usage Patterns` reads `N/A — this skill runs entirely in the main context.`
5. **Portability (§7):** Zero absolute machine paths, zero `skills/core/` or `skills/specialized/` tier paths, zero links outside the skill's own directory, relative paths inside the skill dir.
6. **`references/` hygiene (§8):** `references/` exists; every linked file exists on disk; **every reference `.md` file contains a valid `^## Contents` section** (`DEC-15-07`).
7. **Companion mentions (§9):** Referenced by plain skill name only (no paths, no Markdown links, no backticked single-token skill cells in Companion Skills tables).

---

## Mandatory Rules & `spawn_subagent` Compliance Matrix

| Skill | `uses_subagents` | `## ⚠️ Mandatory Rules` | `ask_followup_question` | Bold `spawn_subagent` offload row | `## Subagent Delegation` | `spawn_subagent` in body vs. frontmatter | `### Subagent Usage Patterns` summary |
|---|---|---|---|---|---|---|---|
| `git-workflows` | `false` | No *(has `## Safety checks` L156)* | No | N/A | N/A | No (OK) | `N/A — runs entirely in main context` (OK) |
| `github-cli` | `false` | No | No | N/A | N/A | No (OK) | **Missing section** |
| `go-qa` | `true` | No | No | **No** | **No** | Passive mention L410 (`task-verify` spawns `go-qa-runner`) | **Contradiction:** `N/A — go-qa runs inline...` |
| `persona-creator` | `false` | No | **Yes** (L93) | N/A | N/A | No (OK) | **Missing section** |
| `python-qa` | `true` | No | No | **No** | **No** | Passive mention L428 (`task-verify` spawns `python-qa-runner`) | **Contradiction:** `N/A — python-qa runs inline...` |
| `quick-commit` | `true` | No | No | **No** | **No** | **MISMATCH: No `spawn_subagent` in body** *(despite `references/subagent-guide.md`)* | **MISMATCH:** `N/A — runs entirely in main context` |
| `release-prepare` | `true` | No | **Yes** (L51, L136) | **No** | **No** | Yes (L328) | Active — links `references/subagent-guide.md` |
| `release-publish` | `true` | No | **Yes** (L65, L83, L144) | **No** | **No** | Yes (L331) | Active — links `references/subagent-guide.md` |
| `rust-qa` | `true` | No | No | **No** | **No** | Passive mention L469 (`task-verify` spawns `rust-qa-runner`) | **Contradiction:** `N/A — rust-qa runs inline...` |
| `sdd-docs` | `true` | **Ad-hoc** (`## ⚠️ Mandatory File Placement Rule` L51) | No | **No** | **No** | Yes (L280) | Active — links `references/subagent-guide.md` |
| `sdd-plan-next-phase` | `true` | No | No | **No** | **No** | Yes (L263) | Active — links `references/subagent-guide.md` |
| `sdd-populate-tasks` | `true` | No | No | **No** | **No** | Yes (L278) | Active — links `references/subagent-guide.md` |
| `sdd-rotate-phase` | `true` | **Ad-hoc** (`## ⚠️ Mandatory File Placement Rule` L41) | No | **No** | **No** | Yes (L122, L256) | Active — links `references/subagent-guide.md` |
| `sdd-status` | `true` | No | No | **No** | **No** | Yes (L155) | Active — links `references/subagent-guide.md` |
| `sdd-validate` | `true` | No | No | **No** | **No** | Yes (L269 — follow-up commit/push only) | **Contradiction:** `N/A — sdd-validate itself reads file content...` |
| `skill-creator` | `false` | **Ad-hoc** (`## CRITICAL: Loop Prevention` L29) | No | N/A | N/A | No (OK) | **Missing section** |
| `task-commit` | `false` | No | No | N/A | N/A | No (OK) | `N/A — runs entirely in main context` (OK) |
| `task-implement` | `false` | No | No | N/A | N/A | No (OK) | `N/A — runs entirely in main context` (OK) |
| `task-merge` | `false` | No | No | N/A | N/A | No (OK) | `N/A — runs entirely in main context` (OK) |
| `task-verify` | `true` | No | No | **No** | **No** | Yes (L109) | Active — links `references/subagent-guide.md` |

### Notable Subagent Posture Discrepancies

1. **`quick-commit` (`uses_subagents: true` / body mismatch):** Declares `uses_subagents: true` and ships `skills/quick-commit/references/subagent-guide.md` (216 lines, referencing `quick-commit-agent` plus 6 `agent_personas/` path refs), yet `skills/quick-commit/SKILL.md` contains zero occurrences of `spawn_subagent`, says at L205 "`quick-commit` does not spawn dedicated subagents. It operates inline.", and repeats at L211 "`N/A — this skill runs entirely in the main context.`" Resolved by `DEC-NEEDED-P29-01`.
2. **`sdd-validate` (`### Subagent Usage Patterns` says `N/A`):** Declares `uses_subagents: true` and notes at L269 that `git-workflows-runner` and `gh-workflows-runner` can be spawned via `spawn_subagent` for follow-up commit/push remediation, yet L275 states `N/A — sdd-validate itself reads file content and produces a report; it does not run shell commands or spawn subagents.` Align during `T29-03` so the delegation boundary is explicit and unambiguous (or re-evaluate whether validation itself stays inline while remediation delegates).
3. **`go-qa`, `python-qa`, `rust-qa` (persona-host skills):** All three declare `uses_subagents: true` and carry active `references/subagent-guide.md` files for `go-qa-runner`, `python-qa-runner`, and `rust-qa-runner`, but their `SKILL.md` bodies mention `spawn_subagent` only passively (explaining that *orchestrating skills* like `task-verify` spawn the runner) while `### Subagent Usage Patterns` says `N/A — <skill> runs inline in the main context.` During `T29-04`, clarify whether each QA skill itself delegates QA suite execution to its `*-qa-runner` persona or whether its `uses_subagents` contract reflects direct delegation.
4. **`git-workflows` (`uses_subagents: false` with non-stub guide):** Ships a 21-line `skills/git-workflows/references/subagent-guide.md` starting with `**Not applicable.**` explaining its role as knowledge source for `git-workflows-runner`. `scripts/ci-validate-openers.sh` passes cleanly (exit 0). Note: it lacks `## Contents`.

---

## Format, File Structure, Portability & `references/` Gap Matrix

### A. Frontmatter, Body Structure, Line Budget & Portability

All 20 skills pass `yaml.safe_load`, use `author: "Product Excellence Office"`, `version: "1.22.2"`, `short_description` ending in `.`, native boolean `uses_subagents` inside `metadata`, zero `skills/core/` or `skills/specialized/` tier paths, zero cross-skill `SKILL.md` links, and zero backticked skill-name cells inside `## Companion Skills` tables.

| Skill | Template Fit | Lines (`wc`/actual) | Cap Note (≤500) | FM Order / `EP` | `OA` | `Companion` pos | Intro links (`comp`/`trbl`) | Untagged fences | Body portability / link / table-cell findings |
|---|---|---:|---|---|---|---|---|---:|---|
| `git-workflows` | `SKILL.specialized.md` | 233 / 233 | OK (267 left) | OK / 5 | No | Bottom (L211) | N / N | 0 | **Duplicate `reference/` dir** (4 identical files; `SKILL.md` cites `reference/` ×16 vs `references/` ×2) |
| `github-cli` | `SKILL.specialized.md` | 400 / **401** *(no EOF `\n`)* | Watch (99 left) | OK / 5 | No | **Missing** | N / N | 0 | **9 broken `references/*.md` links** (L133, L136–L143); 4 tech-table backtick cells; `/etc/apt/sources.list.d/github-cli.list` L78 (benign OS apt cmd) |
| `go-qa` | `SKILL.specialized.md` | 416 / 416 | **Watch** (84 left) | OK / 5 | No | Bottom (L396) | N / N | 0 | 10 tech-table backtick cells (`golangci-lint`, linters) |
| `persona-creator` | `SKILL.md` (base) | 498 / **498** | **Near cap (2 left)** | OK / 5 | No | **Missing** | N / N | **9** | 5 tech-table backtick cells (`read`, `edit`, `execute`, `browser`, `mcp`); bundles `eval-viewer/`, `evals/`, `scripts/`, `LICENSE.txt` |
| `python-qa` | `SKILL.specialized.md` | 434 / 434 | **Watch** (66 left) | OK / 5 | No | Bottom (L414) | N / N | 0 | 1 ext URL (L166 `responses`); 6 strict / 13 broad tech-table backtick cells (`pytest-*`, ruff rules) |
| `quick-commit` | `SKILL.md` (base) | 211 / 211 | OK (289 left) | **Defect** (`disable-model-invocation` before `author`) / **6** | No | Bottom (L191) | N / N | 2 | 1 ext URL (L101 Conventional Commits); 6 `agent_personas/` refs in `references/subagent-guide.md` |
| `release-prepare` | `SKILL.core.md` | 334 / 334 | OK (166 left) | OK / 5 | No | Bottom (L313) | N / N | 2 | 15 tech-table backtick cells (`skill-repo`, `go`, `node`, `python`, `docs-only` ×3 tables) |
| `release-publish` | `SKILL.core.md` | 337 / 337 | OK (163 left) | **Defect** (`argument-hint` before `author`) / 5 | No | Bottom (L316) | N / N | 2 | **2 outside-dir links** L314 (`../../install.sh`, `../../install.ps1`) |
| `rust-qa` | `SKILL.specialized.md` | 475 / **475** | **Near cap (25 left)** | OK / 5 | No | Bottom (L455) | N / N | 0 | 2 ext URLs (L203 `mockall`, `wiremock`); 11 strict / 12 broad tech-table backtick cells (`clippy`, `rustfmt`, crates) |
| `sdd-docs` | `SKILL.core.md` | 286 / 286 | OK (214 left) | OK / 5 | **Yes** | Bottom (L257) | Y / Y | 0 | 11 broad tech-table backtick cells (spec paths, not Companion Skills) |
| `sdd-plan-next-phase` | `SKILL.core.md` | 281 / 281 | OK (219 left) | OK / 5 | **Yes** | Bottom (L250) | Y / Y | 2 | Clean |
| `sdd-populate-tasks` | `SKILL.core.md` | 284 / 284 | OK (216 left) | OK / 5 | **Yes** | Bottom (L262) | Y / Y | 1 | Illustrative blockquote link L208: `phases/phase-<prev>/tasks.md` (inside template snippet, not a live link) |
| `sdd-rotate-phase` | `SKILL.core.md` | 329 / 329 | OK (171 left) | **Defect** (`user-invocable`, `disable-model-invocation` before `author`) / **7** | No | Bottom (L237) | N / N | 1 | **2 broken outside-dir links** L132 & L269 (`../specs/phases/phase-17/plan.md`); 8 broad tech-table backtick cells (spec paths) |
| `sdd-status` | `SKILL.core.md` | 173 / 173 | OK (327 left) | **Defect** (`user-invocable`, `disable-model-invocation` before `author`) / 5 | No | Bottom (L133) | N / N | 3 | Clean |
| `sdd-validate` | `SKILL.core.md` | 275 / 275 | OK (225 left) | OK / 5 | **Yes** | Bottom (L254) | Y / Y | **6** | Clean |
| `skill-creator` | `SKILL.md` (base) | 482 / **483** *(no EOF `\n`)* | **Near cap (17 left)** | OK / 5 | No | **Missing** | N / N | **5** | Bundles `agents/` (3 files), `eval-viewer/`, `scripts/`, `BOB_COMPATIBILITY.md`, `LICENSE.txt` |
| `task-commit` | `SKILL.core.md` | 146 / 146 | OK (354 left) | OK / 5 | No | Bottom (L124) | N / N | 0 | Clean |
| `task-implement` | `SKILL.core.md` | 107 / 107 | OK (393 left) | OK / 5 | No | Bottom (L85) | N / N | 0 | Clean |
| `task-merge` | `SKILL.core.md` | 247 / 247 | OK (253 left) | OK / 5 | No | **TOP (L34/247)** | N / N | 1 | **3 hardcoded `/opt/homebrew/bin/gh` paths** (L79, L191, L232) |
| `task-verify` | `SKILL.core.md` | 115 / 115 | OK (385 left) | OK / 5 | No | Bottom (L88) | N / Y | 0 | Clean |

**Template-variant grouping summary:**
- **`SKILL.core.md` (12 skills):** `release-prepare`, `release-publish`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-commit`, `task-implement`, `task-merge`, `task-verify`
- **`SKILL.specialized.md` (5 skills):** `git-workflows`, `github-cli`, `go-qa`, `python-qa`, `rust-qa`
- **`SKILL.md` base (3 skills):** `persona-creator`, `quick-commit`, `skill-creator`
- **`SKILL.minimal.md` (0 skills):** No skill is both short, standalone, and lacking `references/` or companion relationships.

**Untagged fenced code blocks breakdown (34 total across 11 skills):** `persona-creator` (9: L384, L393, L402, L411, L445, L453, L462, L472, L492), `sdd-validate` (6: L65, L87, L93, L99, L138, L148), `skill-creator` (5: L121, L131, L243, L269, L401), `sdd-status` (3: L38, L44, L104), `quick-commit` (2: L65, L120), `release-prepare` (2: L193, L277), `release-publish` (2: L73, L114), `sdd-plan-next-phase` (2: L91, L207), `sdd-populate-tasks` (1: L172), `sdd-rotate-phase` (1: L207), `task-merge` (1: L114).

**Single-token backtick table cells (`grep -c '| \`[a-z-]*\` |' skills/*/SKILL.md`):** 51 total across 6 skills — `release-prepare` (15), `rust-qa` (11), `go-qa` (10), `python-qa` (6), `persona-creator` (5), `github-cli` (4). **Zero** appear in any `## Companion Skills` table. (A broader regex matching slashes/uppercase/dots/angle-brackets also hits technical rows in `python-qa` +7, `rust-qa` +1, `sdd-docs` +11, and `sdd-rotate-phase` +8.)

**Broken `references/*.md` links inside `skills/github-cli/SKILL.md` (9 exact paths):** `references/releases.md` (L133), `references/projects.md` (L136), `references/gists.md` (L137), `references/codespaces.md` (L138), `references/search.md` (L139), `references/secrets-variables.md` (L140), `references/labels.md` (L141), `references/extensions.md` (L142), `references/api.md` (L143).

**Frontmatter `uses_subagents` note:** All 20 skills put `uses_subagents` inside `metadata:`. The 4 ordering defects place allowed optional fields *before* `author` inside `metadata:` instead of *after* `uses_subagents` (`quick-commit`, `release-publish`, `sdd-rotate-phase`, `sdd-status`).

---

### B. Directory Structure & `references/` Gap Matrix

| Skill | `README.md` | `subagent-guide.md` | `companion-skills.md` | `troubleshooting.md` | `cross-skill-map.md` | `file-output.md` candidate? | `references/*.md` with `^## Contents` | Extra top-level dirs |
|---|---|---|---|---|---|---|---|---|
| `git-workflows` | Yes | Yes (N/A, 21L) | Yes | Yes | No | No | **0 / 6** | `eval-viewer/`, `evals/`, **`reference/`**, `scripts/`, `templates/` |
| `github-cli` | Yes | — (`false`) | **No** | **No** | No | No | 4 / 5 *(only `README.md` missing)* | *(none — `references/README.md` only)* |
| `go-qa` | Yes | Yes (92L) | Yes | **No** | No | No | **0 / 5** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `persona-creator` | **No** | — (`false`) | **No** | **No** | No | No | 2 / 5 | `eval-viewer/`, `evals/`, `scripts/` |
| `python-qa` | Yes | Yes (99L) | Yes | **No** | No | No | **0 / 6** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` *(also `.gitkeep`)* |
| `quick-commit` | Yes | Yes (216L) | Yes | **No** | No | No | **0 / 4** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `release-prepare` | Yes | Yes (56L) | Yes | **No** | No | **Candidate** (`RELEASE_NOTES.md`, `CHANGELOG.md`, `VERSION`) | 2 / 7 | `eval-viewer/`, `evals/`, `scripts/` |
| `release-publish` | Yes | Yes (80L) | Yes | **No** | No | Optional (`VERSION`, release tag) | 2 / 6 | `eval-viewer/`, `evals/`, `scripts/` |
| `rust-qa` | Yes | Yes (97L) | Yes | **No** | No | No | **0 / 6** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` *(also `.gitkeep`)* |
| `sdd-docs` | Yes | Yes (235L) | Yes | Yes | Yes | **Candidate** (`specs/*.md`) | 2 / 8 | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `sdd-plan-next-phase` | Yes | Yes (58L) | Yes | Yes | No | Low (draft-only per `DEC-018`) | **0 / 5** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `sdd-populate-tasks` | Yes | Yes (61L) | Yes | Yes | No | **Candidate** (`specs/tasks.md`) | **0 / 5** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `sdd-rotate-phase` | Yes | Yes (191L) | Yes | Yes | No | **Candidate** (`specs/phases/phase-XX/*`) | 2 / 8 | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `sdd-status` | Yes | Yes (192L) | Yes | Yes | No | Optional (syncs `specs/*.md`) | 2 / 7 | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `sdd-validate` | Yes | Yes (128L) | Yes | Yes | No | No (read-only report per `DEC-018`) | **0 / 5** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `skill-creator` | **No** | — (`false`) | **No** | **No** | No | No | 7 / 9 | `agents/` (3 files), `eval-viewer/`, `scripts/` |
| `task-commit` | Yes | — (`false`) | Yes | Yes | No | No | **0 / 4** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `task-implement` | Yes | — (`false`) | Yes | Yes | No | No | **0 / 4** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `task-merge` | Yes | — (`false`) | Yes | Yes | No | No | **0 / 4** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| `task-verify` | Yes | Yes (117L) | Yes | Yes | No | No | **0 / 5** | `eval-viewer/`, `evals/`, `scripts/`, `templates/` |
| **Totals** | **18 / 20** | **14 / 20** *(13 active + 1 N/A)* | **17 / 20** | **11 / 20** | **1 / 20** | **4 candidates** *(+2 optional)* | **23 / 114** *(91 missing)* | — |

### C. `references/subagent-guide.md` Template Gap Breakdown (All 13 Active Guides + `git-workflows`)

All 14 guides pass `bash scripts/ci-validate-openers.sh` (exit 0) and every persona named in an opener exists in `agent_personas/`. However, **0 of 13** active guides satisfy the structural requirements of `templates/skills/references/subagent-guide.md`:

| Skill | Lines | Canonical opener(s) found | `## Contents` | `## Persona inventory` | `## Required opener format` | `## Validation` | `### When to Spawn` | Mandatory wording | Max-2 fallback | `"warnings"` JSON | `agent_personas/` path refs |
|---|---:|---|---|---|---|---|---|---|---|---|---:|
| `go-qa` | 92 | `go-qa-runner` | No | No | No | No | No | No | No | No | 0 |
| `python-qa` | 99 | `python-qa-runner` | No | No | No | No | No | No | No | No | 0 |
| `quick-commit` | 216 | `quick-commit-agent` (×2) | No | No | No | No | No | No | No | No | **6** (L147, L168, L212, L214–L216) |
| `release-prepare` | 56 | `release-changelog-validator` | No | No | No | No | No | No | No | No | 0 |
| `release-publish` | 80 | `release-preflight-clean-tree`, `release-preflight-tag-check`, `release-preflight-test-suite` | No | No | No | No | No | No | No | No | 0 |
| `rust-qa` | 97 | `rust-qa-runner` | No | No | No | No | No | No | No | No | 0 |
| `sdd-docs` | 235 | `sdd-snapshot-agent`, `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner` | No | No | No | No | **Yes** | No | No | **Yes** | 0 |
| `sdd-plan-next-phase` | 58 | `git-workflows-runner`, `gh-workflows-runner` | No | No | No | No | No | No | No | No | 0 |
| `sdd-populate-tasks` | 61 | `git-workflows-runner`, `gh-workflows-runner` | No | No | No | No | No | No | No | No | 0 |
| `sdd-rotate-phase` | 191 | `sdd-snapshot-agent`, `git-workflows-runner`, `gh-workflows-runner` | No | No | No | No | **Yes** | No | No | **Yes** | 0 |
| `sdd-status` | 192 | `sdd-status-analyzer`, `git-workflows-runner`, `gh-workflows-runner`, `quick-commit-agent` | No | No | No | No | **Yes** | No | No | **Yes** | 0 |
| `sdd-validate` | 128 | `git-workflows-runner`, `gh-workflows-runner` | No | No | No | No | No | No | No | No | 0 |
| `task-verify` | 117 | `go-qa-runner`, `python-qa-runner` | No | No | No | No | No | No | No | No | 0 |
| `git-workflows` *(N/A)* | 21 | *(none — `uses_subagents: false`)* | No | No | No | No | No | No | No | No | 0 |

---

## Detailed List of `references/*.md` Files Lacking `## Contents` TOC

Exact inventory: **91 of 114** `references/*.md` files lack a `^## Contents` heading (0 files are one-line `Not applicable` stubs). The **23 files that already have `## Contents`** are in `github-cli` (4/5), `persona-creator` (2/5), `release-prepare` (2/7), `release-publish` (2/6), `sdd-docs` (2/8), `sdd-rotate-phase` (2/8), `sdd-status` (2/7), and `skill-creator` (7/9).

### `git-workflows` (6/6 lacking `## Contents`)
- `skills/git-workflows/references/branching.md` (298 lines)
- `skills/git-workflows/references/commits.md` (604 lines)
- `skills/git-workflows/references/companion-skills.md` (138 lines)
- `skills/git-workflows/references/pull-requests.md` (508 lines)
- `skills/git-workflows/references/subagent-guide.md` (21 lines)
- `skills/git-workflows/references/troubleshooting.md` (464 lines)

### `github-cli` (1/5 lacking `## Contents`)
- `skills/github-cli/references/README.md` (91 lines)

### `go-qa` (5/5 lacking `## Contents`)
- `skills/go-qa/references/ci-templates.md` (416 lines)
- `skills/go-qa/references/companion-skills.md` (94 lines)
- `skills/go-qa/references/linting-config.md` (360 lines)
- `skills/go-qa/references/subagent-guide.md` (92 lines)
- `skills/go-qa/references/testing-patterns.md` (648 lines)

### `persona-creator` (3/5 lacking `## Contents`)
- `skills/persona-creator/references/persona-design-patterns.md` (422 lines)
- `skills/persona-creator/references/platform-bob-fallback.md` (222 lines)
- `skills/persona-creator/references/platform-bob-orchestrator.md` (203 lines)

### `python-qa` (6/6 lacking `## Contents`)
- `skills/python-qa/references/ci-templates.md` (501 lines)
- `skills/python-qa/references/companion-skills.md` (96 lines)
- `skills/python-qa/references/linting-config.md` (586 lines)
- `skills/python-qa/references/subagent-guide.md` (99 lines)
- `skills/python-qa/references/testing-patterns.md` (568 lines)
- `skills/python-qa/references/type-annotation-guide.md` (641 lines)

### `quick-commit` (4/4 lacking `## Contents`)
- `skills/quick-commit/references/branch-strategy.md` (129 lines)
- `skills/quick-commit/references/companion-skills.md` (73 lines)
- `skills/quick-commit/references/conventional-commits.md` (388 lines)
- `skills/quick-commit/references/subagent-guide.md` (216 lines)

### `release-prepare` (5/7 lacking `## Contents`)
- `skills/release-prepare/references/changelog-format.md` (176 lines)
- `skills/release-prepare/references/companion-skills.md` (95 lines)
- `skills/release-prepare/references/project-detection.md` (221 lines)
- `skills/release-prepare/references/script-reference.md` (442 lines)
- `skills/release-prepare/references/subagent-guide.md` (56 lines)

### `release-publish` (4/6 lacking `## Contents`)
- `skills/release-publish/references/companion-skills.md` (99 lines)
- `skills/release-publish/references/install-script-guide.md` (182 lines)
- `skills/release-publish/references/script-reference.md` (256 lines)
- `skills/release-publish/references/subagent-guide.md` (80 lines)

### `rust-qa` (6/6 lacking `## Contents`)
- `skills/rust-qa/references/ci-templates.md` (298 lines)
- `skills/rust-qa/references/companion-skills.md` (95 lines)
- `skills/rust-qa/references/linting-config.md` (416 lines)
- `skills/rust-qa/references/subagent-guide.md` (97 lines)
- `skills/rust-qa/references/testing-patterns.md` (697 lines)
- `skills/rust-qa/references/unsafe-guidelines.md` (204 lines)

### `sdd-docs` (6/8 lacking `## Contents`)
- `skills/sdd-docs/references/companion-skills.md` (55 lines)
- `skills/sdd-docs/references/cross-skill-map.md` (93 lines)
- `skills/sdd-docs/references/doc-conventions.md` (175 lines)
- `skills/sdd-docs/references/subagent-guide.md` (235 lines)
- `skills/sdd-docs/references/task-ordering-guide.md` (197 lines)
- `skills/sdd-docs/references/troubleshooting.md` (185 lines)

### `sdd-plan-next-phase` (5/5 lacking `## Contents`)
- `skills/sdd-plan-next-phase/references/companion-skills.md` (66 lines)
- `skills/sdd-plan-next-phase/references/phase-structure-guide.md` (225 lines)
- `skills/sdd-plan-next-phase/references/quick-reference.md` (130 lines)
- `skills/sdd-plan-next-phase/references/subagent-guide.md` (58 lines)
- `skills/sdd-plan-next-phase/references/troubleshooting.md` (125 lines)

### `sdd-populate-tasks` (5/5 lacking `## Contents`)
- `skills/sdd-populate-tasks/references/companion-skills.md` (62 lines)
- `skills/sdd-populate-tasks/references/quick-reference.md` (144 lines)
- `skills/sdd-populate-tasks/references/subagent-guide.md` (61 lines)
- `skills/sdd-populate-tasks/references/task-ordering-guide.md` (237 lines)
- `skills/sdd-populate-tasks/references/troubleshooting.md` (164 lines)

### `sdd-rotate-phase` (6/8 lacking `## Contents`)
- `skills/sdd-rotate-phase/references/companion-skills.md` (73 lines)
- `skills/sdd-rotate-phase/references/phase-rotation-patterns.md` (138 lines)
- `skills/sdd-rotate-phase/references/plan-md-trimming-guide.md` (128 lines)
- `skills/sdd-rotate-phase/references/rotation-checklist.md` (157 lines)
- `skills/sdd-rotate-phase/references/subagent-guide.md` (191 lines)
- `skills/sdd-rotate-phase/references/troubleshooting.md` (317 lines)

### `sdd-status` (5/7 lacking `## Contents`)
- `skills/sdd-status/references/commit-patterns.md` (106 lines)
- `skills/sdd-status/references/companion-skills.md` (65 lines)
- `skills/sdd-status/references/status-commit-guide.md` (207 lines)
- `skills/sdd-status/references/subagent-guide.md` (192 lines)
- `skills/sdd-status/references/troubleshooting.md` (135 lines)

### `sdd-validate` (5/5 lacking `## Contents`)
- `skills/sdd-validate/references/companion-skills.md` (64 lines)
- `skills/sdd-validate/references/quick-reference.md` (146 lines)
- `skills/sdd-validate/references/subagent-guide.md` (128 lines)
- `skills/sdd-validate/references/troubleshooting.md` (200 lines)
- `skills/sdd-validate/references/validation-rules.md` (165 lines)

### `skill-creator` (2/9 lacking `## Contents`)
- `skills/skill-creator/references/output-patterns.md` (86 lines)
- `skills/skill-creator/references/workflows.md` (28 lines)

### `task-commit` (4/4 lacking `## Contents`)
- `skills/task-commit/references/commit-message-guide.md` (146 lines)
- `skills/task-commit/references/companion-skills.md` (254 lines)
- `skills/task-commit/references/pr-creation-guide.md` (127 lines)
- `skills/task-commit/references/troubleshooting.md` (81 lines)

### `task-implement` (4/4 lacking `## Contents`)
- `skills/task-implement/references/companion-skills.md` (240 lines)
- `skills/task-implement/references/dependency-checking.md` (157 lines)
- `skills/task-implement/references/implementation-guide.md` (130 lines)
- `skills/task-implement/references/troubleshooting.md` (120 lines)

### `task-merge` (4/4 lacking `## Contents`)
- `skills/task-merge/references/companion-skills.md` (109 lines)
- `skills/task-merge/references/merge-strategies.md` (72 lines)
- `skills/task-merge/references/review-checklist.md` (63 lines)
- `skills/task-merge/references/troubleshooting.md` (160 lines)

### `task-verify` (5/5 lacking `## Contents`)
- `skills/task-verify/references/companion-skills.md` (252 lines)
- `skills/task-verify/references/parallel-verification.md` (120 lines)
- `skills/task-verify/references/subagent-guide.md` (117 lines)
- `skills/task-verify/references/toolchain-detection.md` (163 lines)
- `skills/task-verify/references/troubleshooting.md` (232 lines)

*(Note: `skills/git-workflows/reference/` contains 4 additional duplicate `.md` files identical to `references/`; deduplicating that directory removes them from the maintenance surface.)*

---

## Benefit Classification Table

All 20 skills are classified into **High Benefit** (12), **Medium Benefit** (6), **Low Benefit** (0), or **Targeted / Exempt with rationale** (2) to inform `T29-02` scope confirmation.

| Skill | Template Variant | Classification | Primary Rationale & Key Actions |
|---|---|---|---|
| `quick-commit` | `SKILL.md` (base) | **High Benefit** | Active `uses_subagents: true` / `spawn_subagent` mismatch; FM order defect + 6 `example_prompts`; 6 `agent_personas/` refs in `subagent-guide.md`; missing `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, `troubleshooting.md`, TOCs (0/4) |
| `sdd-rotate-phase` | `SKILL.core.md` | **High Benefit** | Active SDD writer; FM order defect + 7 `example_prompts`; ad-hoc Mandatory Rule; 2 broken `../specs/phases/phase-17/plan.md` links; missing `ask_followup_question`, bold offload row, `## Subagent Delegation`, `Operating Assumptions`, TOCs (2/8) |
| `sdd-validate` | `SKILL.core.md` | **High Benefit** | `uses_subagents: true` vs. `N/A` usage-patterns contradiction; 6 untagged fences; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, bold offload row, `## Subagent Delegation`, `subagent-guide.md` sections, TOCs (0/5) |
| `release-publish` | `SKILL.core.md` | **High Benefit** | Critical release gate; FM order defect (`argument-hint`); 2 outside-dir `../../install.*` links; already has `ask_followup_question` but lacks `## ⚠️ Mandatory Rules`, bold offload row, `## Subagent Delegation`, `troubleshooting.md`, TOCs (2/6) |
| `release-prepare` | `SKILL.core.md` | **High Benefit** | Critical release prep; already has `ask_followup_question` but lacks `## ⚠️ Mandatory Rules`, bold offload row, `## Subagent Delegation`, `Operating Assumptions`, `troubleshooting.md`, `subagent-guide.md` sections, TOCs (2/7) |
| `sdd-docs` | `SKILL.core.md` | **High Benefit** | Core SDD writer; ad-hoc Mandatory Rule to consolidate; missing `ask_followup_question`, bold offload row, `## Subagent Delegation`, `subagent-guide.md` sections, TOCs (2/8) |
| `sdd-plan-next-phase` | `SKILL.core.md` | **High Benefit** | Core SDD planner; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, bold offload row, `## Subagent Delegation`, `subagent-guide.md` sections, TOCs (0/5) |
| `sdd-populate-tasks` | `SKILL.core.md` | **High Benefit** | Core SDD writer; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, bold offload row, `## Subagent Delegation`, `subagent-guide.md` sections, TOCs (0/5) |
| `sdd-status` | `SKILL.core.md` | **High Benefit** | Core SDD status skill; FM order defect; 3 untagged fences; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, bold offload row, `## Subagent Delegation`, `Operating Assumptions`, TOCs (2/7) |
| `task-verify` | `SKILL.core.md` | **High Benefit** | Active orchestrator of QA subagents; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, bold offload row, `## Subagent Delegation`, `Operating Assumptions`, `subagent-guide.md` sections, TOCs (0/5) |
| `task-merge` | `SKILL.core.md` | **High Benefit** | Top-placed `## Companion Skills` (L34/247); 3 hardcoded `/opt/homebrew/bin/gh` paths; missing `## ⚠️ Mandatory Rules`, `ask_followup_question`, `Operating Assumptions`, TOCs (0/4) |
| `github-cli` | `SKILL.specialized.md` | **High Benefit** | 9 broken `references/*.md` links; missing `## Companion Skills`, `companion-skills.md`, `troubleshooting.md`, trailing newline; `references/README.md` lacks `## Contents`. Full fix high value; monitor 401-line cap |
| `go-qa` | `SKILL.specialized.md` | **Medium Benefit** | `uses_subagents: true` persona-host clarity gap; lacks `## ⚠️ Mandatory Rules`, `ask_followup_question`, `troubleshooting.md`, `subagent-guide.md` sections, TOCs (0/5); 84-line headroom |
| `python-qa` | `SKILL.specialized.md` | **Medium Benefit** | Same as `go-qa`; 66-line headroom; TOCs (0/6) |
| `rust-qa` | `SKILL.specialized.md` | **Medium Benefit** | Same as `go-qa`; **only 25-line headroom** (requires prose extraction to `references/`); TOCs (0/6) |
| `git-workflows` | `SKILL.specialized.md` | **Medium Benefit** | Clean `uses_subagents: false` posture and safety checks, **but** duplicate `reference/` dir (4 identical files) + 16 singular links; lacks `## ⚠️ Mandatory Rules`, `ask_followup_question`, `Operating Assumptions`, TOCs (0/6) |
| `task-commit` | `SKILL.core.md` | **Medium Benefit** | Clean `uses_subagents: false` posture and portability; lacks `## ⚠️ Mandatory Rules`, `ask_followup_question`, `Operating Assumptions`, Core variant sections, TOCs (0/4) |
| `task-implement` | `SKILL.core.md` | **Medium Benefit** | Clean `uses_subagents: false` posture and portability; lacks `## ⚠️ Mandatory Rules`, `ask_followup_question`, `Operating Assumptions`, Core variant sections, TOCs (0/4) |
| `persona-creator` | `SKILL.md` (base) | **Targeted / Exempt (rationale)** | External-origin bundled tool (`eval-viewer/`, `evals/`, `scripts/`, `LICENSE.txt`) at **498 lines** (2-line headroom). Already has `ask_followup_question` (L93) and 2/5 TOCs. Recommend **targeted alignment** (add `README.md`, `## ⚠️ Mandatory Rules`, `## Companion Skills`, `companion-skills.md`, `troubleshooting.md`, 9 fence tags, remaining 3 TOCs, extract prose to stay ≤ 500 lines) rather than full template rewrite |
| `skill-creator` | `SKILL.md` (base) | **Targeted / Exempt (rationale)** | External-origin bundled tool (`agents/`, `eval-viewer/`, `scripts/`, `BOB_COMPATIBILITY.md`, `LICENSE.txt`) at **483 lines** (17-line headroom). Already has ad-hoc `## CRITICAL: Loop Prevention` and 7/9 TOCs. Recommend **targeted alignment** (fold Loop Prevention into `## ⚠️ Mandatory Rules` + `ask_followup_question`, add `README.md`, `## Companion Skills`, `companion-skills.md`, `troubleshooting.md`, 5 fence tags, 2 TOCs, trailing newline, extract prose to stay ≤ 500 lines) rather than full template rewrite |

---

## Recommendations for Open Decisions (`T29-02`)

### `DEC-NEEDED-P29-01` — `quick-commit` `uses_subagents` / `spawn_subagent` Mismatch

- **Observed state:** `skills/quick-commit/SKILL.md` declares `uses_subagents: true` and ships `references/subagent-guide.md` (216 lines with `quick-commit-agent`), yet contains zero `spawn_subagent` calls and explicitly claims inline-only execution at L205 and L211. Its `subagent-guide.md` also has 6 non-compliant `agent_personas/` path refs.
- **Recommendation:** **Add mandatory `spawn_subagent` delegation using `quick-commit-agent`** (matches the existing persona file in `agent_personas/quick-commit-agent.md` and `references/subagent-guide.md`), replace the `N/A` text in `### Subagent Usage Patterns`, add `## ⚠️ Mandatory Rules` + `## Subagent Delegation`, and strip `agent_personas/` paths from `references/subagent-guide.md`. This aligns with `specs/plan.md`'s default recommendation and avoids deleting an active persona contract.
- **Alternative:** Set `uses_subagents: false` and replace `references/subagent-guide.md` with a `Not applicable` stub (only choose if `quick-commit` is explicitly retired from delegated execution).

### `DEC-NEEDED-P29-02` — Adoption Scope for External-Origin / Near-500-Line Skills (`persona-creator`, `skill-creator`, `github-cli`)

- **Observed state:**
  - `persona-creator` (498 lines) and `skill-creator` (483 lines) bundle standalone scripts, eval viewers, and `agents/` directories and sit right at the 500-line cap.
  - `github-cli` (401 lines) has 9 broken `references/*.md` links, missing `## Companion Skills`, missing `companion-skills.md` & `troubleshooting.md`, and no trailing newline.
- **Recommendation:**
  - **`persona-creator` & `skill-creator`:** Apply **targeted alignment** (add `README.md`, `## ⚠️ Mandatory Rules` with `ask_followup_question`, `## Companion Skills`, missing `references/` docs and TOCs, fence tags, trailing newline, and extract concise inline examples to `references/` to stay comfortably under 500 lines), while **preserving** their specialized workflow structure and bundled `scripts/`/`eval-viewer/`/`agents/` assets intact.
  - **`github-cli`:** Apply **full `SKILL.specialized.md` alignment** plus repair or remove the **9 broken `references/*.md` links** (either author stubs/docs or convert unimplemented entries to clearly labeled planned/CLI-help notes — never leave broken links), add `companion-skills.md`, `troubleshooting.md`, `## Companion Skills`, and trailing newline.

### `DEC-NEEDED-P29-03` — Upstream `templates/skills/` Wording (`support-troubleshooter-agent`, `skills/<tier>/<name>/`)

- **Observed state:** `templates/skills/README.md`, several `.doc.md` files, `templates/skills/references/subagent-guide.md`, and `templates/skills/references/file-output.md` retain upstream `support-troubleshooter-agent`, tiered `skills/<tier>/<name>/`, and `~/support/` wording, whereas this repository uses flat `skills/<skill-name>/`.
- **Recommendation:** **Leave `templates/skills/` untouched in Phase 29** (keeps Phase 29 focused on aligning `skills/` and preserves template provenance), document the flat `skills/<name>/` adaptation rule in `specs/constitution.md` and `skills/AGENT.md` (`T29-13`), and optionally track a separate follow-up task if maintainers want `templates/skills/` localized.

### Additional Housekeeping Item Surfaced for `T29-02` Confirmation

- **`skills/git-workflows/reference/` (duplicate singular directory):** Confirm during `T29-02` whether `T29-06` / `T29-09` should update the 16 singular `reference/` links in `skills/git-workflows/SKILL.md` to `references/` and delete the 4 byte-for-byte duplicate files in `skills/git-workflows/reference/`.
- **`references/file-output.md` scope:** Confirm which of the 4 candidate file-writing skills (`sdd-docs`, `sdd-populate-tasks`, `sdd-rotate-phase`, `release-prepare`) should receive repo-adapted `references/file-output.md` documents in `T29-10` (rather than copying `~/support/` case-id boilerplate verbatim).

---

## Confirmed Adoption Scope

Confirmed by **`T29-02`** on `2026-12-23` via **`DEC-P29-01`**, **`DEC-P29-02`**, and **`DEC-P29-03`** in [`decisions.md`](decisions.md).

- **Zero per-skill exemptions:** All 20 skills adopt universal template invariants (`## Operating Assumptions`, `## ⚠️ Mandatory Rules` with `ask_followup_question`, normalized frontmatter, ≤ 500-line `SKILL.md`, bottom-placed `## Companion Skills and Agent Personas`, `README.md`, `references/companion-skills.md`, `references/troubleshooting.md`, and `## Contents` TOCs in `references/*.md`).
- **Flat layout preserved (`DEC-P29-03`):** All skills stay at `skills/<skill-name>/` (no `skills/core/` or `skills/specialized/` moves); `templates/skills/` remains unmodified in Phase 29.
- **Variant counts:** 12 `SKILL.core.md` + 5 `SKILL.specialized.md` + 3 `SKILL.md` (base / targeted) = **20 skills**.
- **`references/file-output.md` confirmed set (4 skills):** `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `release-prepare`.
- **Deferred cleanup:** Duplicate `skills/git-workflows/reference/` (singular) is left untouched in Phase 29 (`DEC-P29-02`) to avoid breaking external references and tracked as a follow-up cleanup candidate.

| Skill | `uses_subagents` | Template Variant | Adoption Level | `## ⚠️ Mandatory Rules` + `## Subagent Delegation` Scope | Structural / Portability Work | `references/` & `README.md` Work | Line-Budget Action (`file-output.md`) | Decision Ref |
|---|---|---|---|---|---|---|---|---|
| `sdd-docs` | `true` | `SKILL.core.md` | Full (Core) | Consolidate ad-hoc Mandatory Rule into canonical `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Add `## Position in the Workflow` & `## Hand-off`; keep `## Operating Assumptions` & bottom `## Companion Skills` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to remaining 6/8 `references/*.md` | Stay ≤ 500 (286L, 214L headroom); **add repo-adapted `references/file-output.md`** | `DEC-P29-02`, `DEC-P29-03` |
| `sdd-plan-next-phase` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Add `## Position in the Workflow` & `## Hand-off`; tag 2 untagged fences; keep `## Operating Assumptions` & bottom `## Companion Skills` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to 5/5 `references/*.md` | Stay ≤ 500 (281L, 219L headroom); **add repo-adapted `references/file-output.md`** | `DEC-P29-02`, `DEC-P29-03` |
| `sdd-populate-tasks` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Add `## Position in the Workflow` & `## Hand-off`; tag 1 untagged fence; keep `## Operating Assumptions` & bottom `## Companion Skills` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to 5/5 `references/*.md` | Stay ≤ 500 (284L, 216L headroom); **add repo-adapted `references/file-output.md`** | `DEC-P29-02`, `DEC-P29-03` |
| `sdd-rotate-phase` | `true` | `SKILL.core.md` | Full (Core) | Consolidate ad-hoc Mandatory Rule into canonical `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Fix FM order (`user-invocable`, `disable-model-invocation`) & trim 7→3–5 `example_prompts`; fix 2 broken `../specs/phases/phase-17/plan.md` links; tag 1 fence; add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to remaining 6/8 `references/*.md` | Stay ≤ 500 (329L, 171L headroom); `file-output.md` not in Phase 29 set | `DEC-P29-02`, `DEC-P29-03` |
| `sdd-status` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Fix FM order (`user-invocable`, `disable-model-invocation`); tag 3 fences; add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to remaining 5/7 `references/*.md` | Stay ≤ 500 (173L, 327L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `sdd-validate` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation`; resolve `### Subagent Usage Patterns` `N/A` contradiction | Add `## Position in the Workflow` & `## Hand-off`; tag 6 untagged fences; keep `## Operating Assumptions` & bottom `## Companion Skills` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to 5/5 `references/*.md` | Stay ≤ 500 (275L, 225L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `task-implement` | `false` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row; no `## Subagent Delegation`) | Add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off`; keep bottom `## Companion Skills` | Add `## Contents` TOCs to 4/4 `references/*.md` | Stay ≤ 500 (107L, 393L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `task-verify` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation` | Add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off`; keep bottom `## Companion Skills` | Update `subagent-guide.md` to template sections; add `## Contents` TOCs to 5/5 `references/*.md` | Stay ≤ 500 (115L, 385L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `task-commit` | `false` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row; no `## Subagent Delegation`) | Add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off`; keep bottom `## Companion Skills` | Add `## Contents` TOCs to 4/4 `references/*.md` | Stay ≤ 500 (146L, 354L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `task-merge` | `false` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row; no `## Subagent Delegation`) | Move `## Companion Skills` from top (L34) to bottom; replace 3 hardcoded `/opt/homebrew/bin/gh` paths; tag 1 fence; add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off` | Add `## Contents` TOCs to 4/4 `references/*.md` | Stay ≤ 500 (247L, 253L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `release-prepare` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (keep existing `ask_followup_question` + add bold `spawn_subagent` offload row); add `## Subagent Delegation` | Tag 2 untagged fences; add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off` | Add `references/troubleshooting.md`; update `subagent-guide.md` to template sections; add `## Contents` TOCs to remaining 5/7 `references/*.md` | Stay ≤ 500 (334L, 166L headroom); **add repo-adapted `references/file-output.md`** | `DEC-P29-02`, `DEC-P29-03` |
| `release-publish` | `true` | `SKILL.core.md` | Full (Core) | Add `## ⚠️ Mandatory Rules` (keep existing `ask_followup_question` + add bold `spawn_subagent` offload row); add `## Subagent Delegation` | Fix FM order (`argument-hint`); replace 2 outside-dir `../../install.*` links; tag 2 fences; add `## Operating Assumptions`, `## Position in the Workflow`, `## Hand-off` | Add `references/troubleshooting.md`; update `subagent-guide.md` to template sections; add `## Contents` TOCs to remaining 4/6 `references/*.md` | Stay ≤ 500 (337L, 163L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `go-qa` | `true` | `SKILL.specialized.md` | Full (Specialized) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation`; resolve `### Subagent Usage Patterns` `N/A` contradiction | Add `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, `## Routed From`; keep bottom `## Companion Skills` | Add `references/troubleshooting.md`; update `subagent-guide.md` to template sections; add `## Contents` TOCs to 5/5 `references/*.md` | Monitor cap (416L, 84L headroom); extract prose to `references/` if needed; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `python-qa` | `true` | `SKILL.specialized.md` | Full (Specialized) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation`; resolve `### Subagent Usage Patterns` `N/A` contradiction | Add `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, `## Routed From`; keep bottom `## Companion Skills` | Add `references/troubleshooting.md`; update `subagent-guide.md` to template sections; add `## Contents` TOCs to 6/6 `references/*.md` | Monitor cap (434L, 66L headroom); extract prose to `references/` if needed; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `rust-qa` | `true` | `SKILL.specialized.md` | Full (Specialized) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add `## Subagent Delegation`; resolve `### Subagent Usage Patterns` `N/A` contradiction | Add `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, `## Routed From`; keep bottom `## Companion Skills` | Add `references/troubleshooting.md`; update `subagent-guide.md` to template sections; add `## Contents` TOCs to 6/6 `references/*.md` | **Extract prose to `references/`** (475L, 25L headroom) to stay ≤ 500; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `git-workflows` | `false` | `SKILL.specialized.md` | Full (Specialized) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row; consolidate/retain `## Safety checks`; no `## Subagent Delegation`) | Add `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, `## Routed From`; keep bottom `## Companion Skills`; **defer duplicate `reference/` dir (left untouched in Phase 29)** | Add `## Contents` TOCs to 6/6 `references/*.md` (including N/A `subagent-guide.md`) | Stay ≤ 500 (233L, 267L headroom); no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `github-cli` | `false` | `SKILL.specialized.md` | Full (Specialized) | Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row; no `## Subagent Delegation`) | Add trailing newline, `## Operating Assumptions`, `## Use When`, `## Do Not Use When`, `## Routed From`, bottom `## Companion Skills`; resolve 9 broken `references/*.md` links | Add `references/companion-skills.md` & `references/troubleshooting.md`; add `## Contents` TOC to `references/README.md` (remaining 1/5) | Monitor cap (401L, 99L headroom); extract prose to `references/` if needed; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `quick-commit` | `true` | `SKILL.md` (base) | Base / Targeted | Keep `uses_subagents: true`; add `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row); add mandatory `quick-commit-agent` delegation in commit/push workflow, `## Subagent Delegation`, & bottom `## Companion Skills` (replace `N/A`) | Fix FM order (`disable-model-invocation`) & trim 6→3–5 `example_prompts`; tag 2 untagged fences; add `## Operating Assumptions` | Strip 6 `agent_personas/` path refs in `references/subagent-guide.md` (name only) & align sections; add `references/troubleshooting.md`; add `## Contents` TOCs to 4/4 `references/*.md` | Stay ≤ 500 (211L, 289L headroom); no `file-output.md` | `DEC-P29-01`, `DEC-P29-02`, `DEC-P29-03` |
| `persona-creator` | `false` | `SKILL.md` (base) | Base / Targeted | Add `## ⚠️ Mandatory Rules` (keep existing `ask_followup_question`; no `## Subagent Delegation`); preserve `STEP 0..N` workflow & bundled `scripts/`/`eval-viewer/`/`evals/` | Tag 9 untagged fences; add `## Operating Assumptions` & bottom `## Companion Skills` | Add skill `README.md`, `references/companion-skills.md`, & `references/troubleshooting.md`; add `## Contents` TOCs to remaining 3/5 `references/*.md` | **Extract verbose prose to `references/`** (498L, 2L headroom) to stay ≤ 500; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
| `skill-creator` | `false` | `SKILL.md` (base) | Base / Targeted | Fold `## CRITICAL: Loop Prevention` into canonical `## ⚠️ Mandatory Rules` (add `ask_followup_question`; no `## Subagent Delegation`); preserve `STEP 0..N` workflow & bundled `agents/`/`scripts/`/`eval-viewer/` | Add trailing newline; tag 5 untagged fences; add `## Operating Assumptions` & bottom `## Companion Skills` | Add skill `README.md`, `references/companion-skills.md`, & `references/troubleshooting.md`; add `## Contents` TOCs to remaining 2/9 `references/*.md` | **Extract verbose prose to `references/`** (483L, 17L headroom) to stay ≤ 500; no `file-output.md` | `DEC-P29-02`, `DEC-P29-03` |
