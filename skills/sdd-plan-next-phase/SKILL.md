---
name: sdd-plan-next-phase
description: Guided workflow for drafting the next phase section in specs/plan.md based on requirements.md, current phase exit status, and deferred tasks. Use whenever a SDD phase is wrapping up and you need to draft the Phase N+1 objectives, deliverables, non-goals, dependencies, and exit criteria. Trigger phrases include "sdd-plan-next-phase", "plan the next phase", "draft phase 5 in plan.md", "what should phase N+1 contain", "help me write the next phase section", "populate tasks for the next phase", "next phase planning", "draft next phase based on requirements", "what goes in the next phase", "write the next phase plan", "plan after phase rotation", or any request to define Phase N+1 content for a SDD project.
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: SDD Plan Next Phase
  short_description: Guides you through drafting the next phase section in specs/plan.md by reading current exit status and open requirements.
  iconName: plan
  example_prompts:
    - "Plan the next phase for my SDD project"
    - "Draft the Phase 5 section in plan.md"
    - "What should the next phase contain?"
    - "Help me write the Phase N+1 section after rotation"
    - "sdd-plan-next-phase — generate next phase objectives and exit criteria"
---

# SDD Plan Next Phase

Guided workflow for drafting the `## Phase N+1` section in `specs/plan.md`. Reads the
current phase's exit status from `specs/tasks.md` and `specs/validation.md`, then
scaffolds objectives, deliverables, non-goals, dependencies, and exit criteria for the
following phase.

**Reference files:**

- [`references/file-output.md`](references/file-output.md) — output rules, duplicate guards, and redaction for `specs/plan.md`.
- [`references/phase-structure-guide.md`](references/phase-structure-guide.md) — required phase section structure and quality checklist.
- [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes and remediation steps.

---

## When to Use This Skill

Run `sdd-plan-next-phase` after `sdd-rotate-phase` clears `specs/tasks.md` and
`specs/validation.md` — or any time you want to plan ahead before phase rotation.
This skill fills the gap left by `sdd-rotate-phase` Step 6 (*"Populate specs/tasks.md
with Phase N+1 tasks from specs/plan.md"*): it writes the plan section that
`sdd-populate-tasks` or `task-implement` will later execute against.

Do **not** use this skill to populate `specs/tasks.md` itself — that requires a
separate workflow once the phase section is approved.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Phase Planning — drafts `## Phase N+1` in `specs/plan.md` |
| Runs after | sdd-docs or sdd-rotate-phase |
| Runs before | sdd-validate and sdd-populate-tasks |
| Inputs expected | `specs/plan.md`, `specs/requirements.md`, and current phase exit status |

## Operating Assumptions

- SDD documents live in `specs/` (not `docs/`, not the project root).
- `specs/plan.md` already contains Phase 1 through Phase N sections as reference examples.
- `specs/requirements.md` exists and contains the requirements backlog.
- `specs/tasks.md` reflects the current phase task completion state.
- `specs/validation.md` reflects which gates have passed for the current phase.
- Optional: `specs/phases/phase-N/notes.md` may contain retrospective observations.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Do not write to `specs/plan.md` until the user explicitly accepts the drafted Phase N+1 section. | Never overwrite or append to `specs/plan.md` without approval. |

---

## Discovery Workflow

### Step 1 — Determine the current phase number

Read `specs/plan.md` to identify the highest numbered `## Phase N` heading. That is the
current phase. The target output is `## Phase N+1`.

If `specs/plan.md` already has a `## Phase N+1` section (even a stub), note it — the
task is to complete or replace it, not to append a duplicate.

### Step 2 — Read current phase exit status

Read `specs/tasks.md` and count:

- **Total tasks** in the current phase task index table.
- **Completed tasks** (rows marked `[x]`).
- **Incomplete tasks** (rows marked `[ ]`).

Then read `specs/validation.md` to determine which gates are `✅ PASS`, which are
`⬜ PENDING`, and which are `❌ FAIL`.

Summarise:

```text
Current phase: N
Tasks: X / Y complete
Gates: A pass, B pending, C fail
```

If there are incomplete tasks or failed gates, ask the user:

> "Phase N has X incomplete task(s) and Y gate(s) not yet passing.
> Should these be carried forward into Phase N+1, deferred, or cancelled?
> (Proceed with planning anyway / List deferrals first)"

Wait for the user's direction before continuing.

### Step 3 — Read open requirements

Read `specs/requirements.md`. Identify:

- Any requirements that are not yet addressed by a completed phase plan section.
- Any `## Non-Goals` from the current phase that were deferred and could become Phase N+1 goals.

If `specs/phases/phase-N/notes.md` exists, read it for lessons-learned observations that
may shape Phase N+1 scope.

### Step 4 — Identify carried-forward items

Collect items that must carry into Phase N+1:

| Source | Items |
|--------|-------|
| `specs/tasks.md` — incomplete tasks | List task IDs and titles |
| `specs/validation.md` — failing/pending gates | List gate IDs |
| `specs/requirements.md` — unaddressed requirements | List requirement headings |
| Phase N non-goals that are now in scope | Note each one |

Present this list to the user and confirm before drafting. If no carry-forwards exist,
note that and proceed.

### Step 5 — Draft the Phase N+1 section

Using the carry-forwards from Step 4 and the open requirements from Step 3, draft the
`## Phase N+1` section in the following canonical format (see
[`references/phase-structure-guide.md`](references/phase-structure-guide.md) for the
full quality checklist):

```markdown
## Phase N+1 — <Short Title>

**Target Release:** `vX.Y.0`

### Objectives

1. <Primary objective — one sentence>
2. <Secondary objective>
3. <Additional objectives as needed>

### Deliverables

#### Workstream A — <Workstream Title>

- `<file-or-artifact>` — <one-line description>
- ...

#### Workstream B — <Workstream Title>

- ...

### Non-Goals for Phase N+1

- <Thing explicitly out of scope>
- <Reason if non-obvious>

### Dependencies

- Phase N complete (vX.Y-1.0 released, all exit criteria met).
- <Any external dependency>

### Exit Criteria

- [ ] <Concrete, verifiable criterion — one per deliverable>
- [ ] <Another criterion>
```

**Naming the phase:** Derive the title from the dominant theme of the objectives
(e.g., "Eval Infrastructure", "New Skills", "CI Integration"). Keep it ≤ 8 words.

**Target release:** Increment the minor version from the current release. Ask the user
if there is a known target version.

**Workstreams:** Group deliverables into named workstreams when there are 3 or more
deliverables. Use a single flat list for 2 or fewer.

**Exit criteria:** Each criterion must be verifiable (command output, file existence,
test pass). Prefer bash-checkable conditions over prose.

### Step 6 — Present for review

Present the full draft section to the user in a code block. Ask:

> "Does this Phase N+1 section look right?
> Say **accept** to write it to specs/plan.md, **edit** to provide corrections,
> or **abort** to discard."

Do **not** write to `specs/plan.md` until the user explicitly accepts.

### Step 7 — Write to specs/plan.md

On user acceptance:

1. Read `specs/plan.md` to find the correct insertion point: immediately after the last
   `## Phase N` section's content (before any `---` or end-of-file).
2. Append the accepted `## Phase N+1` block using `insert_content` or `apply_diff`.
3. Confirm the write by reading back the appended section.

Report:

```text
✅ Phase N+1 section written to specs/plan.md
   Section starts at line <N>
   Next step: run sdd-validate to confirm plan.md structure, then populate specs/tasks.md
```

After writing, run local Git operations (creating a feature branch and committing
`specs/plan.md` with a Conventional Commits message such as `docs(plan): add Phase N+1 section`)
inline in the active context after confirming the working tree state with `git status --short`.
When ready to share the branch, push and open a PR using `git push` / `gh pr create`
(or invoke `git-workflows` / `github-cli` as needed).

---

## Output Format

The completed `## Phase N+1` section must contain all five subsections:

| Subsection | Required |
|-----------|----------|
| `### Objectives` | ✅ Required |
| `### Deliverables` | ✅ Required |
| `### Non-Goals for Phase N+1` | ✅ Required |
| `### Dependencies` | ✅ Required |
| `### Exit Criteria` | ✅ Required |

Missing any of these is a skip error — stop and add the missing subsection before writing.

---

## Carry-Forward Conventions

When incomplete tasks or requirements are carried into Phase N+1:

- Reference the original task ID in the deliverable description:
  `- <artifact> — carried from Phase N (T<N>-XX)`
- Add a dependency on Phase N completion with the note:
  `- Phase N: <task-id> must be resolved or formally deferred before this phase starts`
- If a gate failed, include it as a Phase N+1 exit criterion:
  `- [ ] Gate <V<N>-XX> equivalents pass for Phase N+1 deliverables`

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Accepted `## Phase N+1` section appended to `specs/plan.md` |
| Next skill | sdd-validate, then sdd-populate-tasks |
| Hand-off condition | User explicitly accepted the draft and all five required subsections exist |

---

## Limitations

- This skill drafts a single `## Phase N+1` section. It does not populate `specs/tasks.md`
  with individual task entries — use a task-decomposition workflow after acceptance.
- Phase numbering follows the existing `specs/plan.md` convention; this skill does not
  renumber phases.
- The skill reads file content only — it does not run shell commands or execute validators.
- If `specs/requirements.md` is missing, the skill can still draft Phase N+1 from task
  carry-forwards alone, but coverage of unaddressed requirements will be incomplete.
