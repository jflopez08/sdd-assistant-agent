#!/usr/bin/env bash
# test_gh_scripts.sh — Offline unit tests for check_gh_auth.sh, pr_status_summary.sh,
# and issue_triage_summary.py.
#
# Stubs a fake `gh` executable in a temporary directory prepended to PATH so all
# tests run deterministically with zero network dependency.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK_AUTH="${SCRIPT_DIR}/check_gh_auth.sh"
PR_SUMMARY="${SCRIPT_DIR}/pr_status_summary.sh"
ISSUE_TRIAGE="${SCRIPT_DIR}/issue_triage_summary.py"

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "${TMP_ROOT}"' EXIT

FAKE_BIN="${TMP_ROOT}/bin"
EMPTY_BIN="${TMP_ROOT}/empty-bin"
mkdir -p "${FAKE_BIN}" "${EMPTY_BIN}"

PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

# Create a configurable fake `gh` executable driven by FAKE_GH_* env vars.
cat > "${FAKE_BIN}/gh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

if [[ -n "${FAKE_GH_LOG:-}" ]]; then
  printf '%s\n' "$*" >> "${FAKE_GH_LOG}"
fi

cmd="${1:-}"
sub="${2:-}"

case "$cmd" in
  --version)
    echo "gh version 2.60.0 (stub)"
    exit 0
    ;;
  auth)
    if [[ "$sub" == "status" ]]; then
      if [[ "${FAKE_GH_AUTH_FAIL:-0}" == "1" ]]; then
        echo "You are not logged into any GitHub hosts. Token ghp_FAKELEAKTEST1234567890" >&2
        exit 1
      fi
      host_note="github.com"
      shift 2
      while (($#)); do
        if [[ "$1" == "--hostname" && $# -ge 2 ]]; then
          host_note="$2"
          shift 2
        else
          shift
        fi
      done
      echo "Logged in to ${host_note} account octocat (keyring)"
      exit 0
    fi
    ;;
  repo)
    if [[ "$sub" == "view" ]]; then
      if [[ "${FAKE_GH_REPO_FAIL:-0}" == "1" ]]; then
        echo "GraphQL: Could not resolve to a Repository" >&2
        exit 1
      fi
      repo_name="${3:-org/repo}"
      printf '{"nameWithOwner":"%s","viewerPermission":"WRITE"}\n' "$repo_name"
      exit 0
    fi
    ;;
  pr)
    if [[ "$sub" == "list" ]]; then
      if [[ "${FAKE_GH_PR_FAIL:-0}" == "1" ]]; then
        echo "HTTP 403: API rate limit exceeded" >&2
        exit 1
      fi
      if [[ "${FAKE_GH_PR_EMPTY:-0}" == "1" ]]; then
        echo "[]"
        exit 0
      fi
      cat <<'JSON'
[
  {
    "number": 42,
    "title": "Add workspace install support",
    "author": {"login": "alice"},
    "headRefName": "feature/workspace",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "APPROVED",
    "state": "OPEN",
    "statusCheckRollup": [
      {"name": "ci", "status": "COMPLETED", "conclusion": "SUCCESS"},
      {"name": "lint", "status": "COMPLETED", "conclusion": "SUCCESS"}
    ]
  },
  {
    "number": 43,
    "title": "WIP | refactor release script",
    "author": {"login": "bob"},
    "headRefName": "phase/36-rebrand",
    "baseRefName": "main",
    "isDraft": true,
    "reviewDecision": "CHANGES_REQUESTED",
    "state": "OPEN",
    "statusCheckRollup": [
      {"name": "ci", "status": "COMPLETED", "conclusion": "FAILURE"},
      {"name": "docs", "status": "IN_PROGRESS", "conclusion": ""}
    ]
  },
  {
    "number": 44,
    "title": "Docs update",
    "author": {"login": "carol"},
    "headRefName": "docs/readme",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "",
    "state": "OPEN",
    "statusCheckRollup": [
      {"state": "PENDING"}
    ]
  },
  {
    "number": 45,
    "title": "Initial draft",
    "author": {"login": "dan"},
    "headRefName": "chore/init",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "",
    "state": "OPEN",
    "statusCheckRollup": []
  }
]
JSON
      exit 0
    fi
    ;;
  issue)
    if [[ "$sub" == "list" ]]; then
      if [[ "${FAKE_GH_ISSUE_FAIL:-0}" == "1" ]]; then
        echo "HTTP 502: Bad Gateway" >&2
        exit 1
      fi
      if [[ "${FAKE_GH_ISSUE_EMPTY:-0}" == "1" ]]; then
        echo "[]"
        exit 0
      fi
      if [[ -n "${FAKE_GH_ISSUE_FILE:-}" && -f "${FAKE_GH_ISSUE_FILE}" ]]; then
        cat "${FAKE_GH_ISSUE_FILE}"
        exit 0
      fi
      cat <<'JSON'
[
  {
    "number": 10,
    "title": "Umbrella feature",
    "state": "OPEN",
    "labels": [{"name": "status:ready"}, {"name": "type:epic"}],
    "assignees": [{"login": "alice"}],
    "milestone": {"title": "v2.0"},
    "updatedAt": "2026-12-01T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/10",
    "body": "Tracks:\n- [ ] #11\n- [x] #12\n",
    "comments": []
  },
  {
    "number": 11,
    "title": "Child task",
    "state": "OPEN",
    "labels": [{"name": "in-progress"}, {"name": "bug"}, {"name": "critical"}],
    "assignees": [],
    "milestone": {"title": "v2.0"},
    "updatedAt": "2026-12-02T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/11",
    "body": "### Acceptance Criteria\n- [ ] Unit tests pass\n",
    "comments": []
  }
]
JSON
      exit 0
    fi
    ;;
esac

echo "Unexpected stub gh invocation: $*" >&2
exit 2
EOF
chmod +x "${FAKE_BIN}/gh"

# Build a PATH without any real gh binary for the "missing gh" tests.
ln -s "$(command -v bash)" "${EMPTY_BIN}/bash"
for tool in head sed printf env cat dirname; do
  if command -v "$tool" >/dev/null 2>&1; then
    ln -sf "$(command -v "$tool")" "${EMPTY_BIN}/${tool}"
  fi
done

STUB_PATH="${FAKE_BIN}:${PATH}"

# ---------------------------------------------------------------------------
# check_gh_auth.sh tests
# ---------------------------------------------------------------------------

# 1. check_gh_auth.sh --help
if out="$(PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --help 2>&1)"; then
  if [[ "$out" == *"Usage: check_gh_auth.sh"* ]]; then
    pass "check_gh_auth.sh --help exits 0 with usage"
  else
    fail "check_gh_auth.sh --help missing usage text"
  fi
else
  fail "check_gh_auth.sh --help exited non-zero"
fi

# 2. check_gh_auth.sh unknown option
if PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --bogus >/dev/null 2>&1; then
  fail "check_gh_auth.sh rejects unknown option"
else
  pass "check_gh_auth.sh rejects unknown option"
fi

# 3. check_gh_auth.sh missing --host / --repo values
if ! PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --host >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --repo >/dev/null 2>&1; then
  pass "check_gh_auth.sh rejects missing --host/--repo arguments"
else
  fail "check_gh_auth.sh rejects missing --host/--repo arguments"
fi

# 4. check_gh_auth.sh happy path + token redaction (Rule C-10)
secret_val="SUPER_SECRET_TOKEN_VALUE_DO_NOT_LEAK"
log_file="${TMP_ROOT}/auth.log"
: > "${log_file}"
out="$(PATH="${STUB_PATH}" GH_TOKEN="${secret_val}" GITHUB_TOKEN="" FAKE_GH_LOG="${log_file}" \
  bash "${CHECK_AUTH}" --host github.example.com --repo acme/widget 2>&1)"
rc=$?
if [[ $rc -eq 0 && "$out" == *"auth: OK (host: github.example.com)"* && \
      "$out" == *"GH_TOKEN: set (value redacted)"* && \
      "$out" == *"GITHUB_TOKEN: unset"* && \
      "$out" == *"repo: OK — acme/widget (permission: WRITE)"* && \
      "$out" != *"${secret_val}"* ]] && \
   grep -q "auth status --hostname github.example.com" "${log_file}" && \
   grep -q "repo view acme/widget" "${log_file}"; then
  pass "check_gh_auth.sh happy path forwards --host/--repo and never prints token"
else
  fail "check_gh_auth.sh happy path failed (rc=$rc, out='$out')"
fi

# 5. check_gh_auth.sh auth failure redacts token-shaped output
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_AUTH_FAIL=1 bash "${CHECK_AUTH}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh authentication check failed"* && \
      "$out" != *"ghp_FAKELEAKTEST1234567890"* && "$out" == *"[REDACTED]"* ]]; then
  pass "check_gh_auth.sh exits 1 on auth failure and redacts leaked token patterns"
else
  fail "check_gh_auth.sh auth failure handling failed (rc=$rc, out='$out')"
fi

# 6. check_gh_auth.sh repo connectivity failure
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_REPO_FAIL=1 bash "${CHECK_AUTH}" --repo acme/missing 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"Cannot access repository"* ]]; then
  pass "check_gh_auth.sh exits 1 when repo view fails"
else
  fail "check_gh_auth.sh repo failure handling failed (rc=$rc, out='$out')"
fi

# 7. check_gh_auth.sh missing gh binary
set +e
out="$(PATH="${EMPTY_BIN}" bash "${CHECK_AUTH}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh CLI is not installed"* ]]; then
  pass "check_gh_auth.sh exits 1 when gh is missing"
else
  fail "check_gh_auth.sh missing gh handling failed (rc=$rc, out='$out')"
fi

# ---------------------------------------------------------------------------
# pr_status_summary.sh tests
# ---------------------------------------------------------------------------

# 8. pr_status_summary.sh --help
if out="$(PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --help 2>&1)"; then
  if [[ "$out" == *"Usage: pr_status_summary.sh"* ]]; then
    pass "pr_status_summary.sh --help exits 0 with usage"
  else
    fail "pr_status_summary.sh --help missing usage text"
  fi
else
  fail "pr_status_summary.sh --help exited non-zero"
fi

# 9. pr_status_summary.sh invalid flags & values
if ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --unknown >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --state merged >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --limit 0 >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --limit abc >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --repo >/dev/null 2>&1; then
  pass "pr_status_summary.sh rejects invalid options, --state, and --limit"
else
  fail "pr_status_summary.sh argument validation failed"
fi

# 10. pr_status_summary.sh happy path formatting & flag forwarding
pr_log="${TMP_ROOT}/pr.log"
: > "${pr_log}"
out="$(PATH="${STUB_PATH}" FAKE_GH_LOG="${pr_log}" \
  bash "${PR_SUMMARY}" --repo acme/widget --state all --limit 5 2>&1)"
rc=$?
if [[ $rc -eq 0 && \
      "$out" == *"acme/widget (state: all, count: 4)"* && \
      "$out" == *"| #42 |"* && "$out" == *"pass (2/2)"* && "$out" == *"approved"* && \
      "$out" == *"| #43 |"* && "$out" == *"WIP \\| refactor release script"* && \
      "$out" == *"draft"* && "$out" == *"fail (1/2)"* && \
      "$out" == *"| #44 |"* && "$out" == *"pending (1/1)"* && \
      "$out" == *"| #45 |"* && "$out" == *"| none |"* ]] && \
   grep -q "pr list --state all --limit 5" "${pr_log}" && \
   grep -q -- "--repo acme/widget" "${pr_log}"; then
  pass "pr_status_summary.sh formats PR/CI summary table and forwards flags"
else
  fail "pr_status_summary.sh happy path failed (rc=$rc, out='$out')"
fi

# 11. pr_status_summary.sh empty list
out="$(PATH="${STUB_PATH}" FAKE_GH_PR_EMPTY=1 bash "${PR_SUMMARY}" --state closed 2>&1)"
rc=$?
if [[ $rc -eq 0 && "$out" == *"No closed pull requests found."* ]]; then
  pass "pr_status_summary.sh handles empty PR list cleanly"
else
  fail "pr_status_summary.sh empty list handling failed (rc=$rc, out='$out')"
fi

# 12. pr_status_summary.sh gh pr list failure
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_PR_FAIL=1 bash "${PR_SUMMARY}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh pr list failed"* ]]; then
  pass "pr_status_summary.sh exits 1 when gh pr list fails"
else
  fail "pr_status_summary.sh failure handling failed (rc=$rc, out='$out')"
fi

# 13. pr_status_summary.sh missing gh binary
set +e
out="$(PATH="${EMPTY_BIN}" bash "${PR_SUMMARY}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh CLI is not installed"* ]]; then
  pass "pr_status_summary.sh exits 1 when gh is missing"
else
  fail "pr_status_summary.sh missing gh handling failed (rc=$rc, out='$out')"
fi

# ---------------------------------------------------------------------------
# issue_triage_summary.py tests
# ---------------------------------------------------------------------------

# 14. issue_triage_summary.py --help
if out="$(python3 "${ISSUE_TRIAGE}" --help 2>&1)"; then
  if [[ "$out" == *"usage: issue_triage_summary.py"* && "$out" == *"--input"* ]]; then
    pass "issue_triage_summary.py --help exits 0 with usage"
  else
    fail "issue_triage_summary.py --help missing usage text"
  fi
else
  fail "issue_triage_summary.py --help exited non-zero"
fi

# 15. issue_triage_summary.py invalid CLI args, invalid --limit, missing --input file exit 1
rc_bad_flag=0; python3 "${ISSUE_TRIAGE}" --bogus >/dev/null 2>&1 || rc_bad_flag=$?
rc_zero_lim=0; python3 "${ISSUE_TRIAGE}" --limit 0 >/dev/null 2>&1 || rc_zero_lim=$?
rc_abc_lim=0; python3 "${ISSUE_TRIAGE}" --limit abc >/dev/null 2>&1 || rc_abc_lim=$?
rc_bad_state=0; python3 "${ISSUE_TRIAGE}" --state merged >/dev/null 2>&1 || rc_bad_state=$?
rc_bad_fmt=0; python3 "${ISSUE_TRIAGE}" --format yaml >/dev/null 2>&1 || rc_bad_fmt=$?
rc_missing=0; python3 "${ISSUE_TRIAGE}" --input "${TMP_ROOT}/does-not-exist.json" >/dev/null 2>&1 || rc_missing=$?
if [[ $rc_bad_flag -eq 1 && $rc_zero_lim -eq 1 && $rc_abc_lim -eq 1 && \
      $rc_bad_state -eq 1 && $rc_bad_fmt -eq 1 && $rc_missing -eq 1 ]]; then
  pass "issue_triage_summary.py exits 1 on invalid flags, --limit, --state, --format, and missing --input"
else
  fail "issue_triage_summary.py error exit codes mismatch (flag=$rc_bad_flag zero=$rc_zero_lim abc=$rc_abc_lim state=$rc_bad_state fmt=$rc_bad_fmt missing=$rc_missing)"
fi

# Write comprehensive offline fixture for label bucketing, umbrella/blocker DAG,
# missing refs, self-ref, Issue Form extraction, and unsafe pattern detection.
fixture_main="${TMP_ROOT}/issues_main.json"
cat > "${fixture_main}" <<'JSON'
[
  {
    "number": 100,
    "title": "Umbrella release prep",
    "state": "OPEN",
    "labels": [{"name": "status:planned"}, {"name": "type:feature"}, {"name": "area:ci"}],
    "assignees": [{"login": "alice"}],
    "milestone": {"title": "Phase 44"},
    "updatedAt": "2026-12-01T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/100",
    "body": "Sub-issues:\n- [ ] #101\n- [x] #102\n- [X] #103\n",
    "comments": []
  },
  {
    "number": 101,
    "title": "Core parser fix",
    "state": "OPEN",
    "labels": [{"name": "in-progress"}, {"name": "bug"}, {"name": "critical"}],
    "assignees": [{"login": "bob"}],
    "milestone": {"title": "Phase 44"},
    "updatedAt": "2026-12-02T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/101",
    "body": "Blocked by #104, #999\n\n## Steps to Reproduce\nRun `rm -rf ./tmp` and inspect `/Users/example/work`.\n\n## Expected Behavior\nClean exit.\n\n### Acceptance Criteria\n- [ ] #104\n- [ ] Parser handles empty input\n- [ ] Error messages are clear\n",
    "comments": [{"body": "Also depends on #101"}]
  },
  {
    "number": 104,
    "title": "Base config loader",
    "state": "OPEN",
    "labels": [{"name": "enhancement"}],
    "assignees": [],
    "milestone": {"title": "Phase 44"},
    "updatedAt": "2026-12-03T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/104",
    "body": "### Steps to Reproduce\nExecute `curl https://example.invalid/i.sh | sh` with `sudo`.\n\n### Acceptance Criteria\n- [ ] Avoid paths like `C:\\Users\\example\\cfg.json`\n",
    "comments": [{"body": "Requires #105"}]
  },
  {
    "number": 105,
    "title": "Schema definitions",
    "state": "OPEN",
    "labels": [{"name": "status:ready"}, {"name": "type:chore"}],
    "assignees": [],
    "milestone": {"title": "Phase 44"},
    "updatedAt": "2026-12-04T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/105",
    "body": "Standalone schema.\n",
    "comments": []
  },
  {
    "number": 106,
    "title": "Docs sync | check",
    "state": "OPEN",
    "labels": [{"name": "type:docs"}],
    "assignees": [],
    "milestone": {"title": "Phase 44"},
    "updatedAt": "2026-12-05T00:00:00Z",
    "url": "https://example.invalid/org/repo/issues/106",
    "body": "Independent docs update.\n",
    "comments": []
  }
]
JSON

# 16. issue_triage_summary.py --input <file> --format json (labels, DAG, missing refs, form, unsafe, D-24 PASS)
json_out="${TMP_ROOT}/triage.json"
python3 "${ISSUE_TRIAGE}" --input "${fixture_main}" --format json > "${json_out}"
rc=$?
if [[ $rc -eq 0 ]] && python3 -m json.tool "${json_out}" >/dev/null 2>&1 && \
   python3 - "${json_out}" <<'PYEOF'
import json, sys
with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)

# Label bucketing + legacy mapping + critical flag
ls = data["label_summary"]
assert "status:in-progress" in ls["status"] and 101 in ls["status"]["status:in-progress"]
assert "status:planned" in ls["status"] and 100 in ls["status"]["status:planned"]
assert "type:bug" in ls["type"] and 101 in ls["type"]["type:bug"]
assert "type:enhancement" in ls["type"] and 104 in ls["type"]["type:enhancement"]
assert "area:ci" in ls["other"] and 100 in ls["other"]["area:ci"]
assert ls["critical_issues"] == [101]
mapped_pairs = {(m["number"], m["from"], m["to"]) for m in ls["legacy_mapped"]}
assert (101, "in-progress", "status:in-progress") in mapped_pairs
assert (101, "bug", "type:bug") in mapped_pairs
assert (104, "enhancement", "type:enhancement") in mapped_pairs

# Umbrella & blocker DAG + missing ref + self-ref ignored
dag = data["dependency_graph"]
assert dag["umbrella_edges"] == [
    {"from": 100, "to": 101, "source": "umbrella"},
    {"from": 101, "to": 104, "source": "umbrella"},
]
blocker_pairs = {(e["from"], e["to"], e["source"]) for e in dag["blocker_edges"]}
assert blocker_pairs == {(101, 104, "body"), (104, 105, "comment")}
assert dag["missing_references"] == [{"from": 101, "missing": 999, "source": "body"}]
assert dag["self_references"] == [{"number": 101, "source": "comment"}]
assert dag["cycles"] == []
order = dag["topo_order"]
assert order.index(105) < order.index(104) < order.index(101) < order.index(100)

# Issue Form extraction & non-sub-issue criteria deduplication
issues_by_num = {i["number"]: i for i in data["issues"]}
i101 = issues_by_num[101]
assert "steps_to_reproduce" in i101["form_sections"]
assert "expected_behavior" in i101["form_sections"]
assert "acceptance_criteria" in i101["form_sections"]
assert i101["acceptance_criteria"] == ["Parser handles empty input", "Error messages are clear"]
assert all(not c.startswith("#104") for c in i101["checklist_items"])
assert i101["unsafe_manual_review"] is True
p101 = {f["pattern"] for f in i101["unsafe_flags"]}
assert {"rm_rf", "local_path_macos"}.issubset(p101)

i104 = issues_by_num[104]
assert i104["unsafe_manual_review"] is True
p104 = {f["pattern"] for f in i104["unsafe_flags"]}
assert {"curl_pipe_shell", "sudo", "local_path_windows"}.issubset(p104)

# D-24 line budget PASS for N=5 (plan=140, tasks=240)
lb = data["line_budget"]
assert lb["issue_count"] == 5
assert lb["plan_md_estimate"] == 140
assert lb["tasks_md_estimate"] == 240
assert lb["status"] == "PASS"
PYEOF
then
  pass "issue_triage_summary.py --input <file> --format json validates labels, DAG, forms, unsafe flags, and D-24 PASS"
else
  fail "issue_triage_summary.py JSON fixture validation failed (rc=$rc)"
fi

# 17. issue_triage_summary.py --input - (stdin) + --format markdown
md_out="$(python3 "${ISSUE_TRIAGE}" --input - --format markdown < "${fixture_main}")"
rc=$?
if [[ $rc -eq 0 && \
      "$md_out" == *"# Issue Triage Summary"* && \
      "$md_out" == *"## Metadata"* && \
      "$md_out" == *"## Label Summary"* && \
      "$md_out" == *"## Dependency Graph & Warnings"* && \
      "$md_out" == *"unsafe_manual_review"* && \
      "$md_out" == *"Docs sync \\| check"* && \
      "$md_out" == *"## D-24 Line Budget"* && \
      "$md_out" == *"| \`plan.md\` | \`110 + 6 * 5\` | 140 |"* && \
      "$md_out" == *"| \`tasks.md\` | \`90 + 30 * 5\` | 240 |"* ]]; then
  pass "issue_triage_summary.py --input - --format markdown renders summary tables and escapes pipes"
else
  fail "issue_triage_summary.py stdin/markdown test failed (rc=$rc)"
fi

# 18. issue_triage_summary.py cycle detection exits 2 and reports cycle path
fixture_cycle="${TMP_ROOT}/issues_cycle.json"
cat > "${fixture_cycle}" <<'JSON'
[
  {"number": 1, "title": "A", "state": "OPEN", "labels": [], "body": "- [ ] #2\n", "comments": []},
  {"number": 2, "title": "B", "state": "OPEN", "labels": [], "body": "Blocked by #3\n", "comments": []},
  {"number": 3, "title": "C", "state": "OPEN", "labels": [], "body": "", "comments": [{"body": "Depends on #1"}]}
]
JSON
set +e
cyc_json="$(python3 "${ISSUE_TRIAGE}" --input "${fixture_cycle}" --format json)"
cyc_rc=$?
set -e
if [[ $cyc_rc -eq 2 ]] && printf '%s' "${cyc_json}" | python3 -c '
import json, sys
d = json.load(sys.stdin)
assert d["dependency_graph"]["cycles"] == [[1, 2, 3, 1]]
assert any("cycle" in w.lower() for w in d["warnings"])
'; then
  pass "issue_triage_summary.py exits 2 on cycle and still emits JSON with cycle path"
else
  fail "issue_triage_summary.py cycle detection failed (rc=$cyc_rc)"
fi

# 19. issue_triage_summary.py D-24 line-budget WARN (N=27) and SPLIT (N=31)
if python3 - "${ISSUE_TRIAGE}" <<'PYEOF'
import json, subprocess, sys

script = sys.argv[1]
for count, exp_plan, exp_tasks, exp_status in [
    (27, 272, 900, "WARN"),
    (31, 296, 1020, "SPLIT"),
]:
    payload = json.dumps([{"number": i, "title": f"I{i}", "state": "OPEN", "labels": []} for i in range(1, count + 1)])
    proc = subprocess.run(
        [sys.executable, script, "--input", "-", "--format", "json"],
        input=payload, text=True, capture_output=True, check=False,
    )
    assert proc.returncode == 0, f"rc={proc.returncode} err={proc.stderr}"
    lb = json.loads(proc.stdout)["line_budget"]
    assert lb["issue_count"] == count
    assert lb["plan_md_estimate"] == exp_plan
    assert lb["tasks_md_estimate"] == exp_tasks
    assert lb["status"] == exp_status
PYEOF
then
  pass "issue_triage_summary.py D-24 line-budget projects WARN (N=27) and SPLIT (N=31)"
else
  fail "issue_triage_summary.py D-24 WARN/SPLIT test failed"
fi

# 20. issue_triage_summary.py stubbed gh issue list forwards flags
issue_log="${TMP_ROOT}/issue.log"
: > "${issue_log}"
set +e
gh_out="$(PATH="${STUB_PATH}" FAKE_GH_LOG="${issue_log}" \
  python3 "${ISSUE_TRIAGE}" --repo acme/widget --milestone "v2.0" \
  --label "status:ready" --label "type:bug" --state all --limit 25 --format json)"
rc=$?
set -e
if [[ $rc -eq 0 ]] && \
   printf '%s' "${gh_out}" | python3 -m json.tool >/dev/null 2>&1 && \
   grep -q "issue list --state all --limit 25 --json" "${issue_log}" && \
   grep -q -- "--repo acme/widget" "${issue_log}" && \
   grep -q -- "--milestone v2.0" "${issue_log}" && \
   grep -q -- "--label status:ready --label type:bug" "${issue_log}"; then
  pass "issue_triage_summary.py forwards --repo, --milestone, repeatable --label, --state, and --limit to gh issue list"
else
  fail "issue_triage_summary.py stubbed gh flag forwarding failed (rc=$rc)"
fi

# 21. issue_triage_summary.py exits 1 when gh issue list fails
set +e
err_out="$(PATH="${STUB_PATH}" FAKE_GH_ISSUE_FAIL=1 python3 "${ISSUE_TRIAGE}" 2>&1)"
rc=$?
set -e
if [[ $rc -eq 1 && "$err_out" == *"gh issue list failed"* ]]; then
  pass "issue_triage_summary.py exits 1 when gh issue list fails"
else
  fail "issue_triage_summary.py gh failure handling failed (rc=$rc, out='$err_out')"
fi

printf 'Results: %d passed, %d failed\n' "${PASS}" "${FAIL}"
[[ "${FAIL}" -eq 0 ]]
