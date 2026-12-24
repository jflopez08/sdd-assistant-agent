# sdd-workflower — Rules Directory

This file describes the `rules/` directory to agents that read, load, or modify rule files.
Read this before touching any file here.

## Directory Purpose

`rules/` contains the single canonical rule file loaded by the Bob `sdd-workflower` mode into its
system context. It encodes non-negotiable constraints for agents working in any SDD-governed
project.

## Current Layout (2 files)

| File | Purpose |
|------|---------|
| `sdd-rules.md` | Single consolidated rule file containing all 91 rules across 4 ordered sections (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) |
| `AGENTS.md` | This directory guide |

> **Consolidation History:** The four former numbered rule files (`01-critical.md`,
> `02-code-style.md`, `03-testing.md`, `04-documentation.md`) were consolidated into
> `rules/sdd-rules.md` in Phase 33 (`DEC-P33-04`, `v1.27.0`). Users upgrading from earlier
> versions should run `install.sh --clean` (or `install.ps1 -Clean`) to remove the retired files
> from `~/.bob/` and avoid duplicate rule loading.

## Ordered Sections & Intra-File Precedence (`C-00`)

`rules/sdd-rules.md` is organized into four ordered Markdown sections:

| Order | Section Heading | Rule ID Range |
|-------|----------------|---------------|
| 1st (highest precedence) | `## Critical Rules (Highest Precedence)` | `C-00`–`C-19` |
| 2nd | `## Code Style Rules` | `S-01`–`S-33` |
| 3rd | `## Testing Rules` | `T-01`–`T-15` |
| 4th | `## Documentation & Process Rules` | `D-01`–`D-23` |

**Intra-file section precedence (`C-00`):** Rules in `## Critical Rules (Highest Precedence)`
override all rules in `## Code Style Rules`, `## Testing Rules`, and
`## Documentation & Process Rules` whenever a conflict exists.

## Rule-ID Maintenance Policy

1. **Never renumber existing rule IDs.** Citations such as `(C-05)`, `(C-12)`, `(S-25)`, and
   `(D-06)` are referenced across specs, skills, and frozen historical phases.
2. **Append new rules** to the end of the appropriate section using the next unused two-digit
   number for that prefix (`C-20`, `S-34`, `T-16`, `D-24`, …).
3. **Preserve suffix format:** End every rule bullet with ` (<PREFIX>-<NN>)` (e.g. `(D-24)`) so
   automated validation checks can locate and verify rule IDs cleanly.
4. **Update documentation together:** Rule additions, removals, or wording changes that affect
   normative policy require updating the active `specs/phases/phase-<NN>/tasks.md`, and any
   structural change affecting `specs/constitution.md` §7 or §8 requires explicit maintainer
   approval (`D-21`).
5. **Keep `rules/` consolidated:** Do not reintroduce numbered split rule files without a
   dedicated decision in `specs/decisions.md` and an amendment to `specs/constitution.md` §2.5.

## AGENTS.md Update Policy

Whenever a structural change occurs in `rules/` (adding, removing, or renaming a rule file, or
changing section structure / ID ranges), update this file in the **same PR** as the change.
