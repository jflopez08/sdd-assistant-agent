# Implementation Guide

Reference for the `task-implement` skill. Covers tool selection, context-reading discipline,
minimal-change practice, and deviation reporting.

---

## Contents

- [1. Tool-Selection Guide](#1-tool-selection-guide)
- [2. Reading Context Before Writing](#2-reading-context-before-writing)
- [3. Minimal-Change Discipline](#3-minimal-change-discipline)
- [4. Deviation Reporting](#4-deviation-reporting)

---

## 1. Tool-Selection Guide

### Decision heuristics

| Situation | Tool | Reason |
|---|---|---|
| Editing one or more clearly-bounded sections of an existing file | `apply_diff` | Surgical — targets exact lines; safe against accidental overwrites |
| Replacing a short, unique string that appears once in a file | `search_and_replace` | Faster than a full diff when only a literal value changes |
| Creating a file that does not yet exist | `write_file` | The only correct choice for new files |
| Completely rewriting an existing file by design | `write_file` | Acceptable only when the task explicitly requires a full rewrite |

### `apply_diff`

Use when:
- You are changing a contiguous block of lines inside an existing file.
- The before-state of those lines is known (you have already read the file).
- Multiple independent hunks need to change in one call.

Rules:
- The `SEARCH` block must match the file exactly, including whitespace and indentation.
- Read the file first if you are uncertain of the exact content.
- Prefer `apply_diff` over `write_file` for any edit to an existing file when the change affects
  fewer than ~30% of the file's lines.

### `search_and_replace`

Use when:
- A unique literal string or simple pattern needs to change everywhere it appears.
- The change is one or two tokens wide (e.g. a version number, a flag name).
- `apply_diff` would require quoting the entire surrounding context just to target a single word.

Rules:
- Confirm the pattern is unique before applying — run `grep` first if unsure.
- Do not use for structural edits that affect indentation or block boundaries.

### `write_file`

Use when:
- The target path does not yet exist.
- The task explicitly requires a complete file rewrite.

Rules:
- Provide the **complete** intended content — no placeholders, no truncation.
- Never use `write_file` on an existing file that only needs a partial update; use `apply_diff`
  instead to avoid accidentally discarding surrounding content.

---

## 2. Reading Context Before Writing

**Never overwrite blind.** Before editing any file:

1. Check whether the file exists (`glob` or `list_files`).
2. If it exists, read the relevant section (`read_file` with a line range, or `GetSymbolsOverview`
   for code files) to confirm the current state.
3. If the file is code, use `FindSymbol` to locate the exact symbol before editing.
4. Only after reading do you compose the diff or replacement.

This prevents:
- Stomping on changes made by another task or by the user between sessions.
- Producing a `SEARCH` block in `apply_diff` that does not match the real file content.
- Writing a `write_file` that silently removes lines added by a prior step.

When the task modifies multiple files, read them all before starting any edits. Reading all targets
upfront surfaces conflicts early and avoids mid-task surprises.

---

## 3. Minimal-Change Discipline

Apply the smallest change that satisfies the step. Specifically:

- **Do not refactor surrounding code** unless the task explicitly asks for it. If you notice a
  style issue or an unrelated bug, note it in the completion report instead of fixing it in-place.
- **Do not reformat files.** If a file uses two-space indentation and the project standard is four
  spaces, leave the file as-is unless the task says otherwise.
- **One step at a time.** Implement the current step, verify it, then move on. Do not batch two
  steps into one diff unless they are logically inseparable.
- **Prefer additive changes.** When adding new content (a function, a section, a config key),
  insert rather than replace wherever the surrounding content remains valid.
- **Line count as a sanity check.** If the diff adds or removes far more lines than the task
  description warrants, stop and re-read the step before committing.

---

## 4. Deviation Reporting

A deviation is any situation where the implementation cannot follow the task spec exactly as
written.

### When to report

Report a deviation when:

- A file referenced by the task does not exist and must be created rather than edited.
- A file's current content differs from what the task spec assumed (e.g. the spec says "add after
  line X" but that line does not exist).
- A step's Verification command fails because the environment does not support it (e.g. a missing
  tool or wrong Go version).
- A step is skipped because it was already done by a prior task.
- The implementation required a different tool or approach than the task spec implied.

### How to report

At the end of the completion summary (Step 6 of `task-implement`), include a **Deviations** section:

```
## Deviations

| Step | Expected | Actual | Reason |
|------|----------|--------|--------|
| Step 3 | Edit existing `config.go` | Created new `config.go` | File did not exist |
```

If there are no deviations, omit the section or write "None."

### What not to do

- Do not silently skip a step without documenting it.
- Do not invent a resolution that contradicts the task spec — surface the conflict to the user
  instead.
- Do not proceed past a blocked step on your own authority; always escalate to the user when the
  spec cannot be followed.
