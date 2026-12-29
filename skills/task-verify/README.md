# task-verify

Validate a completed task by running its Validation block and the broader test suite to catch regressions.

## What it does

Runs the two-phase verification gate for a task from `tasks.md`. First confirms that all expected
files exist, then runs each command from the task's Validation block one at a time, stopping on
the first failure. After task verification passes, detects the project toolchain and runs the
full test suite to check for regressions. Reports ✅ / ❌ per command and tells the user when
it is safe to proceed to `git-workflows`.

## How to invoke

```
Verify task T3A-01
Run tests for this task
Validate my implementation of T-05
Check if task T-03 is working correctly
task-verify — make sure nothing is broken
```

## Example output

Question: `Verify task T28-10`

Normal response:
> ```
> Confirming expected files exist…
>   ✅ skills/git-workflows/README.md
>   ✅ skills/release-prepare/README.md
>   ... (12 total) — all present
>
> Running task verification:
>   Command: for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING: $d"; done
>   Result:  (no output) ✅
>
> No project test suite detected (skill-repo — docs only).
>   Verification complete — ready for git-workflows.
> ```

## Workflow structure

1. **Locate the Validation block** — resolves `specs/phases/phase-<NN>/tasks.md` (via deterministic phase resolution including Step 1.5 branch-name inference, with legacy fallback); `grep` + `read_file` for task commands and Expected changes
2. **Confirm expected files exist** — `glob` or `read_file` for each listed file; stops if missing
3. **Run task-specific verification** — each command one at a time; stops on first failure
4. **Run the broader test suite** — toolchain detected from project root files; runs each applicable suite inline
5. **Report results** — ✅/❌ per command, test suite result, lint/vet result, any failure details

## Toolchain detection

The project toolchain is detected from root files:

| File | Toolchain |
|------|-----------|
| `go.mod` | Go — `go test ./...`, `go vet ./...` |
| `Cargo.toml` | Rust — `cargo test`, `cargo clippy` |
| `pyproject.toml` / `setup.py` | Python — `pytest`, `ruff`, `mypy` |
| `package.json` | Node.js — `npm test` |
| `SKILL.md` files (no above) | Skill repo — no build step |

## Companion skills

| Skill | Domain | When to activate |
|-------|--------|-----------------|
| qa-go | Go test runners, `go vet`, lint | Step 4 — project has `go.mod` |
| qa-rust | Rust test runners and Clippy | Step 4 — project has `Cargo.toml` |
| qa-python | Python test runners and linting | Step 4 — project has `pyproject.toml` / `setup.py` |
| git-workflows | Branch hygiene before committing | Post Step 5 — pre-commit hygiene needed |
| gh-cli-workflows | PR creation and CI status | Post Step 5 — `create_pull_request` unavailable |
| release-prepare | Next-version decision and release notes | Post Step 5 — last task in a release milestone |
| release-publish | Tag creation and GitHub release publication | Post Step 5 — after `release-prepare` approved |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
