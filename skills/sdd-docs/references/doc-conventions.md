# Document Conventions — `sdd-docs`

File naming rules, folder layout, phase snapshot naming, CHANGELOG format, VERSION format,
and `docs/` content-type expectations for a spec-driven development (SDD) project.

---

## Contents

- [Folder Layout](#folder-layout)
- [File Naming Rules](#file-naming-rules)
- [Phase Snapshot Naming](#phase-snapshot-naming)
- [`specs/phases/README.md` Format](#specsphasesreadmemd-format)
- [CHANGELOG Format](#changelog-format)
- [VERSION Format](#version-format)
- [`docs/` Content Types](#docs-content-types)

---

## Folder Layout

```text
.
├── README.md                     ← project overview (root only)
├── CONTRIBUTING.md               ← contribution guide (root only)
├── VERSION                       ← semver string e.g. "1.4.0" (root only)
├── CHANGELOG.md                  ← append-only release log (root only)
├── specs/
│   ├── requirements.md           ← problem, goals, success criteria
│   ├── plan.md                   ← multi-phase technical roadmap (living)
│   ├── tasks.md                  ← current-phase task breakdown
│   ├── validation.md             ← acceptance gates and test mapping
│   ├── constitution.md           ← non-negotiable coding & architecture rules
│   ├── decisions.md              ← optional: ADR log (append-only)
│   ├── risk-register.md          ← optional: risk tracking table
│   ├── spec-index.md             ← optional: capability map
│   └── phases/
│       ├── README.md             ← phase history index
│       └── phase-XX/
│           ├── plan.md           ← frozen plan excerpt for this phase
│           ├── tasks.md          ← frozen tasks for this phase
│           ├── validation.md     ← frozen validation for this phase
│           └── notes.md          ← deviations, lessons, carryover
├── docs/                         ← user-facing reference docs (see below)
└── scripts/                      ← shell helpers (release.sh, ci-test.sh, etc.)
```

**Rule:** Every SDD spec file lives inside `specs/`. Never place `requirements.md`,
`tasks.md`, or similar files at the project root.

---

## File Naming Rules

| Document | Canonical path | Notes |
|----------|---------------|-------|
| Requirements | `specs/requirements.md` | Singular, lowercase |
| Plan | `specs/plan.md` | Singular, lowercase |
| Tasks | `specs/tasks.md` | Singular, lowercase |
| Validation | `specs/validation.md` | Singular, lowercase |
| Constitution | `specs/constitution.md` | Singular, lowercase |
| Decision register | `specs/decisions.md` | Singular, lowercase |
| Risk register | `specs/risk-register.md` | Hyphenated, lowercase |
| Spec index | `specs/spec-index.md` | Hyphenated, lowercase |
| Phase index | `specs/phases/README.md` | Uppercase README, per convention |

**No spaces or uppercase letters in file or folder names** (except `README.md` at any level).
Use hyphens as word separators (`risk-register.md`, not `risk_register.md`).

---

## Phase Snapshot Naming

Phase folders use zero-padded two-digit numbers:

```
specs/phases/phase-01/
specs/phases/phase-02/
...
specs/phases/phase-10/
```

Each snapshot folder contains exactly four files:

| File | Content |
|------|---------|
| `plan.md` | The Phase-N section copied verbatim from `specs/plan.md` |
| `tasks.md` | Full `specs/tasks.md` as it stood at phase close |
| `validation.md` | Full `specs/validation.md` as it stood at phase close |
| `notes.md` | Deviations, lessons learned, risks discovered, carryover items |

**Never rewrite or delete a snapshot folder.** Phase history is immutable — add only.

---

## `specs/phases/README.md` Format

The phase index must contain a table with one row per completed phase:

```markdown
| Phase | Title | Status | Snapshot |
|-------|-------|--------|----------|
| 1 | Foundation | ✅ Complete | [phase-01/](phase-01/) |
| 2 | Core Implementation | ✅ Complete | [phase-02/](phase-02/) |
| 3 | ... | 🔄 In Progress | — |
```

Add a new row when each phase completes. Do not remove rows.

---

## CHANGELOG Format

`CHANGELOG.md` follows [Keep a Changelog](https://keepachangelog.com) conventions:

```markdown
# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- …

## [1.4.0] — 2025-06-01

### Added
- …

### Changed
- …

### Fixed
- …

## [1.3.0] — 2025-04-15
…
```

**Rules:**
- Versions in descending order (newest first).
- Use `[Unreleased]` as the top section during active development.
- Promote `[Unreleased]` to a version heading on release.
- Four allowed sub-headings only: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`.
- Each entry is a bullet starting with a verb in past tense.

---

## VERSION Format

`VERSION` contains a single line with the current semver string, no leading `v`:

```
1.4.0
```

Increment according to semver semantics:

| Change type | Version bump |
|------------|-------------|
| Breaking change | MAJOR (1.x.x → 2.0.0) |
| Backward-compatible new feature | MINOR (1.3.x → 1.4.0) |
| Bug fix or patch | PATCH (1.4.0 → 1.4.1) |

During development before the first stable release, stay on `0.x.y`.

---

## `docs/` Content Types

User-facing documentation lives in `docs/` and is separate from specs. The six canonical
content types are:

| File | Purpose |
|------|---------|
| `docs/INSTALL.md` | Prerequisites, installation steps, initial configuration |
| `docs/USAGE.md` | How to use the project — commands, workflows, examples |
| `docs/TOOLS.md` | Reference for all tools, scripts, or CLI commands exposed by the project |
| `docs/ARCHITECTURE.md` | System architecture — components, data flow, deployment topology |
| `docs/INTEGRATION.md` | How to integrate with external systems, APIs, or other tools |
| `docs/OPERATIONS.md` | Day-to-day operational tasks — monitoring, maintenance, incident response |

Not every project needs all six. Create only the files that apply.

**Rule:** `docs/` is for readers and operators of the project. Specs (`specs/`) are for
developers building it. Do not mix them.
