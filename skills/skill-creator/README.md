# skill-creator

Create, modify, evaluate, and package reusable skills (`SKILL.md`) with bundled references,
scripts, and assets.

## What it does

Provides a structured workflow for designing focused skills using three-level progressive
disclosure: concise YAML frontmatter for triggering, a lean `SKILL.md` body (under 500 lines),
and bundled `references/`, `scripts/`, or `assets/`. Supports quick-draft authoring as well as
optional quantitative evaluation, blind A/B comparison, browser/static review viewing, and
packaging into `.skill` archives. Includes a mandatory loop-prevention guard that forbids running
`skill-creator` on itself.

## How to invoke

```text
create a new skill
build a skill for automating reports
modify an existing skill
run evals on my skill
optimize a skill description
```

## Example output

Question: "Create a skill for auditing CHANGELOG formatting"

Normal response:
> Proposed skill directory:
>
> ```text
> changelog-auditor/
> ├── SKILL.md            # Trigger description + concise workflow
> ├── references/
> │   ├── format-rules.md # Keep a Changelog checklist
> │   └── troubleshooting.md
> └── README.md
> ```
>
> Would you like a **Quick draft** (create and package immediately) or **With eval testing**
> (draft test cases, run evals, and iterate)?

## Workflow structure

1. **STEP 0 — Fit check:** Confirm a recurring, focused skill (not a one-off prompt or persona)
   is the right fit.
2. **STEP 1 — Gather requirements:** Capture purpose, triggers, expected output format, tool
   dependencies, workspace location (never `.bob/`), and testing preference.
3. **STEP 2 — Track TODOs:** Maintain a task list matching either Quick Draft or With Eval
   Testing.
4. **STEP 3 — Create skill structure:** Draft `SKILL.md` (no colons in YAML `description`,
   under 500 lines), add bundled resources under `references/` / `scripts/` / `assets/`, and
   optionally run the eval loop (`references/testing-workflow.md`).
5. **STEP 4 — Package and install:** Package via `python -m scripts.package_skill`, verify the
   archive, and optionally offer global installation into `~/.bob/skills/`.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
