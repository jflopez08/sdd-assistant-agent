# subagent-creator

Design, validate, smoke-test, and deploy standalone specialist agent personas (`.md`) with YAML
frontmatter.

## What it does

Guides you through creating focused, composable custom agent persona files stored in
`~/.bob/agents/` (global) or `.bob/agents/` (workspace-local, overrides global). Covers identity
design, explicit refusals, all 7 optional frontmatter fields (`name`, `description`, `groups`,
`modelTier`, `maxTurns`, `allowTools`, `denyTools`), minimal `groups` selection (10 valid groups
using multi-line YAML block lists), `## Output Constraints` structured contracts (`DEC-P30-01`),
validation with `scripts/validate_agent.py`, smoke testing (including `@agent:<name>`), and
optional evaluation loops.

## How to invoke

```text
create an agent persona
design a specialist sub-agent
write an agent file
make a role for an agent
build a sub-agent persona
```

## Example output

Question: "Create a read-only agent persona that audits Markdown links"

Normal response:
> Scaffolded `~/.bob/agents/link-auditor.md`:
>
> ```yaml
> ---
> name: link-auditor
> description: >-
>   Audits Markdown files for broken relative links and anchors. Read-only; never edits files.
> groups:
>   - read
> ---
> ```
>
> Includes identity opener, step-by-step task, explicit read-only behaviour rules, and strict
> `## Output Constraints` (Broken links, Anchor mismatches, Checked scope, Gaps). Next, run
> `scripts/validate_agent.py` and a minimal smoke test.

## Workflow structure

1. **STEP 0 — Fit check:** Confirm a standalone agent persona (rather than a skill or one-off
   prompt) is the right tool.
2. **STEP 1 — Discover the persona:** Gather core identity, explicit refusals, minimal `groups`
   list (and optional `allowTools`/`denyTools`), `## Output Constraints` contract, required inputs,
   and global vs workspace file location (noting workspace precedence and reserved names
   `explore`/`general`).
3. **STEP 2 — Write the system prompt:** Structure identity opener, task, behaviour rules,
   optional standing instructions, and final `## Output Constraints` (~30–60 lines recommended).
4. **STEP 3 — Assemble the agent file:** Combine valid YAML frontmatter (7 optional fields,
   multi-line block lists, `modelTier` rather than `model`, valid YAML `description` per
   `DEC-P30-02`) and plain-ASCII prompt body.
5. **STEP 4 — Write the file:** Check for existing collisions before writing to
   `~/.bob/agents/<name>.md` or `.bob/agents/<name>.md`.
6. **STEP 5 — Smoke test:** Verify schema completeness and genuine evidence on a realistic input.
7. **STEP 6 — Iterate:** Generalize prompt guidance and re-test; optionally run bundled eval
   scripts (`evals/`, `scripts/grade_run.py`, `eval-viewer/generate_review.py`).

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| skill-creator | Creating or iterating on a `SKILL.md` that delegates to the new persona |
| sdd-docs | Recording persona governance or delegation decisions in `specs/` |
| git-workflows | Committing new or updated agent definitions with Conventional Commits |
| python-qa | Testing or linting bundled Python tooling scripts |
| quick-commit | Out-of-band commits for minor persona documentation fixes |

## Subagent usage

`uses_subagents: false` — this skill runs entirely in the main context and does not delegate its
own authoring workflow to subagents (smoke testing spawns the newly created persona directly on
request).

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
