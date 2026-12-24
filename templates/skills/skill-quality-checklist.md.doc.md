# skill-quality-checklist.md — Template Documentation

> **This file is an authoring aid.** It documents the checklist for maintainers. It must not be
> copied into a skill. Only `skill-quality-checklist.md` itself is used during review.

## Purpose

A manual review checklist covering all quality dimensions that matter when enhancing an existing
skill: frontmatter completeness and field order, trigger phrases, body structure and line budget,
the mandatory `ask_followup_question` rule, subagent-free compliance, output contract,
portability and platform neutrality, `references/` directory layout, companion-by-name linkage, and
tier-specific section requirements (core and specialized).

Use this checklist when enhancing an existing skill to confirm every constraint is met before
committing the change. It is not a creation scaffold — for a new skill, start from `SKILL.md`
(or a tier variant) instead.

---

## How to Use

1. Open the skill's `SKILL.md` alongside this checklist.
2. Work through each section in order.
3. Check each item that passes; leave unchecked items as required fixes.
4. Resolve every unchecked item before submitting the change.
5. Do not copy this file into the skill directory.

---

## What the Checklist Covers

| Section | Items checked |
|---------|--------------|
| 1 — Frontmatter Completeness and Field Order | All required YAML fields present and correctly formed |
| 2 — Trigger Phrases | Description contains specific, PII-free trigger phrases |
| 3 — Body Structure and Line Budget | 500-line limit, 100-char soft limit, code-block syntax |
| 4 — Mandatory Rules Table | `ask_followup_question` row present and enforced |
| 5 — Subagent-Free Compliance | Skill runs directly in the main context with no subagent flags, spawning calls, delegation sections, or removed reference files |
| 6 — Output Contract | Skill states what it produces, where, and in what format |
| 7 — Portability and Platform Neutrality | No absolute paths, no tier-folder paths, no cross-directory links |
| 8 — `references/` Directory | Exists with at least `.gitkeep`; all linked files present; every reference file carries a valid `## Contents` section |
| 9 — Companion Mentions | Referenced by name only; no separate companion catalogue file under `references/` |
| 10 — Tier-Specific Items | Core: workflow position and hand-off; Specialized: Use When / Do Not Use When |

---

## Provenance

Authored in Phase 03 (T03-09). Covers requirements from the base `SKILL.md` template, all three
tier variants (`SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`), the portability
contract, `references/cross-skill-map.md` companion-by-name linkage rules, and the
subagent-free execution policy.

---

## Validation Expectations

- `skill-quality-checklist.md` contains exactly 45 `- [ ]` items (`grep -c '^- \[ \]'` returns `45`).
- Section 4 includes an item that references `ask_followup_question`.
- Section 5 includes items confirming subagent-free compliance (no subagent flag, no spawning tool calls, no delegation sections, and no removed subagent guide or companion catalogue reference files).
- Section 8 includes an item that requires a valid `## Contents` section in every reference file.
- Section 10 includes items that reference "tier".
- This file is present and declares itself an authoring aid that must not be copied into a skill.
