# support-troubleshooter Agent for Bob — Project Roadmap

**Project:** `support-troubleshooter`  
**Purpose:** A coherent bundle of skills, agent personas, and a custom Bob mode that supports
the full lifecycle of technical support tickets — from investigation and knowledge search through
customer-facing response drafting.  

> **Snapshot:** This file is the frozen Phase 15 plan snapshot created at phase rotation on
> 2026-12-08. It is immutable — do not modify after creation.

---

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 01 | Repository Foundation and Release 1.0.0 | ✅ Complete | v0.0.0 → v1.0.0 |
| Phase 02 | Persona Migration, Governance and Release 1.1.0 | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 03 | Skill Template Hardening and Release 1.2.0 | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 04 | Installer Scripts and Documentation and Release 1.3.0 | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 05 | atlassian-support-investigator Enhancement and Release 1.4.0 | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 06 | support-local-codebase-search Rename, Generalization, and Release 1.5.0 | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 07 | support-ibm-knowledge-search Creation and Release 1.6.0 | ✅ Complete | v1.5.0 → v1.6.0 |
| Phase 08 | support-web-knowledge-search Creation and Legacy Cleanup and Release 1.7.0 | ✅ Complete | v1.6.0 → v1.7.0 |
| Phase 09 | support-public-sf-response-writer Rename, Generalization, HTML Template Migration, and Release 1.8.0 | ✅ Complete | v1.7.0 → v1.8.0 |
| Phase 10 | support-technote-writer Rename, Generalization, HTML Template Migration, OS-Aware Workflow, and Release 1.9.0 | ✅ Complete | v1.8.0 → v1.9.0 |
| Phase 11 | qradar-thread-dump-investigator Rename, Enrichment, and Release 1.10.0 | ✅ Complete | v1.9.0 → v1.10.0 |
| Phase 12 | support-research-unifier Creation and Release 1.11.0 | ✅ Complete | v1.10.0 → v1.11.0 |
| Phase 13 | support-internal-sf-ps-writer Creation, Companion Skills Alignment, and Release 1.12.0 | ✅ Complete | v1.11.0 → v1.12.0 |
| Phase 14 | Output Location and File-Name Standard for Four Core Skills and Release 1.13.0 | ✅ Complete | v1.12.0 → v1.13.0 |
| Phase 15 | Authoring Templates, Reference-File Structure, and Release 1.14.0 | ✅ Complete | v1.13.0 → v1.14.0 |

### Phase Dependencies

- **Phase 01** baseline established repository structure, specification foundation, and release tooling.
- **Phase 02** (Complete) completed persona migration, validation repair, subagent governance, and release 1.1.0.
- **Phase 03** (Complete) depends on Phase 02 completion: reworks `templates/skills/` and the validator persona lookup, then publishes release 1.2.0.
- **Phase 04** (Complete) depends on Phase 03 completion: produces `install.sh` and `install.ps1` at the repository root, adapts `docs/INSTALL.md` to document the installer workflow, and synchronises all related documentation before publishing release 1.3.0.
- **Phase 05** (Complete) depends on Phase 04 completion: enhances `atlassian-support-investigator` with the rovo-atlassian MCP tool set, makes it product-neutral, and transitions `qradar-jira-case-analyst.md` to `atlassian-support-analyst.md` before publishing release 1.4.0.
- **Phase 06** (Complete) depends on Phase 04 completion and release sequencing from Phase 05: renames `qradar-codebase-search` to `support-local-codebase-search`, generalizes it to any IBM product, and transitions `qradar-codebase-detective.md` to `support-local-codebase-detective.md` before publishing release 1.5.0.
- **Phase 07** (Complete) depends on Phase 04 completion and release sequencing: creates `support-ibm-knowledge-search` as the IBM-owned half of the `qradar-knowledge-search` split alongside `support-ibm-knowledge-analyst.md`, while keeping the legacy skill intact until both halves are validated (Phase 08) before publishing release 1.6.0.
- **Phase 08** (Complete) depends on Phase 07 completion: creates `support-web-knowledge-search` as the public web half of the split, transitions `qradar-web-research-scout.md` to `support-web-research-scout.md`, and removes the legacy `qradar-knowledge-search` skill and its two legacy personas after both replacement skills pass validation before publishing release 1.7.0.
- **Phase 09** (Complete) depends on Phases 05–08 completion (companion skills stable): renames `qradar-sf-response-writer` to `support-public-sf-response-writer`, migrates templates to HTML format, makes workflow OS-aware (Windows/macOS), and transitions its companion persona before publishing release 1.8.0.
- **Phase 10** (Complete) depends on Phases 05–08 completion: renames `qradar-technote-writer` to `support-technote-writer`, migrates article templates and technote artifacts to HTML format, makes the workflow OS-aware (Windows/macOS), and transitions its companion persona before publishing release 1.9.0.
- **Phase 11** (Complete) depends on Phases 05, 06, and 07 completion (companion skills `support-atlassian-investigator`, `support-local-codebase-search`, and `support-ibm-knowledge-search` must be stable): renames `thread-dump-analyst` to `qradar-thread-dump-investigator`, enriches it with QRadar pipeline domain knowledge, creates `agent_personas/specialized/qradar-thread-dump-analyst.md` as the first specialized persona, and publishes release 1.10.0.
- **Phase 12** (Complete) depends on Phases 05–10 completion (the four upstream producers `support-web-knowledge-search`, `support-ibm-knowledge-search`, `support-local-codebase-search`, and `support-atlassian-investigator` must have stable output contracts, and `support-public-sf-response-writer` and `support-technote-writer` must be stable companion names): creates `skills/core/support-research-unifier/` with no persona and no subagent guide, amends the constitution (§2.1, §7.5), and publishes release 1.11.0. Phase 11 is the release-sequencing predecessor (`v1.11.0` follows `v1.10.0`).
- **Phase 13** (Complete) depends on Phase 12 completion (`support-research-unifier` report and digest contract stable; `v1.11.0` is the release-sequencing predecessor) and on Phases 09 and 10 (`support-public-sf-response-writer` and `support-technote-writer` output contracts and companion names stable): creates `skills/core/support-internal-sf-ps-writer/` and `agent_personas/core/support-internal-sf-ps-drafter.md`, adds names-only rows to the Companion Skills tables of the seven existing core skills, amends the constitution (§2.1, §7.5, §7.6, §9.3), and publishes release 1.12.0.
- **Phase 14** (Complete) depends on Phase 13 completion (`support-internal-sf-ps-writer/references/file-output.md` is the reference pattern; `v1.12.0` is the release-sequencing predecessor) and on Phases 09, 10, and 12 (the three skills whose output location changes and their two personas): rewrites the file-output rules of `support-public-sf-response-writer`, `support-technote-writer`, and `support-research-unifier`, confirms that `support-internal-sf-ps-writer` needs no edit, aligns the save-path lines of `support-public-sf-response-drafter.md` and `support-technote-author.md`, updates the structural documents, records `DEC-14-##` decisions and `RSK-P14-*` risks, and publishes release 1.13.0. No constitution amendment is expected.
- **Phase 15** (Complete) depends on Phase 14 completion (`v1.13.0` baseline, file-output reference standard stable; `v1.13.0` is the release-sequencing predecessor) and on Phase 11 (mandatory subagent delegation pattern established): updates skill templates under `templates/skills/` to mandate subagent delegation conditionally when `uses_subagents` is `true`, standardises reference files under `templates/skills/references/` and `skills/` with a `## Contents` section, enhances `templates/modes/mode-template.yaml` by additions only with abstractions from `external-references/sdd-workflower.yaml`, updates architectural and template documentation, records `DEC-15-01` to `DEC-15-13` decisions and `RSK-P15-*` risks, and publishes release 1.14.0. No skill runtime behavior, output format, or persona changes; `modes/support-troubleshooter.yaml` remains an empty placeholder.

---

## Architecture Overview

### System Components

**Current state (v1.3.0, Phase 04 baseline):**

```text
support-troubleshooter-agent/
├── AGENTS.md                         ← repository-level agent guidance
├── README.md                        ← human overview and quick-reference
├── CHANGELOG.md                     ← Keep a Changelog format; updated on every release
├── VERSION                          ← plain semver version identifier (e.g. 1.3.0)
├── modes/
│   └── support-troubleshooter.yaml  ← custom Bob mode definition (empty placeholder; mode merge deferred)
├── skills/
│   ├── core/                        ← skills supporting the common support workflow
│   │   ├── atlassian-support-investigator/
│   │   ├── qradar-codebase-search/
│   │   ├── qradar-knowledge-search/
│   │   ├── qradar-sf-response-writer/
│   │   └── qradar-technote-writer/
│   └── specialized/                 ← skills supporting specific enhanced scenarios
│       └── thread-dump-analyst/
├── agent_personas/
│   ├── core/                        ← personas supporting core workflows (.md format)
│   │   ├── qradar-codebase-detective.md
│   │   ├── qradar-ibm-knowledge-analyst.md
│   │   ├── qradar-jira-case-analyst.md
│   │   ├── qradar-sf-response-drafter.md
│   │   ├── qradar-technote-author.md
│   │   └── qradar-web-research-scout.md
│   └── specialized/                 ← personas supporting specialized troubleshooting (directory absent; created in Phase 11)
```

**Target state (v1.11.0, after Phase 12):**

```text
support-troubleshooter-agent/
├── AGENTS.md
├── README.md
├── CHANGELOG.md
├── VERSION                          ← 1.11.0
├── modes/
│   └── support-troubleshooter.yaml  ← empty placeholder; mode merge deferred
├── skills/
│   ├── core/                        ← product-neutral IBM support workflow skills
│   │   ├── support-atlassian-investigator/   ← enhanced (Phase 05); rovo-atlassian MCP
│   │   ├── support-local-codebase-search/    ← renamed/generalized (Phase 06); replaces qradar-codebase-search
│   │   ├── support-ibm-knowledge-search/     ← new (Phase 07); IBM half of knowledge-search split
│   │   ├── support-web-knowledge-search/     ← new (Phase 08); propel-web-search MCP
│   │   ├── support-public-sf-response-writer/ ← renamed/generalized (Phase 09); replaces qradar-sf-response-writer
│   │   ├── support-research-unifier/         ← new (Phase 12); evidence auditor and research consolidator; uses_subagents: false; no persona
│   │   └── support-technote-writer/          ← renamed/generalized (Phase 10); replaces qradar-technote-writer
│   └── specialized/                          ← Product-specific troubleshooting skills
│       └── qradar-thread-dump-investigator/  ← renamed/enriched (Phase 11); replaces thread-dump-analyst
├── agent_personas/
│   ├── core/                        ← product-neutral core personas (.md format)
│   │   ├── support-atlassian-analyst.md      ← new (Phase 05, as atlassian-support-analyst.md); renamed after v1.9.0
│   │   ├── support-local-codebase-detective.md ← new (Phase 06); replaces qradar-codebase-detective.md
│   │   ├── support-ibm-knowledge-analyst.md  ← new (Phase 07); replaces qradar-ibm-knowledge-analyst.md
│   │   ├── support-web-research-scout.md     ← new (Phase 08); replaces qradar-web-research-scout.md
│   │   ├── support-public-sf-response-drafter.md ← new (Phase 09); replaces qradar-sf-response-drafter.md
│   │   └── support-technote-author.md        ← new (Phase 10); replaces qradar-technote-author.md
│   └── specialized/                 ← QRadar-specific personas
│       └── qradar-thread-dump-analyst.md     ← new (Phase 11); first specialized persona
├── rules/                           ← ordered rule files loaded by the Bob mode
├── specs/                           ← SDD specification documents (normative)
│   ├── constitution.md              ← governance and coding standards
│   ├── requirements.md              ← problem, goals, success criteria
│   ├── plan.md                      ← multi-phase roadmap (this file)
│   ├── tasks.md                     ← current-phase task breakdown
│   ├── validation.md                ← acceptance gates and test mapping
│   ├── decisions.md                 ← architectural decision register
│   ├── risk-register.md             ← risk tracking
│   └── phases/                      ← frozen phase snapshots (phase-01, phase-02, ...)
├── docs/                            ← user-facing reference documentation
│   ├── ARCHITECTURE.md
│   └── INSTALL.md
├── scripts/                         ← CI, validation, and release automation
├── templates/
│   ├── skills/                      ← skill-structure templates
│   └── modes/                       ← mode templates
└── external-references/             ← reference material and future-workflow references
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `skills/core/` | Skills supporting the universal support-ticket workflow (Jira investigation, knowledge search, evidence verification and consolidation, customer response writing, internal progress summaries, technote authoring) |
| `skills/specialized/` | Skills for specific enhanced scenarios (e.g. thread-dump analysis) |
| `agent_personas/core/` | Headless subagent personas (`.md`) delegated by core skills for parallel, isolated workloads |
| `agent_personas/specialized/` | Headless subagent personas delegated by specialized skills |
| `rules/` | Zero-padded ordered rule files loaded deterministically by the Bob mode |
| `modes/support-troubleshooter.yaml` | Custom Bob mode definition (empty placeholder; reserved for the deferred workflow merge) |
| `scripts/` | Release automation, CI validation, and skill/persona verification helpers |
| `templates/skills/` | Neutral, self-contained, tier-aware templates for new skills (originally derived from the `sdd-docs` reference skill, recoverable at tag `v1.1.0`) |
| `templates/modes/` | Structural templates for custom Bob modes |
| `external-references/` | Reference material and future-workflow files; `INSTALL.md` added and `sdd-docs/` removed in Phase 03 (release 1.2.0) |

### Data Flow

**Current (v1.3.0):**

```text
Support engineer receives a case
         │
         ▼
Bob activates support-troubleshooter mode
         │
         ▼
Core skills orchestrate parallel investigation via subagents
   ├── atlassian-support-investigator  ──►  qradar-jira-case-analyst (.md)
   ├── qradar-knowledge-search         ──►  qradar-ibm-knowledge-analyst (.md) + qradar-web-research-scout (.md)
   └── qradar-codebase-search          ──►  qradar-codebase-detective (.md)
         │
         ▼ (results synthesized)
qradar-sf-response-writer  ──►  qradar-sf-response-drafter (.md)
         │
         ▼ (optional)
qradar-technote-writer     ──►  qradar-technote-author (.md)
```

**Target (v1.11.0, after Phase 12):**

```text
Support engineer receives a case
         │
         ▼
Bob activates support-troubleshooter mode
         │
         ▼
Core skills (product-neutral) orchestrate parallel investigation via subagents
   ├── support-atlassian-investigator   ──►  support-atlassian-analyst (.md)       [Phase 05]
   ├── support-ibm-knowledge-search     ──►  support-ibm-knowledge-analyst (.md)   [Phase 07]
   ├── support-web-knowledge-search     ──►  support-web-research-scout (.md)      [Phase 08]
   └── support-local-codebase-search    ──►  support-local-codebase-detective (.md)  [Phase 06]
         │
         ▼ (reports handed over by the engineer; no search is re-run)
support-research-unifier  (main context, no subagent, no persona)                  [Phase 12]
  ├── verifies draft claims against the upstream evidence reports
  └── writes research-verification-<case-id>-<timestamp>.md to ~/support-research-verification/
      (superseded in Phase 14: rs-<support-case-id>-<timestamp>.md in ~/support/research-verification/ or the workspace)
         │
         ▼ (digest or file path handed over by the engineer or the parent thread)
support-public-sf-response-writer  ──►  support-public-sf-response-drafter (.md)   [Phase 09]
         │
         ▼ (optional)
support-technote-writer     ──►  support-technote-author (.md)                    [Phase 10]
         │
         ▼ (specialized, QRadar-only)
qradar-thread-dump-investigator  ──►  qradar-thread-dump-analyst (.md)            [Phase 11]
   ├── delegates codebase lookups   → support-local-codebase-search
   ├── delegates Atlassian lookups  → support-atlassian-investigator
   └── delegates IBM knowledge      → support-ibm-knowledge-search
```

**Target (v1.12.0, after Phase 13) — delta from v1.11.0:**

```text
skills/core/support-internal-sf-ps-writer/      ← new (Phase 13); uses_subagents: true
│   ├── SKILL.md                                 (about 250–300 lines, at most 500)
│   ├── references/                              (7 files: input-contract, section-writing-guide,
│   │                                             output-contract, file-output, subagent-guide,
│   │                                             examples, troubleshooting)
│   └── templates/progress-summary-template.html (single English template)
agent_personas/core/support-internal-sf-ps-drafter.md  ← new (Phase 13)

support-research-unifier   ──► (digest groups 1–4, handed over as plain input)
support-public-sf-response-writer ──► (Action Taken / Action Plan content, plain input)
user-supplied case material ──► (generic adapter)
          │
          ▼
support-internal-sf-ps-writer  ──►  support-internal-sf-ps-drafter (.md)            [Phase 13]
   └── writes ps-<support-case-id>-<timestamp>.html to ~/support/progress-summaries/
       (the only write; internal audience; never posted to any system)
```

The seven existing core skills keep their workflows; only their Companion Skills tables change.

**Target (v1.13.0, after Phase 14) — delta from v1.12.0:**

```text
Every core skill that persists a file asks the case id and the location (option A default):

support-research-unifier          ──► rs-<support-case-id>-<timestamp>.md   (Markdown)
   A: ~/support/research-verification/      B: research-verification/ in the workspace
support-public-sf-response-writer ──► pr-<support-case-id>-<timestamp>.html
   A: ~/support/public-responses/           B: public-responses/ in the workspace
support-technote-writer           ──► pt-<support-case-id>-<timestamp>.html
   A: ~/support/potential-technotes/        B: potential-technotes/ in the workspace
support-internal-sf-ps-writer     ──► ps-<support-case-id>-<timestamp>.html   (unchanged)
   A: ~/support/progress-summaries/         B: progress-summaries/ in the workspace
```

Windows option A is `%USERPROFILE%\support\<folder>\`. Each skill carries its own copy of the
rules (no cross-skill link). No skill, persona, or top-level entry point is added or removed.

---

## Future Architectural Context (Not Phase 05–15 Scope)

A future phase (not yet scheduled) will **merge** the workflows represented by
`external-references/support-search-orchestrator/` and
`external-references/support-engineer-case-assistant.yaml` into a unified
`modes/support-troubleshooter.yaml` mode. That unified workflow will leverage this
repository's skills, agent personas, and rules.

### Install Model

Skills are authored under `skills/<tier>/<name>/` and copied by the installer to
`~/.bob/skills/<name>/`. Tier folders do not exist after installation, so a skill may only
link to files inside its own directory. Other skills and personas are referenced by name,
because Bob resolves them at runtime. Personas are stored under `agent_personas/<tier>/` and
installed flat into `~/.bob/agents/`.

---

## Cross-Phase Decisions

| Decision | Status | Rationale |
|----------|--------|-----------|
| Persona file extension `.md` | Implemented (Phase 02) | Aligns persona files with `validate_agent.py` and platform persona conventions; replaced `.yaml` |
| Generic mode template retention | Implemented (Phase 02) | `templates/modes/mode-template.yaml` retained as generic orchestrator template |
| Subagent metadata enrichment in future phases | Scheduled (later phase) | Skills will receive `uses_subagents: true` and subagent guides in a later phase; Phase 02 delivered the audit matrix and Phase 03 delivered the templates and validator fix |
| Snapshot immutability with maintainer exception | Enforced (Phase 02) | `specs/phases/` snapshots are strictly immutable by default; exceptional edits require maintainer approval |
| Ephemeral Python venv for PyYAML | Active | Enforces zero working tree pollution during YAML/agent validation |
| Maintainer approval required for Constitution §7/§8 | Enforced | Preserves governance integrity per Constitution §9.1 |
| Phase plan format standardisation | Enforced (Constitution §2.6) | Standardises phase plan format across all phases |
| Installer scripts at repository root (`install.sh`, `install.ps1`) | Accepted (Phase 04) | Enables one-command installation; scripts handle nested `skills/core/` and `skills/specialized/` layout; documented in Constitution §1.4 |
| Generic IBM support requirement for core skills and personas | Implemented (Phases 05–10) | All core skills and personas must support any IBM software product; QRadar-specific language removed from core; `qradar-thread-dump-investigator` and `qradar-thread-dump-analyst.md` remain QRadar-specific as a specialized pair |
| `qradar-knowledge-search` split into two skills | Implemented (Phases 07–08) | `support-ibm-knowledge-search` handles IBM-owned knowledge (product-knowledge MCP); `support-web-knowledge-search` handles public web (propel-web-search MCP); legacy combined skill removed after both replacements are validated in Phase 08 |
| rovo-atlassian MCP replaces mcp-atlassian | Implemented (Phase 05) | `atlassian-support-investigator` migrates from `mcp-atlassian` server to rovo-atlassian MCP tool set; tool prefix `mcp__mcp-atlassian_77b2__` and all `jira_*` tool names replaced; server identifier resolved at runtime |
| Skill renaming sequence (Phases 06–11) | Implemented (Phases 06–11) | Six skills renamed across Phases 06–11 using replace → validate → migrate references → remove sequence; no compatibility aliases or shims; installer warns about stale installs |
| `agent_personas/specialized/` first population | Implemented (Phase 11) | `qradar-thread-dump-analyst.md` is the first file placed in `agent_personas/specialized/`; the directory does not exist at the Phase 04 baseline (git does not track empty directories) and is created in Phase 11 |
| Evidence verification as a separate, evidence-only core skill | Implemented (Phase 12) | `support-research-unifier` verifies draft claims against reports that upstream skills already produced; it runs no searches, has no cross-skill runtime dependency, uses no subagents (first core skill with `uses_subagents: false`), and writes one Markdown report per run; reconciliation of layers stays with the caller (DEC-W04) |
| Internal progress summary as a separate, drafting-only core skill | Implemented (Phase 13) | `support-internal-sf-ps-writer` condenses case material into an internal English HTML Progress Summary; it runs no searches, has no cross-skill runtime dependency (producers are named companions only), delegates drafting to `support-internal-sf-ps-drafter` through `spawn_subagent`, and writes one HTML file per run (DEC-13-01, DEC-13-04) |
| Companion Skills tables list every relevant core skill by name | Implemented (Phase 13) | The seven existing core skills gain names-only rows so that every ordered pair of core skills is listed or recorded as excluded; no workflow, hand-off, or reference change (DEC-13-11) |
| One output location and file-name standard for every core skill that persists a file | Implemented (Phase 14) | Two options per skill (fixed folder under `~/support/`, default; same folder name in the workspace), `<prefix>-<support-case-id>-<timestamp>.<ext>`, never overwrite, user data never deleted; each skill carries its own copy of the rules (no cross-skill runtime dependency); extends DEC-12-09, DEC-12-10, DEC-13-02; recorded as `DEC-14-##` |
| Mandatory subagent rule in skill templates and generic mode template | Implemented (Phase 15) | The four skill templates state that subagent delegation is mandatory when `uses_subagents` is `true` (frontmatter default stays `false`); `templates/modes/mode-template.yaml` is enhanced by additions only with mandatory subagent rules, confirmation gates, and orchestrator patterns abstracted from `external-references/sdd-workflower.yaml` (DEC-15-01, DEC-15-04, DEC-15-05, DEC-15-10, DEC-15-11) |
| Standardized `## Contents` section across all reference files | Implemented (Phase 15) | Every reference template under `templates/skills/references/` and all 31 non-compliant reference files across all nine skills in `skills/` gain a standardized `## Contents` section with resolving anchor links (DEC-15-02, DEC-15-03, DEC-15-07) |

---

## Phase-to-Release Mapping

| Phase | Release Tag | Primary Skill | Companion Persona | Prerequisite Phases |
|-------|-------------|---------------|-------------------|---------------------|
| Phase 05 | `v1.4.0` | `atlassian-support-investigator` (enhance) | `atlassian-support-analyst.md` | Phase 04 |
| Phase 06 | `v1.5.0` | `support-local-codebase-search` (rename from `qradar-codebase-search`) | `support-local-codebase-detective.md` | Phase 04, release sequencing from 05 |
| Phase 07 | `v1.6.0` | `support-ibm-knowledge-search` (new, split from `qradar-knowledge-search`) | `support-ibm-knowledge-analyst.md` | Phase 04, release sequencing |
| Phase 08 | `v1.7.0` | `support-web-knowledge-search` (new, split from `qradar-knowledge-search`) + cleanup | `support-web-research-scout.md` | Phase 07 (both halves must be validated before legacy removal) |
| Phase 09 | `v1.8.0` | `support-public-sf-response-writer` (rename from `qradar-sf-response-writer`) | `support-public-sf-response-drafter.md` | Phases 05–08 (companion names stable) |
| Phase 10 | `v1.9.0` | `support-technote-writer` (rename from `qradar-technote-writer`) | `support-technote-author.md` | Phases 05–08 (companion names stable) |
| Phase 11 | `v1.10.0` | `qradar-thread-dump-investigator` (rename from `thread-dump-analyst`) | `qradar-thread-dump-analyst.md` (new, specialized) | Phases 05, 06, 07 (companion skills stable) |
| Phase 12 | `v1.11.0` | `support-research-unifier` (new, core) | none (`uses_subagents: false`; no persona, no `subagent-guide.md`) | Phases 05–10 (upstream producers and companion names stable); Phase 11 (release sequencing) |
| Phase 13 | `v1.12.0` | `support-internal-sf-ps-writer` (new, core) + Companion Skills alignment of the seven existing core skills | `support-internal-sf-ps-drafter.md` (new, core; `uses_subagents: true`) | Phase 12 (unifier digest contract stable; release sequencing); Phases 09–10 (writer output and companion names stable) |
| Phase 14 | `v1.13.0` | `support-public-sf-response-writer`, `support-technote-writer`, `support-research-unifier` (output location and file-name standard; no new skill) | `support-public-sf-response-drafter.md` and `support-technote-author.md` (save-path wording; the response drafter also changes its three limit lines, D10) | Phase 13 (reference `file-output.md`; release sequencing); Phases 09, 10, 12 |
| Phase 15 | `v1.14.0` | `templates/skills/` (mandatory subagent delegation conditionally + `## Contents` standard), `skills/*/*/references/` (`## Contents` alignment across 31 files), `templates/modes/mode-template.yaml` (additive-only enhancement) | none (no persona added, modified, or removed; `agent_personas/` untouched) | Phase 14 (file-output standard stable; release sequencing); Phase 11 (subagent delegation pattern) |

---

## Skill and Persona Transition Summary

| Current Name | New Name | Phase | Treatment |
|---|---|---|---|
| `atlassian-support-investigator` | `support-atlassian-investigator` | 05 (enhance); standalone rename PR after v1.9.0 | Phase 05 retained the name and migrated MCP; later renamed for `support-` prefix consistency |
| `qradar-codebase-search` | `support-local-codebase-search` | 06 | Rename; generalize |
| `qradar-knowledge-search` | `support-ibm-knowledge-search` + `support-web-knowledge-search` | 07–08 | Split into two skills; remove legacy after Phase 08 |
| `qradar-sf-response-writer` | `support-public-sf-response-writer` | 09 | Rename; generalize; HTML templates; OS-aware |
| `qradar-technote-writer` | `support-technote-writer` | 10 | Rename; generalize; HTML templates; OS-aware |
| `thread-dump-analyst` | `qradar-thread-dump-investigator` | 11 | Rename; enrich; QRadar-specific |
| _(none)_ | `support-research-unifier` | 12 | Create new; product-neutral; evidence-only; no subagents |
| _(none)_ | `support-internal-sf-ps-writer` | 13 | Create new; product-neutral; internal audience; English only; subagent delegation |

| Current Persona | New Persona | Phase | Treatment |
|---|---|---|---|
| `qradar-jira-case-analyst.md` | `atlassian-support-analyst.md` | 05 | Rename; generalize; remove old |
| `atlassian-support-analyst.md` | `support-atlassian-analyst.md` | standalone rename PR after v1.9.0 | Rename for `support-` prefix consistency with `support-atlassian-investigator`; manual cleanup of the old `~/.bob/agents/` file |
| `qradar-codebase-detective.md` | `support-local-codebase-detective.md` | 06 | Rename; generalize; remove old |
| `qradar-ibm-knowledge-analyst.md` | `support-ibm-knowledge-analyst.md` | 07 | Rename; generalize; remove old in Phase 08 |
| `qradar-web-research-scout.md` | `support-web-research-scout.md` | 08 | Rename; generalize; remove old in Phase 08 |
| `qradar-sf-response-drafter.md` | `support-public-sf-response-drafter.md` | 09 | Rename; generalize; HTML output; remove old |
| `qradar-technote-author.md` | `support-technote-author.md` | 10 | Rename; generalize; HTML output; OS-aware; remove old |
| _(none)_ | `qradar-thread-dump-analyst.md` | 11 | Create new; specialized; first file in `agent_personas/specialized/` |
| _(none)_ | `support-internal-sf-ps-drafter.md` | 13 | Create new; core; headless internal-summary drafter; English HTML; no file write |

Phase 12 adds no persona row: `support-research-unifier` runs entirely in the main context.
Phase 14 adds no skill or persona row: it changes output locations only.
Phase 15 adds no skill or persona row: it updates authoring templates (`templates/skills/`), standardises reference-file structure across 31 files in `skills/`, and enhances the generic mode template (`templates/modes/mode-template.yaml`) by additions only.

---

## Phase Dependency Matrix (Phase 15)

Workstream letters follow the alphabetical order of the workstream titles (A to G). Alphabetical
order is a presentation order, not an execution order: the execution order is set by the
dependencies below. In dependency terms the decisions (B) come first, the mode template (C) and the
skill templates (F) follow together, the reference-file alignment (E) follows the reference
templates, documentation (A) and validation (G) close the work, and the release workstream (D) is
last.

### Goal-to-Goal Dependencies Within Workstreams

| Goal | Depends On | Parallel With |
|------|-----------|--------------|
| T15-01 | — | T15-04 |
| T15-02 | T15-05 (ships as the closing step of the first template PR, T15-29 or T15-31, whichever merges first) | T15-08 |
| T15-03 | T15-02, T15-10, T15-28, T15-29, T15-30, T15-31 | — |
| T15-04 | — | T15-01 |
| T15-05 | T15-01, T15-04 | T15-06 |
| T15-06 | T15-04 | T15-05 |
| T15-07 | T15-05 | T15-29, T15-30, T15-31 |
| T15-08 | T15-05, T15-07 | T15-29, T15-30, T15-31 |
| T15-09 | T15-08 | T15-29, T15-30, T15-31 |
| T15-10 | T15-08, T15-09 | T15-31 |
| T15-11 | T15-39 | — |
| T15-12 | T15-11 | — |
| T15-13 | T15-12 | — |
| T15-14 | T15-13 | — |
| T15-15 | T15-14 | — |
| T15-16 | T15-15 | — |
| T15-17 | T15-16 | — |
| T15-18 | T15-17 | — |
| T15-19 | T15-05, T15-31 | T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27 |
| T15-20 | T15-05, T15-31 | T15-19, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27 |
| T15-21 | T15-05, T15-31 | T15-19, T15-20, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27 |
| T15-22 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-23, T15-24, T15-25, T15-26, T15-27 |
| T15-23 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-22, T15-24, T15-25, T15-26, T15-27 |
| T15-24 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-22, T15-23, T15-25, T15-26, T15-27 |
| T15-25 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-26, T15-27 |
| T15-26 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-27 |
| T15-27 | T15-05, T15-31 | T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26 |
| T15-28 | T15-19 to T15-27 | — |
| T15-29 | T15-05 | T15-07, T15-08, T15-30, T15-31 |
| T15-30 | T15-05 | T15-07, T15-08, T15-29, T15-31 |
| T15-31 | T15-05 | T15-07, T15-08, T15-29, T15-30 |
| T15-32 | T15-29, T15-30, T15-31 | — |
| T15-33 | T15-10, T15-28, T15-31 | T15-34, T15-35, T15-36 |
| T15-34 | T15-10, T15-28, T15-29, T15-30, T15-31 | T15-33, T15-35, T15-36 |
| T15-35 | T15-03, T15-29, T15-30, T15-31 | T15-33, T15-34, T15-36 |
| T15-36 | T15-10 | T15-33, T15-34, T15-35 |
| T15-37 | T15-28, T15-29, T15-30 | T15-38 |
| T15-38 | T15-03, T15-10, T15-28, T15-31 | T15-37 |
| T15-39 | T15-03, T15-05, T15-06, T15-32 to T15-38 | — |

### Inter-Workstream Dependencies

```text
Workstream A (T15-01 confirmed inventories)                                  ──► Workstream B (T15-04, T15-05 scope)
Workstream B (T15-04 decisions resolved, T15-05 DEC-15-01 to DEC-15-13)      ──► Workstreams C, E, F, A (T15-02)
Workstream F (T15-31 reference templates)                                    ──► Workstream E (T15-19 to T15-27)
Workstream B (T15-05)                                                        ──► Workstream A (T15-02, closing step of the first template PR: T15-29 or T15-31, whichever merges first; the other re-checks the documents before its own merge)
Workstreams C, E, F (T15-10, T15-28, T15-31)                                 ──► Workstream A (T15-03 final documentation pass)
Workstreams A, B, C, E, F                                                    ──► Workstream G (T15-33 to T15-38)
Workstream G (T15-39 pre-tag gates recorded)                                 ──► Workstream D (T15-11 confirms the carrying PRs merged)
Workstream D: T15-11 ──► T15-12 ──► T15-13 ──► T15-14 ──► T15-15 ──► T15-16 (merge, tag v1.14.0) ──► T15-17 (push tag, GHE release) ──► T15-18 (close-out)
```

### Release Blockers for v1.14.0

1. **Decisions:** `DEC-15-01` to `DEC-15-13` recorded and approved; `RSK-P15-*` risks in the risk
   register (Workstream B).
2. **Template standards (Goals 1 and 2):** the four skill templates and the five reference templates
   carry the agreed wording and the `## Contents` section; the dry runs pass (Workstream F).
3. **Reference files alignment (Goal 3):** all 31 non-compliant reference files under
   `skills/*/*/references/` carry a valid, resolving `## Contents` section with zero `SKILL.md`
   changes and zero persona changes (Workstream E).
4. **Mode template enhancement (Goal 4):** `templates/modes/mode-template.yaml` is enhanced
   additively with zero deletions against baseline `895ca4d` and parses as YAML with dummy tokens
   (Workstream C).
5. **Quality checklists:** all nine skills pass the updated skill quality checklist with the
   `support-research-unifier` `uses_subagents: false` opt-out recorded (Workstream G).
6. **CI and persona validation:** `scripts/ci-validate.sh`, `scripts/ci-validate-openers.sh`,
   `scripts/ci-validate-personas.sh`, and `scripts/validate-skill.sh` exit 0 (Workstream G).
7. **Structural documentation:** `docs/ARCHITECTURE.md`, `templates/skills/README.md`, and
   `templates/modes/README.md` describe the Phase 15 template state; no count changes (Workstream A).
8. **Version and release notes:** `VERSION` is `1.14.0`, all nine `metadata.version` values equal
   `"1.14.0"`, and `release-notes/RELEASE_NOTES.md` and the `[v1.14.0]` changelog entry exist
   (Workstream D).
9. **Validation:** the pre-tag gates of `V15-01` to `V15-21` have passed and are marked by T15-39
   before the tag (rule D-07). The release gates (`V15-22` to `V15-24`) are marked by T15-18 only
   after the tag and the GHE
   release exist (Workstreams G and D).

### Critical Path to Git Tag `v1.14.0`

```text
T15-01 ──► T15-05 (inventories confirmed first; T15-04 runs beside T15-01)
T15-04 ──► T15-05 ──► T15-29, T15-30, T15-31 (templates) ──► T15-32 (dry runs) ───────────────┐
 (D1-D13)  (DEC-15)         │                                                                  │
                            └──► T15-19 … T15-27 (31 reference files) ──► T15-28 ──────────────┤
           T15-05 ──► T15-07 ──► T15-08 ──► T15-09 ──► T15-10 (mode template) ────────────────┤
                                                                                              ▼
           T15-05 ──► T15-02 (closing step of the FIRST template PR: T15-29 or T15-31) ──► T15-03 (final doc pass; verifies both template PRs)
                                                                                              ──► T15-33 … T15-38 (validation)
                                                                                              │
                                                                         T15-39 (pre-tag gates have passed)
                                                                                              │
                         T15-11 (confirm merges) ──► T15-12 (version) ──► T15-13 (notes) ──► T15-14 (audit)
                                                                                              │
                                 T15-15 (release PR opened) ──► T15-16 (merge, tag v1.14.0) ──► T15-17 (push tag, GHE release)
                                                                                              │
                                                           T15-18 (release gates marked; status Complete)
```

T15-06 (risk register) runs beside T15-05 and must be merged before T15-39. T15-09 and T15-10 (mode
template documentation) run beside the template and reference authoring and must be merged before
T15-33. T15-02 depends on T15-05 only and is not a prerequisite of T15-29 or T15-31, so the chain
T15-05 → T15-02 → T15-03 has no cycle. T15-34 (which owns `V15-21`, the S-24 check over all new and
edited files) runs after T15-10, T15-28, T15-29, T15-30, and T15-31. T15-39 formally depends on T15-03,
T15-05, and T15-06 (owners of `V15-01`, `V15-02`, and `V15-03`) as well as T15-32 to T15-38.

---

## Known Risks for Phase 15

The risk register (`specs/risk-register.md`) records each risk below with the ID convention
`RSK-P15-<letter><nn>` in T15-06 (the letter is the owning workstream).

This table is the source for the `RSK-P15-*` IDs: one ID per row, 50 rows, so 50 IDs in the register
(`grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md` prints `50`). The per-workstream risk
tables (constitution section 2.6) must match it; where a risk appears in both, Likelihood equals
Probability and Impact equals Severity (the column order differs between the two table styles).

| Risk | Severity | Probability | Mitigation Strategy |
|------|----------|-------------|---------------------|
| A document that calls subagents optional, or describes the old template state, is missed | Medium | Medium | The search covers every tracked file outside frozen history; it runs at T15-01 and again at T15-03 |
| The architecture and README text ship ahead of the templates and name files that do not exist | Low | Medium | T15-02 depends on T15-05 only and is the closing step of the first template PR (T15-29 or T15-31, whichever merges first); the other template task re-checks the documents before its own merge and T15-03 verifies both |
| The Contents rule is worded differently in the README, the `.doc.md` files, the checklist, and the templates | Medium | Medium | One standard sentence is fixed by D7 and reused verbatim; T15-03 compares the wording across files |
| The Contents audit command matches its own gate row or a `## Contents` heading inside a code fence | Medium | Medium | The command anchors to line starts and ignores fenced blocks; gate rows use the bracket form (`✅ PAS[S]`) |
| A needless constitution amendment is started | Medium | Low | An amendment needs a contradicting line and maintainer approval (D-21); none is expected |
| The frozen-history check is run against the wrong baseline and prints nothing (against `895ca4d`) or flags the new prompt file | Low | Low | The check uses baseline `7c2a62a` and expects exactly the one `A` entry for the prompt file; the two-baseline rule is stated once in the Frozen-history exception |
| Decisions are left open when authoring starts | High | Medium | T15-05 is a prerequisite of Workstreams C, E, and F and of T15-02; no authoring task starts before it is merged |
| A decision is recorded without the maintainer's actual choice | High | Low | Only the answers captured in T15-04 are recorded; the first question is "accept all recommendations, list exceptions" |
| An earlier decision record is rewritten instead of marked, or D13 silently contradicts `DEC-14-09` | Medium | Medium | D13 presents the `DEC-14-09` precedent; the diff check requires zero deletions; status lines only through a `docs(specs):` PR with maintainer approval |
| An existing `DEC` prefix is reused | Medium | Low | `DEC-15-##` was confirmed absent from the prefix table at planning time and is re-confirmed by T15-05 |
| `DEC-12-02` (the unifier uses no subagents) is read as contradicted by the new rule | High | Medium | `DEC-15-01` and `DEC-15-05` state that the rule is conditional on `uses_subagents: true` and name the unifier as the opt-out precedent |
| Decision text drifts from the wording that Workstreams C and F implement | Medium | Medium | The wording elements, standard, and placement list are copied into the decisions once and cited by the implementing tasks; T15-35 compares template text against them |
| A risk is recorded without an owning task or mitigation | Low | Low | T15-06 takes the owner from this table |
| An insertion into `mode-template.yaml` deletes, reflows, re-indents, or renumbers a baseline line | High | Medium | Insert only at named block boundaries with `insert_content`; run the numstat and `diff` checks after each batch; insert from the bottom up so anchors stay valid |
| A block-scalar indentation error changes the meaning of the mode or breaks the YAML parse | High | Low | Six-space indentation rule, no tabs; the dummy-token YAML parse (T15-36) runs on every batch of T15-08 |
| Appended line is folded into an adjacent baseline line in the parsed scalar | High | Medium | Blank-line rule (one blank line between new text and an adjacent same-indent baseline line); T15-07 records the need per insertion point; the parsed ordered-subsequence check (Workstream G step 6) runs after every batch of T15-08 |
| SDD-specific names, a user path, or PII leak into the generic mode template | High | Low | The disposition table drops every SDD-specific block; the genericity greps run over the added lines only; the baseline exception list is explicit |
| The new mandatory block conflicts with the baseline "Direct execution is allowed only when" list, or with the "never spawn a subagent for simple reads" limit | Medium | Medium | Item (d) adds a qualifying sentence; the simple-read limit stays as a scoped exception inside block (a); the failure fallback is the only inline path; `DEC-15-11` records the reconciliation |
| An author removes the `subagent` group when adapting the mode template | Medium | Low | Comment header above line 1 and the README usage step; the genericity checks keep `subagent` in `groups` |
| The enhanced mode template is confused with the empty `modes/support-troubleshooter.yaml` or installed by mistake | Medium | Low | The README keeps the "generic, not installed, copy it" policy; the installer dry run confirms nothing under `templates/` is installed |
| The README token count, line count, and file list go stale | Low | Medium | T15-10 recomputes them from the file with the documented commands; T15-03 and T15-36 re-check them |
| New tokens collide with a baseline token or leave an unreplaced `{{` in a copy | Medium | Low | T15-07 checks token names against the 99 baseline tokens; the README usage step requires that no `{{` remains in a copy |
| Scope creep into repairing the `STEP 2` defect, editing the source, or populating the support-troubleshooter mode | Medium | Low | Non-goals and the additive-only check; the defect is recorded as a follow-up |
| The enhanced mode template is large (about 1,000 lines) and some tools truncate it | Low | Low | Edits use targeted `insert_content` anchors; full-file checks run through shell commands, not a viewer |
| A GitHub anchor slug is generated wrongly, or a heading with backticks or parentheses breaks the link | Medium | Medium | The documented slug rule is applied per file and every anchor is checked by grepping its heading; special characters are verified by hand |
| A `## Contents` block alters or adds a `description:` line in a `subagent-guide.md`, breaking `ci-validate-openers.sh` | High | Low | The `description:` count is recorded before and after every subagent-guide edit; the Contents block contains no `description:` key |
| A file has a duplicate `##` heading and the `-1` suffix is omitted | Medium | Low | `grep "^## " <file> \| sort \| uniq -d` runs before the insert; the second occurrence gets the `-1` suffix |
| `skill-creator` is not activated before an edit in a managed skill directory | High | Medium | Each Workstream E task names the activation as its first step (rule D-08, §7.5); the reviewer checks it before any edit |
| A reference file is rewritten with `write_file` instead of an insertion | High | Medium | The edit rule is `insert_content` or `apply_diff` only; `git diff --numstat` must show zero deletions per file |
| The Contents block lands after the first `##` heading, or the file has no intro paragraph | Medium | Low | Insert at the line of the first `##` heading, or after the title when there is no intro; `grep -n "^##"` is checked before the insert |
| The Contents standard (DEC-15-07) is not final before Workstream E starts, so early and late files differ | High | Medium | Hard dependency on T15-31 and T15-05; enforced by the task dependency table |
| The Contents audit counts a heading inside a code fence as compliance | Low | Low | The audit anchors to line starts and a second check confirms the match is not inside a fenced block |
| `support-research-unifier` is wrongly given a `subagent-guide.md` | Low | Low | Only its `troubleshooting.md` is in scope; no `subagent-guide.md` exists or is created |
| The opener check uses `^description:` and reports `0` for every `subagent-guide.md` | Medium | Medium | The indented form (`^ *description: `` ``) is used; each of the eight guides has exactly one match before and after the edit |
| `support-research-unifier/references/examples.md` carries a deviating contents entry that the audit reports as non-compliant | Low | Medium | T15-24 applies the recorded one-line anchor fix (one deleted and one added line, the only permitted deletion) and `contents_audit` is re-run to `non-compliant=0` |
| `references/` content is edited by a task whose diff is scoped to the baseline and so reports other workstreams' merged files | Medium | Medium | Per-workstream diffs use the merge base with `main`; only the mode-template and the other template, skill, mode, and spec checks stay on `895ca4d`; the frozen-history check uses `7c2a62a` |
| A skill template grows past 500 lines | High | Low | Concise drafting; reference pointers stay modular; `wc -l` check in T15-32 |
| A pre-written or retained comment in a `false` skill carries the literal `spawn_subagent` and triggers the check 9 WARN of `validate-skill.sh` | Medium | Medium | The author rule deletes the pre-written blocks and their comments entirely for `false`; the minimal variant's retained comments contain no `spawn_subagent`; every `false` dry run in T15-32 must print no WARN (`V15-14`) |
| The four skill template variants drift apart | High | Low | T15-29 updates all four variants in one task and one diff review |
| A broken anchor appears in a template `## Contents` section | Medium | Low | Anchor-resolution check during T15-31 and again in T15-34 |
| A validation script fails on the new reference-file format | High | Low | T15-33 runs every script early in Workstream G before the gate sign-off |
| An undetected deletion in the mode template during the additive merge | High | Low | T15-36 enforces the `git diff` check with zero deleted lines |
| `sync-skill-versions.sh` silently skips a skill whose `SKILL.md` lacks a matching version line | High | Low | Run with `--dry-run` first; verify that all nine skills are listed; check the exit code |
| A release is tagged before every pre-tag gate has passed | Critical | Medium | Rule D-07; T15-11 depends on T15-39; before the tag every gate from `V15-01` to `V15-21` is `✅ PAS[S]` and only the release gates (`V15-22` to `V15-24`) remain open; after T15-18 no `V15-` row is open |
| A date is guessed in the release notes or the changelog | Low | Low | `date +%Y-%m-%d` is run before writing any date (rule C-05) |
| A commit, PR, merge, tag, or push happens without its confirmation gate | High | Medium | Gates C-15 to C-19 each need an explicit `ask_followup_question` answer; `scripts/release.sh` is used only as a `--dry-run` rehearsal |
| `CHANGELOG.md` validation fails because of format drift from earlier entries | Medium | Low | `validate-changelog.sh` runs after every edit and before the commit |
| The working tree is not clean after close-out | Low | Low | `git status --short` is run before the final gate is marked |
| Self-matching gate rows in `specs/validation.md` make a check pass by matching itself | Medium | Low | The bracket form `PAS[S]` is used in every gate row and evidence command (Phase 13 and 14 lesson) |
| Model-driven dry runs are reported as command-level re-runs | Medium | Medium | Each gate line is labelled "cited" or "re-run" in `specs/validation.md` |

---

## Phase 15 — Authoring Templates, Reference-File Structure, and Release 1.14.0

**Status:** ✅ Complete  
**Target Release:** Git tag `v1.14.0`  
**Baseline:** `VERSION` `1.13.0`; planning baseline commit `895ca4d60fceadca41120b25b650c6b932817876` (`895ca4d`, the commit that added the prompt, used for all template, skill, mode, and spec diffs); the frozen-history check alone uses `7c2a62a17fcdfa24d05f37f97b124cda47330d26` (`7c2a62a`, the commit before the prompt was added). T15-01 records `git rev-parse` of both; `specs/tasks.md` is now populated (`T15-01` to `T15-39`).

### Objectives

1. **Goal 1 — Mandatory Subagent Delegation in Skill Templates:**
   Align the skill authoring templates (`templates/skills/`) with the standard established across eight of the nine live skills in `skills/` (seven carry the bold Mandatory Rules row; `support-internal-sf-ps-writer` expresses the same rule as a plain row).
   - **Reference Wording Elements:** Derived from `skills/core/support-technote-writer/SKILL.md` (Mandatory Rules table line 94; `## Subagent Delegation` lines 326–338 + `spawn_subagent` block) and `skills/specialized/qradar-thread-dump-investigator/SKILL.md` (Mandatory Rules table line 142; `## Subagent Delegation` lines 109–133). The core rules are:
     - When `uses_subagents` is `true`, subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE** on equal footing with `ask_followup_question`.
     - The skill **MUST ALWAYS OFFLOAD AND DELEGATE** designated specialized work to subagents through the `spawn_subagent` tool using the named companion persona.
     - Inline execution by the parent thread is prohibited when input is valid and the persona is available.
     - The parent thread's role is strictly confined to resolving inputs, asking user questions via `ask_followup_question`, spawning subagents, validating results, and synthesizing outputs.
     - Direct/inline execution is permitted **only** as a reported failure fallback (subagent failure, malformed response, or persona unavailable) and must be explicitly recorded in the output.
   - **Conditional Body Rule & Template Defaults:**
     - The frontmatter default `uses_subagents: false` remains unchanged across all four template variants (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`).
     - `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` each carry two pre-written conditional comment blocks (D6, form (a)): the bold Mandatory Rules row, and the full `## Subagent Delegation` section before `## Companion Skills`; each states that when `uses_subagents` is `true` the author **must** add it. `SKILL.minimal.md` carries neither and says that a skill with delegatable work must use a variant that carries the section.
     - When `uses_subagents: false` is chosen, the author deletes the pre-written blocks and their comments entirely (check 9 of `validate-skill.sh` greps the whole body for the literal `spawn_subagent`) and keeps the standard N/A statement (`N/A — this skill runs entirely in the main context.`), preserving `support-research-unifier` as the authorized opt-out precedent.
   - **Scope:** 4 SKILL templates, their 4 `.doc.md` files, `templates/skills/README.md` (the minimal-tier "Optional" cell of the `references/subagent-guide.md` row), `templates/skills/skill-quality-checklist.md` (sections 4 and 5, plus the section 8 Contents checkbox; 43 items at baseline, 47 planned) and `.doc.md`, and `templates/skills/references/subagent-guide.md` (the "When to Spawn" text that tells the author to "do it inline" is reworded; opener text and `description:` line count unchanged) and `.doc.md`.

2. **Goal 2 — Standardized `## Contents` Section in Reference Templates:**
   Establish a universal standard requiring every reference markdown file to provide structural navigation.
   - **Contents Standard:**
     - Exactly heading `## Contents` placed after the file's introductory block (and after the intro's own `---` where one exists, so no separator is doubled) and before the first other `##` heading, followed by one `---` horizontal rule.
     - A bulleted list of markdown anchor links referencing all `##` headings in the file (e.g. `- [Section Title](#section-title)`).
     - Heading levels: `##` entries are mandatory; `###` entries are optional and recommended primarily for large catalog/example files.
     - Anchors follow GitHub Markdown slug generation rules (underscores kept; an em dash gives a double hyphen; backticks stripped), with numeric suffixes (`-1`, `-2`) resolving duplicate heading texts. Headings inside code fences are ignored.
   - **Scope:** Added to reference templates (`companion-skills.md`, `cross-skill-map.md`, `subagent-guide.md`, `troubleshooting.md`, confirming `file-output.md`), their `.doc.md` files, `templates/skills/skill-quality-checklist.md` (new checkbox in section 8), and documented in `templates/skills/README.md`.

3. **Goal 3 — Align All 31 Reference Files under `skills/`:**
   Bring every reference file across the nine live skills into full compliance with the Goal 2 `## Contents` standard.
   - **Baseline Audit Scope (31 non-compliant files out of 54 total across 9 skills):**
     1. `skills/core/support-atlassian-investigator/references/` (6): `examples.md`, `input-contract.md`, `output-contract.md`, `rovo-atlassian-contract.md`, `subagent-guide.md`, `workflow-selection.md`.
     2. `skills/core/support-ibm-knowledge-search/references/` (2): `examples.md`, `subagent-guide.md`.
     3. `skills/core/support-internal-sf-ps-writer/references/` (1): `subagent-guide.md`.
     4. `skills/core/support-local-codebase-search/references/` (6): `evidence-boundaries.md`, `examples.md`, `input-contract.md`, `output-contract.md`, `search-strategy.md`, `subagent-guide.md`.
     5. `skills/core/support-public-sf-response-writer/references/` (6): `evidence-classification.md`, `examples.md`, `formatting-and-limits.md`, `input-contract.md`, `output-contract.md`, `subagent-guide.md`.
     6. `skills/core/support-research-unifier/references/` (1): `troubleshooting.md`.
     7. `skills/core/support-technote-writer/references/` (6): `article-types-and-templates.md`, `evidence-and-reproducibility.md`, `examples.md`, `input-contract.md`, `output-contract.md`, `subagent-guide.md`.
     8. `skills/core/support-web-knowledge-search/references/` (2): `examples.md`, `subagent-guide.md`.
     9. `skills/specialized/qradar-thread-dump-investigator/references/` (1): `subagent-guide.md`.
   - **Strict Additive Change Rule:** Insert the `## Contents` block and `---` separator only. Do not modify, reword, or reformat any existing line, heading, table, code block, or example. Do not rename headings. Generate anchors strictly matching existing headings. **One recorded exception (`DEC-15-03`):** the unresolved entry `#hand-off-digest-1` in the already compliant `skills/core/support-research-unifier/references/examples.md` is corrected to `#hand-off-digest`; the prompt requires deviations in the 23 compliant files to be listed and fixed.
   - **Governance & Verification:** Activate `skill-creator` before editing any managed skill directory (Rule D-08, Constitution §7.5). Preserve all subagent-guide `description` blocks and canonical opener lines intact to guarantee zero regression on CI opener checks (`scripts/ci-validate-openers.sh`). Leave all `SKILL.md` line counts unchanged.

4. **Goal 4 — Generic Mode Template Enhancement (Additive-Only):**
   Enhance `templates/modes/mode-template.yaml` by incorporating proven operational patterns abstracted from `external-references/sdd-workflower.yaml`.
   - **Strict Additive-Only Rules:** Zero baseline lines deleted, modified, reordered, renumbered, or re-indented. All 734 baseline lines (and 733 newline characters) remain as an ordered subsequence (same order, not necessarily contiguous) of the file and of each parsed scalar; both the raw check (`git diff --numstat`, zero deletions) and the parsed check must pass. Because `whenToUse` and `customInstructions` are folded `>-` scalars, new text next to a same-indent baseline line is separated from it by one blank line. The final line `- mode` remains unmodified with no trailing newline.
   - **Generic Abstractions with `{{PLACEHOLDER}}` Tokens:**
     - Confirmation gates pattern (`{{CONFIRMATION_PROMPT}}`, gate handling).
     - Subagent delegation operational model and mandatory subagent delegation rules.
     - Standard subagent opener rules for spawned tasks.
     - Timestamp command acquisition rule (`date +%Y-%m-%d`, never guess dates).
     - Agent persona inventory block mirroring the skill inventory.
     - Numbered orchestrator operating rules (context discovery, todo tracking, parallel subagents, commit safety).
     - Neutral structured-workflow skeleton and example skeleton.
   - **Mandatory Subagent Mode Placement:**
     - (a) Authoritative block `SUBAGENT DELEGATION — MANDATORY` added to `roleDefinition`.
     - (b) Appended items 21+ in `CRITICAL RULES`.
     - (c) Appended step 5 bullet in `WORKFLOW PATTERN`.
     - (d) Added item in `PARENT MODE ROLE` and qualification on direct execution.
     - (e) Clause appended to closing `Remember` section.
     - (f) Top-of-file comment block above line 1 specifying that the `subagent` tool group is mandatory.
   - **Scope & Governance:** Create `templates/modes/mode-template.yaml.doc.md` documenting provenance and additions. Update `templates/modes/README.md`. Retain `modes/support-troubleshooter.yaml` as an empty placeholder (deferred). `external-references/sdd-workflower.yaml` remains read-only frozen history.

5. **Release v1.14.0 Publication** (not a fifth goal; the prompt defines four goals, and this item
   describes the release that carries them):
   Execute full validation, sync version `1.14.0` across all 9 skills via `scripts/sync-skill-versions.sh`, prepare release notes, and publish Git tag `v1.14.0` and GitHub Enterprise release.

---

### Deliverables

The Work type column categorizes authoring, governance, validation, documentation, and release work.

| Deliverable | Workstream | Goal | Work type |
|------------|-----------|------|-----------|
| Initial `contents_audit` and old-path inventory re-run, with the nine-skill matrix | A | T15-01 | validation |
| Interim structural documentation update shipped with first template PR (`docs/ARCHITECTURE.md`, `templates/skills/README.md`) | A | T15-02 | documentation |
| Final-pass structural documentation check across all repository docs | A | T15-03 | documentation |
| Maintainer decisions D1 to D13 resolved | B | T15-04 | governance |
| `specs/decisions.md` updated with `DEC-15-01` to `DEC-15-13`, prefix table, and index rows | B | T15-05 | governance |
| `specs/risk-register.md` updated with `RSK-P15-*` risks and ID convention paragraph | B | T15-06 | governance |
| Mode template enhancement plan and baseline metrics recorded | C | T15-07 | governance |
| `templates/modes/mode-template.yaml` enhanced by additions only with generic abstractions and mandatory subagent rules | C | T15-08 | authoring |
| `templates/modes/mode-template.yaml.doc.md` created with provenance, line mappings, and token index | C | T15-09 | documentation |
| `templates/modes/README.md` updated with revised token counts, line counts, and maintenance policy | C | T15-10 | documentation |
| Confirmation that every carrying PR and the pre-tag gates are merged to `main` before release preparation | D | T15-11 | release |
| `VERSION` updated to `1.14.0`; `scripts/sync-skill-versions.sh` executed across all 9 skills | D | T15-12 | release |
| `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` `[v1.14.0]` entry drafted | D | T15-13 | release |
| Pre-release audit and `scripts/release.sh --dry-run` rehearsal | D | T15-14 | release |
| Release PR opened with confirmation gate approvals | D | T15-15 | release |
| Release PR merged and annotated Git tag `v1.14.0` created | D | T15-16 | release |
| Remote tag pushed and GitHub Enterprise release `v1.14.0` published | D | T15-17 | release |
| Post-publication gates marked; Phase 15 status marked `✅ Complete` | D | T15-18 | release |
| `skills/core/support-atlassian-investigator/references/` (6 files) aligned with `## Contents` | E | T15-19 | authoring |
| `skills/core/support-ibm-knowledge-search/references/` (2 files) aligned with `## Contents` | E | T15-20 | authoring |
| `skills/core/support-internal-sf-ps-writer/references/` (1 file) aligned with `## Contents` | E | T15-21 | authoring |
| `skills/core/support-local-codebase-search/references/` (6 files) aligned with `## Contents` | E | T15-22 | authoring |
| `skills/core/support-public-sf-response-writer/references/` (6 files) aligned with `## Contents` | E | T15-23 | authoring |
| `skills/core/support-research-unifier/references/` (1 file) aligned with `## Contents`, plus the one-line anchor fix in `examples.md` | E | T15-24 | authoring |
| `skills/core/support-technote-writer/references/` (6 files) aligned with `## Contents` | E | T15-25 | authoring |
| `skills/core/support-web-knowledge-search/references/` (2 files) aligned with `## Contents` | E | T15-26 | authoring |
| `skills/specialized/qradar-thread-dump-investigator/references/` (1 file) aligned with `## Contents` | E | T15-27 | authoring |
| Reference files alignment cross-verification and zero-regression check across `skills/` | E | T15-28 | validation |
| 4 SKILL templates in `templates/skills/` updated with conditional mandatory subagents | F | T15-29 | authoring |
| Supporting template guidance and quality checklists updated (`README.md`, `skill-quality-checklist.md` and `.doc.md`); `install-test-report.md.template` inspected and unchanged | F | T15-30 | authoring |
| 4 reference templates in `templates/skills/references/` updated with `## Contents` + `file-output.md` verified | F | T15-31 | authoring |
| Skill template dry runs (false/true variants) and validation check | F | T15-32 | validation |
| Skill script validation (`validate-skill.sh`) on all 9 skills + CI opener/persona validators | G | T15-33 | validation |
| `contents_audit` executed across `skills/` and `templates/skills/references/` (`files=59 non-compliant=0`) | G | T15-34 | validation |
| Template grep checks for Goal 1 rules and subagent-guide row validation | G | T15-35 | validation |
| Mode template YAML parsing with dummy tokens, structure checks, and SDD token absence scan | G | T15-36 | validation |
| Quality checklist regression across all 9 skills (with unifier opt-out recorded) | G | T15-37 | validation |
| Mode template additive-only verification (`git diff --numstat`), installer dry run, and frozen-history boundary check | G | T15-38 | validation |
| Pre-tag gates `V15-01` to `V15-21` of the Validation Gate Matrix recorded in `specs/validation.md`, marked only after execution | G | T15-39 | validation |

---

### Workstream A — Architecture and Structural Documentation Updates

#### Purpose

Make every structural document that describes the skill templates, the reference-file templates, or the mode template state the Phase 15 rules, and confirm (not assume) that no count, layout, or governance document changes. The documentation ships with the first template change as an interim update and is checked again after all authoring is finished (Phase 14 lesson: interim update with the first change, then a final pass). It is part of the same PR as the structural change it describes (`AGENTS.md` update policy, rules D-01 and D-02).

#### Scope

- **Re-run the inventories at implementation start (T15-01)** and record the full results as the scope of the phase:
  - The Contents audit command (documented, tracked files, run from the repository root) over `skills/*/*/references/` and `templates/skills/references/`: for every file, whether a `## Contents` section exists outside code fences, whether every `##` heading after it has one entry, whether every entry resolves to a heading, and whether the section precedes the first other `##` heading. Baseline expectation: 54 reference files under `skills/`, 23 carrying the section (22 fully compliant and one deviation, `support-research-unifier/references/examples.md`), 31 not; five reference templates, one (`file-output.md`) with the section; summary `files=59 non-compliant=36`.
  - The repository-wide "subagents are optional" search (tracked files, excluding `specs/phases/`, `phase-planning-prompts/`, and `external-references/`) for `uses_subagents: false`, `runs entirely in the main context`, `if uses_subagents`, `Required if`, `Optional` (in `templates/skills/README.md`), `do it inline`, and `if the skill delegates`. Each hit is classified as template (change), skill (unchanged, includes `support-research-unifier`), tooling (unchanged), or history (unchanged). Hits found at planning time: template (change) — the four `SKILL*.md` files and their `.doc.md` files (`SKILL.md.doc.md` lines 31, 60 to 68, and 96; the core, specialized, and minimal `.doc.md` "uses_subagents consistency" sections), `templates/skills/skill-quality-checklist.md` line 43 and its `.doc.md` line 38, `templates/skills/README.md` line 37 (minimal-tier "Optional" cell), and `templates/skills/references/subagent-guide.md` lines 76 to 77, 144 to 145, and 189 to 190 ("do it inline" / "read inline"); template (keep) — `references/subagent-guide.md` line 134 ("write the missing file inline", a reported failure fallback), `references/subagent-guide.md.doc.md` line 12 and `skill-quality-checklist.md.doc.md` line 10 (already conditional), `SKILL.md.doc.md` lines 126 to 128 (frontmatter fields), the other "Optional" cells of the README tier table (about other files), and the `Every companion is optional` sentences of `companion-skills.md` and `cross-skill-map.md` (about companion skills, not subagents); tooling — `scripts/validate-skill.sh` checks 9 and the `uses_subagents` read (unchanged, see D8); skill or history — `AGENTS.md` line 33, `skills/AGENTS.md` lines 89 and 90, `docs/ARCHITECTURE.md` lines 17 and 203, `CHANGELOG.md` line 64, `specs/decisions.md`, `specs/plan.md`, `specs/risk-register.md`.
  - Installer and script check: `install.sh`, `install.ps1`, and `scripts/*` are read again to confirm that none installs, copies, or reads `templates/` (the planning search for `templates` in `install.sh`, `install.ps1`, and `scripts/` found no hit) and that no script rejects a Contents section.
  - The SKILL.md template line counts at baseline (`SKILL.md` 212, `SKILL.core.md` 185, `SKILL.specialized.md` 195, `SKILL.minimal.md` 77) and the count of `skills/*/SKILL.md` files (9), recorded as the reference for the "no SKILL.md changes" check.
- **`docs/ARCHITECTURE.md`** (anchor by text, not by line number; line numbers are baseline hints): the `templates/` tree near lines 117 to 140. The `mode-template.yaml` comment (line 120, "Generic orchestrator mode template ({{PLACEHOLDER}} tokens)") is updated only if it no longer describes the enhanced file. A `mode-template.yaml.doc.md` entry is added under `templates/modes/` if decision D9 adds the provenance file (recommended: yes). The tree heading comment on line 117 ("Structural templates for skills") is reviewed because the tree also holds mode templates. Reference-template entries gain no new file; their `.doc.md` entries already exist.
- **`templates/skills/README.md`** (anchor by table row): the `references/subagent-guide.md` row of the tier table (line 37: "Required if `uses_subagents: true` / Required if `uses_subagents: true` / Optional") is changed so that the minimal-tier cell no longer implies that subagent delegation is optional for a skill that sets the flag to `true` and agrees with the minimal-variant rule of D6 (a skill with delegatable work switches to a variant that carries the section); the tier legend (lines 42 to 46) keeps its definitions and the other "Optional" cells stay; the rule that every reference file carries a `## Contents` section is stated once in the reference-file table. The exact sentence is fixed by the decisions DEC-15-01, DEC-15-02, and the standard of D7, and is reused verbatim in Workstream F so the standard does not drift between files.
- **`templates/modes/README.md`** is owned by Workstream C (T15-10) because the statements that become untrue are bound to the enhancement. Workstream A only confirms in T15-03 that the README, `docs/ARCHITECTURE.md`, and the `.doc.md` file agree on file lists, token count, and line count.
- **`README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`**: read and confirmed by `grep`; edited only if the T15-01 search finds a statement that changes. The existing statements that the unifier is the only skill with `uses_subagents: false` (`AGENTS.md` line 33, `skills/AGENTS.md` lines 89 and 90) stay true and are not edited. No skill, persona, or top-level entry point is added or removed, so no count changes (nine skills: eight core and one specialized; eight personas: seven core and one specialized). T15-03 confirms the counts with `find`.
- **`specs/constitution.md`**: confirmed unchanged. Section 2.1 lists `templates/` only as a folder, no constitution line calls subagents optional, and no managed list changes. If T15-01 finds a contradicting line, the plan routes a `docs(specs):` amendment through maintainer approval (rule D-21, section 9) and records the next constitution version and the section 9.3 history row. Expectation at planning time: no amendment.
- **Specs tracking files** (`specs/plan.md`, `specs/tasks.md`, `specs/validation.md`, `specs/decisions.md`, `specs/risk-register.md`) are updated by the workstreams that own them; T15-03 confirms with `git diff --stat` that only the planned files changed.
- **Frozen history** (`phase-planning-prompts/`, `specs/phases/`, `external-references/`): not edited. `phase-planning-prompts/phase-15-prompt.md` is the only new file in these locations; the frozen-history check uses baseline `7c2a62a` (the commit before the prompt was added), so it lists exactly that one `A` entry (see "Why two baselines exist" in the Frozen-history exception).
- **Not in scope:** skill `SKILL.md` files, reference files in `skills/`, templates (owned by Workstreams C and F), personas, scripts, and installers.

#### Dependencies

- T15-01 has no prerequisites (read-only). Its results feed T15-04 (decisions D1 to D13 are confirmed against the real inventory) and T15-05 (the supersession scope of D13).
- T15-02 (interim update) depends on T15-05 (decisions recorded) only. It ships as the closing step of the FIRST template PR (whichever of T15-29 and T15-31 merges first), so the documents describe files that exist in that PR. The other template task re-checks the documents before its own merge, and T15-03 verifies both. T15-29 and T15-31 do not depend on T15-02, and T15-03 depends on T15-02, so there is no cycle.
- T15-03 (final pass) depends on T15-02, T15-10 (mode template README), T15-28 (reference-file alignment verified), T15-29, T15-30, and T15-31 (template changes), and verifies the documents against both template PRs.
- Workstream G (T15-35, T15-38) depends on T15-03.
- Decision D9 (whether `mode-template.yaml.doc.md` is added) must be resolved by T15-04 before T15-02 edits the architecture tree.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-01 | Re-run the planning inspections at implementation start and record the full results (the "subagents are optional" search covers `Optional`, `if uses_subagents`, `Required if`, and `do it inline`; `grep -n -i "uses_subagents" templates/skills/*.doc.md` with a change or keep decision per hit; the `specs/decisions.md` search for records that say subagents are optional, recording the exact list or "none"; `git rev-parse 895ca4d` and `git rev-parse 7c2a62a`): the `contents_audit` output over `skills/` and `templates/skills/references/` (expected 22 of 54 fully compliant under `skills/`, 23 carrying the section with one deviation, and one of five reference templates compliant; summary `files=59 non-compliant=36`); the "subagents are optional" search with every hit classified as template, skill, tooling, or history; the reads of `install.sh`, `install.ps1`, `scripts/*`, `scripts/tests/`, and `scripts/AGENTS.md` confirming that nothing reads `templates/` and nothing rejects a Contents section; the template SKILL.md line counts and the `skills/*/SKILL.md` count; the baseline commit, the mode template line count (734), newline count (733), SHA-256 (`23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`), distinct token count (99), and dummy-token YAML parse result; the nine-skill matrix of "Planning Inspection Findings" (`uses_subagents`, "Subagent Delegation" present with line range, bold Mandatory Rules row present, reference-file count, count lacking Contents), including the finding that seven skills carry the bold row and `support-internal-sf-ps-writer` has a plain row. Read-only; result feeds T15-04 and T15-05 | — | Parallel with T15-04 |
| T15-02 | Interim structural update shipped with the first template change: update `docs/ARCHITECTURE.md` (the `templates/` tree comment and a `mode-template.yaml.doc.md` entry if D9 accepts it) and `templates/skills/README.md` (subagent-guide row and the Contents rule); `grep` every old statement first; confirm `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, and `docs/INSTALL.md` need no edit. It is the closing step of the FIRST template PR (whichever of T15-29 and T15-31 merges first), so the documents describe files that exist in that PR; the other template task re-checks the documents before its own merge, and T15-03 verifies both | T15-05 | Parallel with T15-08 |
| T15-03 | Final pass after all authoring: re-run the "subagents are optional" search and the Contents audit over the documents; confirm that no count changed (`find skills -name SKILL.md \| wc -l` equals 9; `find agent_personas -name '*.md' -not -name AGENTS.md \| wc -l` equals 8); confirm the token count, line count, and file list stated in `templates/modes/README.md`, `docs/ARCHITECTURE.md`, and `mode-template.yaml.doc.md` agree with the file; confirm that `specs/constitution.md` is unchanged (or the approved amendment is merged); confirm with `git diff --stat <merge-base>` (the merge base with `main`, not `895ca4d`, because other workstreams merge independently) that only the planned documents changed in this workstream | T15-02, T15-10, T15-28, T15-29, T15-30, T15-31 | No |

#### Expected Deliverables

- Recorded T15-01 inventories (Contents audit, subagent-optional hit list with classification, script and installer confirmation, baseline hashes and counts, nine-skill matrix), each labelled as re-run.
- `docs/ARCHITECTURE.md` and `templates/skills/README.md` updated to the Phase 15 template state, in the same PR as the first template change.
- Recorded confirmation that `specs/constitution.md`, `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`, `install.sh`, `install.ps1`, and `scripts/*` need no edit (or an approved amendment).
- Recorded confirmation that no skill, persona, or entry point count changed.
- Final-pass report listing every document that changed in Phase 15 and every document that was checked and left unchanged.

#### Acceptance Criteria

- [x] T15-01 records the Contents audit result for every file under `skills/*/*/references/` and `templates/skills/references/`, with the confirmed list of 31 non-compliant skill reference files (or the confirmed difference from the baseline expectation).
- [x] T15-01 records every "subagents are optional" hit with a classification, and the set of template hits equals the file list planned in Workstream F.
- [x] T15-01 records that `install.sh`, `install.ps1`, and every script in `scripts/` neither install nor read `templates/` and do not reject a Contents section.
- [x] `docs/ARCHITECTURE.md` describes the `templates/modes/` contents as they exist after Phase 15 (including `mode-template.yaml.doc.md` if D9 accepts it) and names no removed or renamed file.
- [x] `templates/skills/README.md` no longer implies that subagent delegation is optional for a skill that sets `uses_subagents: true`, and states the `## Contents` rule once in the reference-file table.
- [x] The skill and persona counts are unchanged (nine skills, eight personas).
- [x] `specs/constitution.md` is unchanged, or an amendment is merged through a `docs(specs):` PR with maintainer approval and a recorded version and section 9.3 history row.
- [x] No file under `phase-planning-prompts/`, `specs/phases/`, or `external-references/` is modified or deleted against baseline `7c2a62a`; `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` prints only `A	phase-planning-prompts/phase-15-prompt.md`.
- [x] Every remaining "subagents are optional" or `uses_subagents: false` mention in a tracked file is in the expected-exception list (skills, `scripts/validate-skill.sh`, `CHANGELOG.md` history, `specs/decisions.md`, `specs/plan.md`, `specs/risk-register.md`, and the `AGENTS.md` and `ARCHITECTURE.md` statements about the unifier).
- [x] The token count, line count, and file list in `templates/modes/README.md`, `docs/ARCHITECTURE.md`, and `mode-template.yaml.doc.md` agree with the enhanced file.

#### Validation Steps

1. Contents audit (`contents_audit`, defined once in "Planning Inspection Findings"; Workstream G cites it): before the first edit it prints `files=59 non-compliant=36` (31 missing skill files, one deviation, four reference templates); after T15-03 it prints `non-compliant=0`. Use the bracket form for any gate row text (for example `✅ PAS[S]`) so no row matches its own evidence command.
2. `git grep -n -E "uses_subagents: false|runs entirely in the main context|if .?uses_subagents|Required if" -- . ':!specs/phases' ':!phase-planning-prompts' ':!external-references' ':!skills/*/*/SKILL.md'` — every hit is in the expected-exception list or in a file edited by Workstream F.
3. `grep -n "Optional" templates/skills/README.md` — the `references/subagent-guide.md` row no longer shows `Optional` for a skill that should delegate (the other `Optional` cells stay).
4. `grep -n "mode-template" docs/ARCHITECTURE.md templates/modes/README.md` — file names agree with `ls templates/modes/`.
5. `find skills -name SKILL.md | wc -l` — `9`; `find agent_personas -name '*.md' -not -name AGENTS.md | wc -l` — `8`.
6. `git diff --stat 895ca4d -- specs/constitution.md README.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md docs/INSTALL.md install.sh install.ps1 scripts` — empty, unless an approved amendment or a documented edit exists.
7. `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` — no `M` or `D` entries; exactly the single `A` entry for `phase-planning-prompts/phase-15-prompt.md` (baseline `7c2a62a` is the commit before the prompt was added).
8. `git diff --stat <merge-base>` (the merge base with `main`, not `895ca4d`, because other workstreams merge independently) — only the planned documents appear for this workstream.

#### Documentation Updates

- This workstream is the documentation update. Rules D-01 and D-02 require `docs/ARCHITECTURE.md` to be reviewed in the same PR as the structural change.
- `specs/tasks.md` receives the status of T15-01 to T15-03; `specs/validation.md` receives the Phase 15 gate rows that cite these checks (gate rows are marked only after execution and are labelled "cited" or "re-run").
- The phase notes record the Phase 14 lesson applied here (interim update with the first change, then a final pass).
- The nine-skill matrix of "Planning Inspection Findings" is the T15-01 deliverable template.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| A document that calls subagents optional or describes the old template state is missed | Medium | Medium | The search covers every tracked file outside frozen history (including `Optional`, `do it inline`, and `if the skill delegates`); it runs at T15-01 and again at T15-03 |
| The architecture and README text ship ahead of the templates and name files that do not exist | Medium | Low | T15-02 depends on T15-05 and is the closing step of the first template PR (T15-29 or T15-31, whichever merges first); the other template task re-checks the documents before its own merge, and T15-03 verifies both |
| The Contents rule is worded differently in the README, the `.doc.md` files, the checklist, and the templates | Medium | Medium | One standard sentence is fixed by D7 and reused verbatim; T15-03 compares the wording across files |
| The Contents audit command matches its own gate row or the `## Contents` heading inside a code fence | Medium | Medium | The command anchors to line starts, ignores fenced blocks, and gate rows use the bracket form |
| A needless constitution amendment is started | Low | Medium | An amendment needs a contradicting line and maintainer approval; none is expected |
| Frozen-history check is run against the wrong baseline and prints nothing (against `895ca4d`) or flags the new prompt file | Low | Low | The check uses baseline `7c2a62a` and expects exactly `A	phase-planning-prompts/phase-15-prompt.md`; the two-baseline rule is stated once in the Frozen-history exception |

#### Expected Affected Files or File Groups

```text
docs/ARCHITECTURE.md                         (templates tree comment; .doc.md entry if D9)
templates/skills/README.md                   (subagent-guide row; Contents rule)
README.md, AGENTS.md, skills/AGENTS.md,
agent_personas/AGENTS.md, docs/INSTALL.md    (read-only unless the T15-01 search finds a hit)
specs/constitution.md                        (read-only unless an amendment is approved)
install.sh, install.ps1, scripts/*           (read-only)
specs/plan.md, specs/tasks.md,
specs/validation.md                          (tracking updates)
```

**Release blocker:** Yes.

---

### Workstream B — Decision Records and Maintainer Decisions

#### Purpose

Resolve the open maintainer decisions D6 to D13 before implementation, record D1 to D13 in `specs/decisions.md` as `DEC-15-01` to `DEC-15-13`, add the `RSK-P15-*` risks to the risk register, and settle how earlier statements that subagents are optional are handled. D1 to D5 are already resolved by the maintainer and are recorded, not asked.

#### Scope

- **`specs/decisions.md`:** add a `DEC-15-##` row to the ID prefix table ("Phase 15 decisions D1 to D13, numbered as in `plan.md`; `DEC-15-01` to `DEC-15-13` are recorded by T15-05") and one row per decision to the Decision Index. The planning inspection found `DEC-11-##` to `DEC-14-##` and no `DEC-15-##`, so the prefix is new and does not reuse an existing one; T15-05 re-confirms against the file. Each record uses the existing DEC format (status, rationale, alternatives, approval, related documents).
- **Records and their content (numbering follows D1 to D13):**
  - `DEC-15-01` (D1): subagent delegation is a mandatory rule in the skill templates, conditional on `uses_subagents: true`. Records scope (four SKILL templates, their `.doc.md` files, README, checklist, `subagent-guide.md`), the wording elements taken from `skills/core/support-technote-writer/SKILL.md` (Mandatory Rules row, line 94; `## Subagent Delegation`, lines 326 to 338) and `skills/specialized/qradar-thread-dump-investigator/SKILL.md` (row, line 142; section, lines 109 to 133), and the opt-out path with `support-research-unifier` as the precedent.
  - `DEC-15-02` (D2): every reference template and every skills reference file carries a `## Contents` section (the standard of D7 is recorded in `DEC-15-07`).
  - `DEC-15-03` (D3): Goal 3 covers every non-compliant reference file in `skills/`, no sampling; records the confirmed list from T15-01 and the one deviation fix in an already compliant file (`support-research-unifier/references/examples.md`, `#hand-off-digest-1` to `#hand-off-digest`) as an explicit exception to "additions only", as the prompt requires deviations in the 23 compliant files to be listed and fixed.
  - `DEC-15-04` (D4): `templates/modes/mode-template.yaml` is enhanced by additions only and carries the mandatory-subagent wording; records the additive-only rule.
  - `DEC-15-05` (D5): `uses_subagents: false` stays as the frontmatter default in all four SKILL templates; the body states the conditional rule (the `## Subagent Delegation` section and the bold Mandatory Rules row when the flag is `true`).
  - `DEC-15-06` (D6): placement and wording of the delegation section and the Mandatory Rules row in the SKILL templates (recommended: majority position observed in the nine skills, placeholders for persona and delegated work, failure-fallback paragraph included in full), the form of the conditional wording (a pre-written block inside the conditional comment versus a pre-written visible section), and the projected sizes (about 259, 232, and 242 lines for the base, core, and specialized templates as shipped, from 212, 185, and 195, and about 77 to 85 lines for `SKILL.minimal.md`, which carries no pre-written row or section; the largest live skill is 401 lines; cap 500). The form chosen is two pre-written conditional comment blocks per base, core, and specialized template (the bold row in the Mandatory Rules table area; the `## Subagent Delegation` section before `## Companion Skills`), and the author rule that for `false` the blocks and their comments are deleted entirely (check 9 of `validate-skill.sh`). It also records that seven skills carry the bold row (at the `SKILL.md` lines of the nine-skill matrix) and `support-internal-sf-ps-writer` has a plain row at line 67.
  - `DEC-15-07` (D7): the Contents standard (heading `## Contents`; placement after the intro and after the intro's own `---` where one exists, before the first other `##` heading, ending with exactly one `---`; `##` entries required, `###` optional; GitHub slug anchors with `-1` suffix for duplicates, underscores kept, em-dash headings giving a double hyphen; placeholder-heading treatment and regeneration in `subagent-guide.md` and `troubleshooting.md`; no exemption; recommended answers apply).
  - `DEC-15-08` (D8): enforcement through the quality-checklist checkbox; no script or CI change in Phase 15; the audit command is the interim evidence; a script check is recorded as future work.
  - `DEC-15-09` (D9): `templates/modes/mode-template.yaml.doc.md` is added; `templates/modes/README.md` changes (the retained-unchanged, no-provenance, and maintenance-policy statements).
  - `DEC-15-10` (D10): disposition of each of the seven candidate abstractions (add, add reduced, or skip), token names, insertion points between named baseline lines, and the projected size (baseline 734 lines; recommended: add all seven; skip the review, documentation-search, and knowledge-capture workflows the baseline already has).
  - `DEC-15-11` (D11): placement of the mandatory-subagent wording (recommended: authoritative `SUBAGENT DELEGATION — MANDATORY` block in `roleDefinition`, plus CRITICAL RULES items 21 and up, a bullet at the end of WORKFLOW PATTERN step 5, a PARENT MODE ROLE item with a qualifying sentence after the "Direct execution is allowed only when" list, a comment header on the `subagent` group, and one clause after the closing reminder) and the scoped exception for simple reads.
  - `DEC-15-12` (D12): version bump MINOR, `1.13.0` to `1.14.0`, with the rationale that no skill behavior changes but templates, the reference-file structure, and the template set change (constitution section 8.1 does not list the case exactly).
  - `DEC-15-13` (D13): handling of earlier statements that subagents are optional in templates and decision records. The planning search of `specs/decisions.md` examined `DEC-G06` (`uses_subagents` enrichment scheduled for a later phase), `DEC-J04`, `DEC-R04`, and `DEC-T04` (the `uses_subagents: true` records); none says that subagents are optional in the templates, so the planning result is that no record is affected. `decisions.md` has no "Phase 03 template decisions" record (Phase 03 content lives in the frozen `specs/phases/phase-03/`, which is never edited). T15-01 re-runs the search and T15-05 records the exact list found (possibly none); the recommendation for any record found is a status line only, text unchanged.
- **D13 and the Phase 14 precedent:** `DEC-14-09` rejected "Superseded in part" status lines on `DEC-12-09` to uphold strict immutability of the register. D13 is therefore a real maintainer choice, not a formality: T15-04 presents the precedent and the recommendation together. If the maintainer accepts status lines, T15-05 adds them under a separate `docs(specs):` PR with maintainer approval (rule D-21) and the diff check proves that only status lines and index text were added. If the maintainer follows `DEC-14-09`, no earlier record is touched and `DEC-15-01` carries the supersession statement.
- **Records confirmed as extended, not reopened:** `DEC-11-02` item 5 (the mandatory subagent delegation rule; inline analysis only as the reported failure fallback) and `DEC-C01` (the Phase 06 record whose Consequences state "T06-05 and T06-06 must implement the mandatory subagent delegation rule"; `DEC-11-01` is the thread-dump analyst rename and is not the rule), `DEC-12-02` (the unifier uses no subagents, no persona), `DEC-14-03` and `DEC-14-11` (file-output reference and shared template), and the `DEC-P09` provisions on `external-references/` and templates.
- **`specs/risk-register.md`:** add the Phase 15 risk detail section with `RSK-P15-<letter><nn>` IDs (the letter is the owning workstream) from "Known Risks for Phase 15", and extend the ID Convention paragraph with the sentence "Phase 15 risks use the prefix `RSK-P15-<letter><nn>`".
- No new dependency is introduced (a throwaway venv with `pyyaml` follows constitution section 3.3), so no dependency record under section 3.4 is needed.
- **Not in scope:** constitution amendments (Workstream A confirms none), changes to any decision other than an optional status line, and rewriting any earlier decision text.

#### Dependencies

- T15-04 has no prerequisites except the T15-01 inventories that it cites (the two tasks run in parallel; T15-04 questions that depend on inventory results wait for them).
- T15-05 depends on T15-01 (confirmed inventories) and T15-04 (maintainer answers).
- T15-06 depends on T15-04.
- Workstreams C, E, and F depend on T15-05 (Workstream E also depends on T15-31); T15-02 depends on T15-05.
- If D13 is accepted, the status-line PR is part of T15-05 and depends on the `DEC-15-13` record being written first.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-04 | Present the open decisions D6 to D13 to the maintainer through `ask_followup_question`: the first question offers "accept all recommendations, list exceptions", and only the listed exceptions are then asked one per turn; present D13 together with the `DEC-14-09` precedent and D10 and D11 with the insertion-point table; D1 to D5 are confirmed, not asked, except the D3 sub-question, which is always asked: "Keep the one-line anchor fix in `support-research-unifier/references/examples.md`? The prompt's Goal 3 says deviations are 'listed and fixed' but its Non-Goals say 'no link repair'. Options: fix (recommended) or record as follow-up." The recorded default is "fix" only if the maintainer answers so; with "follow-up" the sections listed in the D3 row (T15-24, Workstream E scope and acceptance, V15-07, V15-08, the T15-13 release notes, and the Non-Goals exception bullet) change before implementation; record the answers as given, with the date taken from `date +%Y-%m-%d` | — | Parallel with T15-01 |
| T15-05 | Record `DEC-15-01` to `DEC-15-13` in `specs/decisions.md` with the prefix-table row and the Decision Index rows; each entry has status, rationale, alternatives, and approval; `DEC-15-03` carries the confirmed list of reference files, `DEC-15-10` the abstraction dispositions, `DEC-15-11` the placement list, `DEC-15-13` the exact list of records that receive a status line (possibly none); if D13 accepts status lines, ship them in a separate `docs(specs):` PR with maintainer approval and verify that only status lines and index text were added | T15-01, T15-04 | Parallel with T15-06 |
| T15-06 | Add the `RSK-P15-*` risks to `specs/risk-register.md` from "Known Risks for Phase 15" (50 rows, so 50 IDs `RSK-P15-<letter><nn>`; detail section, summary table row per risk, owning task) and extend the ID Convention paragraph with the Phase 15 prefix | T15-04 | Parallel with T15-05 |

#### Expected Deliverables

- Thirteen decision records `DEC-15-01` to `DEC-15-13` with the prefix-table row and Decision Index rows.
- The Phase 15 risk entries `RSK-P15-*` and the extended ID Convention paragraph.
- A recorded D13 outcome: either status lines on the named earlier records (text unchanged) or an explicit statement that no earlier record is touched.
- A recorded maintainer-answer log for D6 to D13 (answers as given, date from the command).

#### Acceptance Criteria

- [x] `grep -c "^## DEC-15-" specs/decisions.md` equals 13.
- [x] The prefix table and the Decision Index include `DEC-15-##`; `DEC-15-01` records the mandatory-subagent template rule, `DEC-15-07` the Contents standard, and `DEC-15-10` and `DEC-15-11` the mode template design and the placement of the mandatory wording.
- [x] `DEC-15-05` states that `uses_subagents: false` stays the frontmatter default and names `support-research-unifier` as the recorded opt-out precedent.
- [x] `DEC-15-11` states the scoped exception for simple reads and the rule that the `subagent` group must not be removed.
- [x] `DEC-15-12` records the MINOR bump `1.13.0` to `1.14.0` with the section 8.1 rationale.
- [x] `DEC-15-13` records the D13 outcome. If status lines were accepted, each affected earlier record carries only the added status line and its index text; every other line of every earlier decision is unchanged.
- [x] `DEC-11-02` (item 5), `DEC-C01`, `DEC-12-02`, `DEC-14-03`, `DEC-14-11`, and `DEC-P09` are unchanged and recorded as extended, not reopened.
- [x] Every Phase 15 risk is in the risk register with a `RSK-P15-<letter><nn>` ID, an owning task, a status, and a mitigation; the ID Convention paragraph names the Phase 15 prefix.
- [x] Every decision records the maintainer's actual answer from T15-04, not an assumed one.

#### Validation Steps

1. `grep -c "^## DEC-15-" specs/decisions.md` — `13`.
2. `grep -n "DEC-15-##" specs/decisions.md` — prefix row present, and not equal to any existing prefix row.
3. `grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md` — exactly `50`, the number of rows in "Known Risks for Phase 15" (anchored to the line start; recount the rows if that table changes).
4. `grep -n "Phase 15 risks use the prefix" specs/risk-register.md` — one hit.
5. `git diff 895ca4d -- specs/decisions.md` — hunks are the new `DEC-15-##` records, the prefix row, the index rows, and, if D13 accepts them, the added status lines only; no removed line (`git diff --numstat 895ca4d -- specs/decisions.md` reports zero deletions).
6. `git diff --numstat 895ca4d -- specs/risk-register.md` — the only changed existing line is the last line of the ID Convention paragraph that gains the Phase 15 sentence; all other changes are additions.
7. `git diff --name-status 7c2a62a -- specs/phases phase-planning-prompts external-references` — only `A	phase-planning-prompts/phase-15-prompt.md` (baseline `7c2a62a`, the commit before the prompt was added; against `895ca4d` the output would be empty).

#### Documentation Updates

- `specs/decisions.md` and `specs/risk-register.md` are the deliverables of this workstream.
- `specs/plan.md` Cross-Phase Decisions table cites the new records (done by the plan itself); `specs/tasks.md` records the status of T15-04 to T15-06; `specs/validation.md` cites the checks above.
- The phase notes record the maintainer answers that deviated from a recommendation, if any.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Decisions are left open when authoring starts | Medium | High | T15-05 is a prerequisite of Workstreams C, E, and F and of T15-02; no authoring task starts before it is merged |
| A decision is recorded without the maintainer's actual choice | Low | High | Record only the answers captured in T15-04; the first question is "accept all recommendations, list exceptions" |
| An earlier record is rewritten instead of marked, or D13 contradicts `DEC-14-09` silently | Medium | Medium | D13 presents the `DEC-14-09` precedent; the diff check requires zero deletions; status lines only through a `docs(specs):` PR with maintainer approval |
| An existing `DEC` prefix is reused | Low | Medium | `DEC-15-##` confirmed absent from the prefix table at planning time and re-confirmed by T15-05 |
| `DEC-12-02` (the unifier uses no subagents) is read as contradicted by the new rule | Medium | High | `DEC-15-01` and `DEC-15-05` state the rule is conditional on `uses_subagents: true` and name the unifier as the opt-out precedent |
| Decision text drifts from the wording that Workstreams C and F actually implement | Medium | Medium | The wording elements, standard, and placement list are copied into the decisions once and cited by the implementing tasks; T15-35 compares template text against them |
| A risk is recorded without an owning task or mitigation | Low | Low | T15-06 takes the owner from the "Known Risks for Phase 15" table |

#### Expected Affected Files or File Groups

```text
specs/decisions.md      (DEC-15-01 to DEC-15-13; prefix row; index rows;
                         optional status lines on earlier records under D13)
specs/risk-register.md  (RSK-P15-* section; ID Convention sentence)
```

**Release blocker:** Yes.

---

### Workstream C — Mode Template Enhancement

#### Purpose

Enhance the existing generic mode template `templates/modes/mode-template.yaml` by additions only, with generic, tokenized abstractions of `external-references/sdd-workflower.yaml`, and add the mandatory-subagent wording in the best places found. After the change every baseline line is still present, unchanged, in the same order; the template stays generic and is still not the support-troubleshooter mode.

#### Scope

- **Baseline record (T15-07), re-verified by command:** `templates/modes/mode-template.yaml` has 734 lines, 733 newline characters (the final line `- mode` has no trailing newline), SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`, 99 distinct `{{...}}` tokens, seven keys (`slug`, `name`, `description`, `roleDefinition`, `whenToUse`, `customInstructions`, `groups`), and a `groups` list that already holds `read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, and `mode`. The `subagent` word occurs once in the baseline (in `groups`). The baseline parses as YAML after the tokens are replaced by dummy values (throwaway venv with `pyyaml`, deleted afterwards, constitution section 3.3).
- **Source (read-only):** `external-references/sdd-workflower.yaml` (646 lines): `roleDefinition` lines 9 to 140, `whenToUse` 142 to 179, `customInstructions` 181 to 633, `groups` 635 to 645. Never edited. Each source block receives a disposition: add as generic, add tokenized, already present in the template, or drop.
- **Abstractions (decision D10; recommended: add all seven; the plan table in T15-07 records add, add reduced, or skip, the token names, and the insertion point):**

  | # | Abstraction | Source lines | Disposition | Insertion point (baseline line hints; anchor by text) | Candidate tokens |
  |---|-------------|--------------|-------------|--------------------------------------------------------|------------------|
  | 1 | Confirmation gates | 22 to 41 | Add tokenized | Between baseline line 380 and the `📋 WORKFLOW PATTERN` heading at line 381, as a new `🔐` block closed by `====` | `{{CONFIRMATION_GATE_ACTIONS}}`, `{{CONFIRMATION_PROMPT}}`, `{{CONFIRMATION_YES_HANDLING}}`, `{{CONFIRMATION_NO_HANDLING}}`, `{{CONFIRMATION_EDIT_HANDLING}}` |
  | 2 | Subagent delegation operating rules (`spawn_subagent` versus `start_subtask`, the `general` name for build, test, and write work, the simple-read exception, the `uses_subagents` check) | 43 to 66 | Add tokenized; this block carries the mandatory wording for customInstructions | Same insertion region as item 1, after it | `{{GENERAL_SUBAGENT_NAME}}`, `{{SUBAGENT_DELEGATION_SCOPE}}` |
  | 3 | Subagent opener (first sentence of every `spawn_subagent` description) | 68 to 74 | Add tokenized | Directly after item 2 | `{{SUBAGENT_OPENER_SENTENCE}}` |
  | 4 | Timestamp rule (date from a command, never guessed) | 76 to 84 | Add generic (no token beyond the command example) | Directly after item 3 | `{{DATE_COMMAND}}` |
  | 5 | Agent persona inventory block mirroring the baseline Skill inventory | persona-inventory parts of 9 to 140 and 182 to 237 | Add tokenized, with `~/.bob/agents` and `$HOME\.bob\agents` replaced by tokens | Between the `====` at baseline line 296 (end of `AVAILABLE SKILLS FOR DELEGATION`) and the `🔌 AVAILABLE MCP SERVERS` heading at line 298 | `{{AVAILABLE_AGENT_PERSONAS}}`, `{{AGENT_PERSONAS_DIRECTORY}}`, `{{AGENT_PERSONA_NAME}}`, `{{AGENT_PERSONA_PURPOSE}}` |
  | 6 | Orchestrator operating rules (dynamic discovery of project context before work, todo tracking, parallel subagents for independent suites, never force-push, a final report with fixed fields, reading external rule files from a token directory) | 182 to 237 | Add tokenized, as a numbered list | Same insertion region as items 1 to 4, after item 4 | `{{RULES_DIRECTORY}}`, `{{FINAL_REPORT_FIELDS}}` |
  | 7 | One neutral structured-workflow skeleton and one neutral example skeleton (purpose, prerequisites, inputs, outputs, staged delegation, error recovery, completion criteria) | 357 to 629 | Add tokenized, reduced to two neutral skeletons | Between the `====` at baseline line 718 and the `Remember:` paragraph at line 720 | `{{WORKFLOW_NAME}}`, `{{WORKFLOW_PURPOSE}}`, `{{WORKFLOW_PREREQUISITES}}`, `{{WORKFLOW_INPUTS}}`, `{{WORKFLOW_OUTPUTS}}`, `{{WORKFLOW_STAGES}}`, `{{WORKFLOW_ERROR_RECOVERY}}`, `{{WORKFLOW_COMPLETION_CRITERIA}}`, `{{EXAMPLE_WORKFLOW_REQUEST}}` |

  Skipped because the baseline already covers them: the review workflow (`🔍 CODE AND CONFIGURATION REVIEW WORKFLOW`, baseline line 567), the documentation-search workflow (`📚 DOCUMENTATION SEARCH WORKFLOW`, line 598), and the knowledge-capture workflow (`🧠 KNOWLEDGE CAPTURE WORKFLOW`, line 620). Token names are candidates; T15-07 fixes them, checks that none collides with an existing baseline token, and records them in the `.doc.md` token list.
- **Disposition of every block of `external-references/sdd-workflower.yaml` (646 lines; T15-07 re-verifies the ranges and the baseline anchors, and the `.doc.md` file records the final table):**

  | Source range | Block | Disposition | Baseline counterpart or target |
  |--------------|-------|-------------|--------------------------------|
  | 9 to 140 | `roleDefinition` | Split below | `roleDefinition` (baseline line 8 `YOUR ROLE`) |
  | 14 | YOUR ROLE | Already present | Baseline `YOUR ROLE` (line 8) |
  | 22 to 41 | CONFIRMATION GATES | Add tokenized (abstraction 1) | New `🔐` block before the WORKFLOW PATTERN heading (line 381) |
  | 43 to 66 | SUBAGENT DELEGATION | Add tokenized (abstraction 2; carries the mandatory wording) | Same region, and block (a) in `roleDefinition` |
  | 68 to 74 | SUBAGENT OPENER | Add tokenized (abstraction 3) | After abstraction 2 |
  | 76 to 84 | TIMESTAMP RULE | Add generic (abstraction 4) | After abstraction 3 |
  | 86 to 93 | OPERATING MODEL | Already present | Baseline `OPERATING MODEL` (line 34) |
  | 95 to 113 | SDD LIFECYCLE SKILLS | Drop (SDD-specific skill names); the generic inventory form exists | Baseline `AVAILABLE SKILLS FOR DELEGATION` (line 255) |
  | 114 to 140 | SDD LIFECYCLE AGENT PERSONAS | Add tokenized as a generic persona inventory (abstraction 5); persona names dropped | Between line 296 and the MCP heading (line 298) |
  | 142 to 179 | `whenToUse` trigger lists | Drop (SDD-specific triggers); the baseline keeps its own `whenToUse` | Baseline `whenToUse` |
  | 182 to 237 | ORCHESTRATOR OPERATING RULES | Add tokenized (abstraction 6) | After abstraction 4 |
  | 241 to 282 | GENERAL REQUEST WORKFLOW | Already present | Baseline `WORKFLOW PATTERN` (line 381) |
  | 286 to 304 | CODE AND CONFIGURATION REVIEW WORKFLOW | Already present | Baseline line 567 |
  | 308 to 328 | DOCUMENTATION SEARCH WORKFLOW | Already present | Baseline line 598 |
  | 332 to 353 | KNOWLEDGE CAPTURE WORKFLOW | Already present | Baseline line 620 |
  | 357 to 505 | STRUCTURED SDD WORKFLOWS (five workflows, at 366, 389, 413, 456, and 484) | Drop the five SDD bodies; add one neutral skeleton (abstraction 7) | Baseline `SPEC-DRIVEN DEVELOPMENT WORKFLOW` (line 645) stays as is |
  | 509 to 627 | GENERIC COMPLETE FLOW EXAMPLES | Drop the five SDD examples; add one neutral example skeleton (abstraction 7) | Baseline `GENERIC COMPLETE FLOW` (line 685) |
  | 631 to 633 | Closing `Remember` paragraph | Already present in generic form; add the closing clause (e) | Baseline lines 720 to 722 |
  | 635 to 645 | `groups` | Already present, unchanged | Baseline `groups` (includes `subagent`) |

  Other baseline anchors that the insertions use: `PARENT MODE ROLE` (198), `MCP` (298), `INCIDENT MANAGEMENT` (494), `CRITICAL RULES` (660), and `TEAM CONFIGURATION` (41).
- **Not abstracted (SDD-specific, dropped with the reason recorded in the `.doc.md` file):** the `sdd-*`, `task-*`, `release-*`, git, and QA skill names; the SDD lifecycle persona names; the `specs/` file names; the task-id branch convention; the five SDD workflow bodies and their five examples; the `whenToUse` trigger lists. The template stays generic.
- **Mandatory-subagent wording (decision D11; recommended placement):**
  - (a) A new block `SUBAGENT DELEGATION — MANDATORY` in `roleDefinition`, between baseline line 40 (the blank line after the OPERATING MODEL list ending at line 39) and `**TEAM CONFIGURATION:**` at line 41. This is the authoritative block. It states: for every skill whose `uses_subagents` is `true`, the mode MUST ALWAYS OFFLOAD AND DELEGATE through `spawn_subagent` using the persona the skill names; inline work is prohibited when the input is valid and the persona is available; the parent thread asks questions, spawns subagents, verifies results, and merges; inline execution is allowed only as the reported failure fallback (persona not installed, or a subagent failed or returned a malformed result). The scoped exception stays inside this block: never spawn a subagent for simple file reads, searches, single-tool operations, or work that must be integrated into ongoing edits.
  - (b) CRITICAL RULES items 21 and up appended after baseline line 681 (item 20), continuing the numbering without renumbering.
  - (c) One added bullet at the end of step 5 "Delegate Execution" of the WORKFLOW PATTERN, after baseline line 413.
  - (d) One added item 11 after baseline line 211 (item 10 of PARENT MODE ROLE), and one sentence after baseline line 218 (the last bullet of "Direct execution is allowed only when") that makes direct execution subject to the mandatory block.
  - (e) One clause after the closing "Remember" paragraph, after baseline line 722.
  - (f) A comment header above line 1 stating that the `subagent` group is required and must not be removed.
  - The baseline bullet "Delegate execution tasks to specialized Skills" (line 12) stays; the new block carries the rule because the baseline cannot be edited.
- **Insertion rules (to make the additive-only rule checkable):** insert only between existing lines, at block boundaries (before or after a `====` separator line, or after the last item of a list); keep the six-space indentation of the block scalar so the YAML meaning is unchanged; use no tabs; continue numbered lists by appending the next number and never renumber; leave the final line `- mode` and its missing trailing newline exactly as they are and put nothing after it; comment lines that start with `#` may be inserted above line 1 for template notes. Baseline line numbers above are hints for the plan; the insertion anchors are the named text lines, re-verified by T15-07.
  - **Blank-line rule (folded scalars):** `whenToUse` and `customInstructions` are `>-` folded scalars, in which adjacent lines at the same indent fold into one parsed line (baseline CRITICAL RULES items 17 to 20 parse as ONE long line). An inserted line or block that sits next to a same-indent baseline line therefore must be separated from it by one blank line, on the side or sides that face baseline text, so that no baseline line is folded together with new text. The rule applies to: CRITICAL RULES items 21 and up (D11 b), the PARENT MODE ROLE item 11 and the sentence after the "Direct execution is allowed only when" list (D11 d), the step 5 bullet (D11 c), and the closing clause (D11 e). The planning simulation (see "Planning Inspection Findings") showed that the bullet of D11 c, being more indented than its neighbours, does not need the blank line; T15-07 records for every insertion point whether a blank line is needed after checking the neighbouring baseline lines. `roleDefinition` is a literal `|-` scalar and is not folded; block (a) there needs no blank line for the parse, but may carry one for readability.
  - **Both additive checks must pass:** the raw check (`git diff --numstat`, zero deletions) and the parsed check (every baseline line of `roleDefinition`, `whenToUse`, and `customInstructions` remains in the parsed scalar as an ordered subsequence — same order, not necessarily contiguous). The raw check alone passes even when an appended line is folded into a baseline line.
- **Template notes above line 1:** comment lines that state which new tokens to replace, which new blocks to keep, and that the `subagent` group must not be removed.
- **Known baseline defect (recorded, not repaired):** the `STEP 2` line of the SPEC-DRIVEN DEVELOPMENT WORKFLOW block (baseline line 654: `**STEP 2: Follow the .bob/rules/coding-style.md`) has no closing bold marker. The additive-only rule leaves it as it is; the defect is recorded as a follow-up in the `.doc.md` file and the phase notes, and new text works around it by adding text only.
- **Constraints on new content:** no absolute user path and no user name (use `{{AGENT_PERSONAS_DIRECTORY}}` and `{{RULES_DIRECTORY}}`); no PII; no string `rules-sdd-workflower`; no SDD-specific name (the allowed exception is the baseline stub that names spec-driven development); the enhanced template still parses as YAML after tokens are replaced by dummy values; no runtime dependency of one skill on another skill's reference file is introduced.
- **Projected size:** baseline 734 lines; the source blocks total roughly 300 lines before abstraction; planned addition roughly 250 to 300 lines, so the enhanced file is projected at roughly 980 to 1,040 lines (T15-07 records the final projection; T15-08 records the actual count).
- **Provenance file (decision D9):** `templates/modes/mode-template.yaml.doc.md` records the source file, each added block with its source line range, what was dropped and why, the new token list, the known baseline defect, and the note that the source is read-only.
- **`templates/modes/README.md`:** each changed sentence is listed by the plan. The README is not subject to the additive-only rule. Statements that become untrue: "retained unchanged by maintainer decision"; "has no `.doc.md` provenance file. It is left unmodified."; the maintenance-policy line "Do not overwrite or edit `mode-template.yaml` without an explicit maintainer decision"; "99 distinct tokens on 108 lines" (the count and the line figure are recomputed from the file); the token-group table gains the new groups (gates, delegation, personas, workflow skeleton, operating rules). The README keeps the policy "generic, not a support-troubleshooter mode, copy it and never use it in place". The maintenance-policy sentence is changed to say that Phase 15 is the recorded maintainer decision and that further changes are made by maintainer decision and never remove existing content.
- **Not in scope:** any deletion, rewording, reordering, renumbering, re-indentation, or reformatting of a baseline line; repair of the `STEP 2` line; `modes/support-troubleshooter.yaml` (stays an empty placeholder); `external-references/sdd-workflower.yaml` (read-only frozen history); any installer or script change; any file in `agent_personas/`.

#### Dependencies

- T15-07 depends on T15-05 (`DEC-15-04`, `DEC-15-09`, `DEC-15-10`, and `DEC-15-11` recorded, so D9, D10, and D11 are settled).
- T15-08 depends on T15-05 and T15-07 (the recorded baseline and the disposition and insertion table).
- T15-09 depends on T15-08 (the `.doc.md` describes the blocks that exist).
- T15-10 depends on T15-08 and T15-09 (token groups, counts, and file list are taken from the final file).
- Workstream C is independent of Workstreams E and F and can run in parallel with them; it needs no output of F.
- Workstream A (T15-03) depends on T15-10. Workstream G (T15-33, T15-36) depends on T15-10.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-07 | Record the pre-edit baseline and the enhancement plan for `templates/modes/mode-template.yaml`: line count (734), newline count (733), SHA-256, distinct token count (99), final-line check (`- mode`, no trailing newline), dummy-token YAML parse result, the baseline copy saved for the comparison (`git show 895ca4d:templates/modes/mode-template.yaml`); re-read `external-references/sdd-workflower.yaml` in full and `external-references/README.md` (provenance rule); fix the disposition table of every source block (add as generic, add tokenized, already present, or drop), the final token names (none colliding with a baseline token), the exact anchor line for every insertion (re-verified against the file, not taken from line numbers), the exact text of the mandatory block (a) and of items (b) to (f), for every insertion point whether a blank line is needed (the blank-line rule of Insertion rules: check the neighbouring baseline lines for a same-indent line that the folded scalar would merge), and the projected size; no file under `templates/` is edited by this task | T15-05 | Parallel with T15-29, T15-30, T15-31 |
| T15-08 | Edit `templates/modes/mode-template.yaml` by insertions only with `insert_content` or `apply_diff`, never by rewriting the file: the comment header above line 1 with the template notes and the `subagent` group warning (f); the `SUBAGENT DELEGATION — MANDATORY` block in `roleDefinition` (a); the PARENT MODE ROLE item and the qualifying sentence (d); the persona inventory block (5); the confirmation gates, subagent delegation operating rules, subagent opener, timestamp rule, and orchestrator operating rules blocks (1 to 4 and 6); the WORKFLOW PATTERN step 5 bullet (c); CRITICAL RULES items 21 and up (b); the structured-workflow skeleton and example skeleton (7); the closing clause (e). Insert from the bottom of the file upward so line-number anchors stay valid. Apply the blank-line rule: separate every inserted block from an adjacent same-indent baseline line with one blank line on the side facing baseline text (CRITICAL RULES items 21 and up, PARENT MODE ROLE item 11, the sentence after the "Direct execution is allowed only when" list, the step 5 bullet where T15-07 says it is needed, and the closing clause). After each batch run BOTH the raw additive-only comparison and the parsed ordered-subsequence check of Workstream G step 6; the final line `- mode` stays last and unchanged | T15-05, T15-07 | Parallel with T15-29, T15-30, T15-31 |
| T15-09 | Create `templates/modes/mode-template.yaml.doc.md` (if D9 accepts it): source file, each added block with its source line range, each dropped block with the reason, the new token list, the insertion-point table with the baseline anchor lines, the known `STEP 2` defect recorded as a follow-up, the note that the source is read-only, and the note that the template is generic and not installed; follow the structure of the existing `templates/skills/*.doc.md` files | T15-08 | Parallel with T15-29, T15-30, T15-31 |
| T15-10 | Update `templates/modes/README.md`: the status paragraph (Phase 15 enhanced the template by additions only; the provenance file now exists), the placeholder count and line count recomputed with the documented command (`grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml \| sort -u \| wc -l`; `wc -l`), the new token groups, the file list (now two files plus the README), the Usage step that tells the author to keep the new blocks and never remove the `subagent` group, and the maintenance-policy sentence; keep the "generic, not a support-troubleshooter mode, copy it and never use it in place" policy and the pointer to `modes/support-troubleshooter.yaml` | T15-08, T15-09 | Parallel with T15-31 |

#### Expected Deliverables

- Recorded T15-07 baseline (counts, hash, tokens, parse result, baseline copy) and the disposition and insertion table for every source block.
- `templates/modes/mode-template.yaml` enhanced by additions only: the generic blocks of decision D10, the mandatory-subagent wording at the places of decision D11, and the template notes above line 1.
- `templates/modes/mode-template.yaml.doc.md` (if D9 accepts it) with provenance, line ranges, dropped blocks and reasons, tokens, and the recorded follow-up.
- `templates/modes/README.md` updated with the changed sentences, the recomputed counts, and the new token groups.
- Recorded additive-only evidence: zero deletions (raw check) and every baseline line of the three folded or literal scalars an ordered subsequence of the parsed scalar (parsed check; both must pass), final line unchanged.
- Recorded follow-up for the `STEP 2` defect (not repaired).

#### Acceptance Criteria

- [x] `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` reports zero deleted lines (raw check; the parsed check below must also pass).
- [x] A line-by-line comparison shows the 734 baseline lines as an ordered subsequence (same order, not necessarily contiguous) of the enhanced file; the final line `- mode` is unchanged, still the last line, and still has no trailing newline.
- [x] The seven keys are present and `subagent` is in `groups`; the `groups` list is unchanged.
- [x] The enhanced file parses as YAML after the tokens are replaced by dummy values (throwaway venv with `pyyaml`, deleted afterwards), and the parsed `roleDefinition`, `whenToUse`, and `customInstructions` strings contain every baseline line as an ordered subsequence (the blank-line rule keeps new text from being folded into a baseline line).
- [x] The mandatory-subagent wording appears at each place chosen under D11 (a to f), contains the elements of decision `DEC-15-01` adapted to a mode (`MUST ALWAYS OFFLOAD AND DELEGATE`, `spawn_subagent`, the persona named by the skill, inline work prohibited when the input is valid and the persona is available, the parent thread asks, spawns, verifies, and merges, inline only as the reported failure fallback), and keeps the "no subagent for simple reads" limit as a scoped exception inside block (a).
- [x] The new blocks contain no SDD-specific name (the `sdd-`, `task-`, and `release-` skill prefixes, `specs/`, and the SDD persona names), no absolute user path, no user name, no `rules-sdd-workflower` string, and no PII.
- [x] Each of the seven abstractions has its recorded disposition; the review, documentation-search, and knowledge-capture workflows are skipped and the skip is recorded with the baseline line numbers.
- [x] No new token collides with a baseline token with a different meaning; every new token is listed in the `.doc.md` file and the README token groups.
- [x] `templates/modes/mode-template.yaml.doc.md` exists (if D9 accepts it) and names the source, every block added with its source line range, what was dropped and why, the new tokens, and the read-only status of the source.
- [x] `templates/modes/README.md` statements about "retained unchanged", "no `.doc.md` provenance file", and the maintenance policy are replaced; the token count and line count equal the output of the documented commands; the policy that the template is generic and not a support-troubleshooter mode is kept.
- [x] `external-references/sdd-workflower.yaml` and `modes/support-troubleshooter.yaml` are byte-identical to the baseline commit.
- [x] The `STEP 2` defect is recorded as a follow-up and the line is unchanged.
- [x] No file under `agent_personas/`, no skill, no script, and no installer is changed by this workstream.

#### Validation Steps

1. Baseline record (T15-07): `wc -l templates/modes/mode-template.yaml` — `733` (newline count; the 734th line has no trailing newline); `sha256sum templates/modes/mode-template.yaml` — the recorded hash; `grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l` — `99`; `tail -c 7 templates/modes/mode-template.yaml | od -c` — ends in `- mode` with no newline.
2. Additive-only, raw check (T15-08, re-run in T15-36): `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` — the second column (deletions) is `0` (the old `grep "^-" | grep -v "^---"` form is not used because it also hides a deleted `---` line). Both this check and the parsed check of step 5 must pass.
3. Raw line comparison: `git show 895ca4d:templates/modes/mode-template.yaml > "$TMP/base.yaml"` then `diff "$TMP/base.yaml" templates/modes/mode-template.yaml | grep -c '^<'` — `0` (no baseline line is missing or changed in the file; the parsed ordered-subsequence check of step 5 covers the folded scalars).
4. Final line: `tail -n 1 templates/modes/mode-template.yaml` — `- mode`; `tail -c 1 templates/modes/mode-template.yaml | od -c` — `m`, not a newline.
5. YAML parse (T15-36): run the venv-based YAML check of Workstream G step 6 (throwaway venv with `pyyaml`, deleted afterwards; dummy values for every `{{TOKEN}}`; the seven keys, the `subagent` group, an unchanged `groups` list, and the baseline lines of `roleDefinition`, `whenToUse`, and `customInstructions` kept as an ordered subsequence: same order, not necessarily contiguous). Run it after every batch of T15-08 (the blank-line rule risk). Label the run as re-run.
6. Mandatory wording (documented grep, anchored so it cannot match its own gate row): `grep -n "MUST ALWAYS OFFLOAD AND DELEGATE" templates/modes/mode-template.yaml`, `grep -n "SUBAGENT DELEGATION — MANDATORY" templates/modes/mode-template.yaml`, `grep -n "spawn_subagent" templates/modes/mode-template.yaml`, and `grep -n "^ *2[1-9]\. " templates/modes/mode-template.yaml`, and `grep -n "^#.*subagen[t]" templates/modes/mode-template.yaml` (the comment header of D11 f) — a hit in each place chosen under D11 (a) to (f); gate `V15-06` cites this step and lists the expected hit per place (bracket patterns there keep the gate row from matching itself).
7. Genericity: `grep -n -E "sdd-|task-implement|task-verify|task-commit|release-prepare|release-publish|specs/|rules-sdd-workflower" templates/modes/mode-template.yaml` — only the allowed baseline exceptions (the spec-driven development stub), and none in the added lines (check the added lines with `git diff -U0 895ca4d -- templates/modes/mode-template.yaml | grep '^+'`); `grep -n -E "/Users/|/home/|C:\\\\|\\\$HOME" templates/modes/mode-template.yaml` — no hit in added lines.
8. Token and count statements: compare `grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l` and `wc -l` with the numbers in `templates/modes/README.md` and `mode-template.yaml.doc.md` — equal.
9. Frozen sources: `git diff --stat 895ca4d -- external-references/sdd-workflower.yaml modes/support-troubleshooter.yaml` — empty.
10. Installer: `./install.sh --dry-run` — the installed skill and persona set is unchanged (nine skills, eight personas) and nothing under `templates/` is installed (label as re-run in Workstream G).

#### Documentation Updates

- `templates/modes/mode-template.yaml.doc.md` (new, if D9 accepts it) and `templates/modes/README.md` are deliverables of this workstream.
- `docs/ARCHITECTURE.md` (templates tree) is updated by Workstream A (T15-02, confirmed by T15-03) to list the `.doc.md` file.
- `specs/decisions.md` (`DEC-15-04`, `DEC-15-09`, `DEC-15-10`, `DEC-15-11`), `specs/risk-register.md` (`RSK-P15-C*`), `specs/tasks.md`, and `specs/validation.md` are updated for this workstream.
- The phase notes record the `STEP 2` defect as a follow-up for a future maintainer-approved template change.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Appended line is folded into an adjacent baseline line in the parsed scalar | Medium | High | Blank-line rule (one blank line between new text and an adjacent same-indent baseline line, on the side facing baseline text); T15-07 records the need per insertion point; the Workstream G step 6 parsed check runs after every batch of T15-08 |
| An insertion deletes, reflows, re-indents, or renumbers a baseline line | Medium | High | Insert only at named block boundaries with `insert_content`; run the numstat and `diff` checks after each batch; insert from the bottom up so anchors stay valid |
| A block-scalar indentation error changes the meaning of the mode or breaks the YAML parse | Low | High | Six-space indentation rule, no tabs; the dummy-token YAML parse (T15-36) runs on every batch of T15-08 |
| SDD-specific names, a user path, or PII leak into the generic template | Low | High | Disposition table drops every SDD-specific block; the genericity greps run over the added lines only; the baseline exception list is explicit |
| The new mandatory block conflicts with the baseline "Direct execution is allowed only when" list | Medium | Medium | Item (d) adds a qualifying sentence after the list; the failure-fallback case is the only inline path; `DEC-15-11` records the reconciliation |
| The mandatory wording contradicts the "never spawn a subagent for simple reads" limit | Medium | Medium | The limit is kept as a scoped exception inside block (a); wording is checked by grep and read-through |
| An author removes the `subagent` group when adapting the template | Low | Medium | Comment header above line 1 and the README usage step; the genericity checks keep `subagent` in `groups` |
| The enhanced template is confused with the empty `modes/support-troubleshooter.yaml` or installed by mistake | Low | Medium | The README keeps the "generic, not installed, copy it" policy; the installer dry run confirms nothing under `templates/` is installed |
| README token count, line count, and file list go stale | Medium | Low | T15-10 recomputes them from the file with the documented commands; T15-03 and T15-36 re-check them |
| New tokens collide with a baseline token or leave unreplaced `{{` in a copy | Low | Medium | T15-07 checks token names against the 99 baseline tokens; the README usage step requires that no `{{` remains in a copy |
| Scope creep into repairing the `STEP 2` defect, editing the source, or populating the support-troubleshooter mode | Low | Medium | Non-goals and the additive-only check; the defect is recorded as a follow-up |
| The enhanced file is large (about 1,000 lines) and some tools truncate it | Low | Low | Edits use targeted `insert_content` anchors; the full-file checks run through shell commands, not through a viewer |

#### Expected Affected Files or File Groups

```text
templates/modes/mode-template.yaml           (additions only; baseline lines untouched)
templates/modes/mode-template.yaml.doc.md    (new, if D9 accepts it)
templates/modes/README.md                    (changed sentences, counts, token groups)
external-references/sdd-workflower.yaml      (read-only source; byte-identical)
modes/support-troubleshooter.yaml            (read-only; byte-identical)
specs/decisions.md, specs/risk-register.md,
specs/tasks.md, specs/validation.md          (tracking updates)
```

**Release blocker:** Yes.

---

### Workstream D — Release Preparation and Publication (v1.14.0)

#### Purpose

Confirm that every evidence-carrying PR is merged, bump the version, write the release notes and the changelog entry, audit the
release, and publish Git tag and GHE release `v1.14.0` only after every pre-tag gate has passed. The
release closes Phase 15: mandatory subagent wording and the `## Contents` standard in the templates
(Goals 1 and 2), the alignment of 31 reference files in `skills/` (Goal 3), and the additive
enhancement of `templates/modes/mode-template.yaml` (Goal 4). No skill behavior, output format, or
persona changes.

#### Scope

- Bump `VERSION` from `1.13.0` to `1.14.0` and run `scripts/sync-skill-versions.sh` so that every
  `SKILL.md` `metadata.version` matches (all nine skills). This is the only change to a `SKILL.md`
  in Phase 15; it is a separate change from the zero-line-change rule of Workstream E.
- Draft `release-notes/RELEASE_NOTES.md` and the `CHANGELOG.md` `[v1.14.0]` entry. Run
  `date +%Y-%m-%d` before writing any date. The entry covers Goals 1 to 4, the list of changed
  templates, the count of 31 aligned reference files with a per-skill count (stated as "31 files
  gained `## Contents`; 1 anchor corrected in an already compliant file", the second clause only if
  the `DEC-15-03` anchor fix is kept), the mode-template additions, and two explicit statements: "No skill behavior, output format, response structure, or
  persona changed" and "The `uses_subagents: false` opt-out of `support-research-unifier` is
  unchanged".
- Confirm the bump level against constitution §8.1 and record it in `DEC-15-12` (MINOR, `1.13.0` to
  `1.14.0`; §8.1 does not list the case exactly, which the record states).
- Run the pre-release audit and the full CI validation suite (`scripts/ci-test.sh all`,
  `scripts/ci-validate.sh`, `scripts/ci-validate-openers.sh`, `scripts/ci-validate-personas.sh`,
  `scripts/validate-changelog.sh`).
- `scripts/release.sh` bundles sync, validation, commit, tag, push, and release without per-step
  confirmation, which conflicts with gates C-15 to C-19; it is used only as a `--dry-run`
  rehearsal. Commit, PR, merge, tag, and push each have their own confirmation gate (C-15 to C-19).
- Mark the pre-tag gates and the release gates in two separate steps (Phase 13 and 14 lesson). Tag
  `v1.14.0` only after every pre-tag gate is PASS (rule D-07).
- **Not in scope:** any edit to `skills/*/*/SKILL.md` other than `metadata.version`, any edit to
  `agent_personas/`, `scripts/`, templates, or reference files, any CI behavior change, any skill or
  persona created or removed, and `modes/support-troubleshooter.yaml`.

#### Dependencies

- T15-11 depends on T15-39 (all pre-tag gates recorded). Each validation task merges its own evidence
  through its own PR (Phase 14 lesson); T15-11 creates no evidence PR.
- T15-12 depends on T15-11; T15-13 on T15-12; T15-14 on T15-13; T15-15 on T15-14; T15-16 on T15-15;
  T15-17 on T15-16; T15-18 on T15-17.
- `v1.14.0` follows `v1.13.0`; no intermediate or later tag may exist.
- `date +%Y-%m-%d` must be run before T15-13 writes any date.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-11 | Confirm that every carrying PR (the T15-32 to T15-39 evidence and the template, reference-file, mode-template, and document PRs) is merged to `main`, that the pre-tag gates `V15-01` to `V15-21` are marked `✅ PASS` on `main`, and that `git status --short` is clean; no new PR is opened | T15-39 | No |
| T15-12 | Write `1.14.0` to `VERSION` and run `scripts/sync-skill-versions.sh` (first with `--dry-run`); confirm all nine `metadata.version` values equal `"1.14.0"` | T15-11 | No |
| T15-13 | Run `date +%Y-%m-%d`; draft `release-notes/RELEASE_NOTES.md` and the `[v1.14.0]` changelog entry covering Goals 1 to 4, the 31-file count with a per-skill table ("31 files gained `## Contents`; 1 anchor corrected in an already compliant file"; the second clause is dropped if the T15-04 answer to the anchor-fix sub-question is "follow-up"), the mode-template additions, and the two explicit statements; run `scripts/validate-changelog.sh` | T15-12 | No |
| T15-14 | Pre-release audit: `ci-test.sh all`, `ci-validate.sh`, `ci-validate-openers.sh`, `ci-validate-personas.sh`, installer `--dry-run`, `release.sh --dry-run`; nothing staged; only the expected release files modified; no content beyond Phase 15 scope | T15-13 | No |
| T15-15 | Open the release PR (C-15 commit confirmation, C-16 PR confirmation) from branch `feature/t15-15`; commit message `chore(release): bump VERSION to 1.14.0` | T15-14 | No |
| T15-16 | Merge the release PR (C-17) and create Git tag `v1.14.0` locally on the merge commit (C-18) | T15-15 | No |
| T15-17 | Push tag `v1.14.0` to `origin` (C-19) and publish the GHE release `v1.14.0` with `GH_HOST=github.ibm.com gh release create` | T15-16 | No |
| T15-18 | Mark the release gates in `specs/validation.md` after publication; set the Phase 15 roadmap row and status to `✅ Complete`; the doc-only close-out is its own PR | T15-17 | No |

#### Expected Deliverables

- `VERSION` `1.14.0`, nine synchronised `metadata.version` values.
- Release notes and changelog entry with the Goals 1 to 4 summary and the two explicit statements.
- Audit evidence, Git tag, GHE release, and the closed-out roadmap row.

#### Acceptance Criteria

- [x] `cat VERSION` prints `1.14.0` and `bash scripts/sync-skill-versions.sh --dry-run` reports nothing to change.
- [x] `release-notes/RELEASE_NOTES.md` mentions all four goals, the count of 31 reference files and the anchor correction ("31 files gained `## Contents`; 1 anchor corrected in an already compliant file", per the T15-04 answer), and both explicit statements; `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` exits 0.
- [x] `CHANGELOG.md` has a `[v1.14.0]` entry with the date from `date +%Y-%m-%d`.
- [x] `bash scripts/ci-test.sh all`, `ci-validate-openers.sh`, and `ci-validate-personas.sh` exit 0; the persona count is still eight.
- [x] Confirmation gates C-15 to C-19 were each confirmed before the matching action.
- [x] `git diff --name-status v1.13.0` lists only Phase 15 scope (templates, reference files, specs, release artifacts, `VERSION`, the `metadata.version` lines, `CHANGELOG.md`, and release notes).
- [x] Git tag `v1.14.0` exists locally and on `origin`; the GHE release exists and is not a draft.
- [x] The working tree is clean after the release, apart from `specs/tasks.md` if the lifecycle requires it.
- [x] The Phase 15 roadmap row reads `✅ Complete`.

#### Validation Steps

1. `cat VERSION` — `1.14.0`; `grep -h "version:" skills/*/*/SKILL.md | sort | uniq -c` — one value, nine files.
2. `bash scripts/sync-skill-versions.sh --dry-run` — exit 0 before and after the real run.
3. `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` — exit 0; `grep -c "\[v1.14.0\]" CHANGELOG.md` — `1`.
4. `bash scripts/ci-test.sh all` and `bash scripts/ci-validate-openers.sh` — exit 0.
5. `grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]"` — `0` for the pre-tag gates `V15-01` to `V15-21` before T15-12; `grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]"` — `0` for all 24 gates after T15-18.
6. `git ls-remote --tags origin refs/tags/v1.14.0` — one line; `GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName` — `isDraft` is `false`.

#### Documentation Updates

- `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` (ephemeral), and the roadmap row in `specs/plan.md`.
- `specs/validation.md` receives the release gates; `specs/tasks.md` receives the status of T15-11 to T15-18.
- `specs/phases/phase-15/` (plan, tasks, validation, notes) is created later by `sdd-rotate-phase`.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| `sync-skill-versions.sh` silently skips a skill whose `SKILL.md` lacks a matching version line | Low | High | Run with `--dry-run` first; verify that all nine skills are listed; check the exit code |
| A release is tagged before every pre-tag gate passed | Medium | Critical | Rule D-07; T15-11 depends on T15-39 and confirms the merges; the first `grep` in Validation Step 5 (gates `V15-01` to `V15-21`) must print `0` before T15-12 |
| Evidence is bundled into one late PR, so a gate is marked before its evidence is merged | Medium | Medium | Each validation task merges its own evidence; T15-11 only confirms the merges |
| `release.sh` runs end to end without confirmation | Low | High | Used only with `--dry-run`; the real steps use separate confirmations (C-15 to C-19) |
| A date is guessed in the notes or the changelog | Low | Low | `date +%Y-%m-%d` is run before writing |
| Changelog validation fails because of format drift from earlier entries | Low | Medium | `validate-changelog.sh` runs after every edit and before the commit |
| A gate row matches its own evidence command | Low | Medium | Gate rows use the bracket form `PAS[S]` |
| The working tree is not clean after close-out | Low | Low | `git status --short` runs before the final gate is marked |

#### Expected Affected Files or File Groups

```text
VERSION
skills/*/*/SKILL.md          (metadata.version only, through sync-skill-versions.sh)
CHANGELOG.md
release-notes/RELEASE_NOTES.md
specs/validation.md
specs/tasks.md
specs/plan.md                (roadmap row and status at close-out)
```

**Release blocker:** Yes.

---

### Workstream E — Skill Reference Files Contents Alignment

#### Purpose

Add the standard `## Contents` section to each of the 31 reference files under `skills/` that lack it,
following the standard fixed by `DEC-15-07` and established in the reference templates (Workstream F,
T15-31). No other line in any reference file is added, removed, or modified. No `SKILL.md`, persona,
template, script, or frontmatter field changes in this workstream.

The Contents section lists anchor links to every `##` heading that follows it, sits after the
introductory block and before the first other `##` heading, and ends with a `---` separator. It is
required by the quality checklist (`DEC-15-08`).

One recorded exception to "additions only" exists (`DEC-15-03`): the `support-research-unifier`
`examples.md` entry `[Hand-Off Digest](#hand-off-digest-1)` does not resolve and is corrected to
`#hand-off-digest`, because the only heading outside a code fence is `### Hand-Off Digest` (line 319;
the `## Hand-off digest` headings at lines 145 and 322 sit inside a code fence). The prompt requires
that deviations in the 23 compliant files are listed and fixed.

#### Scope

- **31 files in nine skill directories** (the list below is re-confirmed by T15-01):

  | Skill directory | Files (count) |
  |-----------------|---------------|
  | `support-atlassian-investigator` | `examples.md`, `input-contract.md`, `output-contract.md`, `rovo-atlassian-contract.md`, `subagent-guide.md`, `workflow-selection.md` (6) |
  | `support-ibm-knowledge-search` | `examples.md`, `subagent-guide.md` (2) |
  | `support-internal-sf-ps-writer` | `subagent-guide.md` (1) |
  | `support-local-codebase-search` | `evidence-boundaries.md`, `examples.md`, `input-contract.md`, `output-contract.md`, `search-strategy.md`, `subagent-guide.md` (6) |
  | `support-public-sf-response-writer` | `evidence-classification.md`, `examples.md`, `formatting-and-limits.md`, `input-contract.md`, `output-contract.md`, `subagent-guide.md` (6) |
  | `support-research-unifier` | `troubleshooting.md` (1; this skill has `uses_subagents: false`, so no `subagent-guide.md` exists and none is added); plus the one-line anchor fix in the already compliant `examples.md` (not counted in the 31) |
  | `support-technote-writer` | `article-types-and-templates.md`, `evidence-and-reproducibility.md`, `examples.md`, `input-contract.md`, `output-contract.md`, `subagent-guide.md` (6) |
  | `support-web-knowledge-search` | `examples.md`, `subagent-guide.md` (2) |
  | `qradar-thread-dump-investigator` | `subagent-guide.md` (1) |
  | **Total** | **31** |

- **Anchor-generation rule (applied per file):** list every line that matches `^## ` after the insertion
  point, **skipping lines inside fenced code blocks** (fenced `## ` lines exist in
  `support-local-codebase-search/references/output-contract.md` (7), `evidence-boundaries.md` (1), and
  `examples.md` (1), and in `support-research-unifier/references/examples.md`); for each heading text
  generate the GitHub slug (lowercase, spaces to `-`, remove every character that is not alphanumeric,
  underscore, `-`, or a space; underscores are kept); an em-dash heading gives a double hyphen (for
  example `## Part 1 — Workflow Audit Table` gives `part-1--workflow-audit-table`) and backticks are
  stripped (`## \`cloudId\` Resolution` gives `cloudid-resolution`); append `-1`, `-2`, and so on to the
  second and later occurrences of a duplicate heading, counted outside fences only. The
  `contents_audit` function in "Planning Inspection Findings" applies the same rule and is the
  authority; verify each anchor with it after the edit.
- **Placement and separator rule (`DEC-15-07`):** the block goes after the intro and, where the file
  already has a `---` after the intro (25 of the 31 files), after that `---`, so no separator is
  doubled; the block ends with exactly one `---` before the first other `##` heading. Six files have
  no intro `---` (`support-internal-sf-ps-writer/references/subagent-guide.md` and five
  `support-technote-writer` files: `article-types-and-templates`, `evidence-and-reproducibility`,
  `examples`, `input-contract`, `output-contract`); they receive the block and its own `---`.
- **Opener safety (every `subagent-guide.md`):** count the opening lines of the description blocks
  before and after the edit with `grep -c '^ *description: `' <file>` (each guide has count 1 today;
  the real blocks are indented, so `^description:` returns 0 and must not be used); the count must be
  identical and no description line may be added, modified, or removed. `scripts/ci-validate-openers.sh`
  stays the authority.
- **Edit method:** `insert_content` or `apply_diff` only; never `write_file` on an existing reference
  file. A file without an introductory paragraph receives the block after its title line.
- **Governance:** `skill-creator` is activated with `use_skill` once per task, before any file in that
  skill directory is edited (rule D-08, constitution §7.5). The activation is per task and is not
  batched across skill directories.
- **Not in scope:** any `SKILL.md`, persona, template, script, CI file, frontmatter field, heading
  rename, wording change, or link repair, except the one recorded `DEC-15-03` anchor fix in `support-research-unifier/references/examples.md` (kept only if the T15-04 answer is "fix"; with "follow-up" the exception, the T15-24 fix, and the one-deleted-one-added-line allowance are dropped). Decision `DEC-15-07` grants no exemptions.

#### Dependencies

- T15-19 to T15-27 depend on T15-05 (`DEC-15-07` and `DEC-15-08` recorded) and T15-31 (the standard
  is defined in the reference templates first).
- The nine skill tasks are independent of each other and can run in parallel, one branch per skill
  directory (separate `skill-creator` activations).
- T15-28 depends on T15-19 to T15-27.
- Workstream G (T15-33, T15-34) depends on T15-28.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-19 | Activate `skill-creator`; add `## Contents` to the 6 files in `skills/core/support-atlassian-investigator/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-20 to T15-27 |
| T15-20 | Activate `skill-creator`; add `## Contents` to the 2 files in `skills/core/support-ibm-knowledge-search/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19, T15-21 to T15-27 |
| T15-21 | Activate `skill-creator`; add `## Contents` to `skills/core/support-internal-sf-ps-writer/references/subagent-guide.md`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19, T15-20, T15-22 to T15-27 |
| T15-22 | Activate `skill-creator`; add `## Contents` to the 6 files in `skills/core/support-local-codebase-search/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19 to T15-21, T15-23 to T15-27 |
| T15-23 | Activate `skill-creator`; add `## Contents` to the 6 files in `skills/core/support-public-sf-response-writer/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19 to T15-22, T15-24 to T15-27 |
| T15-24 | Activate `skill-creator`; add `## Contents` to `skills/core/support-research-unifier/references/troubleshooting.md`; fix the one unresolved entry in `examples.md` (`#hand-off-digest-1` becomes `#hand-off-digest`, recorded in `DEC-15-03`); run the audit (no opener check; no `subagent-guide.md` exists) | T15-05, T15-31 | Yes, with T15-19 to T15-23, T15-25 to T15-27 |
| T15-25 | Activate `skill-creator`; add `## Contents` to the 6 files in `skills/core/support-technote-writer/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19 to T15-24, T15-26, T15-27 |
| T15-26 | Activate `skill-creator`; add `## Contents` to the 2 files in `skills/core/support-web-knowledge-search/references/`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19 to T15-25, T15-27 |
| T15-27 | Activate `skill-creator`; add `## Contents` to `skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md`; run the audit and the opener check | T15-05, T15-31 | Yes, with T15-19 to T15-26 |
| T15-28 | Run `contents_audit skills/*/*/references` (expect `files=54 non-compliant=0`); run `bash scripts/ci-validate-openers.sh` and `bash scripts/validate-skill.sh` on all nine skill directories; confirm zero `SKILL.md` changes with `git diff --stat 895ca4d -- 'skills/*/*/SKILL.md'`; record the evidence | T15-19 to T15-27 | No |

#### Expected Deliverables

- 31 reference files, each with a `## Contents` section: the heading on its own line, a bullet list of anchor links for every `##` heading that follows, a `---` line immediately after the list, placed before the first other `##` heading; plus the one-line anchor fix in `support-research-unifier/references/examples.md`.
- Zero changed lines in any `SKILL.md`, persona, template, script, or frontmatter field.
- `scripts/ci-validate-openers.sh` exit 0 and `validate-skill.sh` exit 0 for all nine skill directories.
- Audit output before and after each task.

#### Acceptance Criteria

- [x] `contents_audit skills/*/*/references` reports `files=54 non-compliant=0`.
- [x] `git diff --name-only 895ca4d -- 'skills/*/*/SKILL.md'` prints nothing before the Workstream D version sync.
- [x] `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md'` shows zero deletions for every edited file, except one deleted and one added line in `support-research-unifier/references/examples.md` (the recorded anchor fix).
- [x] `bash scripts/ci-validate-openers.sh` exits 0 after all edits, and the `grep -c '^ *description: `'` count of each edited `subagent-guide.md` is unchanged.
- [x] `bash scripts/validate-skill.sh` (check 10) exits 0 for each of the nine skill directories.
- [x] Every Contents entry resolves to an existing heading, and no `##` heading after the section is missing from it.
- [x] Every file with a duplicate `##` heading uses the `-1` suffix for the second occurrence.
- [x] The `---` separator is on the line immediately after the last bullet, and the section precedes the first other `##` heading.
- [x] Scoped to this workstream's PRs, no file under `agent_personas/`, `templates/`, or `scripts/` is changed (the diff is taken against the PR's merge base with `main`, because Workstreams C and F change `templates/` and merge independently).
- [x] `skill-creator` was activated at the start of each task, and every edit used `insert_content` or `apply_diff`.

#### Validation Steps

1. Baseline audit (before T15-19): `contents_audit skills/*/*/references` (defined in "Planning Inspection Findings") lists the 31 files in the table above plus the unifier `examples.md` deviation, and prints `files=54 non-compliant=32`.
2. Per-task opener baseline: `grep -c '^ *description: `' <subagent-guide.md>` before and after the edit gives the same number (1 today).
3. Per-task anchor check: `contents_audit skills/<tier>/<skill>/references` reports `non-compliant=0` for the skill (it resolves every entry outside code fences).
4. Per-task diff check (replaces the old `grep "^-" | grep -v "^---"` form, which also hides a deleted `---` line): `git diff --numstat 895ca4d -- skills/<tier>/<skill>/references/` shows only the expected files and zero deletions (exactly one deleted and one added line, `1\t1`, in the unifier `examples.md`; zero deletions everywhere else).
5. Per-task scope check: `git diff --stat 895ca4d -- skills/<tier>/<skill>/SKILL.md` is empty.
6. Per-task validators: `bash scripts/validate-skill.sh skills/<tier>/<skill>` exits 0; `bash scripts/ci-validate-openers.sh` exits 0 after each subagent-guide edit.
7. After T15-28: `contents_audit skills/*/*/references` prints `non-compliant=0`; `git diff --name-only 895ca4d -- skills/` lists only the 31 reference files and the unifier `examples.md`; `git diff --stat $(git merge-base HEAD main) -- agent_personas/ templates/ scripts/` is empty for this workstream's PRs.

#### Documentation Updates

- The 31 reference files are the deliverables.
- `specs/validation.md` receives the Workstream E gates (labelled "cited" or "re-run"); `specs/tasks.md` receives the status of T15-19 to T15-28.
- `sync-skill-versions.sh` (Workstream D, T15-12) later changes `metadata.version` in the same `SKILL.md` files. That is a separate change and does not contradict the zero-line-change rule, which applies only inside Workstream E.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| An anchor does not match the GitHub slug algorithm and the link breaks | Medium | Medium | Apply the documented slug rule and verify each anchor by grepping its heading |
| A heading with backticks or parentheses produces an unexpected slug | Low | Medium | Check each such heading by hand: strip backticks, omit parentheses; an em dash gives a double hyphen |
| A `subagent-guide.md` edit adds or alters a description block and breaks `ci-validate-openers.sh` | Low | High | Count `^ *description: \`` lines before and after; the Contents block contains no `description:` key |
| Fenced `## ` lines are counted as headings and produce phantom entries | Medium | Medium | The anchor rule and `contents_audit` skip fenced blocks; checked on `support-local-codebase-search` files |
| The `---` separator is doubled or missing next to an existing intro separator | Medium | Low | The placement rule fixes the position; `contents_audit` checks the separator after the list |
| A duplicate `##` heading is listed without the `-1` suffix | Low | Medium | `grep "^## " <file> \| sort \| uniq -d` runs before the insert |
| `skill-creator` is not activated before an edit | Medium | High | The task text names the activation as its first step; the reviewer checks it (rule D-08) |
| A file is rewritten with `write_file` and non-Contents content changes | Medium | High | `insert_content` or `apply_diff` only; `git diff --numstat` must show zero deletions |
| The block is inserted after the first `##` heading, or a file has no intro paragraph | Low | Medium | Insert at the line of the first `##` heading, or after the title; check `grep -n "^##"` before the insert |
| The Contents standard is not final before the first edit, so early and late files differ | Medium | High | Hard dependency on T15-05 and T15-31; enforced by the task table |
| The audit counts a heading inside a code fence as compliance | Low | Low | `contents_audit` ignores fenced lines in every step |
| `support-research-unifier` is wrongly given a `subagent-guide.md` | Low | Low | Only `troubleshooting.md` is in scope; no `subagent-guide.md` is created |

#### Expected Affected Files or File Groups

```text
skills/core/support-atlassian-investigator/references/        (6 files: examples, input-contract, output-contract,
                                                               rovo-atlassian-contract, subagent-guide, workflow-selection)
skills/core/support-ibm-knowledge-search/references/          (2 files: examples, subagent-guide)
skills/core/support-internal-sf-ps-writer/references/         (1 file: subagent-guide)
skills/core/support-local-codebase-search/references/         (6 files: evidence-boundaries, examples, input-contract,
                                                               output-contract, search-strategy, subagent-guide)
skills/core/support-public-sf-response-writer/references/     (6 files: evidence-classification, examples,
                                                               formatting-and-limits, input-contract, output-contract,
                                                               subagent-guide)
skills/core/support-research-unifier/references/              (1 file: troubleshooting; plus the one-line fix in examples)
skills/core/support-technote-writer/references/               (6 files: article-types-and-templates,
                                                               evidence-and-reproducibility, examples, input-contract,
                                                               output-contract, subagent-guide)
skills/core/support-web-knowledge-search/references/          (2 files: examples, subagent-guide)
skills/specialized/qradar-thread-dump-investigator/references/ (1 file: subagent-guide)
specs/tasks.md, specs/validation.md                           (tracking updates)
(no SKILL.md, persona, template, script, or frontmatter field is edited by this workstream)
```

**Release blocker:** Yes.

---

### Workstream F — Skill Template Updates

#### Purpose

Workstream F delivers **Goal 1** (updating all skill templates and documentation so that subagent delegation is presented as a mandatory architectural pattern whenever `uses_subagents: true`) and **Goal 2** (updating all reference templates and authoring guidelines so that every reference file carries a standardized `## Contents` section).

This workstream establishes the canonical standards in `templates/skills/` before they are propagated to the 31 live skill reference files in Workstream E. Shipping Workstream F first satisfies the SDD governance principle that templates must embody project standards before existing components are refactored against them.

#### Scope

- **Goal 1 (Mandatory Subagents in Skill Templates):**
  - Update `templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, and `SKILL.minimal.md`:
    - Retain frontmatter default `uses_subagents: false` (unchanged per D5).
    - Add TWO pre-written conditional comment blocks to `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` (per D6, form (a)): (1) in the Mandatory Rules table area, a comment holding the bold row with placeholders and the sentence "when `uses_subagents` is `true` the author MUST add this bold row"; (2) before `## Companion Skills`, a comment holding the full `## Subagent Delegation` section (placeholders, `spawn_subagent` call pattern, failure-fallback paragraph in full) and the sentence "when `uses_subagents` is `true` the author MUST add this section".
    - `SKILL.minimal.md` carries no pre-written row or section; its Mandatory Rules area and tail comment state that a skill with delegatable work must use a variant that carries the section.
    - When `uses_subagents: false`, the author deletes the pre-written blocks and their comments entirely (check 9 of `scripts/validate-skill.sh` greps the whole body, comments included, for the literal `spawn_subagent`) and keeps the existing `### Subagent Usage Patterns` heading and the single-line placeholder: `"N/A — this skill runs entirely in the main context."`
  - Update corresponding `.doc.md` files: `SKILL.md.doc.md`, `SKILL.core.md.doc.md`, `SKILL.specialized.md.doc.md`, and `SKILL.minimal.md.doc.md`.
  - Update `templates/skills/README.md` to remove any statement that subagent delegation is optional for skills with `uses_subagents: true` (the minimal-tier cell of the `references/subagent-guide.md` row, line 37, says "Optional"; the other "Optional" cells are about other files and stay).
  - Reword the "When to Spawn" text in `templates/skills/references/subagent-guide.md` (lines 76 to 77 "Spawn when <condition>. If only <simpler scenario>, do it inline — subagent overhead is not worth it.", lines 144 to 145 "For smaller inputs, read inline — the overhead is not worth it.", and lines 189 to 190): keep the placeholders, say that delegation is mandatory for the named work, and keep inline execution as the reported failure fallback only (line 134 "write the missing file inline" is already a failure fallback and stays). The live guides carry no such sentence. The opener text and the number of `^ *description: ` lines in the template (3 at baseline: lines 84, 152, 197) stay unchanged (opener check, validate-skill check 10).
  - Update `templates/skills/skill-quality-checklist.md` (and its `.doc.md`): Section 4 (Mandatory Rules Table) gains a check that a `uses_subagents: true` skill has the bold delegation row; Section 5 gains explicit checks that a `true` skill carries the `## Subagent Delegation` section, the bold mandatory rule row, and the mandatory offload instruction.
  - Inspect `templates/skills/install-test-report.md.template` (and its `.doc.md`): they contain no subagent or `references/` text (zero hits), so they stay unchanged.

- **Per-file change table (anchors from the baseline; T15-01 re-confirms them):**

  | File | Planned change |
  |------|----------------|
  | `SKILL.md` | Block 1 (new): a comment in the Mandatory Rules table area (heading at line 70, table rows at lines 77 to 80), after the table, holding the pre-written bold row. Block 2 (new): a comment before `## Companion Skills and Agent Personas` (line 179) holding the pre-written `## Subagent Delegation` section. Kept: the existing end-of-file `CONDITIONAL SECTION` comment (lines 196 to 200, strengthened with the MUST sentence), the `### Subagent Usage Patterns` heading (line 202), and the `N/A` line (line 212). Reworded: the comment at lines 204 to 210 ("Describe each spawn_subagent call") stays as the `false`-case author hint only if it has no literal `spawn_subagent` after the author deletes the blocks, otherwise it is part of the deleted material (T15-29 decides and T15-32 proves it with the `false` dry run) |
  | `SKILL.core.md` | Block 1 after the Mandatory Rules table (heading at line 95, first row at line 105); block 2 before `## Companion Skills` (line 154); kept and strengthened: the `CONDITIONAL SECTION` comment (about lines 169 to 173), the heading (line 175), the `N/A` line (line 185); the comment at line 178 that carries `spawn_subagent` is handled as in `SKILL.md` |
  | `SKILL.specialized.md` | Block 1 after the Mandatory Rules table (heading at line 124, first row at line 134); block 2 before `## Companion Skills and Agent Personas` (line 163); kept and strengthened: the `CONDITIONAL SECTION` comment (lines 179 to 183), the heading (line 185), the `N/A` line (line 195); the comment at line 188 that carries `spawn_subagent` is handled as in `SKILL.md` |
  | `SKILL.minimal.md` | No pre-written row or section. The Mandatory Rules area (heading at line 50, first row at line 58) gains a one-line comment and the tail comment (lines 74 to 77, "switch to a template that includes Subagent Usage Patterns") is reworded: a skill with delegatable work must use a variant that carries the section. Neither retained comment contains the literal `spawn_subagent` (check 9) |
  | `SKILL.md.doc.md` | Line 31 (frontmatter description of `uses_subagents`), lines 60 to 68 ("uses_subagents consistency" section), and line 96 ("Set `uses_subagents: true` if the skill delegates to subagents"): reworded to the conditional-mandatory rule. Lines 126 to 128 ("Only the optional fields listed above may follow `uses_subagents`") are about frontmatter fields and stay |
  | `SKILL.core.md.doc.md` | "uses_subagents consistency" section (lines 48 to 55): reworded to the conditional-mandatory rule and the two blocks |
  | `SKILL.specialized.md.doc.md` | "uses_subagents consistency" section (lines 49 to 56): same |
  | `SKILL.minimal.md.doc.md` | "uses_subagents consistency" section (lines 44 to 48): state that the minimal variant has no pre-written section and a `true` skill must switch variant |
  | `README.md` | Line 37, the minimal-tier cell of the `references/subagent-guide.md` row, says "Optional": change to "Required if `uses_subagents: true` (switch to a variant that carries the delegation section)", consistent with the minimal-variant rule; the legend (lines 42 to 46) keeps its definitions and the other "Optional" cells stay. Add the Contents rule sentence to the reference-file table (D7) |
  | `skill-quality-checklist.md` | Section 4 (Mandatory Rules Table, lines 33 to 37): new check that a `uses_subagents: true` skill carries the bold delegation row. Section 5 (lines 39 to 43): two new checks and lines 42 and 43 gain the always-use statement. Section 8 (lines 59 to 63): new Contents checkbox. The 43 items (`grep -c '^- \[ \]'`) become 47 (43 + 1 + 2 + 1); the file is 82 lines at baseline |
  | `skill-quality-checklist.md.doc.md` | Mirror the new items and the item count (61 lines at baseline): the section table row at line 38 and the count at line 10 |
  | `references/subagent-guide.md` | Contents section; the "When to Spawn" reword at lines 76 to 77, 144 to 145, and 189 to 190 (see Scope); opener text and the `description:` line count unchanged |
  | `references/subagent-guide.md.doc.md` | Review of "Required opener format" (unchanged) and line 12 ("use this template when your skill sets `uses_subagents: true`", already conditional, stays); add the Contents authoring rule and a note on the reworded "When to Spawn" placeholders |
  | `references/companion-skills.md`, `cross-skill-map.md`, `troubleshooting.md` and their `.doc.md` files | Contents section and the authoring rule |
  | `references/file-output.md.doc.md` | Document the Contents rule; `file-output.md` already carries the section and is re-verified |
  | `install-test-report.md.template` and `.doc.md` | Inspected only; unchanged |

- **Projected size (D6, `DEC-15-06`):** the live delegation sections are 28 to 35 lines (re-measure
  with `grep -n "^## "`). The two comment blocks add about 47 lines (row block about 7 lines; section
  block about 35 lines plus about 5 lines of wrapper), so the templates as shipped grow from 212, 185,
  and 195 lines (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`) to about 259, 232, and 242 lines.
  `SKILL.minimal.md` (77 lines at baseline) gains only a few comment lines and stays at about 77 to 85
  lines. A filled-in `true` skill is about the same size minus the wrapper lines; a filled-in `false`
  skill returns to at most the baseline size. T15-29 re-measures all four sizes from the final block
  lengths. The largest live skill is 401 lines; the cap is 500 lines (§1.3).

- **Goal 2 (`## Contents` Standard in Reference Templates):**
  - Add a standardized `## Contents` table of contents (placed after the document header and intro, after the intro's own `---` where one exists, and before the first operational `##` section; one `---` follows the block) to:
    - `templates/skills/references/companion-skills.md`
    - `templates/skills/references/cross-skill-map.md`
    - `templates/skills/references/subagent-guide.md`
    - `templates/skills/references/troubleshooting.md`
  - Re-verify that `templates/skills/references/file-output.md` already adheres to the standard.
  - Update the corresponding `.doc.md` files for all reference templates to document the `## Contents` authoring rule, including that authors regenerate the list after replacing placeholder headings (`## \`<persona-1-name>\``, `## Failure Mode 1 — <Failure Mode Title>`).
  - Update `templates/skills/skill-quality-checklist.md` (and its `.doc.md`) Section 8 to include a checkbox requiring every reference file to contain a valid `## Contents` section.

- **Out of Scope for Workstream F:**
  - Live files under `skills/*/*/` (governed exclusively by Workstream E).
  - Mode templates under `templates/modes/` (governed by Workstream C).
  - Installer scripts (already tested; no installer changes).

#### Dependencies

- **Prerequisites:**
  - Workstream B: `DEC-15-01` (mandatory delegation rule extended to templates), `DEC-15-02` (`## Contents` standard scope), `DEC-15-05` (frontmatter default retention), `DEC-15-06` (placement and wording in the SKILL templates), `DEC-15-07` (`## Contents` standard text), and `DEC-15-08` (the enforcement decision, D8) recorded in `specs/decisions.md` (T15-05).
  - Baseline check: `T15-01` baseline audit verified.
- **Downstream Impact:**
  - Enables Workstream E (`T15-19` to `T15-28`), which aligns the 31 live skill reference files against the templates established here.

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-29 | **Goal 1 Skill Templates Update:** Update `templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, and `SKILL.minimal.md` along with their `.doc.md` files, following the per-file change table in Scope. Ensure frontmatter retains `uses_subagents: false` by default. Add the two pre-written conditional comment blocks (bold row in the Mandatory Rules table area; full `## Subagent Delegation` section before `## Companion Skills`) to the base, core, and specialized variants, and keep or strengthen the existing end-of-file conditional comment, the `### Subagent Usage Patterns` heading, and the `N/A` line. `SKILL.minimal.md` gets no pre-written text, only the reworded Mandatory Rules comment and tail comment, with no literal `spawn_subagent` in them. Update all `.doc.md` authoring guides to match, and re-measure the final sizes of all four variants from the block lengths. | T15-05 | With T15-07, T15-08, T15-30, T15-31 |
| T15-30 | **Goal 1 & 2 Template Guidance & Checklists:** Update `templates/skills/README.md` and `templates/skills/skill-quality-checklist.md` (and `.doc.md`) per the per-file change table: a Section 4 bold-row check for a `true` skill, Section 5 delegation and bold-row checks, a Section 8 `## Contents` checkbox, the new item count (re-count with `grep -c '^- \[ \]'`; baseline 43, planned 47) mirrored in the `.doc.md`, and the README line 37 minimal-tier cell. Re-run `grep -n -i "uses_subagents" templates/skills/*.doc.md` and the repository-wide "subagents are optional" search (`Optional`, `if uses_subagents`, `Required if`, `do it inline`), and record every hit with a decision (change or keep). Inspect `install-test-report.md.template` (and `.doc.md`) and leave them unchanged. | T15-05 | With T15-07, T15-08, T15-29, T15-31 |
| T15-31 | **Goal 2 Reference Templates Update:** Add valid `## Contents` sections to `templates/skills/references/companion-skills.md`, `cross-skill-map.md`, `subagent-guide.md`, and `troubleshooting.md`. Reword the three "When to Spawn" passages of `subagent-guide.md` (delegation mandatory for the named work; inline only as the reported failure fallback; placeholders, opener text, and the `description:` line count unchanged). Re-verify `file-output.md`. Update all `.doc.md` companion files to document the Contents section rule, including regeneration after placeholder headings are replaced. | T15-05 | With T15-07, T15-08, T15-29, T15-30 |
| T15-32 | **Template Dry Runs & Validation:** Execute template dry runs in a throwaway directory outside the repository (`mktemp -d`). Primary pair on `SKILL.core.md`: (1) `uses_subagents: false` — delete the whole pre-written block pair including its comments (check 9 warns if `spawn_subagent` appears anywhere in the body, comments included), keep the `N/A` line, and validate; the run prints no WARN; (2) `uses_subagents: true` — unwrap the delegation block and the bold row, copy `references/subagent-guide.md` with the opener naming an existing persona (for example `support-web-research-scout`; adding a persona is out of scope and check 10 requires `agent_personas/**/<persona>.md`), and validate. Additionally run the `false` case on `SKILL.md`, `SKILL.specialized.md`, and `SKILL.minimal.md` (the retained minimal comments must not contain the literal `spawn_subagent`), and the `true` case on `SKILL.md` and `SKILL.specialized.md`; record the `SKILL.minimal.md` `true` case as "not applicable: switch variant". `scripts/validate-skill.sh` takes a skill directory and requires `references/`. Confirm `wc -l` stays under 500 lines against the re-measured sizes (about 259, 232, 242, and 77 to 85) and remove the scaffolds. | T15-29, T15-30, T15-31 | No |

#### Expected Deliverables

- Updated `templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md` (and `.doc.md` files).
- Updated `templates/skills/README.md`, `templates/skills/skill-quality-checklist.md` (and `.doc.md`); `install-test-report.md.template` (and `.doc.md`) inspected and unchanged.
- Updated `templates/skills/references/companion-skills.md`, `cross-skill-map.md`, `subagent-guide.md`, `troubleshooting.md` (and `.doc.md` files) with valid `## Contents` sections.
- Verified dry-run execution reports demonstrating clean passing validation of template-generated skills.

#### Acceptance Criteria

- [x] Every SKILL template in `templates/skills/` retains `uses_subagents: false` as its frontmatter default.
- [x] `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` carry two pre-written conditional comment blocks (bold row; `## Subagent Delegation` section) that state the author MUST add them when `uses_subagents: true`; `SKILL.minimal.md` carries none and states that a skill with delegatable work must switch variant.
- [x] `references/subagent-guide.md` no longer tells the author to "do it inline" as a choice; inline execution appears only as the reported failure fallback; the opener text and the `description:` line count are unchanged.
- [x] Every `.doc.md` hit of `grep -n -i "uses_subagents" templates/skills/*.doc.md` has a recorded decision (change or keep) and no sentence presents `true`/`false` as a free choice.
- [x] Every reference template in `templates/skills/references/` (5 operational `.md` files) carries a valid `## Contents` section.
- [x] Every anchor in the reference template `## Contents` sections maps to an exact downstream heading.
- [x] `templates/skills/skill-quality-checklist.md` contains explicit checks for mandatory subagent delegation (Section 4 bold row, Section 5) and reference `## Contents` (Section 8); `grep -c '^- \[ \]'` prints the planned 47.
- [x] All updated template files remain under the 500-line ceiling.
- [x] Dry-run validation of generated skills passes `scripts/validate-skill.sh` with exit code 0, and every `false` run prints no WARN.

#### Validation Steps

1. Verify frontmatter default across all SKILL templates:
   ```bash
   grep -n "^  uses_subagents: false" templates/skills/SKILL*.md
   # Expected: exactly 4 matches (1 per template variant)
   ```
2. Verify mandatory delegation wording in templates:
   ```bash
   grep -rn "Subagent Delegation" templates/skills/
   grep -rn "MUST ALWAYS OFFLOAD AND DELEGATE" templates/skills/
   grep -c '^- \[ \]' templates/skills/skill-quality-checklist.md   # Expected: 47
   ```
3. Verify `## Contents` section in reference templates:
   ```bash
   for f in templates/skills/references/*.md; do
     [[ "$f" == *".doc.md" ]] && continue
     grep -q "^## Contents" "$f" || echo "MISSING: $f"
   done
   # Expected: zero output (all 5 operational reference templates carry ## Contents)
   ```
4. Run the template dry runs (T15-32) in a throwaway directory and ensure exit code 0. Primary pair
   on `SKILL.core.md` (`false` and `true`); the `false` case also on `SKILL.md`, `SKILL.specialized.md`,
   and `SKILL.minimal.md`; the `true` case also on `SKILL.md` and `SKILL.specialized.md`; the
   `SKILL.minimal.md` `true` case is recorded as "not applicable: switch variant":
   ```bash
   DRY=$(mktemp -d)
   # Build $DRY/dryrun-skill-false and $DRY/dryrun-skill-true from the filled-in SKILL.core.md template
   # (repeat for the other variants as listed above), each with references/ (the true variant also
   # carries subagent-guide.md naming an existing persona)
   bash scripts/validate-skill.sh "$DRY/dryrun-skill-false"
   bash scripts/validate-skill.sh "$DRY/dryrun-skill-true"
   wc -l "$DRY"/*/SKILL.md      # Expected: each under 500 lines
   rm -rf "$DRY"
   ```
   Every `false` variant must print no WARN (the `support-research-unifier` WARN is baseline for the
   live skill only; check 9 greps the whole body, comments included, for `spawn_subagent`).
5. Run `contents_audit templates/skills/references` (defined in "Planning Inspection Findings").
   Expected: `Audit summary: files=5 non-compliant=0`.

#### Documentation Updates

- `templates/skills/README.md` updated with subagent mandatory delegation rules and reference Contents standards.
- The `.doc.md` files under `templates/skills/` and `templates/skills/references/` (11 files: 4 SKILL templates, the checklist, `install-test-report.md.template`, and 5 reference templates) are updated where the per-file change table lists a change; `install-test-report.md.template.doc.md` is inspected only.

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Template line count exceeds 500-line ceiling due to new sections | Low | High | Concise drafting; keep reference pointers modular; verify with `wc -l`. |
| Broken anchor links in template `## Contents` sections | Low | Medium | Automated anchor-resolution verification during T15-31. |
| Inconsistency between SKILL template variants | Low | High | T15-29 updates all 4 variants in the same task and diff review. |
| A pre-written or retained comment in a `false` skill carries the literal `spawn_subagent` and triggers the check 9 WARN | Medium | Medium | Author rule: for `false` the pre-written blocks and their comments are deleted entirely; the minimal variant's retained comments contain no `spawn_subagent`; every `false` dry run prints no WARN (T15-32, `V15-14`). |

#### Expected Affected Files or File Groups

```text
templates/skills/SKILL.md
templates/skills/SKILL.md.doc.md
templates/skills/SKILL.core.md
templates/skills/SKILL.core.md.doc.md
templates/skills/SKILL.specialized.md
templates/skills/SKILL.specialized.md.doc.md
templates/skills/SKILL.minimal.md
templates/skills/SKILL.minimal.md.doc.md
templates/skills/README.md
templates/skills/skill-quality-checklist.md
templates/skills/skill-quality-checklist.md.doc.md
templates/skills/references/companion-skills.md
templates/skills/references/companion-skills.md.doc.md
templates/skills/references/cross-skill-map.md
templates/skills/references/cross-skill-map.md.doc.md
templates/skills/references/file-output.md.doc.md
templates/skills/references/subagent-guide.md
templates/skills/references/subagent-guide.md.doc.md
templates/skills/references/troubleshooting.md
templates/skills/references/troubleshooting.md.doc.md
```

**Release blocker:** Yes.

---

### Workstream G — Validation and Quality Gates

#### Purpose

Workstream G provides comprehensive, automated, and end-to-end quality assurance across all changes introduced in Phase 15. It ensures that every skill, reference file, template, mode artifact, and persona satisfies the repository's strict governance rules, CI test suites, line-count constraints, and audit invariants before release publication.

It validates the 31 updated skill reference files (Goal 3), the updated skill and reference templates (Goals 1 & 2), the enhanced mode template (Goal 4), and the release artifacts (the release, which is not a goal), culminating in the sign-off of validation gates `V15-01` through `V15-24` as mapped in the "Validation Gate Matrix".

#### Scope

- **Comprehensive Validation Suite:**
  - Execute `scripts/validate-skill.sh` across all 9 live skills under `skills/`.
  - Execute `scripts/ci-validate.sh` (full repository validation suite).
  - Execute `scripts/ci-validate-openers.sh` (validating subagent opener invariant across all 8 personas).
  - Execute `scripts/ci-validate-personas.sh` (validating all persona Markdown files).
  - Execute `scripts/validate_agent.py` on every persona in `agent_personas/`.
- **Goal 3 Reference Files Audit & Scope Verification:**
  - Run `contents_audit` (defined in "Planning Inspection Findings") to verify 100% compliance (all 54 live reference files and 5 operational reference templates carry valid, resolving `## Contents` sections; summary `files=59 non-compliant=0`).
  - Inspect `git diff --numstat` against baseline commit `895ca4d` to confirm zero unintended line deletions or modifications outside the added `## Contents` blocks (the single recorded `DEC-15-03` anchor-fix line pair in the unifier `examples.md` excepted).
  - Confirm that all 9 `SKILL.md` files have exactly 0 lines changed.
- **Goal 1 & 2 Template Checks:**
  - Verify frontmatter defaults, mandatory delegation wording, and quality checklist completeness.
- **Goal 4 Mode Template Verification:**
  - Run additive-only verification against baseline `895ca4d` with BOTH checks, and both must pass: the raw check (`git diff --numstat`, zero deletions) and the parsed check (every baseline line of `roleDefinition`, `whenToUse`, and `customInstructions` stays an ordered subsequence — same order, not necessarily contiguous).
  - Re-run the Workstream C Validation step 6 mandatory-wording greps (cited by `V15-06`) at each D11 place (a) to (f).
  - Verify YAML parsing in a clean throwaway Python virtual environment with dummy placeholder tokens (step 6; the check also asserts the seven keys, the unchanged `groups` list, and baseline lines kept as an ordered subsequence).
  - Verify placeholder token counts against `templates/modes/README.md`.
- **Skill Quality Checklist Regression:**
  - Run regression audit across all 9 skills (recording the explicit `support-research-unifier` opt-out).
- **Installer & Frozen History Integrity:**
  - Execute `install.sh --dry-run` and `install.ps1 -DryRun` to ensure clean installation simulation.
  - Verify frozen history immutability across `specs/phases/`, `phase-planning-prompts/`, and `external-references/` against baseline `7c2a62a` (the commit before the prompt was added), allowing only the added `phase-planning-prompts/phase-15-prompt.md`.
  - Run the installer dry run with `HOME=$(mktemp -d)` and assert nine skills, eight agent personas, and nothing from `templates/`.
  - Confirm the `support-research-unifier` baseline WARN is unchanged and that no new or edited file contains an absolute path or user name (S-24).
- **Validation Matrix Sign-Off:**
  - Record and verify gates `V15-01` through `V15-24` in `specs/validation.md`.

#### Dependencies

- **Prerequisites:**
  - Workstreams A, B, C, E, and F completed.
- **Downstream Impact:**
  - Gate sign-off in `specs/validation.md` unblocks Workstream D (`T15-11` confirms that every carrying PR is merged and the pre-tag gates are marked).

#### Ordered Tasks

| ID | Task | Deps | Parallelizable |
|----|------|------|----------------|
| T15-33 | **Validation Scripts Execution:** Run `scripts/validate-skill.sh` on all 9 skills, `scripts/ci-validate.sh`, `scripts/ci-validate-openers.sh`, `scripts/ci-validate-personas.sh`, and `scripts/validate_agent.py`. Run `./scripts/ci-test.sh all` (usage `[validate|syntax|all]`, default `all`; it is also re-run in T15-14 as the pre-release re-run) and record its exit code (`V15-15`). Confirm all exit with code 0 and that the `support-research-unifier` baseline WARN (`uses_subagents: false but spawn_subagent found in body`, then PASS) is unchanged (`V15-10`, `V15-15`, `V15-16`). | T15-10, T15-28, T15-31 | With T15-34, T15-35 |
| T15-34 | **Goal 3 Reference Audit & Change Scope Check:** Run `contents_audit` (Planning Inspection Findings) to confirm `files=59 non-compliant=0`. Run `git diff` to verify only additive changes in reference files (the one recorded deviation line excepted), exactly 0 lines changed in all 9 `SKILL.md` files, no change under `agent_personas/` or in any Companion Skills or workflow section, and no absolute path or user name in new or edited files (S-24), which includes the edited templates and the mode template (`V15-07`, `V15-08`, `V15-09`, `V15-20`, `V15-21`). Because it checks files owned by other workstreams, it runs after them. | T15-10, T15-28, T15-29, T15-30, T15-31 | With T15-33, T15-35 |
| T15-35 | **Goal 1 & 2 Template Checks:** Run automated grep checks over `templates/skills/` to confirm: (1) `uses_subagents: false` default preserved; (2) mandatory subagent delegation wording and the bold row present; (3) checklist sections 5 & 8 complete with the new item count; (4) subagent-guide row in README updated; (5) `contents_audit templates/skills/references` reports `non-compliant=0` (`V15-11` to `V15-13`). | T15-03, T15-29, T15-30, T15-31 | With T15-33, T15-34, T15-36 |
| T15-36 | **Goal 4 Mode Template Validation:** Verify `templates/modes/mode-template.yaml` additive-only diff against baseline `895ca4d` with BOTH checks (raw: `git diff --numstat` deletions column `0`; parsed: ordered-subsequence check of step 6 — both must pass). Execute the venv YAML check of step 6 with dummy tokens. Re-run the Workstream C Validation step 6 mandatory-wording greps (`MUST ALWAYS OFFLOA[D] AND DELEGATE`, `SUBAGENT DELEGATION — MANDATOR[Y]`, `spawn_subagen[t]`, `^ *2[1-9]\. `, and the `#` comment header on the `subagent` group) and record the expected hit for each D11 place (a) to (f). Verify token count matches `templates/modes/README.md`. Confirm zero project-specific or user-specific strings (`V15-04` to `V15-06`). | T15-10 | With T15-33, T15-34 |
| T15-37 | **Skill Quality Checklist Regression:** Complete and sign off the skill quality checklist (43 items at baseline; the item count after T15-30 is used) for all 9 skills in `skills/`, confirming that all 8 subagent-using skills satisfy mandatory delegation (the seven bold-row skills and the plain-row `support-internal-sf-ps-writer`, per the nine-skill matrix) and that `support-research-unifier` correctly records its `uses_subagents: false` opt-out (`V15-17`). | T15-28, T15-29, T15-30 | With T15-38 |
| T15-38 | **Installer Dry Run & Frozen History Boundary Check:** Run `HOME=$(mktemp -d) bash install.sh --dry-run` and `install.ps1 -DryRun` (command level if `pwsh` is unavailable) and assert nine skills, eight agent personas, and nothing from `templates/`. Run `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` (baseline `7c2a62a`, the commit before the prompt was added; against `895ca4d` the output would be empty) and allow only the `A` entry for `phase-planning-prompts/phase-15-prompt.md` (`V15-18`, `V15-19`). | T15-03, T15-10, T15-28, T15-31 | With T15-37 |
| T15-39 | **Validation Matrix Recording (V15-01 to V15-24):** Record evidence and sign off the pre-tag gates `V15-01` to `V15-21` of the "Validation Gate Matrix" in `specs/validation.md` (the release gates `V15-22` to `V15-24` are marked by T15-18); label each gate line "cited" or "re-run". Confirm zero pending or failing pre-tag gates. | T15-03, T15-05, T15-06, T15-32 to T15-38 | No |

#### Expected Deliverables

- Clean passing test logs for all validation scripts (`validate-skill.sh`, `ci-validate.sh`, `ci-validate-openers.sh`, `ci-validate-personas.sh`).
- Reproducible audit log: `contents_audit` reports `files=59 non-compliant=0` (54 live reference files and 5 reference templates).
- YAML validation and additive-only diff report for `mode-template.yaml`.
- Signed-off skill quality checklist audit.
- Complete validation matrix in `specs/validation.md` with the pre-tag gates of `V15-01` to `V15-24` marked `✅ PASS`.

#### Acceptance Criteria

- [x] `scripts/ci-validate.sh` passes with exit code 0.
- [x] `scripts/ci-validate-openers.sh` passes with exit code 0 (all 8 personas compliant).
- [x] `scripts/validate-skill.sh` passes with exit code 0 for all 9 skills.
- [x] `contents_audit` reports `files=59 non-compliant=0` (54 skill reference files and 5 reference templates).
- [x] `git diff --numstat` against baseline `895ca4d` proves exactly 0 lines deleted in `templates/modes/mode-template.yaml` (raw check) AND the parsed ordered-subsequence check passes (both must pass), and exactly 0 lines changed in `skills/*/*/SKILL.md`.
- [x] The mandatory-wording greps (`MUST ALWAYS OFFLOA[D] AND DELEGATE`, `SUBAGENT DELEGATION — MANDATOR[Y]`, `spawn_subagen[t]`, `^ *2[1-9]\. `, the `#` comment header on the `subagent` group) hit at each D11 place (a) to (f) as listed in `V15-06`.
- [x] `./scripts/ci-test.sh all` exits 0 (`V15-15`).
- [x] Throwaway virtual environment YAML check passes for `mode-template.yaml`.
- [x] `HOME=$(mktemp -d) bash install.sh --dry-run` and `install.ps1 -DryRun` succeed; nine skills, eight agent personas, nothing from `templates/`.
- [x] Frozen history check (baseline `7c2a62a`) lists only `A phase-planning-prompts/phase-15-prompt.md`.
- [x] The `support-research-unifier` WARN is unchanged and no new or edited file contains an absolute path or user name.
- [x] The pre-tag gates of `V15-01` to `V15-24` are verified and marked `✅ PASS` by T15-39; the release gates are marked by T15-18.

#### Validation Steps

1. Run full CI validation suite:
   ```bash
   ./scripts/ci-validate.sh
   # Expected: all checks pass, exit code 0
   ```
2. Run subagent opener validation:
   ```bash
   ./scripts/ci-validate-openers.sh
   # Expected: all 8 persona openers validated, exit code 0
   ```
3. Run the reproducible reference audit (the `contents_audit` function defined in "Planning
   Inspection Findings"; it skips fenced headings and checks entries, resolution, placement, and the
   `---` separator):
   ```bash
   contents_audit
   # Expected: Audit summary: files=59 non-compliant=0 (exit 0)
   ```
4. Verify SKILL.md zero-change invariant (before the Workstream D version sync, T15-12):
   ```bash
   git diff 895ca4d -- skills/*/*/SKILL.md
   # Expected: zero diff (empty output)
   ```
5. Verify additive-only mode template diff (raw check; the parsed check is step 6, and both must pass;
   the old `grep "^-" | grep -v "^---"` form is not used because it also hides a deleted `---` line):
   ```bash
   git diff --numstat 895ca4d -- templates/modes/mode-template.yaml
   # Expected: the deletions (second) column is 0
   ```
6. Run the YAML check in a throwaway virtual environment (constitution §3.3, rule S-30; no bare
   `import yaml`). It checks the seven keys, the `subagent` group, an unchanged `groups` list, and
   that the baseline lines stay in order inside `roleDefinition`, `whenToUse`, and `customInstructions`:
   ```bash
   VENV_DIR=$(mktemp -d)
   python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
   BASE_REF=${BASE_REF:-895ca4d}  # prompt-added baseline (not 7c2a62a)
   git show "$BASE_REF:templates/modes/mode-template.yaml" > "$VENV_DIR/base.yaml"
   "$VENV_DIR/bin/python3" - "$VENV_DIR/base.yaml" templates/modes/mode-template.yaml <<'PY'
   import re, sys, yaml
   KEYS = ['slug', 'name', 'description', 'roleDefinition', 'whenToUse',
           'customInstructions', 'groups']
   SCALARS = ['roleDefinition', 'whenToUse', 'customInstructions']
   def load(path):
       text = re.sub(r'\{\{[A-Z0-9_]+\}\}', 'dummy', open(path, encoding='utf-8').read())
       assert '{{' not in text, path + ': unreplaced token'
       mode = yaml.safe_load(text)['customModes'][0]
       assert all(k in mode for k in KEYS), path + ': missing key'
       assert 'subagent' in mode['groups'], path + ': subagent group missing'
       return mode
   base, new = load(sys.argv[1]), load(sys.argv[2])
   assert base['groups'] == new['groups'], 'groups list changed'
   for k in SCALARS:
       it = iter(new[k].split('\n'))
       assert all(any(b == n for n in it) for b in base[k].split('\n')), \
           k + ': baseline lines are not an ordered subsequence'
   print('YAML check passed: seven keys, subagent group, baseline lines kept in order')
   PY
   rc=$?; rm -rf "$VENV_DIR"; exit $rc
   # Expected: "YAML check passed: ..." and exit code 0
   ```
7. Verify frozen history boundary against `7c2a62a` (the commit before the prompt was added; the prompt
   file is the single addition):
   ```bash
   git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references
   # Expected: only "A	phase-planning-prompts/phase-15-prompt.md"
   ```
8. Verify the installer dry run in an isolated home (Phase 14 lesson):
   ```bash
   HOME=$(mktemp -d) bash install.sh --dry-run
   # Expected: "would install 9 skill(s)", "Installing 8 agent file(s)", nothing from templates/
   ```
9. Verify the unifier baseline WARN and the S-24 rule:
   ```bash
   bash scripts/validate-skill.sh skills/core/support-research-unifier
   # Expected: WARN "uses_subagents: false but spawn_subagent found in body", then PASS (as at baseline)
   git diff "$(git merge-base HEAD main)" -- . ':!specs' | grep "^+" | grep -E "/Users/|/home/"
   # Expected: no output (specs/ is excluded because the plan quotes the pattern)
   ```

#### Documentation Updates

- `specs/validation.md` updated with full Phase 15 validation matrix, evidence commands, and gate sign-offs (`V15-01` to `V15-24`).

#### Risks and Migration Considerations

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Validation script fails on new reference file format | Low | High | T15-33 tests all scripts early in Workstream G before final gate sign-off. |
| Undetected deletion in mode template during additive merge | Low | High | T15-36 enforces strict `git diff` check verifying 0 deleted lines. |
| Self-matching gate rows in validation script output | Low | Medium | Standard bracket pattern `PAS[S]` used in all gate status checks; audit expected output uses `non-compliant=0`. |
| An unpinned scope makes a diff non-empty after other workstreams merge | Medium | Medium | Diffs that assert "no change" for a workstream use the merge base with `main`, not `895ca4d`. |

#### Expected Affected Files or File Groups

```text
specs/validation.md
specs/plan.md
```

**Release blocker:** Yes.

---

## Phase 15 Dependency, Scope, and Governance Sections

### Non-Goals for Phase 15

- **No edit to any pre-existing file under `phase-planning-prompts/`, `specs/phases/`, or
  `external-references/`.** These are frozen history. The only exception is the newly added
  `phase-planning-prompts/phase-15-prompt.md`; `external-references/sdd-workflower.yaml` is a
  read-only source. Any check that asserts the boundary is scoped to pre-existing files and records
  its baseline commit (`7c2a62a`, the commit before the prompt was added; see the "Frozen-history
  exception" paragraph for why this check does not use `895ca4d`).
- **No new, renamed, or removed skill or persona** (nine skills, eight personas) and no change to
  any `agent_personas/` file. All nine skill directory names and eight persona file names stay.
- **No change to any `SKILL.md` body or line count.** The nine `SKILL.md` files change only in the
  `metadata.version` line, in Workstream D.
- **No change to the content of any reference file other than the added `## Contents` block.** The
  edits to the 31 reference files are insertions of the block and its `---` separator; no existing
  line, heading, table, code block, or example is modified, reworded, or reformatted. **One recorded
  exception (`DEC-15-03`, subject to the maintainer's answer to the T15-04 sub-question):**
  `skills/core/support-research-unifier/references/examples.md`, an already compliant file, has its
  unresolved Contents entry `- [Hand-Off Digest](#hand-off-digest-1)` replaced by
  `- [Hand-Off Digest](#hand-off-digest)` (one deleted and one added line; the only heading outside a
  code fence is `### Hand-Off Digest`). The prompt's Goal 3 says deviations are "listed and fixed"
  while its Non-Goals say "no link repair"; the plan resolves the tension by recording this single
  fix as an explicit, separately recorded exception. If the maintainer answers "record as
  follow-up", the exception is removed and the sections named in the T15-04 sub-question change.
- **No deletion or modification of any `templates/modes/mode-template.yaml` line.** The file
  receives additions only.
- **No repair of the `STEP 2` defect** in `templates/modes/mode-template.yaml`. The line is
  recorded in `mode-template.yaml.doc.md` as a follow-up and left unchanged.
- **No population of `modes/support-troubleshooter.yaml`.** It stays an empty placeholder; the mode
  merge is deferred and not scheduled.
- **No script, CI, or installer change.** `install.sh` and `install.ps1` are verified with
  `--dry-run` and need no logic or path change; a `## Contents` check in a script is future work
  (D8, `DEC-15-08`).
- **No change to skill runtime behavior or output format.**
- **No constitution amendment** unless the T15-01 search finds a contradicting line in
  `specs/constitution.md` (rule D-21).
- **`specs/tasks.md` is now populated** with `T15-01` to `T15-39` through `sdd-populate-tasks`; the
  planning task itself did not populate it.
- **`support-research-unifier` stays `uses_subagents: false`.** It is not converted, gains no
  persona, and keeps its `## Subagent Usage Patterns` N/A line; its baseline `validate-skill.sh`
  WARN (`uses_subagents: false but spawn_subagent found in body`) is unchanged.
- **No cross-skill runtime dependency.** No template or reference file makes one skill read another
  skill's reference file.
- **No move, rename, or deletion of any file that an earlier version installed or generated.**
- **No localization** of templates, reference files, or the mode template.

---

### Specs and Phase-Notes Update Tracker

| Document | Phase 15 update | Task | Note |
|----------|-----------------|------|------|
| `specs/plan.md` | Phase 15 section (this change); roadmap row In Progress to Complete | T15-18 | Rotation snapshots it |
| `specs/tasks.md` | Populated with `T15-01` to `T15-39` through `sdd-populate-tasks`; `[x]` only after verification | populated | Task IDs `T15-01` to `T15-39` |
| `specs/validation.md` | `V15-01` to `V15-24` mapped to `EC-15-*` (see "Validation Gate Matrix") | T15-39, T15-18 | Pre-tag gates (`V15-01` to `V15-21`) by T15-39; release gates (`V15-22` to `V15-24`) by T15-18; marked only after execution |
| `specs/decisions.md` | `DEC-15-01` to `DEC-15-13`, prefix row, index rows; status lines on earlier records only if D13 accepts them | T15-05 | D13 |
| `specs/risk-register.md` | `RSK-P15-*` rows and ID Convention sentence | T15-06 | |
| `specs/constitution.md` | None expected; confirm in T15-01 and T15-03 | none | An amendment would need maintainer approval (D-21, §9) |
| `specs/requirements.md` | None | none | Out of scope |
| `docs/ARCHITECTURE.md` | `templates/` tree comment; `mode-template.yaml.doc.md` entry if D9 accepts it | T15-02, T15-03 | Rules D-01 and D-02 |
| `templates/skills/README.md` | Subagent-guide row; `## Contents` rule | T15-02, T15-30 | One standard sentence (D7) |
| `templates/modes/README.md` | Status paragraph, counts, token groups, maintenance policy | T15-10 | Not subject to the additive-only rule |
| `specs/phases/phase-15/notes.md` | Created by `sdd-rotate-phase` with the plan, tasks, and validation snapshots | post-release | Outside the frozen-history check |
| `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md` | `[v1.14.0]` entry | T15-13 | |

---

### Dependencies

#### Dependency Ordering Justification

1. **B (decisions) precedes C, E, and F:** the templates, the reference files, and the mode template
   cite `DEC-15-01` to `DEC-15-13`, and authoring must not start while D6 to D13 are open (T15-04,
   T15-05).
2. **F precedes E:** the `## Contents` standard is defined in the reference templates first, and the
   31 live reference files follow it (T15-31 before T15-19 to T15-27). T15-01 (baseline audit and
   nine-skill matrix) precedes both.
3. **C is independent of E and F** and runs beside them; it needs no output of F.
4. **A ships twice:** an interim update (T15-02) that depends on T15-05 only and ships as the closing
   step of the first template PR (whichever of T15-29 and T15-31 merges first), so the documents
   describe files that exist in that PR; the other template task re-checks the documents before its
   own merge. T15-03 is the final pass after the last authoring change and verifies both. No cycle
   exists: neither T15-29 nor T15-31 depends on T15-02.
5. **G follows A, B, C, E, and F; D follows G:** validation covers the finished templates, reference
   files, mode template, and documents. Each validation task merges its own evidence through its own
   PR (Phase 14 lesson); T15-11 only confirms that every carrying PR is merged and that the pre-tag
   gates are marked (T15-39, then T15-11, then T15-12). The tag is created only after the pre-tag
   gates have passed (rule D-07).
6. **PR grouping:** one task, one PR, with its own gates. Grouping is fixed when `specs/tasks.md` is
   populated; the release PR (T15-15) and the doc-only close-out (T15-18) are separate.

#### Parallel Execution Opportunities

- T15-01 and T15-04 can start together.
- T15-05 and T15-06 can run in parallel once T15-04 completes.
- T15-07, T15-29, T15-30, and T15-31 can run in parallel after T15-05.
- T15-19 to T15-27 can run in parallel, one branch per skill directory, after T15-05 and T15-31.
- T15-09 and T15-10 can run in parallel with the reference-file tasks.
- T15-02 can run beside T15-08 (it is authored inside the first template PR).
- T15-33, T15-34, T15-35, and T15-36 can run in parallel; T15-37 and T15-38 can run in parallel.
  Independent suites run as parallel subagents with `name: "general"` (rule T-07) and are collected
  before continuing (T-09).

#### Technical Dependencies

- `bash` 3.2+ and standard Unix utilities (`grep`, `find`, `sed`, `awk`, `wc`, `date`, `diff`, `shasum`).
- `python3` with `pyyaml` in an ephemeral virtual environment for YAML parsing (constitution §3.3).
- `git` and `gh` CLI (`GH_HOST=github.ibm.com` for the GHE release).
- `scripts/validate-skill.sh`, `scripts/ci-validate.sh`, `scripts/ci-validate-openers.sh`,
  `scripts/ci-validate-personas.sh`, `scripts/validate_agent.py`, `scripts/sync-skill-versions.sh`,
  `scripts/validate-changelog.sh`, `scripts/release.sh` (dry run only).
- Bob skills `skill-creator` (§7.5) and `persona-creator` (§7.6). No new dependency is introduced, so
  no dependency record is needed (D-17).

#### Decision Dependencies

- **`DEC-15-01` to `DEC-15-13`** (Workstream B) require maintainer approval before Workstreams C, E,
  and F start.
- **Version bump level:** `MINOR` (`1.13.0` to `1.14.0`), recorded in `DEC-15-12`.
- **Release sequencing:** `v1.14.0` follows `v1.13.0`; no intermediate or later tag may exist.
- **Prior decisions relied on:** `DEC-11-02` item 5 (thread-dump analysis is always delegated through
  `spawn_subagent`; inline only as the reported failure fallback) and `DEC-C01` (Phase 06, "Rename
  and replacement model"; its Consequences state that T06-05 and T06-06 must implement the mandatory
  subagent delegation rule for `uses_subagents: true`) for the mandatory subagent delegation rule
  (`DEC-11-01` is the thread-dump analyst rename and is not the rule), `DEC-12-02` (the unifier uses
  no subagents and no persona), `DEC-14-03` and `DEC-14-11` (file-output reference and shared
  template), `DEC-14-09` (no status line on earlier records; the D13 precedent), and `DEC-P09`
  (provisions on `external-references/` and templates). `DEC-R04` and `DEC-T04` (item 3 of each
  makes delegation mandatory for `support-public-sf-response-writer` and `support-technote-writer`)
  are consistent with the rule and are cited as further precedent.

#### Inter-Phase Dependencies

- Depends on Phase 14 (`v1.13.0` baseline; the file-output reference standard is stable and is the
  reference template that already carries `## Contents`; `v1.13.0` is the release-sequencing
  predecessor).
- Depends on Phase 11 for the mandatory subagent delegation pattern that the templates adopt.
- Constitution §1.1 (frontmatter), §1.3 (500-line limit), §2.6 (phase plan format), §3.3 (venv),
  §7.5, §7.6, §8.1 (versioning), and §9 govern this phase.

---

### Exit Criteria

All exit criteria must be objectively verifiable before Phase 15 status transitions to `✅ Complete`
and before Git tag `v1.14.0` is published.

| ID | Criterion | Evidence | Workstream |
|----|----------|---------|-----------|
| EC-15-A1 | Structural documents (`docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md`) accurately reflect Phase 15 standards. | `git diff`; documentation reviews | A |
| EC-15-B1 | Maintainer decisions D1–D13 recorded as `DEC-15-01` through `DEC-15-13` with decision index and prefix table updated. | `grep -c "^## DEC-15-" specs/decisions.md` equals `13` | B |
| EC-15-B2 | `specs/risk-register.md` updated with all 50 `RSK-P15-*` risks and ID conventions. | `grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md` equals `50` | B |
| EC-15-C1 | `templates/modes/mode-template.yaml` contains all specified abstractions and mandatory subagent wording with 0 lines deleted against baseline `895ca4d`. | `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` deletions column is `0` | C |
| EC-15-C2 | `templates/modes/mode-template.yaml.doc.md` created with complete provenance and token mapping. | File existence; markdown validation | C |
| EC-15-C3 | Mode template YAML parse test passes in throwaway venv with dummy placeholder tokens, baseline lines remain an ordered subsequence, and the mandatory subagent wording is present at each D11 place (a) to (f). | Python YAML safe_load execution exit code 0; the wording greps of Workstream C Validation step 6 | C |
| EC-15-D1 | `VERSION` file contains `1.14.0` and all 9 `SKILL.md` frontmatter versions equal `"1.14.0"`. | `cat VERSION`; `grep "^  version:" skills/*/*/SKILL.md` | D |
| EC-15-D2 | `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` carry complete `[v1.14.0]` release entries with date from `date +%Y-%m-%d`. | File inspection; changelog validator | D |
| EC-15-D3 | Annotated Git tag `v1.14.0` exists locally and on remote; GitHub Release `v1.14.0` published. | `git tag -v v1.14.0`; GHE release URL | D |
| EC-15-E1 | All 31 non-compliant reference files under `skills/*/*/references/` carry valid, resolving `## Contents` sections, and the one deviation in `support-research-unifier/references/examples.md` is fixed. | `contents_audit skills/*/*/references` reports `files=54 non-compliant=0` | E |
| EC-15-E2 | Edits to the 31 reference files are strictly additive; zero non-Contents lines deleted or modified (exception: one deleted and one added line in the unifier `examples.md`, `DEC-15-03`). | `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md'` deletions column | E |
| EC-15-E3 | Zero lines modified in all 9 `SKILL.md` files (outside Workstream D version sync). | `git diff 895ca4d -- skills/*/*/SKILL.md` | E |
| EC-15-E4 | Subagent opener strings in all `subagent-guide.md` files remain intact and valid. | `scripts/ci-validate-openers.sh` exit code 0 | E |
| EC-15-F1 | All 4 SKILL templates retain `uses_subagents: false` as frontmatter default; the base, core, and specialized templates carry the two pre-written conditional blocks with mandatory delegation wording when `true`; the minimal template carries none. | Automated grep check over `templates/skills/` | F |
| EC-15-F2 | All 5 reference templates in `templates/skills/references/` contain valid `## Contents` sections. | Template audit script reports 5/5 compliant | F |
| EC-15-F3 | `templates/skills/skill-quality-checklist.md` contains explicit checks for mandatory subagent delegation (section 4 bold-row check, section 5 section and offload checks) and reference `## Contents` (section 8); the item count is 47. | Checklist file inspection; `grep -c "^- \[ \]"` | F |
| EC-15-F4 | Skill template dry runs pass `scripts/validate-skill.sh` with line counts strictly under 500 lines; the `false` runs print no WARN (primary pair `false`/`true` on `SKILL.core.md`; `false` also on the other three variants; `true` also on the base and specialized variants; the minimal `true` case is "not applicable: switch variant"). | Dry run test log exit code 0; no `WARN` line in any `false` run | F |
| EC-15-G1 | `scripts/ci-validate.sh` and all individual CI validation scripts pass with exit code 0. | CI script execution output | G |
| EC-15-G2 | Quality checklist regression audit completed for all 9 skills with `support-research-unifier` opt-out recorded. | Quality checklist audit table | G |
| EC-15-G3 | `install.sh --dry-run` and `install.ps1 -DryRun` execute cleanly; nine skills and eight agent personas are listed and nothing from `templates/` is installed. | Installer dry-run output run with `HOME=$(mktemp -d)` | G |
| EC-15-G4 | Frozen history check confirms zero modifications to pre-existing files under `specs/phases/`, `external-references/`, and `phase-planning-prompts/`. | `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` lists only `A	phase-planning-prompts/phase-15-prompt.md` (baseline `7c2a62a`, the commit before the prompt was added) | G |
| EC-15-G5 | All 24 validation gates (`V15-01` through `V15-24`, mapped in "Validation Gate Matrix") in `specs/validation.md` marked `✅ PASS` (pre-tag gates by T15-39, release gates by T15-18). | `grep -E "^\| V15-" specs/validation.md \| grep -vc "✅ PAS[S]"` returns `0` after T15-18 | G |

#### Validation Gate Matrix

Each `V15-nn` row in `specs/validation.md` carries the gate, the evidence command, the phase of the
pipeline (pre-tag or release), the owning task, and the `EC-15-*` row it supports. `EC-15-G5` is the
aggregate of all 24 gates, so it has no gate of its own. Status cells use the bracket form
`✅ PAS[S]` and are marked only after the command has run. Release gates `V15-22` to `V15-24` gather
evidence before the tag (T15-12 to T15-14) and are marked by T15-18 after publication.

| Gate | Gate description | Evidence command | Stage | Task | EC row |
|------|------------------|------------------|-------|------|--------|
| V15-01 | Structural documents reflect the Phase 15 standards | `git diff --stat <merge-base>` over `docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md`; review | pre-tag | T15-03 | EC-15-A1 |
| V15-02 | `DEC-15-01` to `DEC-15-13` recorded; index and prefix rows updated | `grep -c "^## DEC-15-" specs/decisions.md` prints `13` | pre-tag | T15-05 | EC-15-B1 |
| V15-03 | `RSK-P15-*` rows and ID Convention sentence present; 50 risk IDs in the scheme `RSK-P15-<letter><nn>` (the 50 rows of "Known Risks for Phase 15", including the rows for the folded-scalar and check 9 risks) | `grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md` prints `50` (anchored to the line start, so this gate row cannot match it); `grep -c "Phase 15 risks use the prefix" specs/risk-register.md` prints `1` | pre-tag | T15-06 | EC-15-B2 |
| V15-04 | Mode template additive only: zero deleted lines; zero project-specific strings | `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` prints a deletions column of `0` (the old `grep "^-" \| grep -v "^---"` form is not used because it also hides a deleted `---` line) | pre-tag | T15-36 | EC-15-C1 |
| V15-05 | `mode-template.yaml.doc.md` exists; token counts in `templates/modes/README.md` match the template | `test -f` and the token-count command of T15-10 | pre-tag | T15-10, T15-36 | EC-15-C2 |
| V15-06 | Mode template parses with dummy tokens, seven keys, `subagent` group, `groups` unchanged, baseline lines kept as an ordered subsequence, and the mandatory subagent wording is present at each D11 place (a) to (f) | The venv YAML check of Workstream G step 6, plus the Workstream C Validation step 6 greps (bracket patterns, so no gate row matches itself): `grep -n "MUST ALWAYS OFFLOA[D] AND DELEGATE"`, `grep -n "SUBAGENT DELEGATION — MANDATOR[Y]"`, `grep -n "spawn_subagen[t]"`, `grep -n "^ *2[1-9]\. "`, and `grep -n "^#.*subagen[t]"` on `templates/modes/mode-template.yaml`. Expected: (a) the block heading once and the `MUST ALWAYS OFFLOA[D] AND DELEGATE` sentence inside it, before baseline `**TEAM CONFIGURATION:**`; (b) at least one `2[1-9].` item with `spawn_subagen[t]` after item 20; (c) a `spawn_subagen[t]` bullet between step 5 and step 6 of the WORKFLOW PATTERN; (d) item `11.` after item 10 and a qualifying sentence after the "Direct execution is allowed only when" list; (e) a clause after the `Remember:` paragraph and before `groups:`; (f) a `#` comment line naming the `subagent` group above line 1 | pre-tag | T15-36 | EC-15-C3 |
| V15-07 | All 54 live reference files and 5 reference templates carry a resolving `## Contents`; the unifier `examples.md` deviation is fixed | `contents_audit` prints `files=59 non-compliant=0` | pre-tag | T15-34 | EC-15-E1 |
| V15-08 | Reference-file edits are additive only (apart from the recorded deviation line) | `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md'` shows zero deleted lines for every file except exactly one deleted and one added line (`1	1`) in `skills/core/support-research-unifier/references/examples.md` (the `DEC-15-03` exception; with a "follow-up" answer to the T15-04 sub-question the expected deletion count is zero everywhere) | pre-tag | T15-34 | EC-15-E2 |
| V15-09 | Zero lines changed in the nine `SKILL.md` files before the version sync | `git diff 895ca4d -- skills/*/*/SKILL.md` is empty | pre-tag | T15-34 | EC-15-E3 |
| V15-10 | Subagent openers intact in all eight personas | `bash scripts/ci-validate-openers.sh` exits 0 | pre-tag | T15-33 | EC-15-E4 |
| V15-11 | Four SKILL templates keep `uses_subagents: false`; the base, core, and specialized templates carry the two pre-written conditional blocks (bold row, `## Subagent Delegation` section) with the mandatory wording; `SKILL.minimal.md` carries no pre-written block and no literal `spawn_subagent` | `grep -n "^  uses_subagents: false" templates/skills/SKILL*.md` prints 4 lines; `grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE" templates/skills/SKILL.md templates/skills/SKILL.core.md templates/skills/SKILL.specialized.md` is at least 2 per file; `grep -c "spawn_subagen[t]" templates/skills/SKILL.minimal.md` prints `0` | pre-tag | T15-35 | EC-15-F1 |
| V15-12 | Five reference templates carry a resolving `## Contents` | `contents_audit templates/skills/references` prints `files=5 non-compliant=0` | pre-tag | T15-35 | EC-15-F2 |
| V15-13 | Quality checklist carries the delegation checks (section 4 bold-row check, section 5 section and offload checks) and the Contents checkbox (section 8); item count updated from 43 to 47 and mirrored in the `.doc.md` | Checklist inspection; `grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md` prints `47` (43 baseline + 1 + 2 + 1; T15-30 records the final count) | pre-tag | T15-35 | EC-15-F3 |
| V15-14 | Template dry runs pass `validate-skill.sh`; sizes under 500 lines; every `false` dry run prints no WARN. Runs: `false` and `true` on `SKILL.core.md` (primary pair); `false` on `SKILL.md`, `SKILL.specialized.md`, and `SKILL.minimal.md`; `true` on `SKILL.md` and `SKILL.specialized.md`; the `SKILL.minimal.md` `true` case is recorded as "not applicable: switch variant" | T15-32 dry-run log, exit 0; `wc -l`; the `false` runs print no `WARN` line (check 9 greps the whole body, comments included, for the literal `spawn_subagent`) | pre-tag | T15-32 | EC-15-F4 |
| V15-15 | CI suites pass: `ci-test.sh all`, `ci-validate.sh`, `ci-validate-personas.sh`, `validate_agent.py`, `validate-skill.sh` on nine skills | Each command exits 0, including `./scripts/ci-test.sh all` (usage `ci-test.sh [validate\|syntax\|all]`, default `all`) | pre-tag | T15-33 | EC-15-G1 |
| V15-16 | `support-research-unifier` baseline WARN unchanged (`uses_subagents: false but spawn_subagent found in body`, then PASS) | `bash scripts/validate-skill.sh skills/core/support-research-unifier` output compared with the baseline | pre-tag | T15-33 | EC-15-G1 |
| V15-17 | Quality-checklist regression for nine skills; unifier opt-out recorded | Audit table in `specs/validation.md` | pre-tag | T15-37 | EC-15-G2 |
| V15-18 | Installer dry run lists nine skills and eight agent personas; nothing from `templates/` | `HOME=$(mktemp -d) bash install.sh --dry-run`; `install.ps1 -DryRun` at command level if `pwsh` is missing | pre-tag | T15-38 | EC-15-G3 |
| V15-19 | Frozen history unchanged (baseline `7c2a62a`, the commit before the prompt was added; against `895ca4d` the output would be empty) | `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` lists only `A	phase-planning-prompts/phase-15-prompt.md` | pre-tag | T15-38 | EC-15-G4 |
| V15-20 | Companion Skills, workflow sections, and persona files unchanged | `git diff <merge-base> -- agent_personas/` is empty; `SKILL.md` diff of V15-09 | pre-tag | T15-34 | EC-15-E2 |
| V15-21 | S-24: no absolute path or user name in new or edited files (T15-34 runs after the template, mode-template, and reference-file tasks T15-10, T15-28, T15-29, T15-30, T15-31) | `git diff <merge-base> -- . ':!specs' \| grep "^+" \| grep -E "/Users/\|/home/"` prints nothing | pre-tag | T15-34 | EC-15-G1 |
| V15-22 | `VERSION` is `1.14.0` and all nine `metadata.version` values equal `"1.14.0"` | `cat VERSION`; `grep -h "  version:" skills/*/*/SKILL.md \| sort \| uniq -c` | release | T15-12, T15-18 | EC-15-D1 |
| V15-23 | Release notes and changelog entry carry the date and the two statements | `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.14.0\]" CHANGELOG.md` | release | T15-13, T15-18 | EC-15-D2 |
| V15-24 | Annotated tag and GHE release exist and are not a draft | `git ls-remote --tags origin refs/tags/v1.14.0`; `GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName` | release | T15-17, T15-18 | EC-15-D3 |

---

### Maintainer Decisions Required (before implementation)

D1 to D5 are resolved by the planning prompt and recorded as decisions without a maintainer choice.
`DEC-15-##` numbers follow the decision number (`D<n>` is recorded as `DEC-15-<nn>`).

**Batching (T15-04).** The first question offers "accept all recommendations, list exceptions". If the
maintainer accepts, only the listed exceptions are asked, one decision per turn; otherwise each open
decision is asked in turn. Every answer is recorded as given; an accepted recommendation is recorded
as accepted, not as an inferred choice. D13 is presented together with the `DEC-14-09` precedent, and
D10 and D11 with the insertion-point table of Workstream C.

| ID | Decision | Options | Recommendation | Recorded as |
|----|----------|---------|----------------|-------------|
| D1 | Mandatory subagent delegation in the skill templates (resolved, not open) | Mandatory when `uses_subagents` is `true`, in the wording the live skills use; or keep subagents optional | Fixed requirement | `DEC-15-01` |
| D2 | `## Contents` in every reference file (resolved, not open) | Every reference template and every skills reference file carries the section; or ad-hoc structures | Fixed requirement | `DEC-15-02` |
| D3 | Scope of Goal 3 (resolved, not open) | All non-compliant reference files in `skills/`, with the confirmed list recorded; or defer to later skill updates | Fixed requirement. The record also lists the one deviation in an already compliant file (`support-research-unifier/references/examples.md`: entry `#hand-off-digest-1` becomes `#hand-off-digest`) as an explicit exception to "additions only", because the prompt says deviations in the 23 compliant files are listed and fixed. **Sub-question asked in T15-04:** keep the one-line anchor fix in `support-research-unifier/references/examples.md`? The prompt's Goal 3 says deviations are "listed and fixed", but its Non-Goals say "no link repair". Options: **fix** (recommended) or **record as follow-up**. The recorded answer is "fix" only if the maintainer answers so. If the answer is "follow-up", these plan sections change: T15-24 (drop the `examples.md` fix), Workstream E scope and acceptance (the unifier exception and the one-deleted-one-added-line allowance), V15-07 (the audit then ends at `non-compliant=1`, the deviation listed as a follow-up), V15-08 (zero deletions, no exception), the release notes of T15-13 ("31 files gained `## Contents`; 1 anchor corrected in an already compliant file" becomes "31 files gained `## Contents`"), and the Non-Goals exception bullet | `DEC-15-03` |
| D4 | Mode template enhancement by additions only (resolved, not open) | Additions only, zero deletions; or refactor existing lines | Fixed requirement | `DEC-15-04` |
| D5 | Frontmatter default (resolved, not open) | `uses_subagents: false` stays in all four SKILL templates with a conditional mandatory body; or switch the default to `true` | Fixed requirement | `DEC-15-05` |
| D6 | Placement and wording in the SKILL templates | Where `## Subagent Delegation` sits (six live skills put it after `## Workflow` and before `## Hand-off`, the Atlassian investigator before `## Output Format`, the thread-dump skill before `## Mandatory Rules`), the text of the bold Mandatory Rules row (seven skills carry it, at the `SKILL.md` lines of the nine-skill matrix; `support-internal-sf-ps-writer` has a plain row at line 67), placeholders for persona and delegated work, the failure-fallback paragraph in full or reduced, the form of the conditional wording, and the projected size of a filled-in skill. Conditional form: (a) pre-written text inside conditional comments, which the author unwraps for `true` and deletes entirely (comments included) for `false`; or (b) a pre-written visible section that the author deletes for `false` | Majority position observed in the live skills (before the Hand-off and Companion Skills sections); placeholders for persona and work; fallback paragraph in full; form (a) with **two** conditional comment blocks in each of `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md`: (1) in the Mandatory Rules table area, a comment that holds the pre-written bold row with placeholders and says "when `uses_subagents` is `true` the author MUST add this bold row"; (2) before the `## Companion Skills` heading, a comment that holds the pre-written `## Subagent Delegation` section (placeholders, the `spawn_subagent` call pattern, the failure-fallback paragraph in full) and says "when `uses_subagents` is `true` the author MUST add this section"; the existing end-of-file comment, `### Subagent Usage Patterns` heading, and `N/A` line stay for the `false` case. `SKILL.minimal.md` carries no pre-written row or section; its Mandatory Rules area and tail comment state that a skill with delegatable work must use a variant that carries the section. For `false` the author deletes the pre-written blocks and their comments entirely (check 9 of `validate-skill.sh` greps the whole body, comments included, for the literal `spawn_subagent`). Projection: a delegation section is 28 to 35 lines in the live skills; the two comment blocks add about 47 lines (the row block about 7 lines; the section block about 35 lines from the technote skill plus about 5 lines of comment wrapper), so the templates as shipped are about 259, 232, and 242 lines for the base, core, and specialized variants (from 212, 185, and 195); a filled-in `true` skill is about the same minus the wrapper lines, a filled-in `false` skill returns to at most the baseline size, and the minimal variant stays at about 77 to 85 lines (a few comment lines only); T15-29 re-measures all four sizes from the final block lengths; the largest live skill is 401 lines against the 500-line cap (§1.3) | `DEC-15-06` |
| D7 | The `## Contents` standard | Heading `## Contents`; placement after the intro and before the first other `##` heading; separator rule; `##` entries required and `###` optional; GitHub slug anchors with `-1` suffix for duplicates (underscores kept; an em-dash heading gives a double hyphen, for example `## Part 1 — Workflow Audit Table` gives `part-1--workflow-audit-table`; backticks are stripped); treatment of placeholder headings in `subagent-guide.md` and `troubleshooting.md`; exemptions for short files | No exemption; `##` entries required, `###` optional. Placement: the block goes after the intro, and after the intro's own `---` where one already exists (25 of the 31 files), so that no separator is doubled; the block ends with exactly one `---` before the first other `##` heading. The six files without an intro `---` (`support-internal-sf-ps-writer/references/subagent-guide.md` and five `support-technote-writer` files: `article-types-and-templates`, `evidence-and-reproducibility`, `examples`, `input-contract`, `output-contract`) receive the block and its own `---`. Placeholder headings are listed as written, and authors regenerate the list after replacing them (`## \`<persona-1-name>\``, `## Failure Mode 1 — <Failure Mode Title>`); the `.doc.md` rule and the checklist item say the same | `DEC-15-07` |
| D8 | Enforcement | A checkbox in the quality checklist only; or also a check in `scripts/validate-skill.sh` or a CI script | Checkbox only; no script change in Phase 15; record a script check as future work with the audit command as interim evidence | `DEC-15-08` |
| D9 | Provenance and README for the enhanced mode template | Add `templates/modes/mode-template.yaml.doc.md` and change `templates/modes/README.md`; or leave both unchanged | Add the `.doc.md`; the README states that Phase 15 enhanced the template by additions only, keeps the "generic, not a support-troubleshooter mode, copy it" policy, and changes the maintenance-policy sentence | `DEC-15-09` |
| D10 | Abstractions added to the mode template | For each of the seven candidates (confirmation gates, subagent delegation, subagent opener, timestamp rule, agent persona inventory, orchestrator operating rules, structured-workflow and example skeletons): add, add reduced, or skip; token names; insertion points; projected size; whether the review, documentation-search, and knowledge-capture workflows are skipped | Add all seven; skip the three workflows the baseline already has; project the size (baseline 734 lines) | `DEC-15-10` |
| D11 | Placement of the mandatory-subagent wording in the mode template | Six places: (a) `roleDefinition` block, (b) CRITICAL RULES items 21 and up, (c) a bullet at the end of WORKFLOW PATTERN step 5, (d) a PARENT MODE ROLE item and a qualifying sentence, (e) a closing clause, (f) a comment header on the `subagent` group; or one place only; and how the rule reconciles with "never spawn a subagent for simple reads" | (a) as the authoritative block plus (b), (c), (d), (e), (f); the simple-read limit stays as a scoped exception inside (a) | `DEC-15-11` |
| D12 | Version bump level | MINOR `1.13.0` to `1.14.0`; or PATCH `1.13.1` | MINOR (maintainer-specified); no skill behavior changes, but templates, the reference-file structure, and the template set change (§8.1 does not list the case exactly) | `DEC-15-12` |
| D13 | Earlier statements that subagents are optional in templates and decision records. Planning search of `specs/decisions.md`: `DEC-G06` (`uses_subagents` enrichment scheduled for a later phase), `DEC-J04`, `DEC-R04`, and `DEC-T04` (the `uses_subagents: true` records) are the candidates; none of them says that subagents are optional in the templates, and `DEC-R04` and `DEC-T04` already make delegation mandatory. `decisions.md` has no record titled "Phase 03 template decisions"; Phase 03 content lives in the frozen `specs/phases/phase-03/`, which is never edited | A "Superseded by `DEC-15-##`" status line on the records T15-05 lists as affected (possibly none), text unchanged, through a `docs(specs):` PR with maintainer approval; or leave every earlier record untouched and rely on `DEC-15-01` (the `DEC-14-09` precedent). Frozen snapshots under `specs/phases/` get no status line in either option | Leave earlier records untouched when the T15-01 re-run of the search confirms the planning result (no record states that subagents are optional in templates); otherwise a status line on the exact records found. The maintainer chooses with the `DEC-14-09` precedent in view | `DEC-15-13` |

---

### Planning Inspection Findings

The repository inspection required by the planning prompt found the following (baseline commit
`895ca4d` named by the prompt, the commit that added `phase-planning-prompts/phase-15-prompt.md`;
`7c2a62a` is the commit before it, which rotated the Phase 14 snapshot and opened Phase 15; the two
trees differ by exactly the prompt file, `git diff --name-status 7c2a62a 895ca4d` prints only
`A	phase-planning-prompts/phase-15-prompt.md`; `VERSION` `1.13.0`, tag `v1.13.0`; constitution `1.17`).

**Current structure and conventions**

- `skills/core/` holds eight skills; `skills/specialized/` holds `qradar-thread-dump-investigator`;
  `agent_personas/core/` holds seven personas and `agent_personas/specialized/` one. No count changes.
- `DEC-11-##` to `DEC-14-##` exist; `DEC-15-##` and `RSK-P15-*` are new.
- `templates/` is not installed: the planning search for `templates` in `install.sh`, `install.ps1`,
  and `scripts/` found no hit. T15-01 re-reads the scripts to confirm that none rejects a Contents
  section.
- `uses_subagents`: eight of the nine skills declare `true`; `support-research-unifier` declares
  `false` by design. The four SKILL templates ship `false` and treat the delegation block as
  conditional; Phase 15 keeps the default and makes the body wording mandatory when the flag is `true`.

**Template inventory (`templates/skills/`, line counts by `wc -l` at the baseline)**

| File group | Files (lines) |
|------------|---------------|
| SKILL templates | `SKILL.md` (212), `SKILL.core.md` (185), `SKILL.specialized.md` (195), `SKILL.minimal.md` (77) |
| SKILL template `.doc.md` files | `SKILL.md.doc.md` (132), `SKILL.core.md.doc.md` (102), `SKILL.specialized.md.doc.md` (103), `SKILL.minimal.md.doc.md` (92) |
| Supporting templates | `README.md` (142), `skill-quality-checklist.md` (82; `.doc.md` 61), `install-test-report.md.template` (111; `.doc.md` 70) |
| Reference templates | `companion-skills.md` (90), `cross-skill-map.md` (82), `file-output.md` (276; carries `## Contents`), `subagent-guide.md` (223), `troubleshooting.md` (159) |
| Reference template `.doc.md` files | five files (69, 73, 87, 86, 66) |

Five operational reference templates exist: one carries `## Contents` and four do not.

**Mode template inventory (`templates/modes/`)**

- `templates/modes/mode-template.yaml`: 734 lines, 733 newline characters (the final line `- mode` has
  no trailing newline), SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`,
  99 distinct `{{TOKEN}}` tokens on 108 lines.
- Known baseline defect at baseline lines 654 to 657: the `STEP 2` line has no closing bold marker. It
  is recorded and left unchanged.
- `external-references/sdd-workflower.yaml`: 646 lines, valid YAML, read-only.

**Reference-file audit (54 live files across nine skills; T15-01 re-runs it)**

- **Compliant, 23 files carrying `## Contents`:** `support-ibm-knowledge-search` 3
  (`output-contract.md`, `query-strategy.md`, `product-knowledge-contract.md`);
  `support-internal-sf-ps-writer` 6 (`input-contract.md`, `output-contract.md`,
  `section-writing-guide.md`, `file-output.md`, `examples.md`, `troubleshooting.md`);
  `support-public-sf-response-writer` 1 (`file-output.md`); `support-research-unifier` 8
  (`input-contract.md`, `output-contract.md`, `file-output.md`, `claim-type-checks.md`,
  `evidence-normalization.md`, `verdict-rules.md`, `examples.md`, `report-file.md`);
  `support-technote-writer` 1 (`file-output.md`); `support-web-knowledge-search` 4
  (`output-contract.md`, `source-quality.md`, `propel-web-search-contract.md`,
  `citation-and-conflict-rules.md`).
- **Non-compliant, 31 files:** listed per skill in Workstream E (6 + 2 + 1 + 6 + 6 + 1 + 6 + 2 + 1).
- **Deviation in a compliant file, 1 file:** `support-research-unifier/references/examples.md` (the
  entry `#hand-off-digest-1` does not resolve; the correct anchor is `#hand-off-digest`). The other
  22 compliant files have no deviation under the standard of decision D7 (the optional `###`
  entries of the unifier `examples.md` are allowed).
- **Baseline result of the audit command below:** `files=59 non-compliant=36` (31 skill files, 4
  reference templates, 1 deviation).

**Nine-skill matrix (baseline, re-run by T15-01; expected values after Phase 15)**

| Skill | `SKILL.md` lines | `uses_subagents` | Subagent Delegation (lines) | Delegation row in Mandatory Rules (`SKILL.md` line) | Reference files | Lacking Contents before | Lacking after |
|-------|------------------|------------------|-----------------------------|------------------------------------------------------|-----------------|-------------------------|---------------|
| `support-atlassian-investigator` | 348 | `true` | 258 to 285 | bold row, line 319 | 6 | 6 | 0 |
| `support-ibm-knowledge-search` | 359 | `true` | 294 to 323 | bold row, line 86 | 5 | 2 | 0 |
| `support-internal-sf-ps-writer` | 281 | `true` | 203 to 234 | plain row, line 67 (no bold) | 7 | 1 | 0 |
| `support-local-codebase-search` | 344 | `true` | 239 to 267 | bold row, line 84 | 6 | 6 | 0 |
| `support-public-sf-response-writer` | 401 | `true` | 333 to 364 | bold row, line 87 | 7 | 6 | 0 |
| `support-research-unifier` | 292 | `false` (opt-out) | none (`## Subagent Usage Patterns` carries the N/A line) | none | 9 | 1 missing, 1 deviation | 0 |
| `support-technote-writer` | 400 | `true` | 326 to 360 | bold row, line 94 | 7 | 6 | 0 |
| `support-web-knowledge-search` | 389 | `true` | 323 to 353 | bold row, line 89 | 6 | 2 | 0 |
| `qradar-thread-dump-investigator` | 235 | `true` | 109 to 136 | bold row, line 142 | 1 | 1 | 0 |
| **Total** | unchanged except `metadata.version` values | 8 `true`, 1 `false` | 8 sections | 7 bold rows, 1 plain row | 54 | 31 missing + 1 deviation | 0 |

The row lines were measured with `grep -n` over each `## Mandatory Rules` table; T15-01 re-measures
them. After Phase 15 every column except "Lacking Contents" is unchanged; no `SKILL.md` line count
changes (Workstream D changes only `metadata.version` values). Measured with `grep -n "^## "`: six
of the eight delegating skills place the section after `## Workflow` and before `## Hand-off`
(`support-ibm-knowledge-search`, `support-internal-sf-ps-writer`, `support-local-codebase-search`,
`support-public-sf-response-writer`, `support-technote-writer`, `support-web-knowledge-search`);
`support-atlassian-investigator` places it after `## Investigation Workflows` and before
`## Output Format` (it has no Hand-off section); the thread-dump skill places it after
`## Companion Skills` and before `## Mandatory Rules`. In every skill but the thread-dump skill it
precedes `## Companion Skills`. Of the seven bold-row skills,
six put the row directly after the `ask_followup_question` row and `support-atlassian-investigator`
puts it first in the table; `support-internal-sf-ps-writer` has the plain row directly after the
`ask_followup_question` row.

**Reproducible audit command**

The command is documented once here and reused by every task and gate that cites "the audit". It
uses only `git`, `python3`, and the standard library (no `pyyaml`), runs from the repository root, is
scoped to tracked files through `git ls-files`, is pasted into a shell or saved to a throwaway path
outside the repository (it is not a repository script; scripts are a non-goal), and takes an optional
list of reference directories (default: `skills/*/*/references` and `templates/skills/references`).
For each reference file (not `.doc.md`) it reports a problem when:

- no `## Contents` heading exists outside code fences;
- the `## Contents` heading is not before the first other `##` heading outside code fences;
- a `##` heading after the section has no entry, or an entry does not resolve to a heading outside
  code fences (the GitHub slug rule with the `-1` suffix for duplicates, counted outside fences only);
- the next non-list line after the entries is not `---`.

Headings inside code fences are ignored in every step. `###` entries are optional and are checked
only for resolution.

```bash
contents_audit() {
python3 - "$@" <<'PY'
import re, subprocess, sys

FENCE = chr(96) * 3


def slug(text):
    return re.sub(r'[^\w\- ]', '', text.strip().lower()).replace(' ', '-')


dirs = sys.argv[1:]
specs = [d.rstrip('/') + '/*.md' for d in dirs] or [
    'skills/*/*/references/*.md', 'templates/skills/references/*.md']
files = [f for f in subprocess.check_output(
    ['git', 'ls-files', '--'] + specs, text=True).split('\n')
    if f and not f.endswith('.doc.md')]
bad = 0
for f in files:
    lines = open(f, encoding='utf-8').read().split('\n')
    fence, heads = False, []
    for i, line in enumerate(lines):
        if re.match(r'^\s*(' + FENCE + '|~~~)', line):
            fence = not fence
            continue
        m = None if fence else re.match(r'^(#{1,6}) (.+?)\s*$', line)
        if m:
            heads.append((i, len(m.group(1)), m.group(2)))
    seen, anchor_of = {}, {}
    for i, lvl, t in heads:
        s = slug(t)
        n = seen.get(s, 0)
        seen[s] = n + 1
        anchor_of[i] = s if n == 0 else '%s-%d' % (s, n)
    h2 = [h for h in heads if h[1] == 2]
    prob, ci = [], [h for h in h2 if h[2] == 'Contents']
    if not ci:
        prob.append('no Contents section outside code fences')
    else:
        c = ci[0][0]
        others = [h for h in h2 if h[2] != 'Contents']
        if others and others[0][0] < c:
            prob.append('Contents is not before the first other ##')
        after = {anchor_of[i]: lvl for i, lvl, t in heads if i > c}
        entries, j = [], c + 1
        while j < len(lines) and not lines[j].startswith('## ') \
                and lines[j].strip() != '---':
            m = re.match(r'^\s*- \[.*?\]\(#(.*?)\)\s*$', lines[j])
            if m:
                entries.append(m.group(1))
            j += 1
        miss = [a for a, lvl in after.items() if lvl == 2 and a not in entries]
        dead = [e for e in entries if e not in after]
        if miss:
            prob.append('missing entries: ' + ','.join(miss))
        if dead:
            prob.append('unresolved entries: ' + ','.join(dead))
        if j >= len(lines) or lines[j].strip() != '---':
            prob.append('no --- after the list')
    if prob:
        bad += 1
        print('NON-COMPLIANT: %s [%s]' % (f, '; '.join(prob)))
print('Audit summary: files=%d non-compliant=%d' % (len(files), bad))
sys.exit(1 if bad else 0)
PY
}
```

Usage: `contents_audit` (all 59 files) or `contents_audit skills/core/support-technote-writer/references`
(one skill; the exit status is `1` when any file is non-compliant). The baseline result is
`Audit summary: files=59 non-compliant=36`; the target after Phase 15 is `non-compliant=0`. The gate
rows and evidence use the bracket form, so no gate row text contains `NON-COMPLIANT` literally in a
form that the command output could match (use `non-compliant=0` as the expected summary line).

**Folded-scalar simulation (blank-line rule for the mode template; run at planning time, throwaway
copy and throwaway venv with `pyyaml`, both deleted afterwards).** In the baseline
`templates/modes/mode-template.yaml`, `roleDefinition` is a literal block scalar (`|-`, line 5) while
`whenToUse` (`>-`, line 92) and `customInstructions` (`>-`, line 197) are folded scalars, and `groups`
starts at line 724. In a folded scalar, adjacent lines at the same indent are joined into one parsed
line, so a new line appended directly after a baseline line changes that parsed line (the baseline
CRITICAL RULES items 17 to 20 parse as one long line) and the ordered-subsequence check of Workstream
G step 6 fails although the raw additive check (`git diff --numstat`, zero deletions) passes. The five
insertion points were simulated by inserting dummy text directly after each baseline anchor line
(item 20 at line 681, the PARENT MODE ROLE item 10 at line 211, the last "Direct execution is
allowed only when" bullet at line 218, the WORKFLOW PATTERN step 5 last bullet at line 413, and the
last line of the "Remember:" paragraph at line 722):

| Variant | Baseline lines missing from parsed `customInstructions` (`roleDefinition`, `whenToUse`: 0) | Result |
|---------|---------------------------------------------------------------------------------------------|--------|
| All five inserted directly adjacent (no blank line) | 218 | FAIL |
| All five inserted after one blank line (blank line on the side facing baseline text) | 0 | PASS |
| Only the closing clause adjacent | 1 | FAIL |
| Only CRITICAL RULES item 21 adjacent | 15 | FAIL |
| Only the sentence after the "Direct execution" list adjacent | 217 | FAIL |
| Only PARENT MODE ROLE item 11 adjacent | 218 | FAIL |
| Only the step 5 bullet adjacent | 0 | PASS (the bullet is more indented than its neighbours and is kept as its own line) |

Conclusion: a blank line is needed for four of the five insertion points and none was needed for the
step 5 bullet in the simulation. The plan applies the blank-line rule to all five points uniformly
(it is harmless where not needed), and T15-07 records per insertion point whether a blank line is
needed after checking the neighbouring baseline lines. The `git diff --numstat` zero-deletion check
and the parsed ordered-subsequence check must both pass.

**Assumptions:** the maintainer accepts one decision per `DEC-15-##`; the 31-file list is re-confirmed
by T15-01 before any edit; `pwsh` may be unavailable on the validating host, in which case
`install.ps1 -DryRun` is verified at command level.

**Conflicts with repository state and prompt corrections**

- The prompt names baseline `895ca4d`, the commit that added the prompt file. The plan commits sit on
  top of `895ca4d` (`git diff --name-status 895ca4d HEAD` prints only `M	specs/plan.md`). Because
  `895ca4d` already contains the prompt file, the frozen-history check uses `7c2a62a` (the commit
  before the prompt was added) as its baseline, and the prompt file is the only expected addition;
  all other checks keep `895ca4d`.
- Line counts in this plan are `wc -l` values. An earlier planning pass that counted a trailing line
  reported one more line for some files (for example 213 instead of 212 for `SKILL.md`); the
  `wc -l` values are used.
- The prompt asks for no `specs/tasks.md` population; it held a Phase 15 placeholder, and the
  population was a follow-up that is now done (`T15-01` to `T15-39`).
- `scripts/release.sh` bundles several steps without per-step confirmation and conflicts with gates
  C-15 to C-19; Phase 15 uses it only as a `--dry-run` rehearsal.
- The `STEP 2` line of `mode-template.yaml` is a known defect that the additive-only rule forbids
  repairing; it is recorded as a follow-up.
- The prompt says that eight skills carry the bold Mandatory Rules row. Inspection finds seven:
  `support-internal-sf-ps-writer` expresses the same rule as a plain row (`Always delegate drafting
  to ... through spawn_subagent`) and carries no bold row. `SKILL.md` files are not edited, so the
  difference is recorded and informs decision D6 (the template row is bold, as in the seven).
- The prompt expects 31 non-compliant skill reference files. The audit command finds 31 files
  without the section, plus one deviation inside an already compliant file
  (`support-research-unifier/references/examples.md` lists `#hand-off-digest-1`, but its only
  heading outside a code fence is `### Hand-Off Digest`, so the anchor is `#hand-off-digest`),
  plus four reference templates: 36 non-compliant of 59 files in total. The deviation fix is one
  line inside the existing Contents block and is recorded in `DEC-15-03`.
- The `## Subagent Delegation` sections in the eight skills are 28 to 35 lines long, not roughly 25.
  The size projection in decision D6 uses 35 lines.
- `templates/skills/install-test-report.md.template` and its `.doc.md` contain no subagent or
  `references/` text (zero hits), so they are inspected and left unchanged.

**Frozen-history exception:** `phase-planning-prompts/`, `specs/phases/`, and `external-references/`
are frozen history. `phase-planning-prompts/phase-15-prompt.md` is a newly added file and the only
exception. Any check that asserts these locations are unchanged is scoped to pre-existing files
(T15-38). **Baseline ref for the check: `7c2a62a`.** The `specs/phases/phase-15/` snapshot is created
by `sdd-rotate-phase` after the tag and the GHE release, so it is outside the check.

**Why two baselines exist.** `7c2a62a` is the commit before the prompt was added; `895ca4d` is the
commit that added it (`git diff --name-status 7c2a62a 895ca4d` prints only
`A	phase-planning-prompts/phase-15-prompt.md`). The frozen-history check uses `7c2a62a`: against
`895ca4d` the command `git diff --name-status 895ca4d -- phase-planning-prompts specs/phases
external-references` prints nothing, because that commit already contains the prompt file, so the
expected single `A` line could never appear. Against `7c2a62a` it prints exactly
`A	phase-planning-prompts/phase-15-prompt.md`. Every other diff in this plan (template, skill, mode,
and spec diffs) uses `895ca4d`. T15-01 records `git rev-parse 895ca4d` and `git rev-parse 7c2a62a` (full
SHAs at planning time: `895ca4d60fceadca41120b25b650c6b932817876` and
`7c2a62a17fcdfa24d05f37f97b124cda47330d26`).

**Follow-up (not part of this plan):** `specs/tasks.md` is populated with the task IDs `T15-01` to
`T15-39` defined above (done through `sdd-populate-tasks`); after the tag and GHE
release, rotate the phase with `sdd-rotate-phase` (creates `specs/phases/phase-15/` including
`notes.md`).

---
