# task-implement

Implement a task from `tasks.md` by reading its definition, checking dependencies, and executing each step methodically.

## What it does

Provides a disciplined, step-by-step implementation workflow for individual tasks defined in a
`tasks.md` file (canonical path: `specs/tasks.md`). Reads the full task block, checks predecessor
dependencies, builds a `update_todo_list` checklist mirroring the task Steps, implements each step
using the minimal change required, runs the task's Verification commands, and reports completion.
Does not run `task-verify` or `task-commit` automatically — those are the user's next steps.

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
> Reading T28-10 from specs/tasks.md…
> Goal: Create README.md for all 12 skills currently missing one
> Dependencies: None
>
> Todo list created:
>   [x] Read sdd-docs/README.md as benchmark
>   [x] Read all 12 SKILL.md files
>   [-] Write skills/quick-commit/README.md
>   ...
>
> All steps complete. Verification:
>   for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING: $d"; done
>   → no output ✅
>
> Next step: run task-verify, then task-commit
> ```

## Workflow structure

1. **Locate and read the task** — `grep` + `read_file` on `specs/tasks.md`; reads linked spec files
2. **Check dependencies** — stops if any predecessor task is incomplete; reads files before editing
3. **Build a todo list** — `update_todo_list` mirrors task Steps exactly; adds `[ ] Run verification`
4. **Implement step by step** — mark `[-]` → apply change → mark `[x]` for each step
5. **Run verification** — executes the task's Verification block; fixes failures before continuing
6. **Report completion** — files created/modified, verification output, any deviations, next step

## Implementation principles

- Read any target file before editing it — never overwrite without understanding current state
- Apply the minimal change that satisfies the step — do not refactor unrelated code
- Use `apply_diff` / `search_and_replace` for existing files; `write_file` for new files

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Branch management, stash/rebase, merge-conflict resolution |
| github-cli | PR creation and GitHub operations |
| go-qa | Go project test suite, vet, and lint |
| rust-qa | Rust project test suite, Clippy, and fmt check |
| python-qa | Python project test suite, type-check, and lint |
| release-prepare | Changelog and version bump after the final task in a release milestone |
| release-publish | Tagging, publishing, and distributing a release |

## Subagent usage

`task-implement` runs entirely in the main context. No subagent delegation is performed.
QA subagents (e.g., `qa-runner-go`, `qa-runner-rust`, `qa-runner-python`) are spawned by
`task-verify` at Step 4 when independent test targets exist — not by this skill.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
