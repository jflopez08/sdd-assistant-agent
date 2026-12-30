# sdd-rotate-phase

Freeze a completed SDD phase **in place** under `specs/phases/phase-<NN>/`, write its
7-section retrospective `notes.md`, update living roadmap/history records (`CHANGELOG.md` is
owned solely by `release-prepare`), and optionally scaffold `specs/phases/phase-<NN+1>/`.

## What it does

Executes the freeze-in-place phase-closeout ceremony for spec-driven development projects
(`specs/constitution.md` §2.6):

- Resolves the target phase via deterministic 3-step priority (explicit `--phase` / ID prefix
  → active status header scan → legacy root fallback with migration notice).
- Runs a read-only `sdd-status` readiness audit: all tasks `[x]`, all gates `"✅ PAS[S]"`,
  active and new phase `plan.md`/`tasks.md` `<= 1,000` lines (frozen legacy phases exempt; `D-24`), satisfied exit criteria, and risk check.
- Gates the irreversible freeze behind explicit `ask_followup_question` confirmation.
- Flips `Status: 🔵 Active` (or `🔵 In Progress`) to `Status: 🔒 Frozen` **in place** across
  `specs/phases/phase-<NN>/{plan,tasks,validation}.md` — no file moves, no wiping, and no
  trimming of root `specs/plan.md`.
- Runs `date +%Y-%m-%d` and writes the 7-section `specs/phases/phase-<NN>/notes.md` matching
  `phase-file-examples/notes.md`.
- Updates living records (`specs/plan.md` roadmap row, `specs/phases/README.md`,
  and optional `specs/spec-index.md` / `specs/risk-register.md`; `CHANGELOG.md` is
  owned solely by `release-prepare` and left untouched).
- Optionally scaffolds `specs/phases/phase-<NN+1>/` and hands off to `sdd-plan`, `sdd-tasks`,
  and `sdd-validation`.

## How to invoke

```text
/sdd-rotate-phase
/sdd-rotate-phase --phase 32
/sdd-rotate-phase --phase 32 --scaffold-next
Freeze the current phase in place and write notes.md
Close phase 32 and prepare phase 33
Check if phase 32 is ready to rotate
```

## Example output

```text
✅ Phase 32 frozen in place

Phase directory:   specs/phases/phase-32/ (no files moved)
Status flipped:    plan.md, tasks.md, validation.md → Status: 🔒 Frozen
Notes written:     specs/phases/phase-32/notes.md (7 sections, 2026-12-24)
Living docs:       specs/plan.md (roadmap row ✅ Complete), specs/phases/README.md (CHANGELOG.md untouched)
Next phase:        specs/phases/phase-33/ (not scaffolded)

Next steps:
  - Run sdd-plan to author specs/phases/phase-33/plan.md (<= 1,000 lines)
  - Run sdd-tasks to populate specs/phases/phase-33/tasks.md (<= 1,000 lines)
  - Run sdd-validation to create specs/phases/phase-33/validation.md
  - Run sdd-status to verify cross-document integrity
```

## Workflow structure

1. **Resolve target phase** — deterministic 3-step priority; halt if already frozen or `notes.md` exists
2. **Run `sdd-status` readiness check** — tasks `[x]`, gates `"✅ PAS[S]"`, active/new phase `<= 1,000` lines (frozen legacy phases exempt), risks
3. **Gate rotation** — confirm plan and optional next-phase scaffold via `ask_followup_question`
4. **Freeze in place** — flip status headers to `Status: 🔒 Frozen` across `plan.md`, `tasks.md`, `validation.md`
5. **Write 7-section `notes.md`** — dated via `date +%Y-%m-%d` using `templates/phase-notes.md`
6. **Update living docs** — `specs/plan.md` roadmap row, `specs/phases/README.md` (`CHANGELOG.md` is owned solely by `release-prepare`)
7. **Optional next-phase scaffold & gated git commit** — optionally create `specs/phases/phase-<NN+1>/` and commit inline after approval

## File placement rule

All SDD phase artifacts and `notes.md` **must** live inside `specs/phases/phase-<NN>/` —
never at the project root. Do **not** create root `specs/tasks.md` or `specs/validation.md`.

## Related skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-status` | Audit readiness, cross-doc integrity, and line limits before rotating |
| `sdd-plan` | Author `specs/phases/phase-<NN+1>/plan.md` after closeout |
| `sdd-tasks` | Populate `specs/phases/phase-<NN+1>/tasks.md` after planning |
| `sdd-validation` | Create `specs/phases/phase-<NN+1>/validation.md` after tasking |
| `sdd-governance` | Update `specs/decisions.md`, `specs/risk-register.md`, or `specs/spec-index.md` |
| `sdd-constitution` | Verify or update `specs/constitution.md` rules (§2.6) |
| `sdd-requirements` | Confirm project goals align with the next phase |
| `task-implement` | Complete remaining tasks before rotating if blockers appear |
| `release-prepare` | Draft `RELEASE_NOTES.md` when the phase carries a version tag |
| `release-publish` | Tag and publish when the phase boundary is also a release |
| `git-workflows` | Branch and commit conventions at phase boundaries |
| `gh-cli-workflows` | Open a phase-completion PR or publish a GitHub Release |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
