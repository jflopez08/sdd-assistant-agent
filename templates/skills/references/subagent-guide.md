# Subagent Guide — `<skill-name>`

<!--
TEMPLATE NOTES (delete this comment block in the authored file):
- Reference every persona by NAME ONLY. No agent_personas/ paths, no absolute paths.
- Keep only the personas this skill actually spawns, in the inventory table and as sections.
- Every description block must open with the canonical opener (see "Required opener format").
- Self-contained: this file must make sense without opening any other skill.
-->

Full call patterns, variable tables, output schemas, verification scripts, and failure modes for
all agent personas delegatable from `<skill-name>` workflows.

---

## Contents

<!-- Regenerate the persona entries after replacing the placeholder headings below. -->

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`<persona-1-name>`](#persona-1-name)
- [`<persona-2-name>`](#persona-2-name)
- [`<persona-3-name>`](#persona-3-name)

---

## Persona inventory

This persona inventory table lists the agent personas that exist in this repository. Personas are
referenced **by name only**. List in the authored file only the personas that `<skill-name>`
spawns, and give each one a section below.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `support-atlassian-analyst` | Jira deep-dive on a case | Read-only (MCP) | Retrieve and summarise ticket data for an issue key |
| `support-ibm-knowledge-analyst` | IBM-owned knowledge search for any IBM product | Read-only (MCP) | Run assigned search angles over `product-knowledge` sources and return traceable findings |
| `support-local-codebase-detective` | Static code analysis of source trees | Read-only | Locate the raising site and call chain for an error signal |
| `support-web-research-scout` | Public-web research | Read-only (MCP) | Run assigned search angles over `propel-web-search` and return traceable public sources |
| `support-public-sf-response-drafter` | Customer-facing response drafting in HTML format | Reads HTML templates, writes one file | Draft an HTML case response |
| `support-technote-author` | Technote drafting | Reads context, writes one file | Draft a Troubleshooting or Q&A technote |

---

## Required opener format

The first non-blank line of every `spawn_subagent` `description` block must be exactly one of:

```text
**Act as the <persona-name> agent persona.**
Act as the <persona-name> agent persona.
```

- `<persona-name>` is lowercase letters, digits, and hyphens, starting with a letter
  (regex fragment: `[a-z][a-z0-9-]+`).
- The sentence ends with a period; nothing else may share the line.
- The named persona must exist as `<persona-name>.md`, `.yaml`, or `.yml` somewhere under
  `agent_personas/`, at any depth.

---

## Validation

Two scripts enforce the opener rules. Run both before committing an authored guide.

| Script | What it checks |
|--------|----------------|
| `scripts/validate-skill.sh` (check 10) | Every `description` block in the skill's `references/subagent-guide.md` starts with the canonical opener and names an existing persona |
| `scripts/ci-validate-openers.sh` | The same opener rule, swept across every `subagent-guide.md` under `skills/` (used in CI) |

Persona lookup is **recursive**: both scripts walk `agent_personas/` at any depth, so a persona
stored in a tier subfolder is found. A guide whose body is only the line `Not applicable` is
skipped by both scripts.

```bash
./scripts/validate-skill.sh skills/<tier>/<skill-name>
./scripts/ci-validate-openers.sh
```

---

## `<persona-1-name>`

<One sentence describing what this agent persona does and when it is spawned.>

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when <condition>.
Do not do this work inline on the parent thread. Inline execution is permitted only as the
failure fallback: the persona is not installed, or the subagent failed or returned a malformed
result twice. In that case, report the failure and its reason to the user.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the <persona-1-name> agent persona.**

    <Instruction describing exactly what the subagent must do.>

    Source content to use:

    <VARIABLE_1>:
    ${variable1}

    <VARIABLE_2>:
    ${variable2}

    Files to create:
    1. <path/to/file-1>      — <what it contains>
    2. <path/to/file-2>      — <what it contains>

    Constraints:
    - Write ONLY inside <allowed directory> — no other paths.
    - Do NOT modify <protected files>.
    - Do NOT run git commands.

    Return a JSON object exactly matching this schema (no extra keys):
    {
      "files_written": ["<path/to/file-1>", "<path/to/file-2>"],
      "<summary_field>": "<one-sentence summary>",
      "warnings": []
    }
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `variable1` | <Where to read this value from> |
| `variable2` | <Where to read this value from> |

### Verification After Return

```bash
for f in <path/to/file-1> <path/to/file-2>; do
  [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
done
```

### Failure Modes

If any file is missing or empty: check `warnings` in the returned JSON, then write the missing
file inline — do not re-spawn the subagent for a single missing file.

---

## `<persona-2-name>`

<One sentence describing what this agent persona does and when it is spawned.>

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when <condition —
e.g. "the input data set is > N items">. Do not read the input inline on the parent thread.
Inline execution is permitted only as the failure fallback: the persona is not installed, or
the subagent failed or returned a malformed result twice. In that case, report the failure and
its reason to the user.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the <persona-2-name> agent persona.**

    <Instruction.>

    Return a JSON array followed by a plain-text summary block:

    JSON array:
    [
      { "id": "<ID>", "<field>": "...", "status": "<status>" },
      ...
    ]

    Plain-text summary:
      <Summary line 1>
      <Summary line 2>

    Constraints:
    - Read-only. Do NOT write or modify any file.
    - Derive all values exclusively from the input file.
  `
})
```

### Merging the Result

Use the JSON array to <describe how to use the result>. Use the plain-text summary as <describe
how it is used in the parent context>.

---

## `<persona-3-name>`

<One sentence describing this persona — typically a local git runner or remote CI runner.>

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when <condition —
e.g. "the parent context is large and a git sequence should be delegated">. Do not run the
sequence inline on the parent thread. Inline execution is permitted only as the failure
fallback: the persona is not installed, or the subagent failed or returned a malformed result
twice. In that case, report the failure and its reason to the user.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the <persona-3-name> agent persona.**

    Execute these steps exactly:

    1. <Step 1 — e.g. git add ${filesToStage}>
    2. <Step 2 — e.g. git commit -m "${commitSubject}">
    3. <Step 3>
    4. <Step 4>

    Return the <result> and confirmation. Stop on any error and report it clearly.
    Do not modify any files other than what the operations touch.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `<variable-1>` | <Source> |
| `<variable-2>` | <Source> |

### Expected Return

The subagent returns <describe what it returns>. Verify by running `<verification command>`
if needed.
