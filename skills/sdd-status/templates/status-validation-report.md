# SDD Status & Cross-Doc Audit Report Template — `sdd-status`

Canonical report template emitted by `sdd-status` in **default read-only mode**. Replaces
`<placeholders>` with verified outputs from the current run; omits the optional `--sync`
section unless the user explicitly requested `--sync`.

---

## Template

```markdown
# 📊 SDD Status & Cross-Doc Audit Report — Phase <NN>

**Project root:** `<relative-or-repo-name>`
**Checked at:** `<YYYY-MM-DD>` (from `date +%Y-%m-%d`)
**Mode:** `Read-only audit` | `Opt-in --sync checkpoint`
**Resolved phase:** `specs/phases/phase-<NN>/` (`Status: <🔵 Active | 🔒 Frozen | legacy root>`)
**Resolution source:** `<Step 1: --phase <NN> / T<N>-XX | Step 2: active header scan | Step 3: legacy root specs/tasks.md fallback>`
**Git branch / status:** `<branch>` (`<clean | N uncommitted file(s)>`)

---

## Summary

| Metric | Result |
|--------|--------|
| Core specs present | `<present>/6` (`constitution`, `requirements`, root `plan`, phase `plan`/`tasks`/`validation`) |
| Optional governance docs | `<present>/3` (`decisions`, `risk-register`, `spec-index`) |
| Placement violations | `<0 | count>` |
| Phase line ceiling (`<= 1,000`, active/new phases) | `<✅ PASS | ❌ FAIL | ⏭️ Exempt>` |
| Structural checks (`VR-*`) | `<pass>` passed / `<warn>` warn / `<fail>` fail |
| Cross-doc traceability | `<✅ PASS | ⚠️ WARN | ❌ FAIL>` |
| Task progress | `<done>/<total>` (`<pct>%`) — `<in-progress>` in progress, `<pending>` pending |
| Gate progress (`"✅ PAS[S]"`) | `<pre-pass>/<pre-total>` Pre-tag \| `<rel-pass>/<rel-total>` Release |
| **Overall verdict** | **`<✅ PASS | ⚠️ WARN | ❌ FAIL>`** |

**Result:** `<exact count-based summary>`

---

## 1. Document Inventory & Placement Policy

| Document | Path | Status | Notes |
|----------|------|--------|-------|
| Constitution | `specs/constitution.md` | ✅ / ❌ | `<notes>` |
| Requirements | `specs/requirements.md` | ✅ / ❌ | `<notes>` |
| Living Roadmap Plan | `specs/plan.md` | ✅ / ❌ | `<notes>` |
| Phase Plan | `specs/phases/phase-<NN>/plan.md` | ✅ / ❌ | `<status header>` |
| Phase Tasks | `specs/phases/phase-<NN>/tasks.md` | ✅ / ❌ | `<status header>` |
| Phase Validation | `specs/phases/phase-<NN>/validation.md` | ✅ / ❌ | `<status header>` |
| Decisions *(optional)* | `specs/decisions.md` | ✅ / ⚠️ / ⏭️ | `<notes or not present>` |
| Risk Register *(optional)* | `specs/risk-register.md` | ✅ / ⚠️ / ⏭️ | `<notes or not present>` |
| Spec Index *(optional)* | `specs/spec-index.md` | ✅ / ⚠️ / ⏭️ | `<notes or not present>` |

**Placement policy check:** `<✅ No core SDD files found outside specs/ | ❌ PLACEMENT VIOLATION: <paths>>`

---

## 2. Phase Line Ceiling (`wc -l <= 1000`)

| File | Lines | Limit | Phase Rule | Status |
|------|-------|-------|------------|--------|
| `specs/phases/phase-<NN>/plan.md` | `<N>` | `1,000` | `Active/new` / `Frozen legacy (exempt)` | ✅ PASS / ❌ FAIL / ⏭️ Exempt |
| `specs/phases/phase-<NN>/tasks.md` | `<M>` | `1,000` | `Active/new` / `Frozen legacy (exempt)` | ✅ PASS / ❌ FAIL / ⏭️ Exempt |

---

## 3. Structural Findings (`VR-*`)

| Document | Rule ID | Status | Finding | Recommended Fix |
|----------|---------|--------|---------|-----------------|
| `specs/<file>` | `VR-<DOC>-<NN>` | ✅ PASS / ⚠️ WARN / ❌ FAIL | `<finding>` | `<None required | specific fix>` |

---

## 4. Cross-Document Traceability Audit

| Link | Check | Status | Details |
|------|-------|--------|---------|
| `requirements.md` ↔ `plan.md` | Phase goals align with requirements & `constitution.md` | ✅ / ⚠️ / ❌ | `<details>` |
| `specs/plan.md` ↔ `phase-<NN>/plan.md` | Roadmap row status matches phase `Status:` header | ✅ / ⚠️ / ❌ | `<details>` |
| `plan.md` ↔ `tasks.md` | Every `EC-<NN>-*` referenced by task **Gate**; Task Index 1:1 with blocks; dependency tier order valid | ✅ / ⚠️ / ❌ | `<details>` |
| `plan.md` ↔ `validation.md` | Every `EC-<NN>-*` mapped to `V<NN>-*` gate | ✅ / ⚠️ / ❌ | `<details>` |
| `tasks.md` ↔ `validation.md` | Every `V<NN>-*` cites valid `T<N>-*` IDs & task records | ✅ / ⚠️ / ❌ | `<details>` |
| `validation.md` lockstep | Top `**Status:**` counter = Gate Coverage Summary = table counts | ✅ / ⚠️ / ❌ | `<details>` |
| `risk-register.md` *(if present)* | `RSK-P<NN>-*` rows map to valid tasks/gates | ✅ / ⚠️ / ⏭️ | `<details>` |

---

## 5. Progress Snapshot

### Tasks (`specs/phases/phase-<NN>/tasks.md`)

- **Complete `[x]`:** `<done>`
- **In progress `[-]`:** `<in-progress>` (`<task IDs or none>`)
- **Pending `[ ]`:** `<pending>`
- **Total:** `<total>` (`<pct>%` complete)
- **Next pending task:** `<T<N>-XX or none>`

### Gates (`specs/phases/phase-<NN>/validation.md`)

Counted with bracket-form `grep -E "^\| V<NN>-" ... | grep -c "✅ PAS[S]"`:

| Marking Point | Passed | Pending / Failing | Total |
|---------------|--------|-------------------|-------|
| Pre-tag gates | `<pre-pass>` | `<pre-pending>` | `<pre-total>` |
| Release gates | `<rel-pass>` | `<rel-pending>` | `<rel-total>` |
| **All gates** | **`<pass>`** | **`<pending>`** | **`<total>`** |

---

## Issue Drift Audit (--with-issues)

<!-- Populate only when --with-issues is passed and gh is authenticated. Otherwise write: "N/A (offline / flag omitted)". -->

| Class | Issue | Task ID | Local State | Remote State | Recommended Action |
|-------|-------|---------|-------------|--------------|--------------------|
| `<local-ahead | remote-ahead | unplanned-milestone>` | `#<N>` | `<T<N>-XX | none>` | `<[x] / [-] / [ ] / absent>` | `<OPEN / CLOSED / labels>` | `<action or Insert-Task>` |

*Fallback when offline or flag omitted:* `N/A (offline / flag omitted)`

---

## 6. Remediation Steps

<!-- Order ❌ FAIL items before ⚠️ WARN items. If none, write "None — no remediation required." -->

1. **`<file>` — `<Rule ID / check>`:** `<specific action>`

---

## Conclusion

`<✅ All checks passed — specs/ folder is compliant (read-only audit; no files modified). | ⚠️ Audit passed with warnings — N warning(s) (read-only audit; no files modified). | ❌ Audit failed — N error(s) found. Resolve failures before phase rotation or release tagging.>`
```

---

## Notes on Opt-In `--sync` Mode

When the user explicitly runs `/sdd-status --sync`, append the checkpoint summary from
[`templates/status-report.md`](status-report.md) after the audit verdict and **only** after
receiving explicit `ask_followup_question` approval for any file edit, commit, or push.
