# Review Checklist

Use this checklist to perform a strictly read-only code or pull-request review before handing off
to `task-merge`. Record one verdict for each of the five dimensions (plus the Phase Completion
Gate for phase-branch PRs) and cite concrete evidence from the inspected diff or governing files.

## Contents

- [Scoring guide](#scoring-guide)
- [Review dimensions](#review-dimensions)
- [Phase-PR completion gate checklist](#phase-pr-completion-gate-checklist)
- [Blocking rules](#blocking-rules)
- [Verdict mapping (Markdown and persona JSON)](#verdict-mapping-markdown-and-persona-json)
- [Review record](#review-record)

## Scoring guide

| Verdict | Meaning | Required action |
| --- | --- | --- |
| ✅ Pass | The reviewed dimension meets its criteria, and no material risk was found. | Continue the review. |
| ⚠️ Warn | No blocking defect exists, but a minor concern, follow-up item, or non-blocking deviation was found. | Record exact evidence and a concrete follow-up; user decides whether to fix first or accept. |
| ❌ Block | A material defect, unresolved risk, missing requirement, or failed phase gate makes merging unsafe or premature. | Mark overall verdict `BLOCKED`; do not hand off for merge until resolved. |

## Review dimensions

### 1. Correctness & Spec Adherence

Check that the implementation satisfies the stated task/phase acceptance criteria, contracts, and
governing requirements in `specs/constitution.md` and active `tasks.md`. Trace normal, error, and
boundary paths. Confirm there is no dead code, debug output, silent fallback masking errors, or
unrelated scope creep.

**Example finding:** ❌ Block — the handler returns HTTP 200 when the requested resource does not exist, violating the API contract.

**PR closing-keyword & multi-task safety audit (read-only):** When `gh pr view --json ...,body` returns a PR description, audit closing keywords and traceability without modifying GitHub state:

- **Offline / local-diff skip:** If `gh` is unavailable, unauthenticated, or no PR exists, skip cleanly and record `"N/A (gh unavailable or local diff)"`.
- **No-`specs/` skip (`D-25` Step 4):** If `specs/` is absent, skip the multi-task `tasks.md` cross-check and record `"N/A (no specs/ present)"`; still check keyword syntax and base-branch auto-close caveats.
- **❌ Block (`BLOCKED`):** Premature `Closes #<N>` / `Fixes #<N>` on an incomplete multi-task issue — must use `Refs #<N>` until the final task PR merges.
- **⚠️ Warn (`NEEDS CHANGES`):** Malformed keyword syntax (e.g. inline comma-separated list such as `Closes #1, #2` instead of one keyword per line), missing `D-03` task/phase reference in the PR description, or `Closes` / `Fixes` targeting a non-default `--base` branch (auto-close caveat — GitHub only auto-closes on merge to the default branch).

### 2. Tests & Verification

Check that tests or validation checks cover changed behavior, important boundaries, regressions,
and failure paths. Confirm that existing tests are not deleted, skipped, or weakened to hide
failures, and that reported validation evidence matches the actual files changed.

**Example finding:** ⚠️ Warn — the happy path is covered, but a malformed-input case is not tested and should be added in a follow-up.

### 3. Naming & Code Style

Check that identifiers, filenames, YAML frontmatter, rule prefix bullets (`- (Letter-##)`), and
formatting follow `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`) and local repository conventions. Look for unnecessary
complexity, duplicated logic, stale comments, and inconsistent terminology.

**Example finding:** ⚠️ Warn — a public function uses the vague name `process`, making its responsibility unclear; rename it or document the scope before the next change.

### 4. Security & Secrets

Check authentication and authorization boundaries, input validation, output encoding, secret
handling, shell quoting/interpolation, dependency changes, logging, and exposure of sensitive
data. Treat newly introduced vulnerabilities, hardcoded secrets, or access-control bypasses as
blocking.

**Example finding:** ❌ Block — user-controlled input is interpolated into a shell command without validation or safe argument handling.

### 5. Architecture & Maintainability

Check that the change respects layer, skill, and agent persona ownership boundaries,
`specs/constitution.md` invariants, least-privilege scoping (e.g., read-only skills/personas
without edit tools), and file/line limits (e.g., `SKILL.md <= 500` lines, phase docs `<= 1000`
lines). Confirm it avoids unjustified dependencies, duplicated subsystems, or structural drift.

**Example finding:** ⚠️ Warn — the feature adds a second configuration path instead of using the repository's existing configuration service; align it in a follow-up or document the exception.

## Phase-PR completion gate checklist

Run this gate whenever the branch matches `^(feature/)?phase[-/]?0*([0-9]+)` (`phase/<NN>-<slug>`
or `feature/phase-<NN>`) or `--phase <NN>` explicitly selects a phase-branch PR:

- [ ] **All in-scope tasks `[x]`:** Inspect `specs/phases/phase-<NN>/tasks.md`. Zero unchecked `- [ ]` task completion rows or incomplete task blocks may remain in scope.
- [ ] **Pre-tag / pre-merge validation gates `✅ PASS`:** Inspect `specs/phases/phase-<NN>/validation.md` (and `plan.md` exit criteria if present). Zero pending `[ ]` or failing `❌` pre-tag/pre-merge gate items may remain.
- [ ] **Frozen-phase immutability:** Inspect changed paths across the diff. Zero unintended modifications may exist under any `specs/phases/phase-*/` directory marked `Status: 🔒 Frozen`.
- [ ] **Gate recorded:** Explicitly record `✅ PASS`, `❌ BLOCKED`, or `N/A` in the report summary and cite every incomplete item.

## Blocking rules

A review is **BLOCKED** when any of the following is true:

- **Correctness & Spec Adherence:** required behavior is missing, incorrect, regressed, or fails an acceptance criterion; or the PR uses a premature `Closes`/`Fixes` closing keyword on an incomplete multi-task issue instead of `Refs #<N>`.
- **Tests & Verification:** a required verification command fails, a high-risk behavior has no credible coverage, or tests are disabled/weakened to hide a failure.
- **Security & Secrets:** the change introduces a vulnerability, weakens an access control, exposes hardcoded secrets/tokens or sensitive data, or adds an unsafe dependency/configuration.
- **Architecture & Maintainability:** the change violates a non-negotiable `specs/constitution.md` constraint, breaks a supported contract, exceeds a hard line limit, or materially exceeds approved scope.
- **Phase Completion Gate:** any in-scope task in `tasks.md` is unchecked (`- [ ]`), any pre-tag/pre-merge gate in `validation.md` is pending or failing, or any `Status: 🔒 Frozen` phase directory contains unintended modifications.
- **Any dimension:** an unresolved `❌ Block` finding exists.

A `⚠️ Warn` verdict does not block merging by itself, but must be documented with exact evidence
and follow-up guidance. A `✅ Pass` requires concrete evidence from the inspected diff or checks;
never fabricate findings or assume checks passed without reading the evidence.

## Verdict mapping (Markdown and persona JSON)

When `task-review` is run directly in Markdown mode versus invoked by the `task-reviewer` persona:

| Persona JSON `verdict` | Condition | Markdown verdict | Meaning / Action |
| --- | --- | --- | --- |
| `"approve"` | All 5 dimensions `"pass"`, `blocking_findings: []` | `APPROVED` | Safe to hand off to `task-merge` |
| `"comment"` | `0` `"block"`, `>= 1` `"warn"`, `blocking_findings: []` | `NEEDS CHANGES` | Non-blocking warnings require user decision or follow-up (never treated as approval) |
| `"request-changes"` | Any `"block"` or blocking diff/gate finding in `blocking_findings` | `BLOCKED` | Must be fixed and re-reviewed before merging |
| `"comment"` | `blocking_findings` non-empty (incomplete / missing input / unresolved base) | `INCOMPLETE / NOT REVIEWED` (halt) | Review could not be completed reliably; halt until missing inputs are resolved |

## Review record

For each dimension, record:

- **Verdict:** `✅` / `⚠️` / `❌` (JSON: `"pass"` / `"warn"` / `"block"`)
- **Evidence:** exact repo-relative file path, line number or hunk header, rule/constitution/task ID, or command observation
- **Remediation / follow-up:** required action for `❌ Block`; recommended improvement for `⚠️ Warn`
