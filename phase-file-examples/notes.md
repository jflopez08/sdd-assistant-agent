# Phase 15 Retrospective and Snapshot Notes

- **Phase:** 15 — Authoring Templates, Reference-File Structure, and Release 1.14.0
- **Snapshot Date:** 2026-12-08
- **Status at Snapshot:** Complete — Release 1.14.0 Published (Git tag `v1.14.0` on commit `fdd73ff`; annotated tag object `0ca3d71`)
- **Governing Decisions:** [DEC-15-01](../../decisions.md) (mandatory subagent delegation in the skill templates), [DEC-15-02](../../decisions.md) (standard `## Contents` section in reference files), [DEC-15-03](../../decisions.md) (scope of Goal 3 and the anchor correction), [DEC-15-04](../../decisions.md) (mode template enhancement by additions only), [DEC-15-05](../../decisions.md) (`uses_subagents: false` default with conditional mandatory body), [DEC-15-06](../../decisions.md) (placement, wording, and conditional form in the SKILL templates), [DEC-15-07](../../decisions.md) (standard specification for `## Contents`), [DEC-15-08](../../decisions.md) (checklist enforcement of `## Contents`, no script change), [DEC-15-09](../../decisions.md) (mode template documentation and README provenance), [DEC-15-10](../../decisions.md) (abstraction additions to the mode template), [DEC-15-11](../../decisions.md) (placement of mandatory-subagent rules in the mode template), [DEC-15-12](../../decisions.md) (MINOR bump to v1.14.0), [DEC-15-13](../../decisions.md) (earlier decision records stay immutable)

---

## 1. Executive Summary

Phase 15 aligned the authoring templates with the nine live skills and gave every reference file one navigation standard. The four skill templates under `templates/skills/` now state that subagent delegation is mandatory whenever `uses_subagents` is `true`: the skill MUST ALWAYS OFFLOAD AND DELEGATE through `spawn_subagent`, with inline execution only as a reported failure fallback (`DEC-15-01`). The frontmatter default stays `uses_subagents: false` (`DEC-15-05`), and `support-research-unifier` remains the recorded opt-out. A standard `## Contents` section (anchor links to every `##` heading, closed by one `---`) was added to the four reference templates and then to 31 skill reference files across the nine skills.

The phase also enhanced `templates/modes/mode-template.yaml` by additions only (177 lines added, 0 deleted against baseline `895ca4d`; 123 distinct tokens against 99 at baseline), added `templates/modes/mode-template.yaml.doc.md`, and updated `templates/modes/README.md`. The quality checklist, the template `.doc.md` guides, the templates README, and `docs/ARCHITECTURE.md` were updated to match. `DEC-15-01` to `DEC-15-13` and 50 `RSK-P15-*` risks were recorded, and Release 1.14.0 was published (`1.13.0` to `1.14.0`, MINOR; `DEC-15-12`). No skill or persona was added, renamed, or removed (nine skills, eight personas), no `SKILL.md` body changed (only the `metadata.version` line), and no script, installer, persona, or `modes/` file changed.

All 39 planned tasks (T15-01 through T15-39) and all 24 validation gates (`V15-01` to `V15-24`) were executed, validated, and signed off. Tag `v1.14.0` exists locally and on `origin`, and the GHE release `v1.14.0` is published.

---

## 2. Workstream Deliverables Summary

| Workstream | Scope & Key Deliverables | Status |
|------------|--------------------------|--------|
| **A: Architecture and Structural Documentation Updates** | Inventories re-run against baselines `895ca4d` and `7c2a62a` (`contents_audit` printed `files=59 non-compliant=36`; nine-skill matrix confirmed); interim update of `templates/skills/README.md` and `docs/ARCHITECTURE.md`; final pass found no further gap. | Complete (T15-01, T15-02, T15-03) |
| **B: Decision Records and Maintainer Decisions** | Maintainer decisions D1 to D13 resolved; `DEC-15-01` to `DEC-15-13` recorded with 0 deleted lines against `895ca4d`; 50 `RSK-P15-*` risks added to the register (A 6, B 7, C 11, D 6, E 11, F 4, G 5). | Complete (T15-04, T15-05, T15-06) |
| **C: Mode Template Enhancement** | Plan and baseline metrics recorded; `mode-template.yaml` enhanced by insertions only (734 baseline lines kept in order); new `mode-template.yaml.doc.md`; `templates/modes/README.md` updated. | Complete (T15-07 to T15-10) |
| **D: Release Preparation and Publication (v1.14.0)** | 33 carrying PRs (#378 to #410) confirmed merged; `VERSION` set to 1.14.0 and nine `metadata.version` fields synced; release notes and `CHANGELOG.md` `[v1.14.0]` entry; pre-release audit and `release.sh --dry-run`; release PR #412 rebase-merged as `fdd73ff`; annotated tag pushed; GHE release published; release gates closed out. | Complete (T15-11 to T15-18) |
| **E: Skill Reference Files Contents Alignment** | `## Contents` added to 31 reference files in nine skills (6, 2, 1, 6, 6, 1, 6, 2, 1 files) plus the one-line anchor fix in `support-research-unifier/references/examples.md`; cross-check printed `files=54 non-compliant=0` with exactly one deleted line. | Complete (T15-19 to T15-28) |
| **F: Skill Template Updates** | Four SKILL templates carry two conditional comment blocks each (sizes 258, 231, 241, and 79 lines); `.doc.md` guides, README, and quality checklist updated; four reference templates gained `## Contents`; seven dry-run scaffolds validated with 0 `WARN`. | Complete (T15-29 to T15-32) |
| **G: Validation and Quality Gates** | Skill, persona, and CI scripts; `contents_audit` (`files=59 non-compliant=0`) and change-scope checks; template grep checks; mode template YAML parse and token scan; quality checklist regression over nine skills; installer dry run (9 skills, 8 personas, 0 `templates/` lines) and frozen-history check; 21 pre-tag gates recorded. | Complete (T15-33 to T15-39) |

---

## 3. Key Technical Achievements

1. **Conditional Mandatory Delegation in Four Templates:** `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` each carry the bold Mandatory Rules row and the `## Subagent Delegation` section as pre-written conditional blocks; `SKILL.minimal.md` gets a one-line rule and has 0 `spawn_subagent` literals. Seven scaffolds (`true` and `false` cases; `DEC-15-06`) passed `validate-skill.sh` with no `WARN` (`V15-14`).
2. **One `## Contents` Standard Everywhere (`DEC-15-02`, `DEC-15-07`):** The audit over all 59 reference files (54 skill files, 5 reference templates) reports `non-compliant=0`. Edits to the 31 skill files are purely additive; the only deleted line in `skills/` is the `#hand-off-digest-1` anchor fix (`DEC-15-03`).
3. **Mode Template Extended Without Touching Baseline (`DEC-15-04`):** The additions cover confirmation gates, subagent delegation and opener, timestamp rule, persona inventory, orchestrator operating rules, and neutral workflow skeletons, with the mandatory rule placed in all six planned locations (`DEC-15-11`). A venv YAML parse with dummy tokens confirmed seven keys, the `subagent` group, and every baseline line kept in order.
4. **Genericity Preserved (`DEC-15-10`):** SDD workflow bodies, SDD skill and persona names, `specs/` file names, and the source rules path were dropped from the template; the genericity greps print nothing and the tab count is 0.
5. **Minimal Collateral Change:** `git diff` against `895ca4d` shows 0 changed lines in all nine `SKILL.md` files and no change under `agent_personas/`; earlier decision records stay unedited (`DEC-15-13`); the frozen-history check against `7c2a62a` lists only `A	phase-planning-prompts/phase-15-prompt.md`.
6. **Installer Unaffected:** `install.sh --dry-run` listed 9 skills and 8 agents and no `templates/` line; `install.ps1 -DryRun` gave the same counts.
7. **Release Gates Proven Before and After Tagging:** 21 pre-tag gates were marked by T15-39 before release files were touched; `V15-22` to `V15-24` were marked only after publication (T15-18).

---

## 4. Lessons Learned

1. **A Parsed Check Catches What a Raw Check Cannot:** The first T15-36 run failed `V15-06` although the raw diff was clean (`176	0`): item `11.` had no blank line before it, so the `>-` folded scalar joined it to baseline item `10.`. This is the `RSK-P15-C03` case; the blank-line rule must be applied at every insertion next to same-indent baseline text.
2. **Gate Row Wording Carried Over Again:** Rows use the bracket form `"✅ PAS[S]"`, so the closing check `grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]"` returned exactly `0`.
3. **Pick the Right Baseline After Merges:** Once `main` carried every Phase 15 merge, `git merge-base HEAD main` equalled `HEAD`, so T15-34 ran the scope checks against `895ca4d`; the frozen-history check uses `7c2a62a` because `895ca4d` would flag the new prompt file.
4. **Self-Matching Check Text Needs a Recorded Exception:** The literal S-24 command printed one line against `895ca4d`, from the grep pattern text in `mode-template.yaml.doc.md`; stricter `/(Users|home)/[A-Za-z0-9_.-]+` and `jfls` checks printed nothing, so it was recorded as a documented false positive (`V15-21`).
5. **Cited and Re-Run Evidence Are Labelled:** Gates backed by task records are labelled "cited"; command-level gates `V15-02` and `V15-03` were re-run inline on the marking date.
6. **Parallel `general` Subagents for Independent Validation:** T15-33, T15-34, T15-36, and T15-38 each ran their independent checks in one turn and collected them before continuing; single-command greps (T15-35) ran inline.
7. **Throwaway Locations Keep Checks Safe:** Template dry runs, the YAML venv, and the installer check ran in `mktemp -d` directories (a throwaway `HOME` after a C-03 confirmation), and all were removed afterwards.

---

## 5. Deviations from Initial Plan

- **Mode template size below the projection:** `templates/modes/mode-template.yaml` ended at 910 lines (`wc -l`; 734 baseline plus 177 added), against the projected 980 to 1,040 lines recorded in T15-07 and `RSK-P15-C11` (`DEC-15-10`).
- **One extra line after the first T15-36 run:** T15-08 recorded 176 added lines; the failed first `V15-06` run led to one inserted blank line (maintainer-approved at the T15-36 gate), giving 177 added and 0 deleted. The README and `.doc.md` counts and line tables were recomputed.
- **Known baseline defect recorded, not repaired (`DEC-15-09`):** `**STEP 2: Follow the .bob/rules/coding-style.md` and `**STEP 3: Apply changes` (baseline lines 654 to 657) still lack closing bold markers; the additive-only rule kept them (`DEC-15-09`, T15-08, T15-09).
- **T15-08 body checkbox left unticked by mistake:** The Task Index showed T15-08 as done while its body checkbox stayed `[ ]`; it was corrected during rotation.
- **Reference-file counts (`DEC-15-03`):** 31 files gained `## Contents`; `file-output.md` in `support-public-sf-response-writer` already complied and was left unchanged, and `git diff --numstat v1.13.0` lists 32 reference files because of the anchor fix.
- **Extra doc-only PR:** T15-11 changed no file apart from its record and was committed in its own PR (#411) at the maintainer's request instead of riding with the release PR.
- **Tag created after the release PR merged:** PR #412 was rebase-merged into `main` as `fdd73ff`, then the annotated tag was created on that commit (T15-16) and pushed with the GHE release afterwards (T15-17). `main` was one docs-only `specs/tasks.md` commit ahead (`ff4e834`) when the tag was pushed; the tag was not moved.
- **Inline checks in T15-35:** The planned parallel subagents were not used because the checks are single-command greps.

---

## 6. Risks

All 50 `RSK-P15-*` risks were marked `🟢 Mitigated` at rotation (2026-12-08). Key mitigations by workstream:

- A (RSK-P15-A01 to A06: missed optional-subagent wording, docs ahead of templates, audit self-match, wrong frozen-history baseline) — mitigated by the T15-01 inventory, the T15-02 and T15-03 re-checks, the bracket-form gate evidence, and the `7c2a62a` baseline in T15-38.
- B (RSK-P15-B01 to B07: open decisions, decision without the maintainer's choice, rewritten earlier record, reused prefix, `DEC-12-02` misread) — mitigated by T15-04 (D1 to D13 answered one by one), T15-05 (0 deleted lines), and `DEC-15-13`.
- C (RSK-P15-C01 to C11: baseline line changed, scalar folding, SDD leakage, `subagent` group removed, scope creep into `STEP 2`) — mitigated by insertion-only edits (`177 0`), the parsed check in T15-36 that caught `RSK-P15-C03`, the genericity greps, and the recorded `STEP 2` follow-up.
- D (RSK-P15-D01 to D06: version sync skipped, tag before gates, guessed date, missing confirmation, dirty tree) — mitigated by the sync dry-run and re-run (nine `Skipped` lines), 21 gates verified before the release PR, `date +%Y-%m-%d`, and the C-15 to C-19 confirmations.
- E (RSK-P15-E01 to E11: anchor slugs, `description:` lines, duplicate headings, `skill-creator` not activated, rewrite instead of insertion) — mitigated by per-file `contents_audit`, `ci-validate-openers.sh`, and the numstat checks in T15-19 to T15-28.
- F (RSK-P15-F01 to F04: template over 500 lines, `spawn_subagent` literal in a `false` skill, drifting variants, broken anchors) — mitigated by the T15-32 dry runs (largest generated `SKILL.md` 245 lines) and the T15-35 greps.
- G (RSK-P15-G01 to G05: baseline-scoped diff, script failure, hidden mode template deletion, self-matching rows, dry runs reported as re-runs) — mitigated by the `895ca4d` re-runs, the T15-33 script results, `V15-04`, and "cited" and "re-run" labels.
- No 🔴 Open risks remain at phase close.

---

## 7. Carryover and Next Steps

- **Phase 16:** Not yet planned. Run `sdd-plan-next-phase` to draft the Phase 16 section in `specs/plan.md`, then `sdd-populate-tasks` to fill `specs/tasks.md`.
- **Deferred (unscheduled):** The support orchestrator mode merge (`modes/support-troubleshooter.yaml` remains an empty placeholder), including the verification stage deferred by `DEC-12-08`. The enhanced `templates/modes/mode-template.yaml` is a generic template, not that mode.
- **Deferred (`DEC-13-09`):** Wiring a progress-summary stage into the `support-troubleshooter` mode; the mode YAML stays an empty placeholder.
- **Future work (`DEC-15-08`):** An automated `## Contents` check in `scripts/validate-skill.sh` for a later tooling phase; Phase 15 enforces the standard through the quality checklist item and `contents_audit` only.
- **Known baseline defect (`DEC-15-09`):** The unclosed bold markers `**STEP 2` and `**STEP 3` in `templates/modes/mode-template.yaml` (baseline lines 654 to 657) remain recorded and not repaired.
- **Known baseline warning:** `validate-skill.sh` still prints `WARN: support-research-unifier — uses_subagents: false but spawn_subagent found in body (mismatch)` followed by `PASS`; unchanged from baseline.
- **Deferred (`DEC-13-11`):** Three remaining "(planned)" mentions outside the Companion Skills tables and the `templates/skills/SKILL.core.md` Companion Skills policy; recorded as future work.
- **Follow-up (`DEC-13-07`):** `external-references/ps-examples.txt` is tracked at baseline and contains real-looking names; any redaction or removal is a separate maintainer-approved action outside the frozen-history rule.
- **Follow-up (T14-28):** `support-research-unifier/references/examples.md` is not linked from its `SKILL.md`; `references/companion-skills.md` is absent in all eight core skills. Phase 15 left `SKILL.md` untouched, so both remain.
- **Known stale document (out of scope):** `specs/requirements.md` still carries the Phase 01 operational status table (6 skills, 6 personas).
- **Future work (`DEC-12-06`):** Dedicated skills for GitHub and IBM Status Page evidence; until then both are accepted as user-supplied evidence.
- **Deferred (pre-Phase-12 follow-ups):** Three decision follow-ups marked "Deferred/Conditional — not a release blocker" in `specs/decisions.md` remain unticked.
