# task-implement

Implement a task from `tasks.md` by reading its definition, checking dependencies, and executing each step methodically.

## What it does

Provides a disciplined, step-by-step implementation workflow for individual tasks defined in a
`tasks.md` file (resolved via deterministic phase resolution: `--phase <NN>` / `T<N>-XX` prefix
→ Step 1.5 branch-name inference → active header scan → legacy root `specs/tasks.md` fallback). Reads the full task block, checks predecessor
dependencies, builds a `update_todo_list` checklist mirroring the task Steps, implements each step
using the minimal change required, runs the task's Validation commands, and reports completion.
In standalone use, does not run `task-verify` or `git-workflows` automatically — those are the user's next steps (under `sdd-assistant`, the parent advances to Stages 2–4).

## How to invoke

```
Implement task T3A-01
Work on this task from tasks.md
Start the next task in the project
Do task T-05
Implement T-02 from tasks.md
```

## Example output

Question: `Implement task T28-10`

Normal response:
> ```
> Reading T32-04 from specs/phases/phase-32/tasks.md…
> Goal: Create skills/sdd-requirements/
> Dependencies: T32-01 [x]
>
> Todo list created:
>   [x] Read SKILL.core.md and sdd-requirements spec
>   [x] Author skills/sdd-requirements/SKILL.md
>   [-] Add references/ and evals/evals.json
>   ...
>
> All steps complete. Verification:
>   ./scripts/validate-skill.sh skills/sdd-requirements
>   → PASS ✅
>
> Next step: run task-verify, then git-workflows (Workflow 1)
> ```

## Workflow structure

1. **Locate and read the task** — resolves `specs/phases/phase-<NN>/tasks.md` (with Step 1.5 branch-name inference, active scan, and legacy fallback); `grep` + `read_file` on task block and linked spec files
2. **Check dependencies** — stops if any predecessor task is incomplete; reads files before editing
3. **Build a todo list** — `update_todo_list` mirrors task Steps exactly; adds `[ ] Run verification`
4. **Implement step by step** — mark `[-]` → apply change → mark `[x]` for each step
5. **Run verification** — executes the task's Validation block; fixes failures before continuing
6. **Report completion** — files created/modified, verification output, any deviations, next step

## Implementation principles

- Read any target file before editing it — never overwrite without understanding current state
- Apply the minimal change that satisfies the step — do not refactor unrelated code
- Use `apply_diff` / `search_and_replace` for existing files; `write_file` for new files

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Branch management, stash/rebase, merge-conflict resolution |
| gh-cli-workflows | PR creation and GitHub operations |
| qa-go | Go project test suite, vet, and lint |
| qa-rust | Rust project test suite, Clippy, and fmt check |
| qa-python | Python project test suite, type-check, and lint |
| release-prepare | Changelog and version bump after the final task in a release milestone |
| release-publish | Tagging, publishing, and distributing a release |

## Subagent usage

`task-implement` runs entirely inline in the main context with no subagent delegation.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
