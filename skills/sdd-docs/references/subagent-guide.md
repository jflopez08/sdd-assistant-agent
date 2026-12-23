# Subagent Guide — `sdd-docs`

Full call patterns, variable tables, output schemas, verification scripts, and failure modes for all four agent personas delegatable from `sdd-docs` workflows.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`sdd-snapshot-agent`](#sdd-snapshot-agent)
- [`sdd-status-analyzer`](#sdd-status-analyzer)
- [`git-workflows-runner`](#git-workflows-runner)
- [`gh-workflows-runner`](#gh-workflows-runner)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `sdd-snapshot-agent` | SDD phase snapshot specialist | Read and edit (`specs/phases/phase-XX/` only) | Write frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` snapshot files during phase rotation |
| `sdd-status-analyzer` | SDD progress analyst | Read-only | Summarize large `tasks.md` files (> 30 tasks) into counts, JSON array, and blockers |
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Run local staging, committing, tagging, and pushing in an isolated context |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Create PRs and poll CI workflow status via `gh` CLI after push |

---

## Required opener format

The first non-blank line of every `spawn_subagent` `description` block must be exactly one of:

```text
**Act as the <persona-name> agent persona.**
Act as the <persona-name> agent persona.
```

- `<persona-name>` is lowercase letters, digits, and hyphens, starting with a letter
  (regex fragment: `[a-z][a-z0-9-]+`).
- The sentence ends with a period; nothing else may share the line.
- The named persona must exist as a persona definition file in the `agent_personas` directory.

---

## Validation

Two scripts enforce the opener rules. Run both before committing changes to this guide.

| Script | What it checks |
|--------|----------------|
| `scripts/validate-skill.sh` (check 10) | Every `description` block in the skill's `references/subagent-guide.md` starts with the canonical opener and names an existing persona |
| `scripts/ci-validate-openers.sh` | The same opener rule, swept across every `subagent-guide.md` under `skills/` (used in CI) |

A guide whose body is only the line `Not applicable` is skipped by both scripts.

```bash
./scripts/validate-skill.sh skills/sdd-docs
./scripts/ci-validate-openers.sh
```

---

## `sdd-snapshot-agent`

Delegates writing frozen artifact files (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) inside `specs/phases/phase-XX/` during phase snapshots. Invoked during `sdd-rotate-phase` Step 3 so the main context stays free for CHANGELOG updates, root file clearing, and git operations.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when all four snapshot files need to be written into `specs/phases/phase-XX/`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-snapshot-agent agent persona.**

    Write exactly four snapshot files for Phase ${PHASE_NUM} into
    specs/phases/phase-${PHASE_NUM}/. Do not write any other files and do not modify any file
    outside that directory.

    Source content to snapshot:

    PLAN_EXCERPT (Phase ${PHASE_NUM} section from specs/plan.md):
    ${planExcerpt}

    TASKS (full content of specs/tasks.md):
    ${tasksContent}

    VALIDATION (full content of specs/validation.md):
    ${validationContent}

    Files to create:
    1. specs/phases/phase-${PHASE_NUM}/plan.md      — the Phase ${PHASE_NUM} section above
    2. specs/phases/phase-${PHASE_NUM}/tasks.md     — tasks content above, verbatim
    3. specs/phases/phase-${PHASE_NUM}/validation.md — validation content above, verbatim
    4. specs/phases/phase-${PHASE_NUM}/notes.md     — synthesize from:
         Summary: ${summary}
         Deviations: ${deviations}
         Lessons learned: ${lessonsLearned}
         Risks discovered: ${risksDiscovered}
         Carryover items: ${carryoverItems}

    Constraints:
    - Write ONLY inside specs/phases/phase-${PHASE_NUM}/ — no other paths.
    - Do NOT modify specs/tasks.md, specs/validation.md, specs/plan.md, or any root file.
    - Do NOT run git commands.

    Return a JSON object exactly matching this schema (no extra keys):
    {
      "files_written": ["specs/phases/phase-${PHASE_NUM}/plan.md",
                        "specs/phases/phase-${PHASE_NUM}/tasks.md",
                        "specs/phases/phase-${PHASE_NUM}/validation.md",
                        "specs/phases/phase-${PHASE_NUM}/notes.md"],
      "notes_summary": "<one-sentence summary used in specs/phases/README.md>",
      "warnings": []
    }
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `PHASE_NUM` | Zero-padded current phase number (e.g. `"04"`) |
| `planExcerpt` | The Phase XX section read from `specs/plan.md` |
| `tasksContent` | Full content of `specs/tasks.md` |
| `validationContent` | Full content of `specs/validation.md` |
| `summary` | One-paragraph summary of what was delivered |
| `deviations` | Any tasks that deviated from the plan, or `"None"` |
| `lessonsLearned` | Observations worth noting, or `"None"` |
| `risksDiscovered` | New risks surfaced during the phase, or `"None"` |
| `carryoverItems` | Incomplete tasks carried to next phase, or `"None"` |

### Verification After Return

```bash
for f in specs/phases/phase-${PHASE_NUM}/plan.md \
          specs/phases/phase-${PHASE_NUM}/tasks.md \
          specs/phases/phase-${PHASE_NUM}/validation.md \
          specs/phases/phase-${PHASE_NUM}/notes.md; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

### Failure Modes

If any file is missing or empty: check `warnings` in the returned JSON, then write the missing file inline — do not re-spawn the subagent for a single missing file.

---

## `sdd-status-analyzer`

Analyzes large `tasks.md` files (> 30 tasks) to calculate completion counts and surface blockers for status reports. Invoked during `sdd-status` Step 1 when the task list is too large to read inline without inflating the main context.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when `specs/tasks.md` has **> 30 tasks**. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-status-analyzer agent persona.**

    Read specs/tasks.md and return a structured progress summary.

    For each task, extract:
    - Task ID (e.g. T5-01)
    - Short title
    - Status: [ ] pending | [-] in-progress | [x] complete | [!] blocked
    - Workstream

    Return a JSON array followed by a plain-text summary block:

    JSON array:
    [
      { "id": "T5-01", "title": "...", "status": "complete", "workstream": "A" },
      ...
    ]

    Plain-text summary:
      Phase X: N complete, M in-progress, P pending
      In-progress: T5-XX, T5-YY
      Next pending: T5-ZZ

    Constraints:
    - Read-only. Do NOT write or modify any file.
    - Derive all statuses exclusively from checkbox characters in the file.
    - Never infer status from surrounding prose.
  `
})
```

### Merging the Result

Use the JSON array to determine which tasks to mark `[-]` or `[x]` in `specs/tasks.md`. Use the plain-text summary as the `Phase:` line in the Step 4 status report.

---

## `git-workflows-runner`

Executes local Git operations (staging, committing, tagging, pushing) in an isolated context, keeping Git output out of the main rotation context. Invoked during `sdd-rotate-phase` Step 5 or after any task that writes files and needs to commit them.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when executing the local git sequence (stage → commit → tag → push) in `sdd-docs` workflows. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the git-workflows-runner agent persona.**

    Execute these Git steps exactly:

    1. git add ${filesToStage}
    2. git commit -m "${commitSubject}" -m "${commitBody}"
    3. ${tagCommand}
    4. git push origin ${branch} --follow-tags

    Return the commit SHA and push confirmation. Stop on any error and report it clearly.
    Do not modify any files other than what git operations touch.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `filesToStage` | Space-separated list of paths (e.g. `specs/phases/phase-04/ specs/plan.md specs/tasks.md`) |
| `commitSubject` | Conventional commit subject line (e.g. `chore(sdd): rotate to phase 5`) |
| `commitBody` | Multi-line body describing what was done |
| `tagCommand` | Tag command if applicable (e.g. `git tag -a phase-04-snapshot -m "Phase 4 snapshot"`), or omit line if no tag |
| `branch` | Current feature branch name |

### Expected Return

The subagent returns the commit SHA and a push confirmation. Verify by running `git log --oneline -1` if needed.

---

## `gh-workflows-runner`

Executes remote GitHub operations (PR creation, CI polling, merge) using the `gh` CLI. Invoked after `git-workflows-runner` confirms a successful push so the parent context stays free.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when opening a PR or polling CI status via `gh` after a successful push. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the gh-workflows-runner agent persona.**

    Perform these GitHub steps:

    1. gh pr create \
         --base main \
         --head ${branch} \
         --title "${prTitle}" \
         --body "${prBody}"
    2. gh run watch --exit-status
    3. Return the PR URL and CI outcome (pass / fail).

    Stop on any error and report it clearly.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `branch` | Current feature branch name |
| `prTitle` | PR title — typically the commit subject line |
| `prBody` | PR body — task ID, goal, summary of changes, verification status |

### Expected Return

The subagent returns the PR URL and CI outcome. If CI fails, it reports the failing check names and error summaries.
