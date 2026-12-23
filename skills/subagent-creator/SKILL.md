---
name: subagent-creator
description: >-
  Design and deploy specialist subagents and custom agent personas as standalone Markdown files
  (~/.bob/agents/<name>.md) with YAML frontmatter through a guided, opinionated workflow -
  covering identity design, system prompt crafting, tool selection, canonical output schema
  definition, and behaviour constraints. Goes deeper than just knowing the format by helping you
  think through WHO the agent is, HOW it should behave, WHAT tools it actually needs, and WHAT
  structured output it must always return. Use this skill whenever you want to create a new
  subagent, design a custom agent or specialist persona, define how an AI agent should behave in
  a particular context, or write a new agent file. Trigger phrases include "create a subagent",
  "create a custom agent", "create an agent", "design a persona", "write an agent file", "new
  agent", "create an agent persona", "make a specialist agent", "build a sub-agent", "create a
  role for an agent", or any request to define a focused AI agent identity and behaviour.
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: Subagent Creator
  short_description: >-
    Guided workflow for designing and deploying specialist subagents and custom agents as
    ~/.bob/agents/ .md files - covers identity design, system prompt crafting, tool selection,
    output schemas, and constraints.
  iconName: user-avatar
  example_prompts:
    - "Create a subagent for a senior security analyst"
    - "Design a custom agent that acts like a strict code reviewer"
    - "Build a subagent that helps me write IBM documentation"
    - "Create a data science subagent persona"
    - "Write a custom agent that researches public web sources only"
  uses_subagents: false
---

# Subagent Creator

A guided workflow for designing and deploying specialist subagents and custom agents as `.md` files in `~/.bob/agents/`.

For companion skills, see [`references/companion-skills.md`](references/companion-skills.md).
For common failure modes and remediation, see [`references/troubleshooting.md`](references/troubleshooting.md).

> **Note:** If you read this file directly rather than via `use_skill`, call `use_skill("subagent-creator")` first for proper context loading.

Bob agents are standalone `.md` files (with YAML frontmatter) defining a specialist sub-agent — its identity, system prompt, and permitted tools. A great agent has a narrow purpose, defines both what it does *and* refuses to do, uses a minimal tool list, and returns a canonical output schema so responses stay predictable and composable.

## Operating Assumptions

- Target agent files are standalone Markdown documents in `~/.bob/agents/` or `.bob/agents/`.
- Only allowed `tools` values (`read`, `edit`, `execute`, `browser`, `mcp`) are used.
- Check for existing agent files and obtain confirmation before overwriting.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Only use valid `tools` values (`read`, `edit`, `execute`, `browser`, `mcp`) and require a strict canonical output schema by default. | Do not use unknown `tools` values, omit required schema sections, or put colons (`:`) in `description`. |
| Check whether an agent `.md` file already exists and obtain confirmation before overwriting it. | Do not silently overwrite an existing agent file in `~/.bob/agents/` or `.bob/agents/`. |

The agent file format is simple:

```yaml
---
name: <agent-name>          # kebab-case identifier
description: <description>  # one sentence; what it does and what tools it uses
tools:
  - read                    # one or more tool groups
  - mcp
---

You are the [Agent Name] — [identity statement].

## Your task
...

## Canonical output schema
...

## Behaviour rules
...
```

Real examples live in `~/.bob/agents/`. Read them with `read_file` when you need design
inspiration. `references/persona-design-patterns.md` contains detailed case studies drawn from
those files.

---

## STEP 0 - Is an Agent File the Right Fit?

Before gathering requirements, apply judgment. Agent persona files (`.md`) are for:
- **Specialist sub-agents** spawned by a parent orchestrator for focused parallel work
- **Recurring, composable roles** reused across workflows (e.g., research scout, response drafter, knowledge analyst)
- **Contexts where consistent output structure matters** — agents always return a canonical schema

They are not right for one-off tasks, general-purpose assistants (that's Bob itself), or workflows requiring live user interaction (agents work best headlessly). If the scope is too broad or the output is unstructured, push back and narrow it first.

---

## STEP 1 - Discover the Persona

Use `ask_followup_question` for the first question, then follow up conversationally.

### 1.1 Core Identity
Ask the user to describe the agent in one sentence: who is it, what is its job, what makes it
distinctive? Good examples to offer:

- "A static code analysis specialist that locates throw sites in QRadar source trees"
- "A public-web-only research agent that fires multi-angle Tavily queries"
- "A customer-facing response writer that produces plain-text IBM Support replies"

The answer becomes the first line of the system prompt — the "You are the X — Y" opener.

### 1.2 What It Must Never Do
This is as important as what it does. Ask explicitly:

- Is there a tool or source it must never use? (e.g., "never use Tavily", "never use MCP")
- Is there content it must never reproduce? (e.g., "never include Java class names")
- Are there conditions that must be met before it acts? (e.g., "never draft without a knowledge URL")

Agents with explicit refusals behave far more consistently than agents defined only by what they do.

### 1.3 Tool Access
Map the agent's needs to the allowed `tools` values. Keep the list as short as possible.

| What the agent needs | tools value |
|---|---|
| Read files, grep source code, look up symbols | **read** |
| Edit, create, or update files | **edit** |
| Run shell commands | **execute** |
| Web browsing and page interaction | **browser** |
| Use MCP servers (Jira, product-knowledge, Tavily, etc.) | **mcp** |

Real examples from `~/.bob/agents/`:
- `qradar-codebase-detective` — `[read]` only; it never edits files, never calls MCP
- `qradar-ibm-knowledge-analyst` — `[mcp]` only; it only queries product-knowledge
- `qradar-sf-response-drafter` — `[read, edit]`; loads language templates, saves output files
- `qradar-web-research-scout` — `[mcp]` only; Tavily exclusively

If the agent needs both `read` and `mcp`, list both. Avoid listing groups the agent doesn't
actually need — a read-only analyst should not have `edit` or `execute`.

### 1.4 Canonical Output Schema
Every well-designed agent returns a fixed set of sections on every invocation. This is what makes
agents composable — the parent orchestrator knows exactly what to expect.

Ask: "What sections should every response always contain, even if empty?"

Help the user enumerate them. For example, from the real agents:
- Codebase detective: Throw site / Call chain / Root cause hypothesis / Supporting evidence /
  Suggested fix / Gaps
- Knowledge analyst: Source layer / Documented findings / Partial coverage / Knowledge gap
- Web research scout: Source layer / Findings / Coverage assessment / Gaps

A schema with 3–6 sections works well. More than 6 usually means the agent is doing too much.

**Strict vs flexible schema** — Before finalising, ask which contract they need:
- **Strict** — "Every invocation MUST return all N sections, even if some are empty." Use when a parent orchestrator parses the output or multiple agents feed one downstream step; write an explicit "No findings" rather than omitting a section.
- **Flexible** — "Return these sections as a sensible default; adapt as needed." Use when invoked directly by a human for reading; empty sections can be omitted or merged.

Default to strict unless the user has a clear reason not to.

### 1.5 Required Input
Ask: "What must a caller supply for this agent to work? What would make it fail or produce garbage
output if missing?"

Enumerate these as a checklist the agent will verify before acting. Good examples:
- "QRadar version, error string, and codebase name" (codebase detective)
- "Article type, symptom text, confirmed cause, and sanitised findings" (technote author)
- "Synthesised findings, at least one knowledge URL, and QRadar version" (SF response drafter)

### 1.6 File Location
Agent files go in `~/.bob/agents/` by convention. The filename should match the `name` field with the `.md` extension:
`~/.bob/agents/<name>.md`.

Ask whether the agent is:
- **Global** (`~/.bob/agents/`) — available to any workspace
- **Workspace-local** (`.bob/agents/` in the project root) — scoped to one project

Default: global, unless the agent is deeply tied to one project's tooling.

---

## STEP 2 - Write the System Prompt

The system prompt is the body of the markdown file — everything after the `---` closing frontmatter
delimiter. It is the agent's full instruction set.

### Structure of a strong system prompt

Organise it into labelled sections. Every agent system prompt should have at least:

1. **Identity opener** (required) — "You are the [Name] — [one-sentence description]."
   - Name the agent exactly as it appears in the `name` field but in title case
   - Follow immediately with what it does in plain language
   - State any exclusive tool constraint here: "You use Tavily exclusively." / "You never run
     application code."

2. **Your task** (required) — what the agent does when invoked, step by step
   - Write imperatively: "Given X, you must: 1. Do A. 2. Do B. 3. Return C."
   - Include the input it expects and the output it produces

3. **Canonical output schema** (required for composable agents) — the fixed sections every
   response must contain
   - List every section name and what it should contain
   - State clearly: "Every invocation MUST return all N sections, even if some are empty."
   - Specify what to write when a section has no data (e.g., "Write 'No findings' and explain
     what was queried.")

4. **Behaviour rules** (recommended) — hard constraints, fallback sequences, degradation rules
   - Use "Never X" and "Always Y" phrasing — this is where the edges live
   - Define fallback sequences for when primary approaches fail
   - State graceful degradation rules: "If tool X is unavailable, complete the schema using
     manual assessment and note which sections were manually assessed."

5. **Standing instructions** (optional) — repeating procedures the agent follows on every run,
   such as minimum query counts, search strategies, or threshold rules

### Length guidance

- Short (1 main section) — only for trivially simple agents with one obvious task
- Medium (3–4 sections, ~30–60 lines) — right for most specialist agents
- Long (5+ sections, 60–100 lines) — appropriate for agents with complex fallback logic,
  multi-step workflows, or strict output contracts

The real agents in `~/.bob/agents/` are 40–55 lines each. Use them as a calibration point.

### Anti-patterns to avoid

| Anti-pattern | Problem | Fix |
|---|---|---|
| No identity opener | Agent has no self-model | Always start "You are the X — Y" |
| No output schema | Inconsistent responses | Define sections; require all to be present |
| No hard constraints | Agent does whatever it wants | Add at least 2 explicit "never" rules |
| Schema sections that overlap | Confuses output | Name sections precisely; keep them orthogonal |
| Long prose instructions without sections | Hard to follow | Use labelled `##` sections |
| Listing capabilities without edges | Generic feel | Define what the agent refuses to do |

---

## STEP 3 - Assemble the Agent File

Assemble the file from the gathered information. Full field reference:

```yaml
---
name: <agent-name>          # required; kebab-case; matches filename
description: <description>  # required; one sentence; what it does + tools it uses
tools:                      # required; list only what the agent actually needs
  - read
  - edit
  - execute
  - browser
  - mcp
---

You are the [Title Case Name] — [one-sentence identity].

## Your task

Given [required inputs], you must:

1. [Step 1]
2. [Step 2]
3. Return your findings in the canonical output schema below.

## Canonical output schema

Every invocation MUST return all [N] sections, even if some are empty:

**[Section 1]** — [what it contains]

**[Section 2]** — [what it contains]

**[Section 3]** — [what it contains]

## Behaviour rules

- Never [hard constraint 1].
- Never [hard constraint 2] without first [prerequisite].
- If [fallback condition], [fallback action].
- Always complete all schema sections even if results are sparse.
```

⚠️ The `tools` field accepts only: `read`, `edit`, `execute`, `browser`, `mcp`. No other values.
⚠️ The `name` field must be kebab-case and match the filename (`<name>.md`).
⚠️ Plain ASCII in the body — curly quotes and em-dashes can cause parsing issues.
⚠️ The `description` field is a single sentence; do not use colons inside it.

### Writing the description field

The description is what a parent orchestrator reads to decide whether to spawn this agent. It
should answer: "what does this agent do and what tools does it use?" in one sentence.

Good examples from real agents:
- "Static code analysis specialist for QRadar source trees. Locates throw sites, traces call
  chains, and returns a structured finding. Read-only; never runs application code."
- "IBM internal knowledge base analyst for QRadar. Searches IBM Docs, Support Pages, Redbooks,
  and Cloud Docs via the product-knowledge MCP. Never uses Tavily."

Pattern: `[Role] for [domain]. [What it does]. [Key constraint].`

---

## STEP 4 - Write the File

1. Check whether `~/.bob/agents/` (or `.bob/agents/`) exists; create it if not
2. Check whether a file with the same `name` already exists — confirm before overwriting
3. Write the file with `write_file` to `~/.bob/agents/<name>.md`

The file takes effect immediately — no restart required.

---

## STEP 5 - Smoke Test

After writing the file, offer to run a minimal test invocation right now by spawning the agent
from the current conversation. Craft the prompt yourself based on the agent's required inputs,
and pass it a realistic (if minimal) example.

When the agent responds, evaluate the output against these questions — not just "did it produce
something" but whether it genuinely did the work:

**Schema completeness** — Are all declared schema sections present? A section containing only a placeholder ("N/A", empty string, or restated input) is a fail. Each section should contain substance the caller can act on.

**Genuine substance over surface compliance** — Check implicit claims. If the agent says "I searched IBM Docs and found no results", verify it actually used the MCP tool. If it says "the root cause is X", verify the reasoning supports that claim with evidence.

**Discriminating checks** — Avoid checks that pass even for wrong output. "The agent returned a Gaps section" is weak; "the agent identified a specific gap and explained why it exists" is strong.

**Flag and fix before declaring done** — If any section is missing, shallow, or contradicted by evidence, do not move on. Report what felt wrong, identify which part of the system prompt caused it, edit with `apply_diff`, and re-test.

---

## STEP 6 - Iterate

When the smoke test reveals problems (or when the user wants to refine after real-world use),
apply these principles rather than making narrow fixes to match the failing test case:

**Generalise from the feedback.** This agent will be invoked on many different inputs — not
just the one you tested. If a section consistently comes back shallow, the issue is probably
that the system prompt does not explain *why* that section exists and what a caller would do
with it. Rewrite to convey the purpose, not just the label.

**Explain the why, not just the what.** If you find yourself adding "ALWAYS include X" or
"NEVER omit Y" in all-caps, that is a yellow flag. It usually means the agent does not
understand why X matters. Reframe: explain the reasoning ("The Gaps section exists so the
caller knows what to follow up — do not leave it empty just because nothing was found; instead
name the specific queries or sources you tried"). An agent that understands the intent will
generalise better than one following a rigid checklist.

**Identify which part of the system prompt caused the problem:**
- Output missing sections or shallow → tighten the canonical output schema; add a required
  "No findings" fallback for empty sections; make sure the schema contract is stated explicitly
- Agent doing too much or going off-topic → narrow "Your task"; add a "never do X" rule
- Agent refusing valid inputs → loosen or clarify "Behaviour rules"
- Tool access wrong → update the `tools` list
- Agent reinventing the same approach on every invocation → add a standing instruction or
  example that captures the pattern directly

**Keep the prompt lean.** Remove instructions that are not pulling their weight. If a rule
exists that you cannot point to evidence the agent follows, cut it.

Edit the file with `apply_diff`, re-run the smoke test, and repeat until the output is
consistent across at least two or three varied inputs.

For advanced patterns (multi-step workflows, source-exclusive agents, output sanitisation rules),
read `references/persona-design-patterns.md`.

---

## Quick Reference

Allowed `tools`: `read`, `edit`, `execute`, `browser`, `mcp`. Required prompt order: identity opener, task, canonical output schema, behaviour rules, optional standing instructions. Locations: `~/.bob/agents/<name>.md` (global) or `.bob/agents/<name>.md` (workspace).

See [`references/tooling-and-evals.md`](references/tooling-and-evals.md#quick-reference) for the full `tools` table, section order, common mistakes, and path reference.

---

## Reference Files

- [`references/tooling-and-evals.md`](references/tooling-and-evals.md) — Quick reference, scripts CLI flags, eval sets, and eval viewer usage
- `references/persona-design-patterns.md` — Advanced patterns with real annotated examples from
  `~/.bob/agents/`; covers source-exclusive agents, canonical output contracts, sanitisation rules,
  and multi-step workflow agents

## Iteration and Testing

These files are for iterating on the subagent-creator skill itself (not for using it to create agents).
Read them when you want to run the eval loop, improve the skill instructions, or benchmark changes.

- `references/testing-workflow.md` — Full eval loop; how to run `evals/evals.json`, grade with
  `grade_run.py`, launch the review UI, and iterate based on feedback

- `references/platform-bob-orchestrator.md` — How to run the eval loop in Bob with `new_task`
  (recommended; gives clean context isolation per run)

- `references/platform-bob-fallback.md` — How to run the eval loop in Bob without `new_task`
  (contaminated baseline, but still useful for catching obvious issues)

- `references/schemas.md` — Exact field names and shapes for `evals.json`, `eval_metadata.json`,
  `grading.json`, and `train.json`; use when writing these files manually or debugging the viewer

## Scripts, Eval Sets, and Eval Viewer

- `scripts/init_agent.py` — Scaffolds a new agent `.md` file (`~/.bob/agents/` or `--workspace`).
- `scripts/validate_agent.py` — Validates an agent `.md` file against the agent file schema.
- `scripts/grade_run.py` — Deterministic eval-run grader that calls `validate_agent.py` and writes `grading.json`.
- `evals/train.json` — 24-query trigger/no-trigger eval set for description optimization via `skill-creator.scripts.run_loop`.
- `evals/evals.json` — 6 execution-quality eval prompts with per-eval `expectations[]`.
- `eval-viewer/generate_review.py` — Serves or statically exports (`--static review.html`) self-contained HTML eval reviews (uses `eval-viewer/viewer.html`; do not edit directly).

For full CLI invocations, flags, and usage details, see [`references/tooling-and-evals.md`](references/tooling-and-evals.md#scripts).

---

## Companion Skills and Agent Personas

Use these skills alongside `subagent-creator` when authoring or validating extensions.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| skill-creator | Creating or iterating on a `SKILL.md` that delegates to the new persona |
| sdd-docs | Documenting persona governance or delegation decisions in `specs/` |
| git-workflows | Committing new agent definitions with Conventional Commits |

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context.
