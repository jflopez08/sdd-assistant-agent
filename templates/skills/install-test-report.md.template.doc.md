# install-test-report.md.template — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `install-test-report.md.template` itself is used.

## Purpose

Fillable report template for documenting install or test results across multiple platforms.
Produces a structured record of who tested what, on which platform, with what outcomes — suitable
for inclusion in a release artifact or phase deliverable.

Use this template when a task or phase requires evidence that installation scripts, binaries,
or other release artifacts were tested on specific platforms.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<name or role>` | `**Tested by:**` | Name or role of the tester |
| `<YYYY-MM-DD>` | `**Date:**` | Date of the test run |
| `<e.g. install.sh, install.ps1>` | `**Scripts under test:**` | Comma-separated list of scripts or artifacts under test |
| `` `v<X.Y.Z>` `` | `**Version under test:**` | Semantic version of the artifact |
| `<git-tag>` | `**Version under test:**` | Git tag corresponding to the version |
| `<script-1>`, `<script-2>` | Summary Table column headers | Names of the scripts being tested |
| ✅ / ❌ / ⏭ | Summary Table cells | Test result for each platform × script combination |
| `<paste output…>` | Platform detail sections | Actual terminal output from each test step |
| `<command>` | Smoke test bash blocks | The command that was run for the smoke test |
| `<paste stdout/stderr>` | Smoke test output | Actual output from the smoke test |
| `<exit code>` | Smoke test section | Exit code observed |
| `<description of expected output>` | Expected output lines | What the tester expected to see |
| `<one-line summary>` | Overall platform result lines | Pass/fail summary for each platform |

---

## Usage Instructions

1. Follow the repo authoring flow: copy `install-test-report.md.template` to the relevant report
   location (e.g. `docs/install-test-report-vX.Y.Z.md` or a phase snapshot directory). The installer
   copies runtime files to target environments; do not copy files into `~/.bob/skills/` directly.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file.
3. Fill in the header fields (Tested by, Date, Scripts under test, Version under test).
4. For each platform tested, mark the Summary Table cell ✅ Pass, ❌ Fail, or ⏭ Skip.
5. Add a `### <Platform>` detail section for each platform that was live-tested.
6. Copy and fill the platform detail block (Platform detection, Checksum verification, Smoke test) for each platform.
7. List untested platforms in the `## Known Gaps` section with a brief reason.
8. Commit the completed report alongside the release artifacts.

---

## Provenance

Source file: upstream install-test-report template under `external-references/` (removed in Phase 03; recoverable at tag `v1.1.0` — see `specs/decisions.md` DEC-P09)

This template was derived from the upstream install test report template. The source was already
project-neutral. In Phase 03 (T03-08) it was updated to align with the repository authoring flow
and template documentation standards.

---

## Validation Expectations

- The file must contain a `## Summary Table` with at least one platform row.
- The file must contain a `## Test Details` section with at least one platform sub-section.
- The file must contain a `## Known Gaps` section.
- Every platform listed in the Summary Table as ✅ or ❌ must have a corresponding detail section.
- Every detail section must include Platform detection, Checksum verification, and Smoke test blocks.
- No placeholder text (`<…>`) should remain in a completed report.
- No `skills/core/` or `skills/specialized/` paths appear in the authored report.
