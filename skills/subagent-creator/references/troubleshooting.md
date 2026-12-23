# Troubleshooting — `subagent-creator`

Common failure modes encountered when designing, validating, smoke-testing, or evaluating agent
personas with the `subagent-creator` skill, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — `validate_agent.py` Rejects Frontmatter, Legacy `tools:`, `model:`, or Invalid `groups`](#failure-mode-1--validate_agentpy-rejects-frontmatter-legacy-tools-model-or-invalid-groups)
- [Failure Mode 2 — Name/Filename Mismatch, Reserved Built-in Name, or Existing Agent Collision](#failure-mode-2--namefilename-mismatch-reserved-built-in-name-or-existing-agent-collision)
- [Failure Mode 3 — Smoke Test Returns Shallow Sections or Uses Legacy `## Canonical output schema`](#failure-mode-3--smoke-test-returns-shallow-sections-or-uses-legacy--canonical-output-schema)
- [Failure Mode 4 — Non-ASCII Punctuation or Unquoted Colons Break YAML Parsing](#failure-mode-4--non-ascii-punctuation-or-unquoted-colons-break-yaml-parsing)
- [Failure Mode 5 — Eval Grader or Review Viewer Fails to Run](#failure-mode-5--eval-grader-or-review-viewer-fails-to-run)
- [See Also](#see-also)

---

## Failure Mode 1 — `validate_agent.py` Rejects Frontmatter, Legacy `tools:`, `model:`, or Invalid `groups`

**Symptom**

Bob ignores your tool restrictions (falling back to defaults `read`, `edit`, `execute`), rejects
the agent definition, or `scripts/validate_agent.py` exits non-zero reporting legacy `tools:`,
unsupported `model:`, inline YAML arrays (`groups: [read]`), unknown group names (such as
`browser`, `shell`, `bash`, `fs`, or `web`), or invalid `modelTier` / `maxTurns` values.

**Diagnosis**

1. Run the validator directly against the draft file:
   ```bash
   python3 skills/subagent-creator/scripts/validate_agent.py path/to/my-agent.md
   ```
2. Inspect the YAML frontmatter block between the opening and closing `---` markers:
   ```bash
   sed -n '1,25p' path/to/my-agent.md
   ```
3. Check for common Bob custom-agent pitfalls:
   - Using `tools:` instead of `groups:`
   - Writing inline arrays like `groups: [read]` instead of multi-line block lists (`- read`)
   - Writing `model:` instead of `modelTier:` (`fast`, `premium`, or `ultra`)
   - Including undocumented `browser` or other unknown group names

**Remediation**

- Rename `tools:` to `groups:` and use only the 10 valid values: `read`, `edit`, `execute`,
  `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`.
- Format `groups`, `allowTools`, and `denyTools` strictly as **multi-line YAML block lists**
  (one `- item` per line). Never use inline arrays (`[a, b]`), which Bob silently ignores.
- Replace `model:` with `modelTier:` (`fast`, `premium`, or `ultra`); Bob rejects `model`.
- Ensure `maxTurns` (if set) is a whole number `> 0`.
- Trim excessive tool permissions so read-only analysts do not carry `edit` or `execute`.
- Re-run `validate_agent.py` until it exits `0`.

---

## Failure Mode 2 — Name/Filename Mismatch, Reserved Built-in Name, or Existing Agent Collision

**Symptom**

The agent fails to resolve by name, collides with Bob's built-in agents, `validate_agent.py` flags
a naming error, or writing to `~/.bob/agents/` or `.bob/agents/` risks overwriting an existing
persona file.

**Diagnosis**

1. Check existing agent files in the target directory:
   ```bash
   ls -1 "$HOME/.bob/agents/" 2>/dev/null || echo "Global agents directory missing"
   ls -1 ".bob/agents/" 2>/dev/null || echo "Workspace agents directory missing"
   ```
2. Compare the `name:` field against the basename of the `.md` file:
   ```bash
   grep -m1 '^name:' path/to/my-agent.md
   ```
3. Verify `name` is not one of the reserved built-in names (`explore` or `general`).

**Remediation**

- Rename the file or update `name:` so both use identical lowercase kebab-case (for example, `name: code-auditor` in `code-auditor.md`).
- Never name a custom agent `explore` or `general` — both are reserved by IBM Bob.
- Remember workspace-local `.bob/agents/<name>.md` overrides global `~/.bob/agents/<name>.md` when the workspace is trusted.
- If a file with the same name already exists, stop and ask the user via `ask_followup_question` before overwriting, renaming, or aborting.
- Create the target directory before writing if missing (`mkdir -p "$HOME/.bob/agents"` or `mkdir -p .bob/agents`).

---

## Failure Mode 3 — Smoke Test Returns Shallow Sections or Uses Legacy `## Canonical output schema`

**Symptom**

During Step 5 smoke testing, the spawned persona omits declared `## Output Constraints` sections,
fills them with `N/A` placeholders, ignores explicit refusal rules, or `validate_agent.py` emits a
soft deprecation warning for `## Canonical output schema`.

**Diagnosis**

1. Compare the persona's smoke-test response headings against its declared `## Output Constraints`.
2. Check whether the prompt still uses legacy `## Canonical output schema` (per `DEC-P30-01`, Bob's
   `Settings → Agents` editor expects and preserves `## Output Constraints` as the final heading).
3. Check whether the system prompt clearly states:
   - the identity opener (`You are the ...`),
   - whether the output contract is strict (every section required even when empty) or flexible,
   - concrete fallback text for empty sections (for example, `No findings` with what was checked),
   - at least two explicit `Never ...` behaviour rules.

**Remediation**

- Rename legacy `## Canonical output schema` to `## Output Constraints` and keep it as the final
  `##` heading in the prompt body (preserving any structured JSON or section contract inside it).
- Explain *why* each section exists so the agent produces actionable content rather than surface
  compliance.
- Add explicit empty-section fallback guidance and tighten `## Behaviour rules`.
- If the agent wanders out of scope, narrow `## Your task` and verify `groups` (and optional
  `allowTools`/`denyTools`) grant only the minimum needed access.
- Re-run the smoke test on two varied inputs before declaring the persona ready.

---

## Failure Mode 4 — Non-ASCII Punctuation or Unquoted Colons Break YAML Parsing

**Symptom**

YAML frontmatter parsers raise mapping errors on `description`, `validate_agent.py` warns on a raw
unquoted single-line colon in `description`, or downstream consumers choke on curly quotes or
em-dashes inside the prompt body.

**Diagnosis**

1. Scan the `description` line for colons:
   ```bash
   grep -n '^description:' path/to/my-agent.md
   ```
2. Scan the file for common non-ASCII punctuation:
   ```bash
   python3 -c 'import sys; s=open(sys.argv[1], encoding="utf-8").read(); print([(i+1,repr(c)) for i,line in enumerate(s.splitlines()) for c in line if ord(c)>127][:20])' path/to/my-agent.md
   ```

**Remediation**

- Write `description` as a single-line inline string (as in the Bob docs); do not use YAML block
  scalars (`>-`, `>`, `|`). Per `DEC-P30-02`, colons (`:`) are valid when the inline string is
  wrapped in double quotes (`"..."`). Avoid raw unquoted single-line colons, which trigger a soft
  warning because naive parsers can misparse them.
- Replace curly quotes and non-ASCII dashes with straight ASCII quotes and hyphens (`-`) where parsers require plain ASCII.
- Re-run `validate_agent.py` to confirm clean parsing.

---

## Failure Mode 5 — Eval Grader or Review Viewer Fails to Run

**Symptom**

`scripts/grade_run.py` exits with missing key errors, or `eval-viewer/generate_review.py` fails
to render results due to malformed `evals.json`, `grading.json`, or `train.json`.

**Diagnosis**

1. Confirm Python 3 is available and scripts are invoked from the repository root:
   ```bash
   python3 --version
   ls skills/subagent-creator/scripts/ skills/subagent-creator/eval-viewer/
   ```
2. Validate JSON syntax of eval files:
   ```bash
   python3 -m json.tool skills/subagent-creator/evals/evals.json > /dev/null
   python3 -m json.tool skills/subagent-creator/evals/train.json > /dev/null
   ```

**Remediation**

- Fix any JSON syntax or missing-field issues using [`schemas.md`](schemas.md).
- For headless or CI environments without a local browser server, export a static HTML review with `--static review.html`.
- Consult [`tooling-and-evals.md`](tooling-and-evals.md) and [`testing-workflow.md`](testing-workflow.md) for exact CLI flags and eval loop steps.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `subagent-creator`
- [`persona-design-patterns.md`](persona-design-patterns.md) — advanced persona patterns and annotated examples
- [`tooling-and-evals.md`](tooling-and-evals.md) — quick reference, script CLI flags, and eval viewer usage
- [`testing-workflow.md`](testing-workflow.md) — full eval and iteration loop
- [`schemas.md`](schemas.md) — JSON schemas for eval and grading artifacts
