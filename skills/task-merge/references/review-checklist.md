# Review checklist

Use this checklist to review a pull request before deciding whether it is safe and appropriate to merge. Record one verdict for each dimension and include concrete evidence for any warning or block.

## Contents

- [Scoring guide](#scoring-guide)
- [Review dimensions](#review-dimensions)
- [Blocking rules](#blocking-rules)
- [Review record](#review-record)

## Scoring guide

| Verdict | Meaning | Required action |
| --- | --- | --- |
| ✅ Pass | The reviewed dimension meets its criteria, and no material risk was found. | Continue the review. |
| ⚠️ Warn | The change is acceptable to merge, but has a minor concern, follow-up item, or non-blocking deviation. | Record the concern and an owner or follow-up when practical. |
| ❌ Block | The change has a material defect, unresolved risk, or missing requirement that makes merging unsafe or premature. | Do not merge until the finding is resolved or explicitly waived by an authorized owner. |

## Review dimensions

### 1. Correctness

Check that the implementation satisfies the stated goal and acceptance criteria. Trace the changed behavior through its normal, error, and boundary paths. Confirm that interfaces, data transformations, configuration, and compatibility assumptions are correct.

**Example finding:** ❌ Block — the handler returns HTTP 200 when the requested resource does not exist, violating the API contract.

### 2. Tests

Check that tests cover the changed behavior, important boundaries, regressions, and failure paths. Confirm that the relevant test commands pass and that new tests are not misleading, brittle, or testing only implementation details.

**Example finding:** ⚠️ Warn — the happy path is covered, but a malformed-input case is not tested and should be added in a follow-up.

### 3. Naming & Style

Check that names communicate intent, formatting follows repository conventions, and the change is consistent with local patterns. Look for unnecessary complexity, duplicated logic, dead code, and comments that no longer match behavior.

**Example finding:** ⚠️ Warn — a public function uses the vague name `process`, making its responsibility unclear; rename it or document the scope before the next change.

### 4. Security

Check authentication and authorization boundaries, input validation, output encoding, secret handling, dependency changes, logging, and exposure of sensitive data. Treat newly introduced vulnerabilities or bypasses as blocking.

**Example finding:** ❌ Block — user-controlled input is interpolated into a shell command without validation or safe argument handling.

### 5. Architecture & Alignment

Check that the change fits the repository's architecture, ownership boundaries, supported interfaces, and stated product or task requirements. Confirm that it avoids unnecessary coupling and does not introduce a pattern inconsistent with the system's direction.

**Example finding:** ⚠️ Warn — the feature adds a second configuration path instead of using the repository's existing configuration service; align it in a follow-up or document the exception.

## Blocking rules

A review is **blocked** when any of the following is true:

- **Correctness:** required behavior is missing, incorrect, regressed, or fails an acceptance criterion.
- **Tests:** a required verification command fails, a high-risk behavior has no credible coverage, or tests are disabled or weakened to hide a failure.
- **Security:** the change introduces a vulnerability, weakens an access control, exposes secrets or sensitive data, or adds an unsafe dependency/configuration.
- **Architecture & Alignment:** the change violates a non-negotiable architecture constraint, breaks a supported contract, or materially exceeds the approved scope.
- **Any dimension:** a ❌ Block verdict remains unresolved and has not been explicitly waived by the appropriate owner.

A ⚠️ Warn verdict does not block merging by itself. Warnings should still be recorded in the review report, with follow-up work tracked when it affects maintainability, reliability, or future risk. A ✅ Pass requires evidence appropriate to the change; it is not a substitute for running the relevant checks.

## Review record

For each dimension, record:

- Verdict: ✅ / ⚠️ / ❌
- Evidence: files, tests, commands, or observations supporting the verdict
- Follow-up: required only for ⚠️ Warn; unresolved ❌ Block findings must be fixed or formally waived
