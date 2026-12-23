# Subagent Creator Quick Reference, Scripts, and Evals

Extracted quick reference tables, script CLI examples, eval set descriptions, and eval viewer
usage for `subagent-creator`. See [`../SKILL.md`](../SKILL.md) for the guided `STEP 0`–`STEP 6`
workflow and mandatory rules.

## Contents

- [Quick Reference](#quick-reference)
- [Scripts](#scripts)
- [Eval Sets](#eval-sets)
- [Eval Viewer](#eval-viewer)

---

## Quick Reference

### `tools` values

```text
read      → read files, grep, symbol lookup
edit      → edit, create, or modify files
execute   → shell commands
browser   → web browsing and page interaction
mcp       → MCP server tools (Jira, Tavily, product-knowledge, etc.)
```

### System prompt section order

```text
1. Identity opener     (required)    "You are the X — Y."
2. Your task           (required)    What it does step-by-step
3. Canonical schema    (required)    Fixed output sections; all must always be present
4. Behaviour rules     (recommended) Never/always constraints; fallback sequences
5. Standing instructions (optional)  Repeating procedures, thresholds, query strategies
```

### Common mistakes

```text
- tools value not in [read, edit, execute, browser, mcp] → silently ignored
- No output schema → inconsistent responses, hard to orchestrate
- No "never" constraints → agent behaves unpredictably
- description field has a colon → YAML parse error
- name doesn't match filename → confusing, discovery breaks
```

### File location

```text
Global:    ~/.bob/agents/<name>.md
Workspace: .bob/agents/<name>.md   (no settings/ subdirectory)
```

---

## Scripts

- `scripts/init_agent.py` — Scaffolds a new agent `.md` file with all required sections stubbed.
  Fastest way to start a new agent without making format mistakes.
  ```bash
  python scripts/init_agent.py <agent-name>               # writes to ~/.bob/agents/
  python scripts/init_agent.py <agent-name> --workspace   # writes to .bob/agents/ in cwd
  ```

- `scripts/validate_agent.py` — Validates an agent `.md` file against the agent file schema
  (distinct from SKILL.md validation). Catches name/filename mismatches, unknown tools values,
  colons in description, missing output schema and behaviour-rules sections.
  ```bash
  python scripts/validate_agent.py ~/.bob/agents/<name>.md
  ```

- `scripts/grade_run.py` — Deterministic grader for an eval run directory. Calls
  `validate_agent.py` on the agent YAML produced in `outputs/`, applies structural heuristics
  (schema section presence, Never constraint count, bold section headings), and writes a
  `grading.json` in the format the eval-viewer understands. Run after any eval execution to get
  objective pass/fail scores before opening the visual review.
  ```bash
  python scripts/grade_run.py <workspace>/eval-1/with_skill/run-1/
  python scripts/grade_run.py <workspace>/eval-1/with_skill/run-1/ --eval-id 1
  python scripts/grade_run.py <workspace>/eval-1/with_skill/run-1/ --dry-run
  ```

---

## Eval Sets

- `evals/train.json` — 24-query trigger/no-trigger eval set for the subagent-creator skill
  description. Use with the skill-creator scripts to measure and improve description triggering:
  ```bash
  cd ~/.bob/skills
  python -m skill-creator.scripts.run_loop \
    --skill-path subagent-creator \
    --eval-set subagent-creator/evals/train.json \
    --max-iterations 5
  ```

- `evals/evals.json` — 6 execution-quality eval prompts with per-eval `expectations[]`. Covers
  read-only codebase agents, MCP research agents, response-drafting agents, blind comparators,
  multi-tool agents, and the out-of-scope rejection case. Use these as the basis for running the
  skill end-to-end and measuring whether the produced YAML meets structural and behavioural
  standards. Grade each run with `scripts/grade_run.py`; review results in the eval-viewer.

---

## Eval Viewer

- `eval-viewer/generate_review.py` — Scans a workspace directory for run output directories,
  embeds all files (text, images, YAML, PDF) into a self-contained HTML page, and serves it
  locally with feedback auto-saved to `feedback.json`. Supports previous-iteration comparison and
  benchmark data overlay. Run against any workspace produced by executing the evals:
  ```bash
  python eval-viewer/generate_review.py <subagent-creator-workspace>/
  python eval-viewer/generate_review.py <workspace>/ --skill-name subagent-creator
  python eval-viewer/generate_review.py <workspace>/ --static review.html
  ```

- `eval-viewer/viewer.html` — Standalone review UI template injected with workspace data by
  `generate_review.py` (renders outputs, `grading.json` assertions, iteration comparisons, and
  auto-saved feedback). Do not edit directly.
