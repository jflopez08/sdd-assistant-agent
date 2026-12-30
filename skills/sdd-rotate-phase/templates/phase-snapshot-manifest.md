# Phase Closeout Manifest — `sdd-rotate-phase`

> **Note:** The canonical retrospective file written to `specs/phases/phase-<NN>/notes.md`
> follows the 7-section template in [`phase-notes.md`](phase-notes.md) (matching
> `phase-file-examples/notes.md`). Use this manifest only as a quick audit sheet before
> committing a freeze-in-place rotation.

---

## Phase <NN> — Freeze-in-Place Closeout Record

- **Phase closed:** Phase <NN> (<version or internal>)
- **Snapshot date:** YYYY-MM-DD (from `date +%Y-%m-%d`)
- **Closed by:** <maintainer handle>
- **Phase directory:** `specs/phases/phase-<NN>/` (frozen in place; no files moved)

---

## Artifact Status Checklist

- [ ] `specs/phases/phase-<NN>/plan.md` → `Status: 🔒 Frozen` (unchanged body)
- [ ] `specs/phases/phase-<NN>/tasks.md` → `Status: 🔒 Frozen` (all `[x]` or confirmed descopes)
- [ ] `specs/phases/phase-<NN>/validation.md` → `Status: 🔒 Frozen` (0 pending via `"✅ PAS[S]"`)
- [ ] `specs/phases/phase-<NN>/notes.md` written from [`phase-notes.md`](phase-notes.md) with all 7 sections:
  1. `## 1. Executive Summary`
  2. `## 2. Workstream Deliverables Summary`
  3. `## 3. Key Technical Achievements`
  4. `## 4. Lessons Learned`
  5. `## 5. Deviations from Initial Plan`
  6. `## 6. Risks`
  7. `## 7. Carryover and Next Steps`
- [ ] All HTML placeholder comments removed from `notes.md`
- [ ] `specs/plan.md` Roadmap Overview row marked `✅ Complete` (no sections trimmed)
- [ ] `specs/phases/README.md` updated (Phase History row + Frozen Snapshots entry)
- [ ] `CHANGELOG.md` left untouched (`CHANGELOG.md` is owned solely by `release-prepare`)
- [ ] No root `specs/tasks.md` or `specs/validation.md` stubs created
- [ ] Optional: `specs/phases/phase-<NN+1>/` scaffolded for `sdd-plan` / `sdd-tasks` / `sdd-validation`
- [ ] Commit message follows [`rotation-commit-message.md`](rotation-commit-message.md)
