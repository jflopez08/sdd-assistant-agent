# Phase Rotation Patterns

Reference for common scenarios encountered during `sdd-rotate-phase` execution.

---

## Contents

- [1 — Clean Phase (All Tasks Complete)](#1--clean-phase-all-tasks-complete)
- [2 — Phase with Incomplete Tasks](#2--phase-with-incomplete-tasks)
- [3 — Version Tag at Rotation](#3--version-tag-at-rotation)
- [4 — Multi-Workstream Phase](#4--multi-workstream-phase)
- [5 — Phase Without a Git Tag](#5--phase-without-a-git-tag)
- [6 — First Phase (phase-01 → phase-02)](#6--first-phase-phase-01--phase-02)
- [7 — Risk Register Items at Rotation](#7--risk-register-items-at-rotation)

---

## 1 — Clean Phase (All Tasks Complete)

**Condition:** Every task in `specs/tasks.md` is `[x]`; all validation criteria in
`specs/validation.md` are checked; exit criteria in `specs/plan.md` are met.

**Steps:**

1. Skip the incomplete-task warning — proceed directly to Step 2 (Update Progress Documents).
2. Update `CHANGELOG.md`, `specs/plan.md`, and `specs/phases/README.md` normally.
3. Snapshot all four artifacts (`plan.md`, `tasks.md`, `validation.md`, `notes.md`)
   into `specs/phases/phase-XX/`.
4. Clear `specs/tasks.md` and `specs/validation.md` for the next phase.
5. Commit and optionally tag.

---

## 2 — Phase with Incomplete Tasks

**Condition:** One or more tasks remain `[ ]` or `[-]` at rotation time.

**Decision tree:**

| Scenario | Recommended action |
|----------|--------------------|
| Task was explicitly descoped | Mark as `[ ]` with a note, carryover to next phase |
| Task is blocked by an external dependency | Carryover with a `[BLOCKED]` annotation |
| Task was never started but is still needed | Carryover verbatim |
| Task is partially done and safe to leave | Carryover with `[-]` and a progress note |

**Procedure:**

1. List incomplete tasks and ask the user to confirm intent (descope / carryover / block).
2. Write carryover items into `specs/phases/phase-XX/notes.md` under "Carryover Items".
3. Proceed with snapshot — frozen `tasks.md` records the incomplete state honestly.
4. Add carryover tasks to the new `specs/tasks.md` stub for the next phase.

---

## 3 — Version Tag at Rotation

**Condition:** `specs/plan.md` specifies a semver tag for this phase (e.g. `v1.2.0`).

**Extra steps (after commit):**

```bash
git tag -a v<version> -m "Phase XX complete — v<version>"
git push origin v<version>
```

**Coordination with companion skills:**

- Use [`release-notes`](../SKILL.md) (Companion Skills section) to draft the changelog entry
  before tagging.
- Use [`release-publish`](../SKILL.md) to orchestrate the full tag + artifact publish workflow
  if the project produces release binaries or packages.
- Use [`github-cli`](../SKILL.md) to create a GitHub Release after the tag is pushed.

**Order:** commit → tag → push commit → push tag → create GitHub Release.

---

## 4 — Multi-Workstream Phase

**Condition:** `specs/tasks.md` contains tasks from multiple workstreams (e.g. Workstream A, B, C).

**Key considerations:**

- All workstreams must reach `[x]` before rotation unless a workstream is explicitly descoped.
- If workstreams have different owners, use the incomplete-tasks pattern (Pattern 2) for any
  workstream that hasn't landed.
- The `notes.md` should include a per-workstream delivery summary, not just a flat list.

**notes.md structure for multi-workstream phases:**

```markdown
## Workstream A — <Name>
- Delivered: …
- Deviations: …

## Workstream B — <Name>
- Delivered: …
- Carryover: …
```

---

## 5 — Phase Without a Git Tag

**Condition:** The phase does not correspond to a public version bump (internal iteration only).

**Steps:**

1. Skip the `git tag` and `git push origin v<version>` steps entirely.
2. Commit the rotation changes normally: `chore(phase-XX): complete phase XX`.
3. If a future phase will carry the version bump, note this in `specs/plan.md` and
   `specs/phases/phase-XX/notes.md`.

---

## 6 — First Phase (phase-01 → phase-02)

**Condition:** Rotating out of phase 01. `specs/phases/` may not exist yet.

**Extra setup:**

```bash
mkdir -p specs/phases/phase-01
```

Ensure `specs/phases/README.md` is created (not just appended to) if it doesn't exist:

```markdown
# Phase History

| Phase | Completed | Summary |
|-------|-----------|---------|
| Phase 01 | YYYY-MM-DD | <deliverables> |
```

---

## 7 — Risk Register Items at Rotation

**Condition:** `specs/risk-register.md` contains 🔴 Open risks.

**Procedure:**

1. List each Open risk in the confirmation prompt.
2. If the risk was mitigated during this phase, update its status to 🟢 Mitigated before
   snapshotting.
3. If the risk carries over, note it in `notes.md` under "Open Risks".
4. Do not silently rotate past an unaddressed 🔴 risk — always surface it to the user.
