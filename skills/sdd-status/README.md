# sdd-status

Read-only-by-default cross-document integrity auditor and phase-progress reporter for
spec-driven development (`specs/`), with an opt-in gated `--sync` checkpoint mode.

## What it does

Consolidates structural/cross-document spec validation and phase-progress reporting into one
self-contained skill:

- **Default mode (strictly read-only):** Resolves the target phase via deterministic
  priority (`--phase <NN>` / task-ID prefix → Step 1.5 branch-name inference via
  `git branch --show-current` → active `Status: 🔵 Active` header scan → legacy root
  `specs/tasks.md` fallback with migration hint), verifies presence and placement of all
  5 core specs and optional governance docs, audits `plan.md` ↔ `tasks.md` ↔ `validation.md`
  ↔ `requirements.md` traceability under `constitution.md` (`EC-<NN>-*` ↔ `V<NN>-*` ↔
  `T<N>-*`), enforces `wc -l <= 1000` on active and new phase `plan.md` and `tasks.md` (exempting frozen legacy phases), and counts task & gate progress using the bracket-form
  `"✅ PAS[S]"` grep convention.
- **Opt-in `--sync` mode (gated):** Preserves mid-phase checkpointing (`CHANGELOG.md`,
  confirmed task markers, and optional commit/push) only when explicitly requested and
  approved via `ask_followup_question`. Avoid running `--sync` concurrently on parallel phase
  branches to prevent merge conflicts in `CHANGELOG.md`.

## How to invoke

```text
/sdd-status
/sdd-status --phase 32
Audit the active phase specs for cross-doc traceability and progress
Check if the active phase plan and tasks stay within the 1,000-line limit
/sdd-status --sync "docs(skills): checkpoint phase 32 progress"
```

## Example output (default read-only mode)

Question: `/sdd-status`

Normal response:
> ```text
> ## SDD Status & Cross-Doc Audit Report — Phase 32
> Resolution: Step 2 (active status header scan) → specs/phases/phase-32/ (Status: 🔵 Active)
> Core specs:      6/6 present, 0 placement violations
> Governance docs: 3/3 present
> Line ceiling:    plan.md 248/1000 ✅ PASS | tasks.md 646/1000 ✅ PASS
> Traceability:    EC-32-* ↔ V32-* ↔ T32-* ✅ PASS (0 gaps)
> Tasks:           8/18 complete (44.4%), 0 in progress, 10 pending (next: T32-09)
> Gates:           0/14 Pre-tag ✅ PASS | 0/3 Release ✅ PASS
> Verdict:         ✅ PASS — read-only audit complete (no files modified)
> ```

## Workflow structure

1. **Verify `specs/` & resolve target phase** — fatal check on `specs/constitution.md`;
   deterministic resolution (`--phase <NN>` / `T<N>-XX` → Step 1.5 branch-name inference →
   active header scan → legacy fallback).
2. **Inventory & placement check** — 5 core specs, optional governance docs, placement policy.
3. **Structural validation** — `VR-*` rules from `references/cross-doc-validation.md`.
4. **Cross-document traceability** — `EC-<NN>-*` ↔ `V<NN>-*` ↔ `T<N>-*`, Task Index ↔
   blocks, summary lockstep.
5. **Line-ceiling check** — `wc -l <= 1000` on active and new phase `plan.md` and `tasks.md`
   (frozen legacy phases exempt).
6. **Progress snapshot** — task checkboxes and gate counts via `"✅ PAS[S]"`.
7. **Report** — rendered from `templates/status-validation-report.md`.
8. **Opt-in `--sync` (only when explicitly requested)** — gated edits to `tasks.md` /
   `CHANGELOG.md` and optional Conventional Commit + push.

## Files in this skill

| Path | Purpose |
|------|---------|
| [`SKILL.md`](SKILL.md) | Full LLM-facing instructions |
| [`references/cross-doc-validation.md`](references/cross-doc-validation.md) | 3-step resolution, `VR-*` rules, traceability, `<= 1,000`-line check, counting rules |
| [`references/commit-patterns.md`](references/commit-patterns.md) | Conventional Commit patterns (`--sync` mode) |
| [`references/status-commit-guide.md`](references/status-commit-guide.md) | Staging, commit, push, and `CHANGELOG.md` rules (`--sync` mode) |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics for audit and `--sync` failures |
| [`templates/status-validation-report.md`](templates/status-validation-report.md) | Read-only audit & progress report template |
| [`templates/status-report.md`](templates/status-report.md) | Checkpoint report template (`--sync` mode) |
| [`templates/status-commit-message.md`](templates/status-commit-message.md) | Annotated commit message template (`--sync` mode) |
| [`evals/evals.json`](evals/evals.json) | Subagent-free evaluation test cases |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-constitution` | Create, update, or fix `specs/constitution.md` |
| `sdd-requirements` | Create, update, or fix `specs/requirements.md` |
| `sdd-plan` | Create, update, or split `specs/plan.md` / `specs/phases/phase-<NN>/plan.md` |
| `sdd-tasks` | Create, order, update, or split `specs/phases/phase-<NN>/tasks.md` |
| `sdd-validation` | Create or record evidence in `specs/phases/phase-<NN>/validation.md` |
| `sdd-governance` | Create or update `decisions.md`, `risk-register.md`, or `spec-index.md` |
| `sdd-rotate-phase` | Freeze a completed phase in place and write `notes.md` |
| `task-implement` | Implement a single task step-by-step |
| `git-workflows` | Branch strategy, commits, and PR preparation during active development |
| `gh-cli-workflows` | Open a PR after a `--sync` checkpoint on a feature branch |

> **`sdd-status` vs `git-workflows`:** Default `/sdd-status` is strictly read-only. Use
> `/sdd-status --sync` only for mid-phase checkpoints (avoid running it concurrently on
> parallel phase branches), and switch to `git-workflows` once a task passes all verification
> gates and is ready to commit or open a PR.
