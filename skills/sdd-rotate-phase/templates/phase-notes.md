# Phase <NN> Retrospective and Snapshot Notes

- **Phase:** <NN> — <Phase Title>
- **Snapshot Date:** YYYY-MM-DD
- **Status at Snapshot:** Complete — <Release X.Y.Z Published (Git tag `vX.Y.Z` on commit `<sha>`; annotated tag object `<tag-sha>`) | Internal (no release tag)>
- **Governing Decisions:** `<[DEC-P<NN>-01](../../decisions.md) (<short summary>)>` (or `None.`)

<!-- Fill in the header from verified commands (run `date +%Y-%m-%d` for Snapshot Date). Remove all HTML comments before saving to specs/phases/phase-<NN>/notes.md. -->

---

## 1. Executive Summary

<!-- 2–3 concise paragraphs covering: what the phase delivered, key architectural/process decisions, task and gate totals, and release/tag status (or "internal iteration, no tag"). -->

Phase <NN> delivered <summary of core outcome>.

All <X> planned tasks (`T<NN>-01` through `T<NN>-<XX>`) and all <Y> validation gates (`V<NN>-01` through `V<NN>-<YY>`) were executed, verified, and signed off.

---

## 2. Workstream Deliverables Summary

| Workstream | Scope & Key Deliverables | Status |
|------------|--------------------------|--------|
| **A: <Workstream Name>** | <Concise summary of deliverables and key evidence/metrics.> | Complete (T<NN>-01–T<NN>-0X) |
| **B: <Workstream Name>** | <Concise summary of deliverables and key evidence/metrics.> | Complete (T<NN>-0Y–T<NN>-0Z) |

**Resolved Issues:** `<#<N>, #<M> | None.>` *(optional — omit if no GitHub issues were tracked)*

---

## 3. Key Technical Achievements

1. **<Achievement Title>:** <Concrete outcome with verified metric, decision ID, or gate reference.>
2. **<Achievement Title>:** <Concrete outcome with verified metric, decision ID, or gate reference.>

<!-- If none beyond routine delivery, write "None." rather than omitting the heading. -->

---

## 4. Lessons Learned

1. **<Lesson Title>:** <Actionable engineering or process takeaway referencing specific checks, tasks, or decisions.>
2. **<Lesson Title>:** <Actionable engineering or process takeaway.>

<!-- If nothing noteworthy occurred, write "None." rather than omitting the heading. -->

---

## 5. Deviations from Initial Plan

- **<Deviation Title>:** <What changed relative to `specs/phases/phase-<NN>/plan.md` and why (cite decision/task ID).>

<!-- If the phase executed strictly as planned, write "None." rather than omitting the heading. -->

---

## 6. Risks

<!-- Summarize mitigated `RSK-P<NN>-*` risks and explicitly flag any remaining Open or Accepted risks. Do not omit the section. -->

All <R> `RSK-P<NN>-*` risks were marked `🟢 Mitigated` at closeout (YYYY-MM-DD).

- **<Workstream/Risk IDs>:** <Summary of risk conditions and mitigating tasks/gates.>
- No `🔴 Open` risks remain at phase close (or list each open/accepted risk explicitly).

---

## 7. Carryover and Next Steps

- **Phase <NN+1>:** Not yet planned. Run `sdd-plan` to author `specs/phases/phase-<NN+1>/plan.md` (`<= 1,000` lines), `sdd-tasks` to populate `specs/phases/phase-<NN+1>/tasks.md` (`<= 1,000` lines), and `sdd-validation` to create `specs/phases/phase-<NN+1>/validation.md`.
- **Deferred / Follow-up (<ID or decision>):** <Specific, actionable carryover item or write "None.">
