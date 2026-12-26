# Changelog Format Reference

This document defines the canonical format for `CHANGELOG.md` entries produced by the
`release-prepare` skill across any target project.
Optional automation scripts (`validate-changelog.sh`, `cleanup.sh`), when present in the
repository, enforce these rules; otherwise apply the
[Quick Validation Checklist](#quick-validation-checklist) inline.

---

## Contents

- [Header Block](#header-block)
- [Version Heading Pattern](#version-heading-pattern)
- [Allowed Section Headings](#allowed-section-headings)
- [Blank-Line Discipline](#blank-line-discipline)
- [Bullet Entry Format](#bullet-entry-format)
- [`release-notes/RELEASE_NOTES.md` Requirements](#release-notesrelease_notesmd-requirements)
- [Conforming Entry Example](#conforming-entry-example)
- [Non-Conforming Entry Example (with Annotations)](#non-conforming-entry-example-with-annotations)
- [Quick Validation Checklist](#quick-validation-checklist)

---

## Header Block

Preserve the target project's existing `# Changelog` header block as-is. If no `CHANGELOG.md`
exists yet, scaffold a generic Keep a Changelog preamble (replacing `<project name>` with
the target repository's name):

```markdown
# Changelog

All notable changes to <project name> will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
```

A `---` horizontal rule follows the header block, separating it from the first version entry.
The version-entry format rules below apply universally regardless of project preamble wording.

---

## Version Heading Pattern

Each release begins with a level-2 heading in this exact form:

```
## [vX.Y.Z] - YYYY-MM-DD
```

Rules:
- The version is enclosed in square brackets: `[v1.6.0]`
- The version string always starts with a lowercase `v`: `v1.6.0`, not `1.6.0`
- The date follows ISO 8601 format `YYYY-MM-DD`, separated from the bracket by ` - ` (space-dash-space)
- Versions are listed in descending order (newest first)
- The heading is not preceded by a blank line when directly following `---`; otherwise it is preceded by exactly one blank line

---

## Allowed Section Headings

Exactly six `### <Section>` headings are permitted beneath a version heading.
No new headings may be added or renamed.

| Heading | Purpose |
|---|---|
| `### Added` | New files, features, or capabilities |
| `### Changed` | Modifications to existing files or behaviour |
| `### Deprecated` | Features that will be removed in a future release |
| `### Removed` | Files or features deleted in this release |
| `### Fixed` | Bug fixes |
| `### Security` | Security-related changes or patches |

Only include headings that have at least one bullet entry; omit empty sections.

---

## Blank-Line Discipline

```
## [v1.6.0] - 2026-08-28
                              ← ONE blank line
### Added
- entry one
- entry two
                              ← ONE blank line
### Changed
- entry three

## [v1.5.0] - 2026-08-27    ← preceded by ONE blank line (no extra blank lines)
```

Rules:
1. **One blank line** between the version heading and the first `### <Section>` heading.
2. **One blank line** between consecutive `### <Section>` blocks within the same version.
3. **One blank line** between the last bullet of a version and the next `## [` version heading.
4. **No trailing blank lines** at the end of a section or between the last bullet and the next `## [` heading (i.e., rule 3 gives exactly one, not two).
5. No blank lines between a `### <Section>` heading and its first bullet.

---

## Bullet Entry Format

Each entry is a single Markdown list item:

```
- **`path/to/file.ext`** — short description of change (scope, T-ID).
```

Conventions:
- Path or component name is wrapped in bold backticks: `` **`file.ext`** ``
- An em dash ` — ` (space, `—`, space) separates the path from the description
- The entry ends with the task ID in parentheses where applicable: `(T6-01)`
- Entries do not wrap across lines in the source file

---

## `release-notes/RELEASE_NOTES.md` Requirements

The `release-notes/RELEASE_NOTES.md` file must begin with a conforming version heading:

```
## [vX.Y.Z] - YYYY-MM-DD
```

This heading is the first line of the file (no preamble, no `# Changelog` header).
When present, the optional `validate-changelog.sh` script reads this file and verifies the
heading, allowed section headings, and trailing-blank-line discipline before the optional
idempotent `cleanup.sh` script (or inline Stage 1 prepend) inserts it into `CHANGELOG.md`.
If those scripts are absent, apply the [Quick Validation Checklist](#quick-validation-checklist)
inline and verify the version heading does not already exist in `CHANGELOG.md`.

---

## Conforming Entry Example

```markdown
## [v1.7.0] - 2026-09-01

### Added
- **`release-prepare/references/changelog-format.md`** — canonical format reference for CHANGELOG.md entries (`release-prepare/references/`, T7-01).
- **`scripts/validate-changelog.sh`** — validates release notes file against the CHANGELOG format (`scripts/`, T7-02).

### Changed
- **`scripts/cleanup.sh`** — calls `validate-changelog.sh` as a pre-flight gate before prepending release notes (`scripts/`, T7-03).

## [v1.6.0] - 2026-08-28
```

What makes this conforming:
- Version heading matches `## [vX.Y.Z] - YYYY-MM-DD` exactly.
- One blank line after the version heading, before `### Added`.
- One blank line between `### Added` and `### Changed`.
- One blank line between the last Changed entry and the next `## [` heading.
- No trailing blank lines inside a section.
- Bullet entries follow the `` **`path`** — description (scope, T-ID). `` pattern.

---

## Non-Conforming Entry Example (with Annotations)

```markdown
## v1.7.0 - 2026-09-01           ← ✗ missing square brackets around version

### added                          ← ✗ heading must be Title Case: ### Added
- changelog-format.md: new file   ← ✗ path not in bold backticks; no em dash
                                   ← ✗ extra blank line before ### Changed
### Changed

- cleanup.sh updated               ← ✗ blank line between heading and first bullet
## [v1.6.0] - 2026-08-28          ← ✗ no blank line before next version heading
```

Fixes required:
1. Wrap the version in brackets: `## [v1.7.0] - 2026-09-01`
2. Title-case all section headings: `### Added`, `### Changed`
3. Use `` **`path`** — description `` format for bullets
4. Remove the extra blank line between `### Added` and `### Changed`
5. Remove the blank line between `### Changed` and its first bullet
6. Add one blank line before `## [v1.6.0]`

---

## Quick Validation Checklist

| Check | Rule |
|---|---|
| File begins with `# Changelog` header | Header block present |
| Every version heading matches `## [vX.Y.Z] - YYYY-MM-DD` | Version pattern |
| Only `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security` section headings used | Allowed headings |
| One blank line between version heading and first section | Blank-line discipline |
| One blank line between sections | Blank-line discipline |
| One blank line before each new `## [` version heading | Blank-line discipline |
| No blank line between a section heading and its first bullet | Blank-line discipline |
| `release-notes/RELEASE_NOTES.md` begins with `## [vX.Y.Z] - YYYY-MM-DD` | Release notes gate |
| Version heading `## [vX.Y.Z]` does not already exist in `CHANGELOG.md` | Duplicate-version check |

> **Note:** `validate-changelog.sh` and `cleanup.sh` are optional automation helpers. When
> absent from a consumer repository, verify every row above inline before prepending the entry
> to `CHANGELOG.md`.
