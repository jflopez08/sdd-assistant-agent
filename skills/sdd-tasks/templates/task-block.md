# Task Block Template

<!--
  Copy everything between the two horizontal rules (---) below into the matching
  `## Workstream <Letter> — <Name>` section of `specs/phases/phase-<NN>/tasks.md`.
  Replace all <...> placeholders and remove HTML comments before finalizing.

  Field order (mandatory):
    Checkbox -> Objective -> Expected changes -> Dependencies ->
    Implementation Steps -> Validation -> Gate -> Task record (added on completion)
-->

---

### T<N>-XX — <Task Title>

- [ ] **Complete**

**Objective:** <One sentence starting with a verb, naming the artifact and its purpose.>

**Expected changes:**
- `<path/to/new-file>` (new file)
- `<path/to/existing-file>` (modified)

**Dependencies:** None

**Implementation Steps:**
1. <Concrete imperative step referencing exact path(s).>
2. <Concrete imperative step.>
3. <Verification step.>

**Validation:**
```bash
# <Short description of check>
<runnable bash command>
# Expected: <expected output or exit code>
```

**Gate:** <One binary pass/fail sentence mirroring the governing `EC-<NN>-*` criterion.>

**Task record:** <YYYY-MM-DD — commands run, key outputs/counts, exit codes. Omit until marked `[x]`.>

---
