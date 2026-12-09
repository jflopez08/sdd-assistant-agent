# Troubleshooting — `<skill-name>`

<!--
TEMPLATE NOTES (delete this comment block in the authored file):
- Author under skills/<tier>/<name>/references/troubleshooting.md. The installer copies the skill
  to the user's skills directory (~/.bob/skills/); do not author directly in the install directory.
- Self-contained: this file must make sense without opening any other skill.
- Replace placeholder sections with real failure modes encountered during skill execution.
- Reference every companion or reference file by name or relative link within references/.
-->

Common failure modes encountered when working with the `<skill-name>` skill, with diagnostic
steps and remediation actions for each.

---

## Contents

<!-- Regenerate this list after replacing the placeholder headings below. -->

- [Failure Mode 1 — <Failure Mode Title>](#failure-mode-1--failure-mode-title)
- [Failure Mode 2 — <Failure Mode Title>](#failure-mode-2--failure-mode-title)
- [Failure Mode 3 — <Failure Mode Title>](#failure-mode-3--failure-mode-title)
- [Failure Mode 4 — <Failure Mode Title>](#failure-mode-4--failure-mode-title)
- [Failure Mode 5 — <Failure Mode Title>](#failure-mode-5--failure-mode-title)
- [See Also](#see-also)

---

## Failure Mode 1 — <Failure Mode Title>

**Symptom**

<Describe what the user or agent observes when this failure occurs. Include any error messages
or unexpected output that indicates this specific problem.>

**Diagnosis**

1. <Diagnostic step 1 — a concrete command or check to confirm the failure.>
   ```bash
   <diagnostic command>
   ```
2. <Diagnostic step 2 — a command that narrows down the cause.>
   ```bash
   <diagnostic command>
   ```
3. <Diagnostic step 3 — optional; add only if more than two steps are needed.>

**Remediation**

- If <condition 1>: <remediation action.>
- If <condition 2>: <remediation action.>
  ```bash
  <fix command>
  ```
- If <condition 3>: <remediation action.>

---

## Failure Mode 2 — <Failure Mode Title>

**Symptom**

<Describe the observable symptom.>

**Diagnosis**

1. <Diagnostic step.>
   ```bash
   <command>
   ```
2. <Diagnostic step.>
   ```bash
   <command>
   ```
3. <Diagnostic step — check git history if applicable:>
   ```bash
   git log --oneline -- <path/to/file>
   ```

**Remediation**

- If the file was never created: <remediation action.>
- If the file was accidentally deleted: restore it from git history:
  ```bash
  git checkout <commit-sha> -- <path/to/file>
  ```
- If it was intentionally renamed or moved: <remediation action.>

---

## Failure Mode 3 — <Failure Mode Title>

**Symptom**

<Describe the symptom — e.g. a specific error message the skill emits.>

**Diagnosis**

1. <Diagnostic step 1.>
2. <Diagnostic step 2.>
3. <Diagnostic step 3.>

**Remediation**

- <Remediation step 1.>
- <Remediation step 2 — describe the corrective action.>
- After fixing, re-validate using the guidance in the relevant reference document or skill checklist.

---

## Failure Mode 4 — <Failure Mode Title>

**Symptom**

<Describe the symptom.>

**Diagnosis**

1. <Diagnostic step.>
2. Check that all required sub-sections are present and non-empty.
3. Look for placeholder text such as `<!-- TODO -->` or `TBD` left from a prior draft.

**Remediation**

- Fill in the missing or placeholder content before retrying.
- If the content was accidentally deleted: check git history:
  ```bash
  git log --oneline -- <path/to/file>
  git diff <commit-sha> -- <path/to/file>
  ```
  Restore the missing content from the appropriate commit.
- If the file structure has diverged from the expected schema: refer to
  the relevant template documentation and update accordingly.

---

## Failure Mode 5 — <Failure Mode Title>

**Symptom**

<Describe the symptom.>

**Diagnosis**

1. <Diagnostic step.>
   ```bash
   <command>
   ```
2. <Diagnostic step.>
3. Verify the expected artifacts are present:
   - `<required file 1>`
   - `<required file 2>`

**Remediation**

- If <condition 1>: do **not** proceed. Run <prerequisite step> first, then retry.
- If <condition 2>: add the missing files by <remediation action>, then commit:
  ```bash
  <fix command>
  git add <affected path>
  git commit -m "chore: <description of fix>"
  ```
- After the issue is confirmed resolved, re-run the failed command.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `<skill-name>`
- [`subagent-guide.md`](subagent-guide.md) — guide for subagents spawned by `<skill-name>`
- [`cross-skill-map.md`](cross-skill-map.md) — full skill selection reference
