# references/file-output.md — Template Documentation

> **This file is an authoring aid.** It documents the template for authors. It must not be
> copied into a skill. Only `file-output.md` itself is copied.

## Purpose

Gives a skill that persists one file a single, shared structure for its output rules: the two-option
output location, operating system detection, support case id collection and sanitisation, file name,
timestamp, size limit, collision handling, write failures, redaction, user data, git-ignore handling,
and hand-off. The template is derived from the reference implementation,
`skills/core/support-internal-sf-ps-writer/references/file-output.md` (`DEC-14-11`), so that the
skill-specific copies share one documented structure and a later drift is detectable against one
source.

Use this template when a new skill saves a file for a support case. No installed skill links to it.

---

## Variables / Placeholders

| Placeholder | Where it appears | What to replace it with |
|-------------|-----------------|------------------------|
| `<skill-name>` | Title | The name of the skill this document belongs to |
| `<artifact-name>` | Introduction | What the skill saves (for example "response", "technote", "report") |
| `<output-folder>` | Output location, commands, Redaction rules, Git-ignore handling | The fixed folder name under `~/support/` (see the matrix below) |
| `<prefix>` | File name, Collision handling | The two-letter file-name prefix (see the matrix below) |
| `<ext>` | File name, Collision handling | The file extension without a dot (`html` or `md`) |
| `<size-limit>` | Size limit, Hand-off | The character or word limit of the skill; drop the Size limit section when the skill has none |
| Skill-specific redaction bullets | Redaction rules | The skill's own allowed and forbidden content |
| Angle-bracket prose (`<State ...>`) | Introduction, File name, Size limit, Git-ignore handling, Hand-off | One or two sentences specific to the skill |

The fixed standard values stay literal and are not placeholders: the `~/support/` and
`%USERPROFILE%\support\` parents, `<prefix>-<support-case-id>-<timestamp>.<ext>`,
`date +%Y%m%d-%H%M%S`, `Get-Date -Format yyyyMMdd-HHmmss`, `Maximum case-id length: 64`,
`unknown-case` after two asks, the never-overwrite `-2` suffix, the reserved-device-name rule
(`CON-case`), and the rule that a case id collected earlier in the session is offered and confirmed,
never reused silently.

### Cross-skill matrix

| Skill | `<output-folder>` | `<prefix>` | `<ext>` |
|-------|-------------------|------------|---------|
| `support-internal-sf-ps-writer` | `progress-summaries` | `ps` | `html` |
| `support-public-sf-response-writer` | `public-responses` | `pr` | `html` |
| `support-technote-writer` | `potential-technotes` | `pt` | `html` |
| `support-research-unifier` | `research-verification` | `rs` | `md` |

---

## Usage Instructions

1. Follow the repo authoring flow: create the skill under `skills/<tier>/<name>/` and place this
   file at `skills/<tier>/<name>/references/file-output.md`. The installer copies the skill to the
   user's skills directory; do not copy files there by hand.
2. Delete the `TEMPLATE NOTES` comment block at the top of the copied file, and the other HTML
   comments.
3. Replace every placeholder and every angle-bracket prose line.
4. Keep the section order: Output location, Operating system detection, Support case id, File name,
   Timestamp, Size limit, Collision handling, Write failures, Redaction rules, User data, Git-ignore
   handling, Hand-off. Drop only the Size limit section, and only when the skill has no size limit.
5. Keep the `## Contents` section (DEC-15-07). The template already carries it, so no change is
   needed; if you drop the Size limit section, remove the `[Size limit](#size-limit)` entry too.
   Every `##` heading that follows must have an entry, and the list ends with one `---`.
6. Add the folder as an unanchored entry (`<output-folder>/`) to the repository `.gitignore`.
7. List `file-output.md` in the skill's Supporting files list and link it from `SKILL.md`.
8. Do not link to a reference file of another skill; the skill carries its own copy.

---

## Provenance

Source file: `skills/core/support-internal-sf-ps-writer/references/file-output.md` (Phase 13).
Added in Phase 14 (T14-07, `DEC-14-11`).

All progress-summary-specific values (folder, prefix, extension, 10,000-character limit, redaction
rules, hand-off reminder) were replaced with neutral placeholders. The section order and the fixed
standard values are preserved.

---

## Validation Expectations

- The `## Contents` section is present, lists every following `##` heading, resolves with GitHub
  slug rules, and ends with `---`.
- The authored file contains the headings in the section order above (the unifier omits Size limit).
- The two-option location rule, both timestamp commands, `Maximum case-id length: 64`,
  `unknown-case`, and `CON-case` appear literally.
- No placeholder (`<output-folder>`, `<prefix>`, `<ext>`, `<size-limit>`) remains in an authored
  file.
- The authored file names only its own folder; the other three folders and prefixes do not appear.
- No literal home path, no user name, and no environment-variable print appears.
