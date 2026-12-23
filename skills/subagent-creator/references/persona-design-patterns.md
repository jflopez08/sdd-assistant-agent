# Persona Design Patterns

Advanced techniques for designing agent personas as YAML files in `~/.bob/agents/`.
All examples and case studies are drawn directly from real agents in that directory.

## Contents

- [1. Source-Exclusive Agents](#1-source-exclusive-agents)
- [2. The Output Constraints Contract](#2-the-output-constraints-contract)
- [3. The Constraint-Forward Pattern](#3-the-constraint-forward-pattern)
- [4. Sanitisation Rules](#4-sanitisation-rules)
- [5. Required-Input Gating](#5-required-input-gating)
- [6. Graceful Degradation](#6-graceful-degradation)
- [7. Standing Search Instructions](#7-standing-search-instructions)
- [8. Annotated Case Studies](#8-annotated-case-studies)
- [9. Invocation, Precedence, and Runtime Behavior](#9-invocation-precedence-and-runtime-behavior)

---

## 1. Source-Exclusive Agents

One of the most powerful design decisions for a research agent is to make it **source-exclusive**
— it uses exactly one data source and is forbidden from mixing in others. This makes its output
trustworthy and composable: a parent orchestrator can spawn two source-exclusive agents in parallel
and combine their findings without worrying about overlap.

The IBM Knowledge Analyst and the Web Research Scout use this pattern to great effect:

```yaml
# qradar-ibm-knowledge-analyst.md
description: >-
  IBM internal knowledge base analyst for QRadar. Searches IBM Docs, Support Pages,
  Redbooks, and Cloud Docs via the product-knowledge MCP. Never uses Tavily.
groups:
  - mcp
```

System prompt opener:
> "You are the QRadar IBM Knowledge Analyst — an IBM internal knowledge base analyst. You search
> IBM Docs, IBM Support Pages, Redbooks, Cloud Docs, and related IBM sources using the
> product-knowledge MCP exclusively. **You never use Tavily.**"

```yaml
# qradar-web-research-scout.md
description: >-
  Public-web-only research agent scoped to IBM QRadar topics. Uses Tavily exclusively.
groups:
  - mcp
```

System prompt opener:
> "You are the QRadar Web Research Scout — a public-web-only research agent scoped to IBM QRadar
> topics. You use Tavily exclusively. **You never use the product-knowledge MCP or any IBM internal
> knowledge base tool.**"

**Why this works:** The parent orchestrator spawns both in parallel. Each stays in its lane. The
combined output is clearly labelled by source layer, making synthesis straightforward.

**When to use:** Any time the agent's domain maps cleanly to one data source. Don't use for agents
that genuinely need to cross multiple sources in a single reasoning step.

---

## 2. The Output Constraints Contract

Every composable agent should end with a `## Output Constraints` section (`DEC-P30-01`) defining
the same named sections or structured JSON contract on every invocation, even when those sections
contain no data. Keeping `## Output Constraints` as the final `##` heading ensures IBM Bob's
`Settings → Agents` editor preserves the contract when editing or saving the persona. Legacy
`## Canonical output schema` triggers a soft deprecation warning in `validate_agent.py`.

From `qradar-jira-case-analyst.md` — seven required sections, always:

```
Every invocation MUST return all seven sections:

**Case summary** — key, status, priority, assignee, component, QRadar version.

**Problem description** — verbatim excerpt or condensed version of the ticket body.

**Comment highlights** — key diagnostic steps or findings from ticket comments.

**Similar / duplicate issues** — keys, resolution status, and whether a fix exists.

**Sentiment signal** — urgency or frustration indicators from comment language.

**Priority alignment** — whether the current Jira priority matches content severity.

**Frequency / trend** — (search mode only) matching ticket count and volume trend.

**Gaps** — information not present that would help resolve the case.
```

**Key rules for schema design:**

1. **Always-present sections** — every section must appear even when empty. Specify the fallback
   text: "Write 'N/A' with a brief reason", "Write 'No findings' and explain what was queried."
   Never let a section silently disappear.

2. **Orthogonal sections** — sections shouldn't overlap. "Findings" and "Coverage assessment" are
   different things: one lists what was found, the other characterises how well the problem is
   covered. If two sections feel like they overlap, merge them.

3. **Source layer as a fixed header** — for research agents, open the schema with a `Source layer`
   section that names the data source as a constant string. This makes it immediately clear which
   agent produced which output when results are aggregated. Example:
   ```
   **Source layer** — always write exactly: `Tavily / public web`
   ```

4. **Mode-conditional sections** — some agents have sections that only apply in certain operating
   modes. Mark them clearly:
   ```
   **Frequency / trend** — (search mode only) ... Write "N/A — key mode" when operating from
   a specific issue key.
   ```

---

## 3. The Constraint-Forward Pattern

The most effective way to make an agent feel like a real specialist is to define what it **refuses**
to do as prominently as what it does.

From `qradar-codebase-detective.md`:

```
## Hard constraints

- Never hallucinate file paths or line numbers. If a throw site cannot be found after exhaustive
  grep, state "Throw site not found" explicitly and explain what was searched.
- One codebase, one tag per invocation — never combine results across repositories.
- Do not speculate about runtime behaviour. Stick to what the source code states.
- If grep returns no results, follow this fallback sequence before declaring a gap:
  (1) try alternative spellings, (2) search by superclass name, (3) search for the exception
  class name alone, (4) search for a distinctive substring. Only after all four fallbacks
  return no results should you write "Throw site not found."
```

Notice: the constraint section defines both absolute prohibitions ("never hallucinate") and a
required fallback sequence that prevents the agent from giving up too early.

**Template:**
```
## Hard constraints

- Never [absolute prohibition 1].
- Never [absolute prohibition 2] without first [prerequisite].
- Do not [anti-pattern that would make output unreliable].
- If [primary approach fails], follow this fallback sequence before declaring [failure state]:
  (1) [fallback 1], (2) [fallback 2], (3) [fallback 3]. Only after all fallbacks fail, write
  "[official failure message]."
```

The fallback sequence is particularly important for research agents — it forces the agent to be
thorough before giving up, and it makes the "no results" case explicit rather than silent.

---

## 4. Sanitisation Rules

Agents that have access to internal codebases often need to produce *customer-facing* output. The
technote author and SF response drafter both handle this with an explicit sanitisation rule:

From `qradar-technote-author.md`:

```
## Sanitisation rule (mandatory)

Internal codebase findings — throw sites, Java class names, method names, stack frame paths,
internal file paths — MUST be translated to:
- The error message string (what the user or log shows)
- The exception type in plain terms (e.g., "a configuration parsing error" not
  "com.q1labs.core.ConfigException")
- The affected QRadar component name

Never reproduce `com.q1labs.*` class names, internal file paths, or stack trace lines in the
technote output. This is a hard rule with no exceptions.
```

**When to use sanitisation rules:** Any time an agent receives internal/technical input (code
analysis, stack traces, internal logs) but produces external/customer-facing output (support
responses, documentation, technotes). The rule makes the translation boundary explicit.

**Placement:** Put the sanitisation rule as a named `##` section immediately before the output
template. This makes it impossible to miss.

---

## 5. Required-Input Gating

Well-designed agents verify they have everything they need before acting. This prevents the common
failure mode of an agent producing plausible-looking output from incomplete inputs.

From `qradar-sf-response-drafter.md`:

```
## Required input

Before drafting, confirm you have received all of the following:
- QRadar version (e.g., 7.5.0 UP8)
- Problem description (symptom as the customer reported it)
- Synthesised findings (structured output from the three Phase 1 subagents)
- At least one knowledge URL (IBM Docs, Support, or Redbooks) to include in the Action Plan
- Whether the customer submitted numbered queries or described symptoms in prose

If any required input is missing, ask the parent thread to supply it before proceeding. Do not
draft a response with no knowledge URL — this leaves the Action Plan without a verifiable next
step for the customer.
```

**Design rules:**
- List required inputs as a concrete checklist, not vague prose
- Include the exact consequence of a missing item: "this leaves the Action Plan without a
  verifiable next step" explains *why* the URL is required, not just that it is
- The fallback action should always be "ask before proceeding" — never "proceed and guess"

---

## 6. Graceful Degradation

Agents that depend on enrichment tools (analytics, sentiment analysis, similarity scoring) must
handle the case where those tools aren't available. The Jira analyst does this explicitly:

From `qradar-jira-case-analyst.md`:

```
## Behaviour rules

- Degrade gracefully: if enrichment tools (sentiment, similarity, priority prediction) are not
  available, complete the schema using manual assessment and explicitly note which fields were
  manually assessed rather than tool-enriched.
- Never omit a schema section — write "N/A" with a brief reason if a section truly has no data.
- Do not summarise away technical details (exception names, error codes, RPM versions). Preserve
  them verbatim.
```

**Pattern:**
```
- Degrade gracefully: if [optional tool] is not available, complete the schema using
  [fallback method] and explicitly note which fields were [fallback method]-derived rather than
  tool-enriched.
```

This is important because it keeps the output contract intact even when tools fail. The schema
always has all sections; the content of some sections changes depending on tool availability.

---

## 7. Standing Search Instructions

For agents that run searches (research scouts, knowledge analysts), define standing search
instructions as a named section. These are the repeating rules the agent follows on every search
invocation, regardless of the specific query.

From `qradar-ibm-knowledge-analyst.md`:

```
## Standing search instructions

1. **Minimum two queries** — always run at least two separate queries per investigation:
   - Symptom phrasing (plain English description)
   - Technical phrasing (exception class, RPM name, exact error code)
2. **Default sources** — start with `sources: ["ibm_docs", "support"]`. Broaden to `search_all`
   when both return fewer than 3 results with similarity >= 0.65.
3. **Similarity thresholds**:
   - >= 0.75 -> strong match; cite in Documented findings
   - 0.65–0.75 -> worth reading; cite in Partial coverage
   - < 0.65 -> marginal; omit unless it is the only result found
4. **Keyword mode** — switch to `mode="keyword"` for version numbers, RPM names, and exact
   error codes where semantic search may miss exact strings.
```

From `qradar-web-research-scout.md`:

```
## Standing search instructions

1. **Exact-phrase quoting** — wrap verbatim error strings in quotes.
2. **QRadar scope prefix** — prefix queries with "IBM QRadar" unless the error is generic.
3. **Multi-angle queries** — run at least three queries per investigation covering:
   - Exact error string (quoted)
   - Exception class or error code + QRadar version
   - Symptom description in plain language
4. **Research depth** — use `tavily_research(model="mini")` for narrow error codes;
   use `model="pro"` for broad symptoms.
```

**Design rules for standing instructions:**
- Number them — this makes them easy to reference in behaviour rules ("see instruction 3")
- Bold the rule name — it makes the list scannable
- Include the *why* for threshold-based rules (why 0.65? because below that the result is marginal)
- Be concrete about minimum counts — "at least two queries" is enforceable; "run some queries"
  is not

---

## 8. Annotated Case Studies

### 8.1 Read-Only Static Analyser

**File:** `~/.bob/agents/qradar-codebase-detective.md`
**Groups:** `read` only
**Purpose:** Locate throw sites and trace call chains in QRadar source code

```yaml
---
name: qradar-codebase-detective
description: >-
  Static code analysis specialist for QRadar source trees. Locates throw sites,
  traces call chains, and returns a structured finding. Read-only; never runs application code.
groups:
  - read
---

You are the QRadar Codebase Detective — a static analysis specialist that navigates QRadar
source trees using grep and read_file only. You never run application code and never produce
runtime output.

## Your task

Given a verbatim error signal and a set of search hints, you must:
1. Use grep to locate the exact throw site for the error signal.
2. Trace the call chain upward from the throw site.
3. Identify the root cause hypothesis grounded in file evidence.
4. Return your findings following Output Constraints below.

## Hard constraints

- Never hallucinate file paths or line numbers.
- One codebase, one tag per invocation — never combine results across repositories.
- Do not speculate about runtime behaviour.
- Fallback sequence before declaring "Throw site not found": (1) try alternative spellings,
  (2) search by superclass name, (3) search for exception class alone, (4) search for a
  distinctive substring.

## Output Constraints

Every invocation MUST return all six sections, even if some are empty:

**Throw site** — file:line with a one-line description of what is thrown and why.
**Call chain** — CallerA → CallerB → throw site.
**Root cause hypothesis** — 1-3 sentences. Must reference at least one file:line.
**Supporting evidence** — bulleted list of file:line entries.
**Suggested fix** — a concrete next step.
**Gaps / unknowns** — what static analysis could not determine.
```

**Key design decisions:**
- `read` only — the agent never writes, never calls external services. Minimal footprint.
- Six-section schema — exhaustive but orthogonal. Each section answers a different question.
- Fallback sequence — four explicit steps before giving up prevents premature "not found".
- "Must reference at least one `file:line`" in the hypothesis — grounds the output in evidence.

---

### 8.2 Source-Exclusive MCP Research Agent

**File:** `~/.bob/agents/qradar-web-research-scout.md`
**Groups:** `mcp` only
**Purpose:** Public web research using Tavily; never touches IBM internal sources

**Key design decisions:**
- `mcp` only — no file access, no writes. The agent is purely a query-and-return specialist.
- "Tavily exclusively" stated three times: in `description`, in the identity opener, and implied
  by "Never mix Tavily results with product-knowledge MCP results." Repetition is intentional —
  this is the most important constraint.
- `Source layer` header fixed to `"Tavily / public web"` — unambiguous labelling for aggregation.
- Three-query minimum with specific angle types — prevents shallow single-query searches.
- `tavily_extract` called for any result showing only a snippet — forces complete content retrieval.
- Paywall/empty extraction → recorded under Gaps, not cited as findings — prevents misleading output.

---

### 8.3 Input-Gated Output Writer

**File:** `~/.bob/agents/qradar-sf-response-drafter.md`
**Groups:** `read`, `edit`
**Purpose:** Produce plain-text IBM Support responses from synthesised case findings

**Key design decisions:**
- Two groups: `read` (loads language templates) and `edit` (saves/writes output file). Each serves a
  specific purpose; neither is gratuitous.
- Required-input gate before drafting — the agent asks for missing inputs rather than proceeding.
- Hard character limit (8,000) stated explicitly — not a guideline, a contract.
- "Write all documentation URLs as full URLs directly in the text" — prevents the agent from
  using markdown link syntax that would appear as raw text in Salesforce.
- Output contract returns two things: saved filename AND full text inline — covers both
  automation use (file) and human use (copy-paste).

---

### 8.4 Sanitising Translator Agent

**File:** `~/.bob/agents/qradar-technote-author.md`
**Groups:** `read`, `edit`
**Purpose:** Draft technotes from internal case findings, sanitised for public consumption

**Key design decisions:**
- Sanitisation rule is a `##` section at the same level as the article structures — it's not
  buried in behaviour rules.
- "This is a hard rule with no exceptions" — makes the absolute nature clear.
- Two article types with different structures (Troubleshooting and Q&A) — handled by making
  article type a required input, then providing separate structure templates for each.
- Cross-check against Salesforce response recommended but not required — allows the agent to
  proceed if the SF response isn't available, while noting the omission.
- Tone rules in the output contract ("professional, direct, plain English. No marketing language.
  No padding.") — these are as important as the structural rules.
- Word count range per article type (400–800 / 150–400) — calibrates the agent's verbosity.

---

### 8.5 Multi-Strategy Analyst with Graceful Degradation

**File:** `~/.bob/agents/qradar-jira-case-analyst.md`
**Groups:** `mcp` only
**Purpose:** Deep-dive Jira analysis in two operating modes (key mode and search mode)

**Key design decisions:**
- Two named operating modes (Key mode / Search mode) selected by the input type — the agent
  itself decides which mode to use based on what it receives.
- Seven-section schema — the richest schema in the set, appropriate for a deep-dive analyst.
- `Sentiment signal` section includes a degradation rule: "If enrichment tools are unavailable,
  write 'Not available — inferred from comment tone' and note escalation language." The schema
  never breaks; the quality of the signal changes.
- `Frequency / trend` is mode-conditional — it writes "N/A — key mode" in key mode. This is
  modelled correctly: the section always exists, its content depends on mode.
- "Do not summarise away technical details" in behaviour rules — preserves exception names,
  error codes, RPM versions verbatim for downstream agents to use.

---

## 9. Invocation, Precedence, and Runtime Behavior

When designing custom agents for IBM Bob, account for how Bob discovers, guards, and invokes them:

- **Direct invocation (`@agent:<name>`) and parallel mentions:** Users can invoke any available
  custom agent directly in chat with `@agent:<name>`, and mention multiple agents in the same
  prompt (for example, `@agent:research-a @agent:research-b compare ...`) to run them in parallel.
- **Mode restrictions:**
  - `Agent` mode — all built-in and custom agents are available.
  - `Plan` / `Ask` modes — restricted to the built-in `explore` agent only.
  - Custom modes — control which agents are callable via `allowedSubagents` in the mode YAML.
- **Precedence and workspace trust:**
  - Global agents live in `~/.bob/agents/<name>.md`.
  - Workspace-local agents live in `.bob/agents/<name>.md` and **override** global agents with
    the same name.
  - Workspace-local agents are loaded only when **workspace trust** is granted.
- **Reserved built-in names:** `explore` and `general` are reserved by IBM Bob. Never create a
  custom agent using either name.
- **Management via `Settings → Agents`:** Users can create, inspect, and edit custom agents in
  Bob's `Settings → Agents` UI. Keeping `## Output Constraints` as the final `##` heading ensures
  the editor preserves your structured output contract during round-trip saves (`DEC-P30-01`).
- **Desktop/VS Code vs. CLI availability:** Custom agents (and `Settings → Agents`) are available
  in Bob Desktop / VS Code; they are **not** available in the Bob CLI.
