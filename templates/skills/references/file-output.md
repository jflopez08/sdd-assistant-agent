# File Output — `<skill-name>`

<!--
TEMPLATE NOTES (delete this comment block in the authored file):
- Author under skills/<tier>/<name>/references/file-output.md. The installer copies the skill to the
  user's skills directory (~/.bob/skills/); do not author directly in the install directory.
- Self-contained: this file must make sense without opening any other skill. Do not link to a
  reference file of another skill.
- Replace every <placeholder>. Keep the fixed standard values literal: the ~/support/ and
  %USERPROFILE%\support\ parents, the file-name pattern, the two timestamp commands, the case-id
  limit, the unknown-case fallback, the reserved-device-name rule, the -2 collision suffix, and the
  case-id reuse rule.
- Keep the section order. Drop the Size limit section only when the skill has no size limit.
- Replace the skill-specific redaction block with the skill's own rules.
-->

Defines the persisted `<artifact-name>`: where the file is saved on each operating system, how the
output location is chosen, how the support case id is collected and sanitised, how the file is named,
how collisions and write failures are handled, the redaction rules, and the git-ignore handling of the
workspace option. The saved file is the skill's only write. <State here who writes the file and which
other reference files in this directory describe the content and the inputs.>

## Contents

- [Output location](#output-location)
- [Operating system detection](#operating-system-detection)
- [Support case id](#support-case-id)
- [File name](#file-name)
- [Timestamp](#timestamp)
- [Size limit](#size-limit)
- [Collision handling](#collision-handling)
- [Write failures](#write-failures)
- [Redaction rules](#redaction-rules)
- [User data](#user-data)
- [Git-ignore handling](#git-ignore-handling)
- [Hand-off](#hand-off)

---

## Output location

The file is saved in one of two locations. Ask which one to use with `ask_followup_question`,
immediately before the file is written, and offer option A as the default. The answer is never
assumed. An answer already confirmed earlier in the same session is not asked again.

| Option | Location | When to offer it |
|--------|----------|------------------|
| A (default) | `~/support/<output-folder>/` on macOS and Linux; `%USERPROFILE%\support\<output-folder>\` on Windows | Always |
| B | `<output-folder>/` in the current workspace (a relative path) | Always |

- Build the path from the home variable at run time (`$HOME` in bash or zsh, `$env:USERPROFILE` in
  PowerShell). Never write a user name or a literal home path into the file, the conversation, or
  another file.
- Use only the characters in the directory names above. Quote the path in commands.
- Create the directory when it is missing. The commands are in
  [Operating system detection](#operating-system-detection).
- If the user does not answer the location question, use option A and say so in the hand-off.
- Option B places a file inside a workspace that may be a git repository. See
  [Git-ignore handling](#git-ignore-handling).

---

## Operating system detection

Detect the operating system at run time from the session environment details (macOS, Linux, or
Windows). Do not assume a shell, and do not print the value of any environment variable. Choose the
command syntax for the detected system.

macOS or Linux (bash or zsh), option A:

```bash
mkdir -p "$HOME/support/<output-folder>"
date +%Y%m%d-%H%M%S
```

Windows (PowerShell), option A:

```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\support\<output-folder>"
Get-Date -Format yyyyMMdd-HHmmss
```

Option B uses the relative directory `<output-folder>/` with the same commands, for example
`mkdir -p <output-folder>` on macOS and Linux and
`New-Item -ItemType Directory -Force -Path "<output-folder>"` on Windows.

If the operating system cannot be determined, ask once with `ask_followup_question` which one to use,
with the three systems as options. If the user does not answer, use the macOS and Linux syntax and say
so in the hand-off.

---

## Support case id

The case id names the saved file, so it is collected before the file is written. Ask with
`ask_followup_question`, in its own call, separate from the location question and immediately before
the file is written.

1. Ask for the case id. If an id was collected earlier in the same session, offer it as the first
   option and let the user confirm it. An earlier id is never reused silently, and a new session asks
   the question again.
2. If the answer is empty or declined, ask once more and state that `unknown-case` is used if none is
   given.
3. If the id is still missing, use the fallback `unknown-case`. The user is never blocked.

### Sanitisation

Sanitise the id before it is used in a path or file name. Only these characters are allowed: letters
`A-Z` and `a-z`, digits `0-9`, hyphen `-`, and underscore `_`.

1. **Reject path traversal.** If the id contains a path separator (`/` or `\`) or the sequence `..`,
   reject it. Tell the user, and ask once for a different id. If the second answer is also rejected,
   use `unknown-case`. Do not repair an id that contains a separator or `..`.
2. **Replace other characters.** Replace every other character outside the allow-list, including
   spaces, colons, and dots, with a hyphen `-`.
3. **Collapse and trim.** Collapse a run of hyphens into one and trim hyphens from both ends.
4. **Check the result.** If nothing is left, use `unknown-case`.
5. **Limit the length.** Cut the id to the maximum below. The limit is applied after the steps above,
   and the cut is followed by a trim of any trailing hyphen.

   Maximum case-id length: 64

6. **Keep the name legal everywhere.** The allow-list contains no character that is illegal on macOS,
   Linux, or Windows. Avoid a result that is a reserved Windows device name such as `CON`, `NUL`,
   `PRN`, `AUX`, `COM1`, or `LPT1`; if it is one (compared without regard to case), append `-case`.

| Entered | Saved as |
|---------|----------|
| `CASE-0001` | `CASE-0001` |
| `CASE:01 test` | `CASE-01-test` |
| `CASE 02` | `CASE-02` |
| `--CASE---03--` | `CASE-03` |
| `CON` | `CON-case` |
| `CASE/../x` | rejected; ask again |
| `a\b` | rejected; ask again |
| empty, declined twice | `unknown-case` |

Files for several cases without an id share the `unknown-case` name and are told apart by the
timestamp.

---

## File name

```text
<prefix>-<support-case-id>-<timestamp>.<ext>
```

- `<support-case-id>` is the sanitised id, or `unknown-case`.
- `<timestamp>` is `YYYYMMDD-HHMMSS`, taken from the command in [Timestamp](#timestamp).
- The name holds only letters, digits, hyphens, and underscores, plus the `.<ext>` extension. It is
  valid on macOS, Linux, and Windows, and with the 64-character id limit it stays far below the
  255-character file-name limit.
- Example with a fictional id: `<prefix>-CASE-TEST-0001-20250101-093015.<ext>`.

Write the file with the native file tools where available. Use a shell redirect only when no file
tool can write to the directory. <State what the file holds and what checks pass before it is
written.> Confirm the full path to the user after writing.

---

## Timestamp

Never hard-code or guess the timestamp. Run the command for the detected operating system, once per
file, and use its output unchanged.

| Operating system | Command | Output pattern |
|------------------|---------|----------------|
| macOS and Linux | `date +%Y%m%d-%H%M%S` | `YYYYMMDD-HHMMSS` |
| Windows | `Get-Date -Format yyyyMMdd-HHmmss` | `YYYYMMDD-HHMMSS` |

The pattern has no colon or other character that is illegal in a Windows file name.

---

## Size limit

<!-- Drop this section only when the skill has no size limit. -->

The saved file is at most <size-limit> characters. <State who counts the characters, with which
quoted command on each operating system, and what happens to an over-limit result.> The hand-off
reports the character count.

---

## Collision handling

The skill never overwrites an existing file.

1. Check whether a file with the intended name exists.
2. If it does, add a numeric suffix before the extension, starting at `-2`:
   `<prefix>-<support-case-id>-<timestamp>-2.<ext>`.
3. Increase the suffix until the name is free. Never reuse a name, and never modify or delete the
   earlier file.
4. Report the final name and note that a suffix was added.

A second run in the same second for the same case id is the usual cause. A revise or an update at
hand-off always writes a new file under a new timestamp. It never replaces the file it started from.

---

## Write failures

If the directory cannot be created or the file cannot be written, do not stop.

- Show the full content in the conversation.
- State the reason, and give the intended path so the user can save it.
- The hand-off says the file was not saved.

---

## Redaction rules

<!-- Skill-specific block. Replace the bullets below with the redaction or sanitisation rules of the
skill; keep the fixed bullets that apply to every skill. -->

Redact before the file is written, because the saved file is stored on the user's disk and may be
pasted into another system.

- <Skill-specific rule: what is allowed in the file.>
- <Skill-specific rule: what is never written.>
- **Credentials.** Never write a password, token, API key, private key, session cookie, or
  connection string with a secret. Replace the value with `[REDACTED]` and keep the sentence.
- **Environment values.** Never print the value of an environment variable.
- **Home paths.** Write the directory as `~/support/<output-folder>/` or
  `%USERPROFILE%\support\<output-folder>\`. Never write a literal user name or home path.
- **Mark every redaction.** Use `[REDACTED]` or a neutral label so the reader can see that a value
  was removed. Never silently delete or rewrite a value.
- **When unsure, redact.**

---

## User data

The output directory and every file in it are user data. The skill creates the directory on demand and
writes new files only. It never deletes, moves, renames, or edits a saved file, and an upgrade or an
uninstall of the skill never removes them.

---

## Git-ignore handling

<State whether a saved file is internal or may be shared, and why it must not be committed by
accident.>

- **This repository.** Its `.gitignore` contains the line `<output-folder>/`, so option B is ignored
  here.
- **Any other workspace.** After writing the file, and whenever the saved path is inside a git work
  tree, check whether the file is ignored:

  ```bash
  git check-ignore -q "<saved path>" && echo ignored || echo not-ignored
  ```

  If the saved path is inside a work tree and the command reports `not-ignored`, add a warning to the
  hand-off: the file is not ignored by git, and the user should add `<output-folder>/` to the
  `.gitignore` of that repository or move the file. The skill does not edit the other repository's
  `.gitignore`.
- If the path is not inside a git work tree, or `git` is not available, no warning is needed.
- Option A is outside any workspace by design, and needs no check unless the home directory is itself
  a git work tree.

---

## Hand-off

After writing the file, tell the user:

- the full saved path, and the final file name, including a collision suffix when one was added;
- <the skill-specific reminder, for example the audience of the file>;
- the character count of the saved file against the <size-limit>-character limit, when the skill has
  a size limit;
- <the skill-specific findings or gaps to report>;
- the git-ignore warning, when it applies.

Then use `ask_followup_question` to offer the next step: <list the next steps of the skill>.
