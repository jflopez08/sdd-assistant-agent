# Troubleshooting — `sdd-plan-next-phase`

Common failure modes encountered during the SDD Plan Next Phase workflow, with diagnostic steps and
remediation actions for each.

---

## Contents

- [Failure Mode 1 — `plan.md` Not Found](#failure-mode-1--planmd-not-found)
- [Failure Mode 2 — Current Phase Exit Criteria Incomplete](#failure-mode-2--current-phase-exit-criteria-incomplete)
- [Failure Mode 3 — Deferred Tasks Missing from Next Phase](#failure-mode-3--deferred-tasks-missing-from-next-phase)
- [Failure Mode 4 — Conflicting Version Numbers Between `plan.md` and `VERSION` File](#failure-mode-4--conflicting-version-numbers-between-planmd-and-version-file)

---

## Failure Mode 1 — `plan.md` Not Found

**Symptom:** `read_file` on `specs/plan.md` returns an error or the skill cannot locate the file.

**Diagnostic steps:**

1. Confirm the workspace root — the skill always looks relative to the workspace directory.
2. Check whether the file uses a different name or path:
   ```bash
   find . -name "plan.md" -not -path "*/node_modules/*"
   ```
3. Check whether a `docs/plan.md` or `spec/plan.md` variant exists.
4. Verify that `specs/` is present at all:
   ```bash
   ls -1 specs/
   ```

**Remediation:**

| Root cause | Action |
|-----------|--------|
| File exists under a different path (e.g., `docs/plan.md`) | Pass the correct path explicitly when invoking the skill. |
| `specs/` directory is missing entirely | The project has not been initialised with SDD docs. Run `sdd-docs` first to scaffold the required files. |
| File exists but is empty | The file was scaffolded but never populated. Add at least one `## Phase N` section before invoking this skill. |

---

## Failure Mode 2 — Current Phase Exit Criteria Incomplete

**Symptom:** One or more items in the current phase's `### Exit Criteria` block are unchecked (`[ ]`),
and the skill stops or warns that the phase is not ready to close.

**Diagnostic steps:**

1. Read the current phase section in `specs/plan.md` and count unchecked exit criteria:
   ```bash
   grep -n "\[ \]" specs/plan.md
   ```
2. Cross-reference each unchecked criterion against `specs/tasks.md` to determine whether the
   corresponding task is marked complete.
3. Read `specs/validation.md` to check if a gate assessment has been recorded for the current phase.

**Remediation:**

| Root cause | Action |
|-----------|--------|
| Tasks are genuinely incomplete | Complete the outstanding tasks before planning the next phase. |
| Tasks are done but `plan.md` exit criteria were never updated | Check each criterion off manually in `specs/plan.md` and verify `specs/tasks.md` shows matching completions. |
| Exit criteria are vague or unmeasurable | Rewrite each criterion to be verifiable (starts with an observable verb: "All X exist", "Command Y returns 0", etc.). |
| Deliberately skipping an incomplete criterion | Document the skip formally under a `#### Deferred` heading in `specs/plan.md` and record the rationale. The skill will accept a criterion that is explicitly deferred rather than simply unchecked. |

---

## Failure Mode 3 — Deferred Tasks Missing from Next Phase

**Symptom:** After the skill drafts the Phase N+1 section, incomplete tasks from Phase N do not
appear in Deliverables, Dependencies, or Exit Criteria.

**Diagnostic steps:**

1. List all incomplete tasks for the current phase:
   ```bash
   grep -n "\[ \]" specs/tasks.md
   ```
2. Compare that list against the Deliverables block in the newly drafted phase section.
3. Check the Dependencies block for carry-forward references (format: `T<N>-XX`).
4. Check Exit Criteria for any equivalent validation gate.

**Remediation:**

| Root cause | Action |
|-----------|--------|
| Carry-forward list was empty at confirmation time | Re-run the skill; when prompted to confirm carry-forwards, provide the task IDs explicitly. |
| Task IDs were listed but not all appeared in the draft | Edit the draft to add each missing task under Deliverables in the format: `- \`<artifact>\` — carried from Phase N (T<N>-XX)` |
| A task was intentionally dropped (not deferred, not completed) | Record a `## Dropped Items` section in `specs/phases/phase-N/notes.md` with the task ID and rationale before closing the phase. |

**Carry-forward reference format (canonical):**

```markdown
#### Deliverables (excerpt)
- `path/to/artifact` — carried from Phase N (T<N>-XX)

#### Dependencies
- Phase N: T<N>-XX must be resolved or formally deferred before this phase starts.

#### Exit Criteria
- [ ] Equivalent of Gate V<N>-XX passes for Phase N+1 deliverables.
```

---

## Failure Mode 4 — Conflicting Version Numbers Between `plan.md` and `VERSION` File

**Symptom:** The `Target Release` field in a phase section of `specs/plan.md` does not match the
version recorded in the `VERSION` file (or `package.json`, `pyproject.toml`, etc.).

**Diagnostic steps:**

1. Read the current version from the canonical version source:
   ```bash
   cat VERSION          # or: cat package.json | grep '"version"'
   ```
2. Find all `Target Release` lines in `specs/plan.md`:
   ```bash
   grep -n "Target Release" specs/plan.md
   ```
3. Identify which phase sections reference the mismatched version.
4. Determine which source is authoritative: the release tag in `VERSION` or the planning intent
   in `plan.md`.

**Remediation:**

| Root cause | Action |
|-----------|--------|
| `plan.md` target was set before a version bump occurred | Update the `Target Release` line in the affected phase section to match `VERSION`. |
| `VERSION` was bumped without updating `plan.md` | Update `plan.md` to reflect the correct released version for the completed phase and the intended version for the upcoming phase. |
| Both sources disagree on what has already shipped | Run `git tag --list` to find the last actual release tag and treat that as ground truth for the closed phase. Update `plan.md` accordingly. |
| Version numbering scheme changed mid-project | Add a `## Version Scheme Note` to `specs/plan.md` immediately after the document title explaining the change, so future readers understand the discontinuity. |
