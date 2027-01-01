# sdd-assistant — Rules Directory

This file describes the `rules/` directory to agents that read, load, or modify rule files.
Read this before touching any file here.

## Directory Purpose

`rules/` contains the single canonical rule file loaded by the Bob `sdd-assistant` mode
(`modes/sdd-assistant.yaml`) into its system context (installed to
`<workspace>/.bob/rules-sdd-assistant/sdd-rules.md` for workspace installs or
`~/.bob/rules-sdd-assistant/sdd-rules.md` globally; resolved workspace-first with global
fallback). It encodes non-negotiable constraints for agents working in any SDD-governed
project.

## Current Layout (2 files)

| File | Purpose |
|------|---------|
| `sdd-rules.md` | Single consolidated rule file (**155 lines**) containing all 95 unchanged rule IDs (**50 always-on** across 4 general SDD sections incl. `S-25`–`S-27`/`S-30` & `D-08` + **45 conditional** in the 5th `Skills-Repository Rules (Conditional)` section grouped under 3 `###` sub-headings, incl. `S-20`–`S-24` with advisory `S-22`, whose single canonical trigger excludes `.bob/`, `~/.bob/`, `$HOME\.bob\`) with a Pass-4-safe 4-row prefix lookup table in the header and canonical leading-prefix format |
| `AGENTS.md` | This directory guide |

> **Consolidation History:** The four former numbered rule files (`01-critical.md`,
> `02-code-style.md`, `03-testing.md`, `04-documentation.md`) were consolidated into
> `rules/sdd-rules.md` in Phase 33 (`DEC-P33-04`, `v1.27.0`). In Phase 34 (`DEC-P34-06`,
> `v1.28.0`), non-critical orchestrator rules previously embedded in the mode YAML
> were consolidated into `rules/sdd-rules.md` (`C-20`, `D-24`–`D-26`, 95 rules total) and every
> rule bullet was standardized to leading prefix format (`- (<PREFIX>-<NN>) <Rule-definition>`).
> In Phase 36 (`DEC-P36-04`, `v1.30.0`), the rule install target moved to the mode-scoped
> `rules-sdd-assistant/` directory (avoiding workspace-wide `.bob/rules/` leakage). Users
> upgrading from earlier versions should run `install.sh --clean` (or `install.ps1 -Clean`)
> to remove retired rule files and the legacy pre-v1.30.0 rules directory and avoid duplicate
> rule loading. In Phase 37 (`DEC-P37-01`, `DEC-P37-03`, `DEC-P37-04`), skill-repo-only rules
> moved into a conditional 5th section `## Skills-Repository Rules` (zero IDs renumbered or
> dropped; undefined references generalized), `C-20` added `name: "<persona>"` and precedence,
> `D-15` added `none (<reason>)`, `D-22` added 3-step `<base-branch>` resolution (default
> `main`), and `D-25` Step 4 added the missing-`specs/` offer-bootstrap fallback with 4
> standalone/read-only exceptions. In Phase 38, `C-14` dropped `create_pull_request` in favor
> of `git-workflows` / `gh pr create` after `GATE-PR` (`C-16`), `S-25` (referenced by `D-23`) added
> canonical non-task branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`),
> `D-24` became a universal active/new-phase `<= 1,000`-line ceiling (pre-existing
> `Status: 🔒 Frozen` phases exempt), `D-25` Step 4 adopted the 4-state missing-`specs/`
> precondition, and Portability Correction #2 removed repo-only citations (`DEC-P*`,
> `modes/sdd-assistant.yaml`, `specs/constitution.md §2.6`), enforced by `scripts/ci-lint.sh`
> Passes 4 & 5. In Phase 39, `C-02` forbade `--force`/`-f` and permitted
> `--force-with-lease` on personal task/phase branches only after explicit `GATE-PUSH` (`C-19`)
> approval naming the branch (never on `<base-branch>`), `S-26` expanded to all 11 standard
> Conventional Commits types (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`,
> `build`, `ci`, `chore`, `revert`), `D-08` moved next to `D-09` in always-on
> `## Documentation & Process Rules` (95 rules preserved), the conditional Skills-Repository
> trigger excluded `.bob/`, `~/.bob/`, and `$HOME\.bob\`, `T-05`/`T-06` added
> `-not -path './.bob/*'`, and DRY Linux/macOS + Windows/PowerShell OS-awareness equivalents
> were added. In Phase 40 (`#89`, `#91`), 18 source-repository rules (`S-14`–`S-19`,
> `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) were relocated under
> `## Skills-Repository Rules (Conditional)` (**55 always-on + 40 conditional = 95 rules**
> preserved; `D-08` remains always-on next to `D-09`), `S-15` required `set -euo pipefail` for
> Bash with an explicit `set -uo pipefail` exception for multi-check/test-aggregating runners
> plus PowerShell `.ps1` strict mode (`$ErrorActionPreference = 'Stop'`,
> `Set-StrictMode -Version Latest`), and `D-22` defined the single canonical **5-step
> `<base-branch>` resolution ladder** (explicit → PR `baseRefName` → `specs/constitution.md` →
> `symbolic-ref`/`origin/main`/`origin/master`/local `main`/`master` → halt & ask or
> `comment`/`blocked` in read-only subagents). In Phase 41 (`#105`, `#109`, `#110`), 5 rules
> (`S-20`–`S-24`, keeping `S-22` advisory) were relocated under
> `## Skills-Repository Rules (Conditional)` (**50 always-on + 45 conditional = 95 unchanged
> rule IDs**; `S-25`–`S-27`/`S-30` and `D-08` remain always-on), `T-10` standardized on
> `Validation block`, and `D-03` updated to reference `(resolved per D-22)`. In Phase 43
> (`#124`*, `#125`*, `#126`*, `#136`; **155 lines**, 95 rules preserved), a Pass-4-safe 4-row
> Markdown prefix lookup table was added to the header, an OS-aware `D-08`/`D-09` vs.
> `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence and 3 `###` sub-headings organized
> `## Skills-Repository Rules (Conditional)`, `C-20` added a bounded small-edit inline clause,
> `D-25` Step 1.5 required explicit `--phase <NN>` for `chore/phase-<NN>-closeout` and
> `docs/phase-<NN>-plan`, and canonical zero-padded numeric `T<NN>-<XX>` grammar replaced
> workstream-suffixed task IDs (incl. `D-03` `T02-01`). In Phase 45 (`#162`; **155 lines**,
> 95 unchanged rule IDs preserved), `C-02`, `C-14`, `C-15`–`C-19`, and `D-15` migrated from
> numbered gates to named confirmation gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`,
> `GATE-MERGE`, `GATE-RELEASE`).

## Ordered Sections & Intra-File Precedence (`C-00`)

`rules/sdd-rules.md` is organized into five ordered Markdown sections (four always-on general
SDD sections totaling **50 rules** plus one conditional section totaling **45 rules** for
skills repositories):

| Order | Section Heading | Rule IDs | Count |
|-------|----------------|----------|-------|
| 1st (highest precedence) | `## Critical Rules (Highest Precedence)` | `C-00`–`C-20` | 21 rules |
| 2nd | `## Code Style Rules` | `S-25`–`S-27`, `S-30` | 4 rules |
| 3rd | `## Testing Rules` | `T-07`–`T-10` | 4 rules |
| 4th | `## Documentation & Process Rules` | `D-03`, `D-04`, `D-06`–`D-18`, `D-21`–`D-26` | 21 rules |
| 5th (conditional — excludes `.bob/`, `~/.bob/`, `$HOME\.bob\`; 3 `###` sub-headings) | `## Skills-Repository Rules (Conditional)` | `S-01`–`S-24`, `S-28`, `S-29`, `S-31`–`S-33`, `T-01`–`T-06`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20` | 45 rules |

**Intra-file section precedence (`C-00`):** Rules in `## Critical Rules (Highest Precedence)`
override all rules in `## Code Style Rules`, `## Testing Rules`,
`## Documentation & Process Rules`, and conditional `## Skills-Repository Rules (Conditional)`
whenever a conflict exists.

## Rule-ID Maintenance Policy

1. **Never renumber existing rule IDs.** Citations such as `(C-05)`, `(C-12)`, `(S-25)`, and
   `(D-06)` are referenced across specs, skills, and frozen historical phases.
2. **Append new rules** to the end of the appropriate section using the next unused two-digit
   number for that prefix (`C-21`, `S-34`, `T-16`, `D-27`, …).
3. **Preserve prefix format:** Start every rule bullet with `- (<PREFIX>-<NN>) <Rule-definition>`
   (e.g. `- (D-27) <Rule-definition>`) with no trailing suffix IDs, so automated validation
   checks can locate and verify all 95 rules cleanly.
4. **Update documentation together:** Rule additions, removals, or wording changes that affect
   normative policy require updating the active `specs/phases/phase-<NN>/tasks.md`, and any
   structural change affecting `specs/constitution.md` §7 or §8 requires explicit maintainer
   approval (`D-21`).
5. **Keep `rules/` consolidated & portable:** Do not reintroduce numbered split rule files
   without a dedicated decision in `specs/decisions.md` and an amendment to
   `specs/constitution.md` §2.5. Do not add repo-only citations (`DEC-P*`, `DEC-0*`,
   `specs/constitution.md §*`, `phase-file-examples/`, `docs/INSTALL.md`, `scripts/release.sh`)
   into `rules/sdd-rules.md`; enforced by `scripts/ci-lint.sh` Passes 4 & 5.

## AGENTS.md Update Policy

Whenever a structural change occurs in `rules/` (adding, removing, or renaming a rule file, or
changing section structure / ID ranges), update this file in the **same PR** as the change.
