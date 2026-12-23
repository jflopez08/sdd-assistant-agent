# sdd-workflower — Rules Directory

This file describes the `rules/` directory to agents that read, load, or modify rule files.
Read this before touching any file here.

## Directory Purpose

`rules/` contains reusable rule files that the Bob `sdd-workflower` mode loads into its
system context. These files encode non-negotiable constraints for agents working in any
SDD-governed project.

## Load Order — Numeric Prefix Convention

Files are named with a **zero-padded two-digit numeric prefix** that determines load order:

```
rules/<NN>-<slug>.md
```

- `<NN>` — zero-padded integer (`01`, `02`, …).
- `<slug>` — lowercase kebab-case (e.g. `critical`, `code-style`).

Files are loaded in **ascending numeric order**. Lower prefix = higher precedence:
`01-critical.md` is always loaded before `02-code-style.md`.

## Current Rule Files (4 files)

| File | Load Order | Contents |
|------|-----------|---------|
| `01-critical.md` | 1st (highest precedence) | Hard stop constraints — C-01 … C-19 |
| `02-code-style.md` | 2nd | SKILL.md schema, scripts, markdown style — S-01 … S-33 |
| `03-testing.md` | 3rd | Script and YAML testing requirements |
| `04-documentation.md` | 4th | PR, review, and documentation standards |

## Precedence Rule

Rules in `01-critical.md` override all other rule files. When any rule in
`02-code-style.md`, `03-testing.md`, or `04-documentation.md` contradicts a rule in
`01-critical.md`, the `01-critical.md` rule wins. (C-00)

## File Naming Requirements

Every file in `rules/` must match the pattern `^[0-9]{2}-[a-z][a-z0-9-]*\.md$`.

- Two digits, leading zero if `< 10`.
- Slug is lowercase kebab-case.
- Examples: `01-critical.md`, `10-deployment.md`.

Verify the pattern manually before committing a new rule file.
CI enforcement via `scripts/ci-validate.sh` is planned but not yet active.

## Adding a New Rule File

1. Choose the **next available unused prefix integer** (append to the sequence — do not
   insert in the middle unless you renumber surrounding files).
2. Name it `<NN>-<slug>.md` following the pattern above.
3. Register it in `docs/ARCHITECTURE.md` rule files table and in the rule file list in
   `modes/sdd-workflower.yaml` (operating rule 11), using the full numbered filename.
4. Update this `AGENTS.md` file with the new entry in the inventory table.

## Renumbering Existing Files

Renumbering is a **breaking change**: any Bob mode YAML, install script, or external reference
that names a rule file by its full filename will break. Renumbering requires:

1. A dedicated task in `specs/tasks.md` for the rename.
2. A companion task to update all references (modes, install scripts, `docs/ARCHITECTURE.md`,
   `README.md`, `specs/constitution.md` examples).
3. A `MAJOR` version bump if it changes the order of already-published rule files.

## AGENTS.md Update Policy

When a rule file is added, removed, or renamed, update this file in the **same PR** as the
structural change.
