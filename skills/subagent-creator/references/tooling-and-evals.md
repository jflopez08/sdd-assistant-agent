# Subagent Creator Quick Reference, Scripts, and Evals

Extracted quick reference tables, script CLI examples, eval set descriptions, and eval viewer
usage for `subagent-creator`. See [`../SKILL.md`](../SKILL.md) for the guided `STEP 0`–`STEP 6`
workflow and mandatory rules.

## Contents

- [Quick Reference](#quick-reference)
  - [Frontmatter Fields (All 7 Optional)](#frontmatter-fields-all-7-optional)
  - [Valid `groups` Values (10 Total)](#valid-groups-values-10-total)
  - [Individual Bob Tools Catalogue](#individual-bob-tools-catalogue)
  - [System Prompt Section Order](#system-prompt-section-order)
  - [Common Mistakes](#common-mistakes)
  - [File Location](#file-location)
- [Scripts](#scripts)
- [Eval Sets](#eval-sets)
- [Eval Viewer](#eval-viewer)

---

## Quick Reference

### Frontmatter Fields (All 7 Optional)

| Field | Format / Allowed Values | Default if Omitted | Notes |
|---|---|---|---|
| `name` | Kebab-case (`a-z`, `0-9`, `-`) | Filename stem | Cannot reuse reserved built-in names `explore` or `general`. |
| `description` | Single-line inline YAML string, no block scalars (double-quote it if it contains colons per `DEC-P30-02`) | None | Shown in `@` menu and used by Bob for delegation; avoid raw unquoted single-line colons. |
| `groups` | Multi-line YAML block list of the 10 valid group names | `read`, `edit`, `execute` | **Inline arrays (`groups: [read]`) are ignored by Bob** and fall back to defaults. |
| `modelTier` | `fast`, `premium`, or `ultra` | Inherit task model | **Bob rejects `model`** — always use `modelTier`. |
| `maxTurns` | Whole number `> 0` | Inherit task limit | Bounds agentic loop iterations. |
| `allowTools` | Multi-line YAML block list of individual tool names | All tools in `groups` | Narrows access within declared `groups`. |
| `denyTools` | Multi-line YAML block list of individual tool names | None | Blocks specific tools (for example, `use_skill`). |

**Mandatory multi-line YAML block-list rule:**

```yaml
# Correct — Bob parses each item
groups:
  - read
  - edit
allowTools:
  - read_file
  - apply_diff
denyTools:
  - use_skill

# WRONG — Bob ignores inline arrays and falls back to [read, edit, execute]
groups: [read]
```

### Valid `groups` Values (10 Total)

| Group | Purpose |
|---|---|
| `read` | Read files, glob/grep search, directory listing, symbol inspection, postprocessing |
| `edit` | Write, diff, insert, and search-and-replace files |
| `execute` | Run shell commands |
| `mcp` | Call tools exposed by connected MCP servers |
| `skill` | Invoke reusable Bob skills |
| `workflow` | Start multi-step workflows |
| `todo` | Create or update task todo lists |
| `subtask` | Launch isolated subtasks |
| `subagent` | Launch specialist subagents |
| `mode` | Switch active Bob mode |

### Individual Bob Tools Catalogue

Reference catalogue (from IBM Bob `core-concepts/tools`) for `allowTools` and `denyTools`:

| Category (`groups`) | Individual Tool Names | Notes |
|---|---|---|
| Read (`read`) | `read_file`, `glob`, `grep`, `list_files`, `GetSymbolsOverview`, `FindSymbol`, `FindReferencingSymbols`, `postprocess_file` | `postprocess_file` is macOS/Linux only. |
| Write (`edit`) | `write_file`, `apply_diff`, `insert_content`, `search_and_replace` | File creation and targeted edits. |
| Command (`execute`) | `execute_command` | Shell execution. |
| Subagent (`subagent`) | `spawn_subagent` | Launches `explore`, `general`, or custom agents; supports `fork_context: true`. |
| Subtask (`subtask`) | `start_subtask` | Starts an isolated subtask. |
| MCP (`mcp`) | MCP server tools | Custom tool names defined per connected MCP server. |
| Mode (`mode`) | `switch_mode` | Transitions between Bob modes. |
| Skill (`skill`) | `use_skill` | Loads a skill (commonly placed in `denyTools` if disallowed). |
| Workflow (`workflow`) | `start_workflow` | Starts a Bob workflow. |
| Todo (`todo`) | `update_todo_list` | Updates the active todo list. |
| Question (built-in) | `ask_followup_question` | Interactive user clarification prompt. |

### System Prompt Section Order

```text
1. Identity opener       (required)                  "You are the X — Y."
2. Your task             (required)                  What it does step-by-step
3. Behaviour rules       (recommended)               Never/always constraints; fallback sequences
4. Standing instructions (optional)                  Repeating procedures, thresholds, strategies
5. Output Constraints    (required, final section)   Fixed sections or JSON contract (DEC-P30-01)
```

Per `DEC-P30-01`, keep `## Output Constraints` as the final `##` heading so Bob's
`Settings → Agents` editor preserves the contract on save. Legacy `## Canonical output schema`
triggers a soft deprecation warning in `validate_agent.py`.

### Common Mistakes

```text
- Legacy `tools:` key instead of `groups:` → wrong schema field
- Inline array `groups: [read]` / `allowTools: [...]` → silently ignored by Bob, defaults apply
- Using `model:` instead of `modelTier:` → rejected by Bob
- Group value not in the 10 valid groups → rejected/ignored
- Reusing reserved built-in names `explore` or `general` → conflict with built-ins
- Raw unquoted single-line colon in `description` → naive parser risk (DEC-P30-02: wrap the inline string in double quotes)
- Missing `## Output Constraints` → inconsistent responses; legacy heading emits deprecation warning
- No "never" constraints → agent behaves unpredictably
- `name` doesn't match filename → confusing, discovery breaks
```

### File Location

```text
Global:    ~/.bob/agents/<name>.md
Workspace: .bob/agents/<name>.md   (overrides global on name collision; requires workspace trust)
```

---

## Scripts

- `scripts/init_agent.py` — Scaffolds a new agent `.md` file with all required sections stubbed.
  Fastest way to start a new agent without making format mistakes.
  ```bash
  python scripts/init_agent.py <agent-name>               # writes to ~/.bob/agents/
  python scripts/init_agent.py <agent-name> --workspace   # writes to .bob/agents/ in cwd
  ```

- `scripts/validate_agent.py` — Validates an agent `.md` file against the official Bob
  custom-agent schema (distinct from SKILL.md validation). Checks all 7 optional frontmatter
  fields, multi-line block lists, valid `groups` (10 values), `modelTier` (rejects `model`),
  reserved names (`explore`, `general`), valid YAML `description` (`DEC-P30-02`), and
  `## Output Constraints` (`DEC-P30-01`, soft warning on legacy `## Canonical output schema`).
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
