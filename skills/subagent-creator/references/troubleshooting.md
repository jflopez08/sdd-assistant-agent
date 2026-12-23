# Troubleshooting — `subagent-creator`

Common failure modes encountered when designing, validating, smoke-testing, or evaluating agent
personas with the `subagent-creator` skill, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — `validate_agent.py` Rejects Frontmatter or Unknown Tool Values](#failure-mode-1--validate_agentpy-rejects-frontmatter-or-unknown-tool-values)
- [Failure Mode 2 — Name/Filename Mismatch or Existing Agent Collision](#failure-mode-2--namefilename-mismatch-or-existing-agent-collision)
- [Failure Mode 3 — Smoke Test Returns Shallow or Incomplete Schema Sections](#failure-mode-3--smoke-test-returns-shallow-or-incomplete-schema-sections)
- [Failure Mode 4 — Non-ASCII Punctuation or Colons Break YAML Parsing](#failure-mode-4--non-ascii-punctuation-or-colons-break-yaml-parsing)
- [Failure Mode 5 — Eval Grader or Review Viewer Fails to Run](#failure-mode-5--eval-grader-or-review-viewer-fails-to-run)
- [See Also](#see-also)

---

## Failure Mode 1 — `validate_agent.py` Rejects Frontmatter or Unknown Tool Values

**Symptom**

`scripts/validate_agent.py` exits non-zero reporting missing required keys (`name`,
`description`, `tools`), invalid tool names (such as `shell`, `bash`, `fs`, or `web`), or
missing prompt sections.

**Diagnosis**

1. Run the validator directly against the draft file:
   ```bash
   python3 skills/subagent-creator/scripts/validate_agent.py path/to/my-agent.md
   ```
2. Inspect the YAML frontmatter block between the opening and closing `---` markers:
   ```bash
   sed -n '1,20p' path/to/my-agent.md
   ```

**Remediation**

- Ensure `tools` contains only allowed values: `read`, `edit`, `execute`, `browser`, `mcp`.
- Ensure `name`, `description`, and `tools` are all present and properly indented.
- Trim excessive tool permissions so read-only analysts do not carry `edit` or `execute`.
- Re-run `validate_agent.py` until it exits `0`.

---

## Failure Mode 2 — Name/Filename Mismatch or Existing Agent Collision

**Symptom**

The agent fails to resolve by name, `validate_agent.py` flags a naming error, or writing to
`~/.bob/agents/` or `.bob/agents/` risks overwriting an existing persona file.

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

**Remediation**

- Rename the file or update `name:` so both use identical lowercase kebab-case (for example, `name: code-auditor` in `code-auditor.md`).
- If a file with the same name already exists, stop and ask the user via `ask_followup_question` before overwriting, renaming, or aborting.
- Create the target directory before writing if missing (`mkdir -p "$HOME/.bob/agents"` or `mkdir -p .bob/agents`).

---

## Failure Mode 3 — Smoke Test Returns Shallow or Incomplete Schema Sections

**Symptom**

During Step 5 smoke testing, the spawned persona omits declared `## Canonical output schema`
sections, fills them with `N/A` placeholders, or ignores explicit refusal rules.

**Diagnosis**

1. Compare the persona's smoke-test response headings against its declared `## Canonical output schema`.
2. Check whether the system prompt clearly states:
   - the identity opener (`You are the ...`),
   - whether the schema contract is strict (every section required even when empty) or flexible,
   - concrete fallback text for empty sections (for example, `No findings` with what was checked),
   - at least two explicit `Never ...` behaviour rules.

**Remediation**

- Explain *why* each schema section exists so the agent produces actionable content rather than surface compliance.
- Add explicit empty-section fallback guidance and tighten `## Behaviour rules`.
- If the agent wanders out of scope, narrow `## Your task` and verify `tools` grants only the minimum needed access.
- Re-run the smoke test on two varied inputs before declaring the persona ready.

---

## Failure Mode 4 — Non-ASCII Punctuation or Colons Break YAML Parsing

**Symptom**

YAML frontmatter parsers raise mapping errors on `description`, or downstream consumers choke
on curly quotes or em-dashes inside the prompt body.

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

- Rephrase `description` as a single plain-ASCII sentence with no colons (`:`). Use semicolons, commas, or dashes instead.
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
