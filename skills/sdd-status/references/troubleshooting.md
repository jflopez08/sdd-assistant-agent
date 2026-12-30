# Troubleshooting — `sdd-status`

Diagnostics and remediation guide for common failures and edge cases encountered during
default read-only audits and opt-in `--sync` checkpoints.

---

## Contents

- [1. `constitution.md` Not Found](#1-constitutionmd-not-found)
- [2. Multiple Active Phases Detected](#2-multiple-active-phases-detected)
- [3. Legacy Root `specs/tasks.md` Fallback](#3-legacy-root-specstasksmd-fallback)
- [4. Phase Spec Exceeds 1,000-Line Ceiling](#4-phase-spec-exceeds-1000-line-ceiling)
- [5. Cross-Document Traceability Mismatch](#5-cross-document-traceability-mismatch)
- [6. Rule-Match False Positive](#6-rule-match-false-positive)
- [7. Nothing to Commit (`--sync` Mode)](#7-nothing-to-commit---sync-mode)
- [8. `tasks.md` Not Updated Before `--sync`](#8-tasksmd-not-updated-before---sync)
- [9. `CHANGELOG.md` Merge Conflict](#9-changelogmd-merge-conflict)
- [10. Push Rejection Due to Missing Upstream Branch (`--sync` Mode)](#10-push-rejection-due-to-missing-upstream-branch---sync-mode)

---

## 1. `constitution.md` Not Found

### Symptom
```text
❌ FATAL: specs/constitution.md not found. Cannot proceed.
```

### Likely Cause
- `sdd-status` was invoked outside the repository root.
- `specs/constitution.md` has not been created yet, was misplaced (e.g. `docs/`), or has
  wrong casing (`Constitution.md` fails on Linux).

### Safe Remediation
1. Confirm working directory and check across the repo:
   ```bash
   pwd && find . -iname "constitution.md" -not -path "./.git/*"
   ```
2. Run `sdd-constitution` if missing, or move/rename the file to `specs/constitution.md`.

---

## 2. Multiple Active Phases Detected

### Symptom
Step 2 header scan finds more than one `specs/phases/phase-*/` directory marked
`Status: 🔵 Active` or `Status: 🔵 In Progress`.

### Safe Remediation
1. `sdd-status` halts and asks via `ask_followup_question` which phase to audit.
2. Re-run with `--phase <NN>` (or a task-ID prefix like `T33-01`) to trigger Step 1 explicit
   resolution.
3. Freeze any already-completed phase via `sdd-rotate-phase`.

---

## 3. Legacy Root `specs/tasks.md` Fallback

### Symptom
Audit emits:
```text
⚠️ WARN: Using Step 3 legacy fallback (root specs/tasks.md) — no active specs/phases/phase-*/ found.
```

### Likely Cause
The repository uses the pre-Phase-32 root layout (`specs/tasks.md` / `specs/validation.md`).

### Safe Remediation
- No immediate error during read-only inspection; `sdd-status` reads root files safely without
  moving or editing them.
- For new phases, adopt permanent `specs/phases/phase-<NN>/{plan,tasks,validation}.md` using
  `sdd-plan`, `sdd-tasks`, and `sdd-validation`.

---

## 4. Phase Spec Exceeds 1,000-Line Ceiling

### Symptom
```text
❌ FAIL: specs/phases/phase-33/tasks.md has 1,042 lines (limit: <= 1,000 for active/new phases per D-24)
```

### Likely Cause
Too much prose, inline examples, or combined workstreams in a single phase `plan.md` or
`tasks.md`.

### Safe Remediation
1. Verify exact line counts:
   ```bash
   wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
   ```
2. Confirm whether the phase is `>= 32`. Frozen `phase-01`–`phase-31` are exempt
   (grandfathered) — never edit them.
3. For active and new phases (frozen legacy phases exempt), tighten verbose blocks or split the phase into two sequential phases using
   `sdd-plan` and `sdd-tasks`.

---

## 5. Cross-Document Traceability Mismatch

### Symptom
- `EC-<NN>-*` in `phase-<NN>/plan.md` has no matching `V<NN>-*` gate or task `**Gate:**`.
- `validation.md` top `**Status:**` counter disagrees with counted gate rows.
- Task Index checkbox differs from its `### T<N>-XX` task-block checkbox.

### Safe Remediation
1. Count gates using the bracket-form grep convention to avoid self-matching:
   ```bash
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]"
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
   ```
2. Use the owning skill to repair the source of truth: `sdd-plan` (`EC-*`), `sdd-tasks`
   (Task Index ↔ blocks), or `sdd-validation` (`V<NN>-*` mappings & summary lockstep).

---

## 6. Rule-Match False Positive

### Symptom
A `VR-*` heading check reports `❌ FAIL` even though the section appears to exist.

### Likely Cause
- Wrong heading level (`#` or `###` instead of `##`).
- Non-breaking space (`\u00a0`) or curly quotes inside the heading.
- Heading wrapped inside an HTML comment block.

### Safe Remediation
Inspect raw characters:
```bash
cat -A specs/requirements.md | grep -i "problem"
```
Fix the heading level, whitespace, or comment placement, then re-run `/sdd-status`.

---

## 7. Nothing to Commit (`--sync` Mode)

### Symptom
`git status --short` produces empty output during `/sdd-status --sync`.

### Safe Remediation
- Report that nothing has changed since the last commit.
- Skip `git add`, `git commit`, and `git push` — never create empty commits.
- Verify with `git status --short && git log -1 --oneline`.

---

## 8. `tasks.md` Not Updated Before `--sync`

### Symptom
Task files changed in the working tree, but checkboxes in `specs/phases/phase-<NN>/tasks.md`
remain `[ ]`.

### Safe Remediation
1. Do **not** auto-mark `[x]` without explicit user confirmation and verified evidence.
2. Propose `[-]` (in progress) or `[x]` (only if confirmed complete) in the `--sync` summary
   and request approval via `ask_followup_question`.
3. Update both the Task Index row and task-block checkbox together after approval.

---

## 9. `CHANGELOG.md` Merge Conflict

### Symptom
Merging or rebasing produces conflict markers in `CHANGELOG.md`. (`CHANGELOG.md` is owned
solely by `release-prepare` and is never written by `sdd-status` or `sdd-status --sync`.)

### Safe Remediation
1. Inspect conflicts (read-only): `git diff CHANGELOG.md`.
2. Reconcile conflicting release entries via `release-prepare` (do not edit `CHANGELOG.md`
   from `sdd-status --sync`).
3. Confirm no conflict markers remain (read-only):
   - **Bash (Linux/macOS):**
     ```bash
     ! grep -E "^(<<<<<<<|=======|>>>>>>>)" CHANGELOG.md
     ```
   - **Windows PowerShell:**
     ```powershell
     if (Select-String -Path CHANGELOG.md -Pattern '^(<<<<<<<|=======|>>>>>>>)') { exit 1 }
     ```
4. Stage `CHANGELOG.md` and continue the merge/rebase.

---

## 10. Push Rejection Due to Missing Upstream Branch (`--sync` Mode)

### Symptom
```text
fatal: The current branch feature/t32-09 has no upstream branch.
```

### Safe Remediation
1. Confirm the current branch:
   ```bash
   CURRENT_BRANCH=$(git branch --show-current)
   ```
2. After user approval, push with upstream tracking:
   ```bash
   git push --set-upstream origin "$CURRENT_BRANCH"
   ```
3. On non-fast-forward rejection, run `git pull --rebase origin "$CURRENT_BRANCH"` and retry.
   Never force-push (`--force` / `-f`).
4. Verify tracking branch: `git rev-parse --abbrev-ref --symbolic-full-name @{u}`.
