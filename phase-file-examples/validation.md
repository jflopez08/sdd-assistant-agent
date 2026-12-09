# Validation — support-troubleshooter Agent for Bob

**Phase:** 15 — Authoring Templates, Reference-File Structure, and Release 1.14.0

**Status:** ✅ Complete — all 24 gates passed (21 pre-tag, 3 release)

---

> **Lifecycle notice**
>
> **At Phase 15 close:** The Phase 15 validation document will be snapshotted verbatim to
> `specs/phases/phase-15/validation.md` before any changes are made to this root file.
>
> **Prior phase validation** is archived in:
> - [`specs/phases/phase-01/validation.md`](phases/phase-01/validation.md) — Phase 01
> - [`specs/phases/phase-02/validation.md`](phases/phase-02/validation.md) — Phase 02
> - [`specs/phases/phase-03/validation.md`](phases/phase-03/validation.md) — Phase 03
> - [`specs/phases/phase-04/validation.md`](phases/phase-04/validation.md) — Phase 04
> - [`specs/phases/phase-05/validation.md`](phases/phase-05/validation.md) — Phase 05
> - [`specs/phases/phase-06/validation.md`](phases/phase-06/validation.md) — Phase 06
> - [`specs/phases/phase-07/validation.md`](phases/phase-07/validation.md) — Phase 07
> - [`specs/phases/phase-08/validation.md`](phases/phase-08/validation.md) — Phase 08
> - [`specs/phases/phase-09/validation.md`](phases/phase-09/validation.md) — Phase 09
> - [`specs/phases/phase-10/validation.md`](phases/phase-10/validation.md) — Phase 10
> - [`specs/phases/phase-11/validation.md`](phases/phase-11/validation.md) — Phase 11
> - [`specs/phases/phase-12/validation.md`](phases/phase-12/validation.md) — Phase 12
> - [`specs/phases/phase-13/validation.md`](phases/phase-13/validation.md) — Phase 13
> - [`specs/phases/phase-14/validation.md`](phases/phase-14/validation.md) — Phase 14

---

## Introduction

This document records the acceptance-criteria evidence and gate sign-offs for Phase 15 (Authoring
Templates, Reference-File Structure, and Release 1.14.0). It maps every gate `V15-01` to `V15-24` to
the corresponding `EC-15-*` acceptance criterion from `specs/plan.md`.

**Baseline refs:** Template, skill, mode, and spec diff checks use baseline `895ca4d`
(`895ca4d60fceadca41120b25b650c6b932817876`, the commit that added
`phase-planning-prompts/phase-15-prompt.md`). The frozen-history check alone uses `7c2a62a`
(`7c2a62a17fcdfa24d05f37f97b124cda47330d26`, the commit before the prompt was added).

**Two marking points:**
- **Pre-tag gates `V15-01` to `V15-21`:** marked `✅ PASS` by T15-39 after each evidence command has
  run; the annotated tag is created only after all 21 pre-tag gates are `✅ PASS` (rule D-07).
- **Release gates `V15-22` to `V15-24`:** marked `✅ PASS` by T15-18 after publication.

**Evidence labelling:** Each gate line is labelled either **re-run** (the evidence command was
executed during this task) or **cited** (the evidence was collected by an earlier task and is
referenced here from that task's `**Task record:**`).

---

## Phase 15 Gate Tables

### Pre-tag Gates (V15-01 to V15-21)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V15-01 | Structural documents reflect the Phase 15 standards | `git diff --stat <merge-base>` over `docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md`; review | ✅ PASS (2026-12-08) | T15-03 | EC-15-A1 |
| V15-02 | `DEC-15-01` to `DEC-15-13` recorded; index and prefix rows updated | `grep -c "^## DEC-15-" specs/decisions.md` prints `13` | ✅ PASS (2026-12-08) | T15-05 | EC-15-B1 |
| V15-03 | `RSK-P15-*` rows and ID Convention sentence present; 50 risk IDs in the scheme `RSK-P15-<letter><nn>` | `grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md` prints `50`; `grep -c "Phase 15 risks use the prefix" specs/risk-register.md` prints `1` | ✅ PASS (2026-12-08) | T15-06 | EC-15-B2 |
| V15-04 | Mode template additive only: zero deleted lines; zero project-specific strings | `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` prints a deletions column of `0` | ✅ PASS (2026-12-08) | T15-36 | EC-15-C1 |
| V15-05 | `mode-template.yaml.doc.md` exists; token counts in `templates/modes/README.md` match the template | `test -f templates/modes/mode-template.yaml.doc.md && echo OK`; token-count command of T15-10 | ✅ PASS (2026-12-08) | T15-10, T15-36 | EC-15-C2 |
| V15-06 | Mode template parses with dummy tokens, seven keys, `subagent` group, `groups` unchanged, baseline lines kept as an ordered subsequence, and the mandatory subagent wording is present at each D11 place (a) to (f) | Venv YAML check (T15-36 record); `grep -n "MUST ALWAYS OFFLOA[D] AND DELEGATE"`, `grep -n "SUBAGENT DELEGATION — MANDATOR[Y]"`, `grep -n "spawn_subagen[t]"`, `grep -n "^ *2[1-9]\. "`, `grep -n "^#.*subagen[t]"` on `templates/modes/mode-template.yaml` | ✅ PASS (2026-12-08) | T15-36 | EC-15-C3 |
| V15-07 | All 54 live reference files and 5 reference templates carry a resolving `## Contents`; the unifier `examples.md` deviation is fixed | `contents_audit` prints `files=59 non-compliant=0` | ✅ PASS (2026-12-08) | T15-34 | EC-15-E1 |
| V15-08 | Reference-file edits are additive only (apart from the recorded deviation line) | `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md'` shows zero deleted lines for every file except `1	1` in `skills/core/support-research-unifier/references/examples.md` (the `DEC-15-03` exception) | ✅ PASS (2026-12-08) | T15-34 | EC-15-E2 |
| V15-09 | Zero lines changed in the nine `SKILL.md` files before the version sync | `git diff 895ca4d -- skills/*/*/SKILL.md` is empty | ✅ PASS (2026-12-08) | T15-34 | EC-15-E3 |
| V15-10 | Subagent openers intact in all eight personas | `bash scripts/ci-validate-openers.sh` exits 0 | ✅ PASS (2026-12-08) | T15-33 | EC-15-E4 |
| V15-11 | Four SKILL templates keep `uses_subagents: false`; the base, core, and specialized templates carry the two pre-written conditional blocks with the mandatory wording; `SKILL.minimal.md` carries no pre-written block and no literal `spawn_subagent` | `grep -n "^  uses_subagents: false" templates/skills/SKILL*.md` prints 4 lines; `grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE" templates/skills/SKILL.md templates/skills/SKILL.core.md templates/skills/SKILL.specialized.md` is at least 2 per file; `grep -c "spawn_subagen[t]" templates/skills/SKILL.minimal.md` prints `0` | ✅ PASS (2026-12-08) | T15-35 | EC-15-F1 |
| V15-12 | Five reference templates carry a resolving `## Contents` | `contents_audit templates/skills/references` prints `files=5 non-compliant=0` | ✅ PASS (2026-12-08) | T15-35 | EC-15-F2 |
| V15-13 | Quality checklist carries the delegation checks (section 4 bold-row check, section 5 section and offload checks) and the Contents checkbox (section 8); item count updated from 43 to 47 and mirrored in the `.doc.md` | `grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md` prints `47` | ✅ PASS (2026-12-08) | T15-35 | EC-15-F3 |
| V15-14 | Template dry runs pass `validate-skill.sh`; sizes under 500 lines; every `false` dry run prints no WARN | T15-32 dry-run log, exit 0; `wc -l`; the `false` runs print no `WARN` line | ✅ PASS (2026-12-08) | T15-32 | EC-15-F4 |
| V15-15 | CI suites pass: `ci-test.sh all`, `ci-validate.sh`, `ci-validate-personas.sh`, `validate_agent.py`, `validate-skill.sh` on nine skills | Each command exits 0, including `./scripts/ci-test.sh all` | ✅ PASS (2026-12-08) | T15-33 | EC-15-G1 |
| V15-16 | `support-research-unifier` baseline WARN unchanged (`uses_subagents: false but spawn_subagent found in body`, then PASS) | `bash scripts/validate-skill.sh skills/core/support-research-unifier` output compared with the baseline | ✅ PASS (2026-12-08) | T15-33 | EC-15-G1 |
| V15-17 | Quality-checklist regression for nine skills; unifier opt-out recorded | Audit table in `specs/validation.md` (see Nine-Skill Audit Table below) | ✅ PASS (2026-12-08) | T15-37 | EC-15-G2 |
| V15-18 | Installer dry run lists nine skills and eight agent personas; nothing from `templates/` | `HOME=$(mktemp -d) bash install.sh --dry-run`; `install.ps1 -DryRun` | ✅ PASS (2026-12-08) | T15-38 | EC-15-G3 |
| V15-19 | Frozen history unchanged (baseline `7c2a62a`, the commit before the prompt was added) | `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` lists only `A	phase-planning-prompts/phase-15-prompt.md` | ✅ PASS (2026-12-08) | T15-38 | EC-15-G4 |
| V15-20 | Companion Skills, workflow sections, and persona files unchanged | `git diff <merge-base> -- agent_personas/` is empty; `SKILL.md` diff of V15-09 | ✅ PASS (2026-12-08) | T15-34 | EC-15-E2 |
| V15-21 | S-24: no absolute path or user name in new or edited files | `git diff <merge-base> -- . ':!specs' \| grep "^+" \| grep -E "/Users/\|/home/"` prints nothing (one documented false positive from `mode-template.yaml.doc.md` self-referencing the pattern text; stricter checks confirm no real absolute path or user name) | ✅ PASS (2026-12-08) | T15-34 | EC-15-G1 |

### Release Gates (V15-22 to V15-24)

| Gate | Description | Evidence command | Status | Owner | EC |
|------|-------------|-----------------|--------|-------|----|
| V15-22 | `VERSION` is `1.14.0` and all nine `metadata.version` values equal `"1.14.0"` | `cat VERSION`; `grep -h "  version:" skills/*/*/SKILL.md \| sort \| uniq -c` | ✅ PASS (2026-12-08) | T15-12, T15-18 | EC-15-D1 |
| V15-23 | Release notes and changelog entry carry the date and the two statements | `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md`; `grep -c "\[v1.14.0\]" CHANGELOG.md` | ✅ PASS (2026-12-08) | T15-13, T15-18 | EC-15-D2 |
| V15-24 | Annotated tag and GHE release exist and are not a draft | `git ls-remote --tags origin refs/tags/v1.14.0`; `GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName` | ✅ PASS (2026-12-08) | T15-17, T15-18 | EC-15-D3 |

---

## Evidence Section

### V15-01 — Structural Documents (cited from T15-03 record)

**Label:** cited

T15-03 task record (date `2026-12-04`): Final pass on `feature/t15-03` from `main` at `5c46911`. The
re-check found no gap. Documents changed: none. Documents checked and left unchanged:
`docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md`, `README.md`,
`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`,
`specs/constitution.md`.
- "Subagents are optional" search: every remaining hit is under `templates/skills/` (Workstream F
  files) or is the single `Required if \`uses_subagents: true\`` cell of the `references/subagent-guide.md`
  row; no hit outside the expected-exception list. Subagent-guide `Optional` count: 0.
- Contents audit: `Audit summary: files=59 non-compliant=0`.
- Counts: 9 `SKILL.md` files and 8 personas.
- Mode template agreement: `mode-template.yaml` has 123 distinct tokens, 135 lines containing `{{`,
  `awk` line count 910 (`wc -l` prints 909: no trailing newline). `templates/modes/README.md` states
  "123 distinct tokens on 910 lines" and "`wc -l` prints 909"; `mode-template.yaml.doc.md` states 909
  newline characters (910 lines) and 123 distinct tokens. `ls templates/modes/` lists `README.md`,
  `mode-template.yaml`, `mode-template.yaml.doc.md`. Every file under `templates/` is named in
  `docs/ARCHITECTURE.md`.
- Constitution and entry points: `git diff --stat 895ca4d` over the unedited structural documents
  prints nothing.
- Merge-base check: all Workstream A, C, and F documentation changes already merged to `main`; the
  merge-base check prints nothing.
- Frozen history: `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases
  external-references` prints only `A	phase-planning-prompts/phase-15-prompt.md`.

Gate row count check (re-run):
```bash
grep -E "^\| V15-01 " specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 1
```

---

### V15-02 — Decision Records (re-run)

**Label:** re-run

```bash
grep -c "^## DEC-15-" specs/decisions.md
# Result: 13
```

Output: `13` ✅

---

### V15-03 — Risk Register (re-run)

**Label:** re-run

```bash
grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md
# Result: 50
grep -c "Phase 15 risks use the prefix" specs/risk-register.md
# Result: 1
```

Output: `50` and `1` ✅

---

### V15-04 to V15-06 — Mode Template (cited from T15-36 record)

**Label:** cited

T15-36 task record (date `2026-12-08`, re-run after fix): authored on `feature/t15-36` from `main` at
`bb0e216`. **Fix note:** one blank line was inserted before item `11.` of `PARENT MODE ROLE` to
prevent the folded scalar `>-` from merging it with item `10.`; counts recomputed accordingly.

- **V15-04 (re-run result):** `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml`
  printed `177	0` (deletions column `0`).
- **V15-05 (re-run result):** `test -f templates/modes/mode-template.yaml.doc.md` prints `OK`;
  distinct tokens `123`, `wc -l` `910`, `awk` line count `911`; README and doc counts match.
- **V15-06 (re-run result):** Venv YAML check printed `YAML check passed: seven keys, subagent group,
  baseline lines kept in order` with exit 0; venv removed afterwards. Mandatory wording at all D11
  places: (a) heading line 49 and `MUST ALWAYS OFFLOAD AND DELEGATE` line 51; (b) items `21.` to `23.`
  at lines 800 to 802 with `spawn_subagent` in items 21 and 23; (c) bullet at line 530; (d) item `11.`
  after item 10 at line 232; (e) clause before `groups:` at line 865; (f) `# -- Subagent` comment
  above the `subagent` group.

---

### V15-07 to V15-09, V15-20, V15-21 — Change-Scope Checks (cited from T15-34 record)

**Label:** cited

T15-34 task record (date `2026-12-08`): authored on `feature/t15-34` from `main` at `84122da`.

- **V15-07:** `contents_audit` printed `Audit summary: files=59 non-compliant=0` (exit 0);
  `grep -c "#hand-off-digest-1" skills/core/support-research-unifier/references/examples.md` printed
  `0`.
- **V15-08:** `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md' | awk '$2 != 0'` printed
  only `1	1	skills/core/support-research-unifier/references/examples.md` (the `DEC-15-03` exception);
  32 reference files differ from the baseline, 31 of them with zero deleted lines.
- **V15-09:** `git diff 895ca4d -- skills/*/*/SKILL.md` is empty (0 bytes).
- **V15-20:** `git diff --stat 895ca4d -- agent_personas/` is empty; merge-base check also empty
  (all changes already merged to `main`).
- **V15-21:** Literal S-24 check (`git diff <base> -- . ':!specs' | grep "^+" | grep -E
  "/Users/|/home/"`) printed exactly one line from `templates/modes/mode-template.yaml.doc.md`
  line 104: the documented genericity-check example whose grep pattern text contains the literal
  strings `/Users/|/home/`. This is a self-match of the pattern text, not an absolute path or user
  name. Stricter checks `grep -E "/(Users|home)/[A-Za-z0-9_.-]+"` and `grep -inE "jfls"` over the
  same added lines print nothing, so no absolute path or user name exists in new or edited files
  outside `specs/`.

---

### V15-10, V15-15, V15-16 — CI Validation Scripts (cited from T15-33 record)

**Label:** cited

T15-33 task record (date `2026-12-08`): authored on `feature/t15-33` from `main` at `4c17ef2`.

- **V15-10:** `ci-validate-openers.sh` exit 0 (`All subagent-guide.md files pass opener validation.`).
- **V15-15:** `ci-validate.sh` exit 0 (`All 9 SKILL.md files passed validation.`);
  `ci-validate-personas.sh` exit 0 (8 `OK:` lines); `validate_agent.py` exit 0 on all eight personas
  (`✅ Agent file is valid.`) in a throwaway venv (removed afterwards); `./scripts/ci-test.sh all`
  exit 0 (YAML lint, structure, and persona checks 9/9, metadata validation passed, shell syntax check
  passed on all scripts, no FAIL or ERROR lines).
- **V15-16:** `bash scripts/validate-skill.sh skills/core/support-research-unifier` output:
  `WARN: support-research-unifier — uses_subagents: false but spawn_subagent found in body (mismatch)`
  followed by `PASS: support-research-unifier`. Unchanged from baseline.

---

### V15-11 to V15-13 — Goal 1 & 2 Template Checks (cited from T15-35 record)

**Label:** cited

T15-35 task record (date `2026-12-08`): authored on `feature/t15-35` from `main` at `5331fb2`.

- **V15-11:** `grep -n "^  uses_subagents: false" templates/skills/SKILL*.md` printed 4 lines
  (`SKILL.core.md:30`, `SKILL.md:30`, `SKILL.minimal.md:28`, `SKILL.specialized.md:30`);
  `grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE"` printed `2` for each of `SKILL.md`, `SKILL.core.md`,
  and `SKILL.specialized.md`; `grep -c "spawn_subagen[t]" templates/skills/SKILL.minimal.md` printed
  `0`.
- **V15-12:** `contents_audit templates/skills/references` printed `Audit summary: files=5 non-compliant=0`
  (exit 0).
- **V15-13:** `grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md` printed `47`; section
  8 holds 1 `## Contents` checkbox; section 4 bold-row check and section 5 `## Subagent Delegation`
  section and offload checks are present; the `references/subagent-guide.md` row of
  `templates/skills/README.md` no longer ends in `Optional` (count `0`).

---

### V15-14 — Template Dry Runs (cited from T15-32 record)

**Label:** cited

T15-32 task record: Seven scaffolds built in a `mktemp -d` directory outside the repository from
filled-in templates, each with `references/`: `false` and `true` on `SKILL.core.md` (primary pair),
`false` and `true` on `SKILL.md`, `false` and `true` on `SKILL.specialized.md`, and `false` on
`SKILL.minimal.md`. `scripts/validate-skill.sh` returned exit 0 and `PASS` for all seven, with zero
`WARN` lines (including all four `false` runs). Generated `SKILL.md` line counts: core false 188,
core true 218, base false 215, base true 245, specialized false 198, specialized true 228, minimal
false 79; all under 500. `SKILL.minimal.md` `true` case: not applicable: switch variant. Scaffolds
and scratch directory removed afterwards.

---

### V15-17 — Quality-Checklist Regression — Nine-Skill Audit Table (cited from T15-37 record)

**Label:** cited

T15-37 task record (date `2026-12-04`): Quality checklist regression completed against
`templates/skills/skill-quality-checklist.md` (47 items after T15-30).

| # | Skill | Dir | `uses_subagents` | Delegation row | `## Subagent Delegation` | Ref files w/ Contents | Checklist |
|---|-------|-----|-----------------|---------------|--------------------------|----------------------|-----------|
| 1 | `support-atlassian-investigator` | core | `true` | bold offload row (line 319) | line 258 → `support-atlassian-analyst` | 6 | PASS (37p / 5 NA) |
| 2 | `support-ibm-knowledge-search` | core | `true` | bold offload row (line 86) | line 294 → `support-ibm-knowledge-analyst` | 5 | PASS (39p / 7 NA) |
| 3 | `support-internal-sf-ps-writer` | core | `true` | plain `Always delegate` row (line 67) | line 203 → `support-internal-sf-ps-drafter` | 7 | PASS (42p / 4 NA) |
| 4 | `support-local-codebase-search` | core | `true` | bold offload row (line 84) | line 239 → `support-local-codebase-detective` | 6 | PASS (41p / 5 NA) |
| 5 | `support-public-sf-response-writer` | core | `true` | bold offload row (line 87) | line 333 → `support-public-sf-response-drafter` | 7 | PASS (42p / 4 NA) |
| 6 | `support-research-unifier` | core | **`false` (opt-out)** | N/A line (line 292) | _none_ | 9 | PASS (40p / 5 NA) |
| 7 | `support-technote-writer` | core | `true` | bold offload row (line 94) | line 326 → `support-technote-author` | 7 | PASS (42p / 1 NA) |
| 8 | `support-web-knowledge-search` | core | `true` | bold offload row (line 89) | line 323 → `support-web-research-scout` | 6 | PASS (42p / 4 NA) |
| 9 | `qradar-thread-dump-investigator` | specialized | `true` | bold offload row (line 142) | line 109 → `qradar-thread-dump-analyst` | 1 | PASS (35p / 5 NA) |

Summary: 7 bold Mandatory Rules rows; 1 plain `Always delegate` row (`support-internal-sf-ps-writer`);
8 `## Subagent Delegation` sections (1 in each of the 8 delegating skills, 0 in unifier);
8 `uses_subagents: true` and 1 `false` (`support-research-unifier`).

---

### V15-18 and V15-19 — Installer Dry Run & Frozen History (cited from T15-38 record)

**Label:** cited

T15-38 task record (date `2026-12-08`): authored on `feature/t15-38` from `main` at `1a0b95d`.

- **V15-18:** `install.sh --dry-run` in isolated `mktemp -d` home printed `[DRY-RUN] Skills: would
  install 9 skill(s), 0 skipped.` and `[INFO] Installing 8 agent file(s) to <temp home>/.bob/agents...`;
  `grep -c "Would install: "` printed `9`; `grep -c "Would install agent: "` printed `8`;
  `grep -c "templates"` printed `0`. `pwsh` available (`/opt/homebrew/bin/pwsh`): `install.ps1 -DryRun`
  printed 9 `Would install` skill lines and 8 `Would install agent` lines (exit 0). Temporary home
  removed with `rm -rf` and confirmed gone.
- **V15-19:** `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases
  external-references` printed only `A	phase-planning-prompts/phase-15-prompt.md` (exit 0).
  `git status --short -- phase-planning-prompts specs/phases external-references` printed nothing.

---

### V15-22 to V15-24 — Release Gates (re-run by T15-18, 2026-12-08)

**Label:** re-run (commands executed on `feature/t15-18` after publication; `V15-23` content also
cited from the T15-14 record)

- **V15-22:** `cat VERSION` printed `1.14.0`; `grep -h "  version:" skills/*/*/SKILL.md | sort |
  uniq -c` printed `9   version: "1.14.0"`.
- **V15-23:** `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` exited 0 and printed
  `OK: release-notes/RELEASE_NOTES.md passes all release notes validation checks.`;
  `grep -c "\[v1.14.0\]" CHANGELOG.md` printed `1`.
- **V15-24:** `git ls-remote --tags origin refs/tags/v1.14.0` printed
  `0ca3d71cd07da8cff5627f23b22ab7212591b28a	refs/tags/v1.14.0` (annotated tag object on `fdd73ff`);
  `GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName` printed
  `{"isDraft":false,"tagName":"v1.14.0"}`. Release URL:
  `https://github.ibm.com/jfls/support-troubleshooter-agent/releases/tag/v1.14.0`.

---

## Gate Coverage Summary

| Workstream | Gates | Pre-tag | ✅ PASS | 🔵 In Progress |
|------------|-------|---------|---------|---------------|
| A — Structural Docs | V15-01 | pre-tag | 1 | 0 |
| B — Decision Records | V15-02, V15-03 | pre-tag | 2 | 0 |
| C — Mode Template | V15-04, V15-05, V15-06 | pre-tag | 3 | 0 |
| E — Reference Alignment | V15-07, V15-08, V15-09, V15-10, V15-20 | pre-tag | 5 | 0 |
| F — Skill Templates | V15-11, V15-12, V15-13, V15-14 | pre-tag | 4 | 0 |
| G — Validation Gates | V15-15, V15-16, V15-17, V15-18, V15-19, V15-21 | pre-tag | 6 | 0 |
| D — Release | V15-22, V15-23, V15-24 | release | 3 | 0 |
| **Total** | **24** | — | **24** | **0** |

Pre-tag gates `V15-01` to `V15-21`: **21 of 21 passed**.
Release gates `V15-22` to `V15-24`: **3 of 3 passed** (marked by T15-18 after publication).
