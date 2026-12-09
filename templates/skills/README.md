# templates/skills/ — Skill Template Directory

This directory contains project-neutral template files for authoring new Bob skills in the
`support-troubleshooter-agent` repository. Each template preserves the structural pattern
established by Phase 03 while replacing all source-specific content with `<placeholder>` tokens.

> **Maintainer note — provenance:** All templates here were derived from `external-references/`
> source material. Source-specific content was replaced with neutral placeholders. Files under
> `external-references/` are read-only and were never modified. The upstream skill directory that
> served as template source in Phase 01–02 was removed in Phase 03 (recoverable at tag `v1.1.0`);
> see `specs/decisions.md` DEC-P09.

---

## Overview

Skills in this repository live at `skills/<tier>/<name>/`. When a contributor or the `install.sh`
script runs, skill directories are copied from `skills/<tier>/<name>/` into `~/.bob/skills/<name>/`.
The templates here provide the canonical starting point for each file inside that directory.

---

## Tier Requirement Matrix

The table below lists which template files are **required**, **recommended**, or **optional** for
each skill tier. Use the tier that matches where the skill will live in the repository.

| Template file | `core/` tier | `specialized/` tier | Minimal / new skill |
|---|---|---|---|
| `SKILL.md` (base) or tier variant | Required | Required | Required |
| `SKILL.core.md` variant | Preferred | — | — |
| `SKILL.specialized.md` variant | — | Preferred | — |
| `SKILL.minimal.md` variant | — | — | Preferred |
| `skill-quality-checklist.md` | Required (review gate) | Required (review gate) | Recommended |
| `references/companion-skills.md` | Recommended | Optional | Optional |
| `references/cross-skill-map.md` | Recommended | Optional | — |
| `references/subagent-guide.md` | Required if `uses_subagents: true` | Required if `uses_subagents: true` | Required if `uses_subagents: true` (switch to a variant that carries the delegation section) |
| `references/troubleshooting.md` | Recommended | Recommended | Optional |
| `references/file-output.md` | Recommended for a skill that persists a file | Optional | Optional |
| `install-test-report.md.template` | Recommended | Recommended | Optional |

**Key:**
- **Required** — must be present before a PR is merged.
- **Recommended** — strongly encouraged; omit only with documented rationale.
- **Optional** — include when the skill's complexity warrants it.
- **—** — not applicable for this tier.

---

## Scaffold vs. Checklist Guidance

**Scaffolding** (use when authoring a new skill from scratch):

1. Pick the tier variant that matches where the skill will live:
   - `SKILL.core.md` → `skills/core/<name>/SKILL.md`
   - `SKILL.specialized.md` → `skills/specialized/<name>/SKILL.md`
   - `SKILL.minimal.md` → any tier when the skill body is short and self-contained
2. Copy the chosen variant into `skills/<tier>/<name>/SKILL.md`.
3. Copy any `references/` templates the tier matrix marks as required or recommended.
4. Copy `install-test-report.md.template` when you plan to document a multi-platform test run.
5. Read each template's companion `.doc.md` file (see the rule below — do **not** copy `.doc.md` files into the skill).
6. Replace every `<…>` placeholder with skill-specific content.
7. Confirm no placeholder text remains (`grep '<' skills/<tier>/<name>/SKILL.md`).

**Checklist usage** (use when reviewing or enhancing an existing skill):

1. Copy `skill-quality-checklist.md` into a scratch location or read it in-place.
2. Work through every section of the checklist against the target SKILL.md.
3. Fix all unchecked items before opening a PR.
4. Do **not** commit the checklist file into the skill directory.

---

## `.doc.md` Authoring-Aid Rule

Every template file in this directory has a companion `<template-name>.doc.md` file. These
`.doc.md` files are **authoring aids only**:

- They explain each placeholder, list validation steps, and describe optional sections.
- They are **not** copied into a skill directory. Installing a skill via `install.sh` never
  writes `.doc.md` files to `~/.bob/skills/`.
- Do not reference `.doc.md` files from within a SKILL.md body.

---

## Maintainer-Only Provenance Note

The files in this directory represent the canonical template set for Phase 03 and beyond. Only
repository maintainers should modify them. If you believe a template needs updating:

1. Open an issue or PR referencing the relevant task ID.
2. Update the companion `.doc.md` to reflect any template changes in the same PR.
3. Do not add new template files without a corresponding entry in the inventory table below
   and an update to the tier requirement matrix.

---

## Repo Authoring Flow

```
templates/skills/<template>.md          ← starting point (this directory)
        │
        │  copy + fill placeholders
        ▼
skills/<tier>/<name>/SKILL.md           ← live skill in the repository
        │
        │  install.sh copies to
        ▼
~/.bob/skills/<name>/SKILL.md           ← Bob reads from here at runtime
```

`<tier>` is either `core` or `specialized` (see `specs/constitution.md` §2.1).

---

## Template Inventory

All non-`.doc.md` template files are listed below. Every file in this directory that is not a
`.doc.md` or this README must appear in this table.

### Root-level Templates

| File | Tier | Description | Companion doc |
|------|------|-------------|---------------|
| [`SKILL.md`](SKILL.md) | All tiers (base) | Primary SKILL.md template — YAML frontmatter + full skill body with all optional section comments | [`SKILL.md.doc.md`](SKILL.md.doc.md) |
| [`SKILL.core.md`](SKILL.core.md) | `core/` | Core-tier variant — extends the base template with Position in the Workflow, Hand-off, and Companion Skills sections | [`SKILL.core.md.doc.md`](SKILL.core.md.doc.md) |
| [`SKILL.specialized.md`](SKILL.specialized.md) | `specialized/` | Specialized-tier variant — extends the base template with Use When, Do Not Use When, and Routed From sections | [`SKILL.specialized.md.doc.md`](SKILL.specialized.md.doc.md) |
| [`SKILL.minimal.md`](SKILL.minimal.md) | Any (short skills) | Minimal variant — frontmatter plus a concise body; notes `references/.gitkeep` for an empty references directory | [`SKILL.minimal.md.doc.md`](SKILL.minimal.md.doc.md) |
| [`skill-quality-checklist.md`](skill-quality-checklist.md) | All tiers | Fillable review checklist — covers frontmatter completeness, body quality, references/ hygiene, and validation steps | [`skill-quality-checklist.md.doc.md`](skill-quality-checklist.md.doc.md) |
| [`install-test-report.md.template`](install-test-report.md.template) | All tiers | Fillable install/test report for documenting multi-platform test results after `install.sh` runs | [`install-test-report.md.template.doc.md`](install-test-report.md.template.doc.md) |

### `references/` Templates

Copy one or more of these into `skills/<tier>/<name>/references/` as needed (see the tier matrix).
Every reference file carries a `## Contents` section (DEC-15-02, DEC-15-07).

| File | Description | Companion doc |
|------|-------------|---------------|
| [`references/companion-skills.md`](references/companion-skills.md) | Catalogue of companion skills with lifecycle guidance and example invocations | [`references/companion-skills.md.doc.md`](references/companion-skills.md.doc.md) |
| [`references/cross-skill-map.md`](references/cross-skill-map.md) | Comprehensive skill matrix, lifecycle flow diagram, and quick-reference selection table | [`references/cross-skill-map.md.doc.md`](references/cross-skill-map.md.doc.md) |
| [`references/subagent-guide.md`](references/subagent-guide.md) | Call patterns, variable tables, output schemas, verification scripts, and failure modes for delegatable agent personas | [`references/subagent-guide.md.doc.md`](references/subagent-guide.md.doc.md) |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Common failure modes with Symptom / Diagnosis / Remediation structure | [`references/troubleshooting.md.doc.md`](references/troubleshooting.md.doc.md) |
| [`references/file-output.md`](references/file-output.md) | Output location, file name, timestamp, case id, collision, redaction, git-ignore, and hand-off rules for a skill that persists a file | [`references/file-output.md.doc.md`](references/file-output.md.doc.md) |
