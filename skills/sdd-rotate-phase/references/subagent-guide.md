# Subagent Guide — `sdd-rotate-phase`

Full call patterns, variable tables, output schemas, verification scripts, and failure modes for the `sdd-snapshot-agent`, `git-workflows-runner`, and `gh-workflows-runner` personas used during phase rotation workflows.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`sdd-snapshot-agent`](#sdd-snapshot-agent)
- [`git-workflows-runner`](#git-workflows-runner)
- [`gh-workflows-runner`](#gh-workflows-runner)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `sdd-snapshot-agent` | SDD phase snapshot specialist | Read and edit (`specs/phases/phase-XX/` only) | Write the four frozen snapshot files at Step 3 |
| `git-workflows-runner` | Local Git workflows runner | Execute and read | Stage, commit, tag, and push rotation changes at Step 5 |
| `gh-workflows-runner` | GitHub remote workflows runner | Execute and read | Open the rotation PR and watch CI checks after push |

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
./scripts/validate-skill.sh skills/sdd-rotate-phase
./scripts/ci-validate-openers.sh
```

---

## `sdd-snapshot-agent`

Writes all four frozen snapshot files (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) into `specs/phases/phase-XX/` during Step 3, keeping the main context free for CHANGELOG updates, root file clearing, and git operations.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when writing the four phase snapshot files at Step 3 — Create Phase Snapshot. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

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

## `git-workflows-runner`

Executes local Git operations (staging, committing, tagging, pushing) during Step 5 of the
rotation workflow, keeping Git output out of the main rotation context.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when executing the local Git sequence (stage → commit → tag → push) at Step 5 of `sdd-rotate-phase`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```python
spawn_subagent(
    name="general",
    description="""
**Act as the git-workflows-runner agent persona.**

Execute these Git steps exactly:

1. git add specs/phases/phase-02/ specs/plan.md specs/tasks.md specs/validation.md
2. git commit -m "chore(sdd): rotate to phase 3" -m "<body>"
3. git tag -a phase-02-snapshot -m "Phase 2 snapshot"
4. git push origin feature/rotate-phase-2 --follow-tags

Return the commit SHA and push confirmation. Stop on any error.
"""
)
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `filesToStage` | Space-separated list of paths (phase snapshot dir + plan.md, tasks.md, validation.md) |
| `commitSubject` | Conventional commit subject (e.g. `chore(sdd): rotate to phase 3`) |
| `commitBody` | Multi-line body describing what was snapshotted and cleared |
| `tagCommand` | Tag command if applicable (e.g. `git tag -a phase-02-snapshot -m "Phase 2 snapshot"`), or omit |
| `branch` | Current feature branch name (e.g. `feature/rotate-phase-2`) |

### Expected Return

The subagent returns the commit SHA and push confirmation. Verify with `git log --oneline -1` if needed.

---

## `gh-workflows-runner`

Executes remote GitHub operations (PR creation, CI polling) after `git-workflows-runner`
confirms a successful push, so the parent context stays free.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when opening a PR or polling CI status via `gh` immediately after a successful rotation push. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```python
spawn_subagent(
    name="general",
    description="""
**Act as the gh-workflows-runner agent persona.**

Perform these GitHub steps:

1. gh pr create \
     --base main \
     --head feature/rotate-phase-2 \
     --title "chore(sdd): rotate to phase 3" \
     --body "<rotation PR body>"
2. gh run watch --exit-status   # wait for CI to finish; fail if any check fails
3. Return the PR URL and CI outcome (pass / fail).

Stop on any error and report it clearly.
"""
)
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `branch` | Current feature branch name |
| `prTitle` | PR title — typically the rotation commit subject line |
| `prBody` | PR body — snapshot paths, phase number, verification checklist |

### Expected Return

The subagent returns the PR URL and CI outcome. If CI fails, it reports failing check names and error summaries.
