#!/usr/bin/env bash
# test_install_uninstall.sh — Offline integration tests for install.sh surgical uninstall.
#
# Uses isolated mktemp directories, a fake HOME, a stubbed curl (fails loudly if
# invoked), and a temporary venv with PyYAML so all tests run deterministically
# with zero network dependency and never modify ~/.bob/.
#
# Scenarios:
#   1. Global (custom-env) install → --uninstall --dry-run → -u → idempotent re-run
#   2. Workspace (--workspace) install → surgical uninstall → idempotent re-run
#   3. Piped offline stdin simulation (--uninstall --dry-run)
#   4. Piped offline --uninstall --clean removes active + legacy retired artifacts
#      while preserving user-owned assets
#   5. Workspace global fallback rules: dry-run, dual install, idempotency,
#      and uninstall preservation
#   6. Workspace RULES_DIR env override suppresses global fallback write

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
INSTALL_SH="${PROJECT_ROOT}/install.sh"

TMP_ROOT="$(mktemp -d)"
VENV_DIR="${TMP_ROOT}/venv"
FAKE_HOME="${TMP_ROOT}/fake-home"
STUB_BIN="${TMP_ROOT}/stub-bin"

cleanup() {
    rm -rf "${TMP_ROOT}"
}
trap cleanup EXIT

mkdir -p "${FAKE_HOME}" "${STUB_BIN}"

# Fail loudly if install.sh ever tries to call curl during offline tests.
cat > "${STUB_BIN}/curl" <<'EOF'
#!/usr/bin/env bash
echo "ERROR: unexpected curl invocation during offline test: $*" >&2
exit 99
EOF
chmod +x "${STUB_BIN}/curl"

export HOME="${FAKE_HOME}"
export NO_COLOR=1

# ─── Temp venv for PyYAML verification ───────────────────────────────────────
if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: python3 is required for test_install_uninstall.sh" >&2
    exit 1
fi

python3 -m venv --system-site-packages "${VENV_DIR}" >/dev/null 2>&1
if ! "${VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
    "${VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1 || true
fi
VENV_PYTHON="${VENV_DIR}/bin/python3"
if ! "${VENV_PYTHON}" -c "import yaml" >/dev/null 2>&1; then
    echo "ERROR: PyYAML is required for YAML assertions in test_install_uninstall.sh" >&2
    exit 1
fi

# ─── Counters & assertions ───────────────────────────────────────────────────
PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

assert_exists() {
    local path="$1"
    local label="$2"
    if [ -e "${path}" ]; then
        pass "${label}"
    else
        fail "${label} (missing: ${path})"
    fi
}

assert_absent() {
    local path="$1"
    local label="$2"
    if [ ! -e "${path}" ] && [ ! -L "${path}" ]; then
        pass "${label}"
    else
        fail "${label} (still exists: ${path})"
    fi
}

assert_eq() {
    local expected="$1"
    local actual="$2"
    local label="$3"
    if [ "${expected}" = "${actual}" ]; then
        pass "${label}"
    else
        fail "${label} (expected='${expected}', actual='${actual}')"
    fi
}

count_bak_files() {
    local dir="$1"
    find "${dir}" -maxdepth 1 -name "custom_modes.yaml.bak.*" 2>/dev/null | wc -l | tr -d ' '
}

assert_yaml_slugs() {
    local yaml_path="$1"
    local expected_csv="$2"
    local label="$3"
    local actual=""
    local rc=0
    actual="$("${VENV_PYTHON}" - "${yaml_path}" <<'PYEOF'
import sys, yaml
with open(sys.argv[1], "r", encoding="utf-8") as f:
    doc = yaml.safe_load(f)
if not isinstance(doc, dict) or not isinstance(doc.get("customModes"), list):
    raise SystemExit("invalid customModes structure")
slugs = [e.get("slug", "") for e in doc["customModes"] if isinstance(e, dict)]
print(",".join(slugs))
PYEOF
    )" || rc=$?

    if [ "${rc}" -ne 0 ]; then
        fail "${label} (invalid YAML in ${yaml_path})"
    elif [ "${actual}" = "${expected_csv}" ]; then
        pass "${label}"
    else
        fail "${label} (expected slugs='${expected_csv}', actual='${actual}')"
    fi
}

assert_all_managed_present() {
    local skills_dir="$1"
    local agents_dir="$2"
    local rules_dir="$3"
    local modes_yaml="$4"
    local prefix="$5"

    local missing_skills=0
    for skill in "${MANAGED_SKILLS[@]}"; do
        [ -d "${skills_dir}/${skill}" ] || missing_skills=$((missing_skills + 1))
    done
    assert_eq "0" "${missing_skills}" "${prefix}: all ${#MANAGED_SKILLS[@]} managed skills present"

    local missing_agents=0
    for agent in "${MANAGED_AGENTS[@]}"; do
        [ -f "${agents_dir}/${agent}" ] || missing_agents=$((missing_agents + 1))
    done
    assert_eq "0" "${missing_agents}" "${prefix}: all ${#MANAGED_AGENTS[@]} managed personas present"

    assert_exists "${rules_dir}/sdd-rules.md" "${prefix}: sdd-rules.md present"

    local has_sdd=0
    if "${VENV_PYTHON}" - "${modes_yaml}" <<'PYEOF'
import sys, yaml
with open(sys.argv[1], "r", encoding="utf-8") as f:
    doc = yaml.safe_load(f)
slugs = [e.get("slug") for e in (doc or {}).get("customModes", []) if isinstance(e, dict)]
raise SystemExit(0 if "sdd-assistant" in slugs else 1)
PYEOF
    then
        has_sdd=1
    fi
    assert_eq "1" "${has_sdd}" "${prefix}: slug 'sdd-assistant' present in custom_modes.yaml"
}

assert_mode_multiline_formatting() {
    local modes_yaml="$1"
    local prefix="$2"
    local check_out=""
    local rc=0

    check_out="$("${VENV_PYTHON}" - "${modes_yaml}" <<'PYEOF'
import sys, yaml

with open(sys.argv[1], "r", encoding="utf-8") as f:
    doc = yaml.safe_load(f)

modes = (doc or {}).get("customModes", [])
matches = [e for e in modes if isinstance(e, dict) and e.get("slug") == "sdd-assistant"]
if len(matches) != 1:
    raise SystemExit(f"expected exactly 1 'sdd-assistant' entry, found {len(matches)}")

mode = matches[0]
ci = mode.get("customInstructions", "")
wtu = mode.get("whenToUse", "")
if not isinstance(ci, str) or not isinstance(wtu, str):
    raise SystemExit("customInstructions or whenToUse is not a string")

ci_lines = ci.splitlines()
wtu_lines = wtu.splitlines()
errors = []

# 1. Standalone table separator line (not concatenated with "| |---|---|---|---|---| |")
if "|---|---|---|---|---|" not in ci_lines:
    errors.append("customInstructions missing standalone '|---|---|---|---|---|' line")
elif any("| |---|---|---|---|---| |" in line for line in ci_lines):
    errors.append("customInstructions contains concatenated '| |---|---|---|---|---| |' line")

# 2. STEP 1 & STEP 2 headers on their own line followed by newline-separated '- ' bullets
for header in (
    "**STEP 1: Determine the Correct Artefact & Owner**",
    "**STEP 2: Delegate, Register & Land**",
):
    matches_idx = [i for i, line in enumerate(ci_lines) if line == header]
    if not matches_idx:
        errors.append(f"customInstructions missing standalone header line: {header}")
        continue
    idx = matches_idx[0]
    if idx + 1 >= len(ci_lines) or not ci_lines[idx + 1].startswith("- "):
        errors.append(f"header '{header}' is not immediately followed by a '- ' bullet line")
        continue
    bullet_count = 0
    for next_line in ci_lines[idx + 1:]:
        if next_line == "":
            break
        if next_line.startswith("- "):
            bullet_count += 1
    if bullet_count < 2:
        errors.append(f"header '{header}' expected >= 2 newline-separated '- ' bullets, found {bullet_count}")

# 3. No line containing **Purpose:** also contains **Prerequisites:**
collapsed_purpose = [
    line for line in ci_lines if "**Purpose:**" in line and "**Prerequisites:**" in line
]
if collapsed_purpose:
    errors.append(f"found {len(collapsed_purpose)} collapsed '**Purpose:**'/'**Prerequisites:**' line(s)")

# 4. whenToUse contains **Task execution triggers:** on its own line (not concatenated with "implement task")
if "**Task execution triggers:**" not in wtu_lines:
    errors.append("whenToUse missing standalone '**Task execution triggers:**' line")
elif any("**Task execution triggers:**" in line and '"implement task"' in line for line in wtu_lines):
    errors.append("whenToUse concatenates '**Task execution triggers:**' with '\"implement task\"'")

if errors:
    for err in errors:
        print(err)
    raise SystemExit(1)
PYEOF
    )" || rc=$?

    if [ "${rc}" -eq 0 ]; then
        pass "${prefix}: sdd-assistant multi-line YAML formatting preserved"
    else
        fail "${prefix}: sdd-assistant multi-line YAML formatting failed (${check_out})"
    fi
}

assert_all_managed_removed() {
    local skills_dir="$1"
    local agents_dir="$2"
    local prefix="$3"

    local remaining_skills=0
    for skill in "${MANAGED_SKILLS[@]}"; do
        [ -e "${skills_dir}/${skill}" ] && remaining_skills=$((remaining_skills + 1))
    done
    assert_eq "0" "${remaining_skills}" "${prefix}: all ${#MANAGED_SKILLS[@]} managed skills removed"

    local remaining_agents=0
    for agent in "${MANAGED_AGENTS[@]}"; do
        [ -e "${agents_dir}/${agent}" ] && remaining_agents=$((remaining_agents + 1))
    done
    assert_eq "0" "${remaining_agents}" "${prefix}: all ${#MANAGED_AGENTS[@]} managed personas removed"
}

seed_user_skill() {
    local skills_dir="$1"
    mkdir -p "${skills_dir}/custom-user-skill"
    printf -- "---\nname: custom-user-skill\ndescription: User-owned skill\n---\n" \
        > "${skills_dir}/custom-user-skill/SKILL.md"
}

seed_user_agent() {
    local agents_dir="$1"
    mkdir -p "${agents_dir}"
    printf -- "---\nname: custom-user-agent\ndescription: User-owned agent\n---\n" \
        > "${agents_dir}/custom-user-agent.md"
}

seed_modes_yaml() {
    local modes_dir="$1"
    local include_legacy="${2:-0}"
    mkdir -p "${modes_dir}"
    {
        cat <<'EOF'
customModes:
  - slug: my-custom-mode
    name: My Custom Mode
    roleDefinition: User-owned custom mode
    groups:
      - read
EOF
        if [ "${include_legacy}" = "1" ]; then
            cat <<'EOF'
  - slug: sdd-workflower
    name: Legacy SDD Workflower
    roleDefinition: Retired legacy mode entry
    groups:
      - read
EOF
        fi
    } > "${modes_dir}/custom_modes.yaml"
}

# ─── Discover active managed skills (23) and personas (17) ───────────────────
MANAGED_SKILLS=()
while IFS= read -r -d '' skill_md; do
    MANAGED_SKILLS+=("$(basename "$(dirname "${skill_md}")")")
done < <(find "${PROJECT_ROOT}/skills" -mindepth 2 -maxdepth 2 -name "SKILL.md" -print0 | sort -z)

MANAGED_AGENTS=()
while IFS= read -r -d '' agent_file; do
    MANAGED_AGENTS+=("$(basename "${agent_file}")")
done < <(find "${PROJECT_ROOT}/agent_personas" -maxdepth 1 -type f -name "*.md" -not -name "AGENTS.md" -print0 | sort -z)

assert_eq "23" "${#MANAGED_SKILLS[@]}" "repo discovery: 23 managed skills"
assert_eq "17" "${#MANAGED_AGENTS[@]}" "repo discovery: 17 managed personas"

# ===========================================================================
# Test 1 — Global (custom-env) install → --uninstall --dry-run → -u → idempotent
# ===========================================================================
printf '\n--- Test 1: Global (custom-env) install/dry-run/uninstall/idempotency ---\n'
T1_ROOT="${TMP_ROOT}/t1"
T1_SKILLS="${T1_ROOT}/skills"
T1_AGENTS="${T1_ROOT}/agents"
T1_RULES="${T1_ROOT}/rules-sdd-assistant"
T1_MODES="${T1_ROOT}/settings"

seed_user_skill "${T1_SKILLS}"
seed_user_agent "${T1_AGENTS}"
seed_modes_yaml "${T1_MODES}"

if NO_COLOR=1 SKILLS_DIR="${T1_SKILLS}" AGENTS_DIR="${T1_AGENTS}" RULES_DIR="${T1_RULES}" MODES_DIR="${T1_MODES}" \
    bash "${INSTALL_SH}" >/dev/null 2>&1; then
    pass "T1: install.sh exited 0"
else
    fail "T1: install.sh failed"
fi

assert_all_managed_present "${T1_SKILLS}" "${T1_AGENTS}" "${T1_RULES}" "${T1_MODES}/custom_modes.yaml" "T1 install"
assert_mode_multiline_formatting "${T1_MODES}/custom_modes.yaml" "T1 install"

t1_bak_before="$(count_bak_files "${T1_MODES}")"
if NO_COLOR=1 SKILLS_DIR="${T1_SKILLS}" AGENTS_DIR="${T1_AGENTS}" RULES_DIR="${T1_RULES}" MODES_DIR="${T1_MODES}" \
    bash "${INSTALL_SH}" --uninstall --dry-run >/dev/null 2>&1; then
    pass "T1: --uninstall --dry-run exited 0"
else
    fail "T1: --uninstall --dry-run failed"
fi
t1_bak_after_dry="$(count_bak_files "${T1_MODES}")"
assert_all_managed_present "${T1_SKILLS}" "${T1_AGENTS}" "${T1_RULES}" "${T1_MODES}/custom_modes.yaml" "T1 dry-run"
assert_eq "${t1_bak_before}" "${t1_bak_after_dry}" "T1 dry-run: no new .bak.* created"

if NO_COLOR=1 SKILLS_DIR="${T1_SKILLS}" AGENTS_DIR="${T1_AGENTS}" RULES_DIR="${T1_RULES}" MODES_DIR="${T1_MODES}" \
    bash "${INSTALL_SH}" -u >/dev/null 2>&1; then
    pass "T1: -u exited 0"
else
    fail "T1: -u failed"
fi

assert_all_managed_removed "${T1_SKILLS}" "${T1_AGENTS}" "T1 uninstall"
assert_absent "${T1_RULES}" "T1 uninstall: empty rules-sdd-assistant removed"
assert_exists "${T1_SKILLS}/custom-user-skill/SKILL.md" "T1 uninstall: custom-user-skill survives"
assert_exists "${T1_AGENTS}/custom-user-agent.md" "T1 uninstall: custom-user-agent.md survives"
assert_yaml_slugs "${T1_MODES}/custom_modes.yaml" "my-custom-mode" "T1 uninstall: custom_modes.yaml retains only my-custom-mode"

if NO_COLOR=1 SKILLS_DIR="${T1_SKILLS}" AGENTS_DIR="${T1_AGENTS}" RULES_DIR="${T1_RULES}" MODES_DIR="${T1_MODES}" \
    bash "${INSTALL_SH}" --uninstall >/dev/null 2>&1; then
    pass "T1: idempotent second --uninstall exited 0"
else
    fail "T1: idempotent second --uninstall failed"
fi

# ===========================================================================
# Test 2 — Workspace (--workspace) install → surgical uninstall → idempotency
# ===========================================================================
printf '\n--- Test 2: Workspace install/uninstall/idempotency ---\n'
T2_WS="${TMP_ROOT}/t2-ws"
T2_BOB="${T2_WS}/.bob"

seed_user_skill "${T2_BOB}/skills"
seed_user_agent "${T2_BOB}/agents"
seed_modes_yaml "${T2_BOB}"

if (
    unset SKILLS_DIR AGENTS_DIR RULES_DIR MODES_DIR
    NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T2_WS}" >/dev/null 2>&1
); then
    pass "T2: workspace install exited 0"
else
    fail "T2: workspace install failed"
fi

assert_all_managed_present "${T2_BOB}/skills" "${T2_BOB}/agents" "${T2_BOB}/rules-sdd-assistant" "${T2_BOB}/custom_modes.yaml" "T2 install"
assert_mode_multiline_formatting "${T2_BOB}/custom_modes.yaml" "T2 install"

if (
    unset SKILLS_DIR AGENTS_DIR RULES_DIR MODES_DIR
    NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T2_WS}" --uninstall >/dev/null 2>&1
); then
    pass "T2: workspace --uninstall exited 0"
else
    fail "T2: workspace --uninstall failed"
fi

assert_all_managed_removed "${T2_BOB}/skills" "${T2_BOB}/agents" "T2 uninstall"
assert_absent "${T2_BOB}/rules-sdd-assistant" "T2 uninstall: empty rules-sdd-assistant removed"
assert_exists "${T2_BOB}/skills/custom-user-skill/SKILL.md" "T2 uninstall: custom-user-skill survives"
assert_exists "${T2_BOB}/agents/custom-user-agent.md" "T2 uninstall: custom-user-agent.md survives"
assert_yaml_slugs "${T2_BOB}/custom_modes.yaml" "my-custom-mode" "T2 uninstall: custom_modes.yaml retains only my-custom-mode"

if (
    unset SKILLS_DIR AGENTS_DIR RULES_DIR MODES_DIR
    NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T2_WS}" --uninstall >/dev/null 2>&1
); then
    pass "T2: idempotent second workspace --uninstall exited 0"
else
    fail "T2: idempotent second workspace --uninstall failed"
fi

# ===========================================================================
# Test 3 — Piped offline stdin simulation (--uninstall --dry-run)
# ===========================================================================
printf '\n--- Test 3: Piped offline stdin simulation ---\n'
T3_WS="${TMP_ROOT}/t3-ws"
T3_BOB="${T3_WS}/.bob"
mkdir -p "${T3_WS}"

if env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T3_WS}" >/dev/null 2>&1; then
    pass "T3: workspace install exited 0"
else
    fail "T3: workspace install failed"
fi

t3_bak_before="$(count_bak_files "${T3_BOB}")"
t3_piped_out=""
if t3_piped_out="$(cat "${INSTALL_SH}" | env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    NO_COLOR=1 PATH="${STUB_BIN}:${PATH}" bash -s -- --workspace "${T3_WS}" --uninstall --dry-run 2>&1)"; then
    pass "T3: piped offline --uninstall --dry-run exited 0"
else
    fail "T3: piped offline --uninstall --dry-run failed (${t3_piped_out})"
fi
t3_bak_after="$(count_bak_files "${T3_BOB}")"
assert_all_managed_present "${T3_BOB}/skills" "${T3_BOB}/agents" "${T3_BOB}/rules-sdd-assistant" "${T3_BOB}/custom_modes.yaml" "T3 piped dry-run"
assert_eq "${t3_bak_before}" "${t3_bak_after}" "T3 piped dry-run: no new .bak.* created"

# ===========================================================================
# Test 4 — Piped offline --uninstall --clean removes active + legacy artifacts
# ===========================================================================
printf '\n--- Test 4: Piped offline --uninstall --clean ---\n'
T4_WS="${TMP_ROOT}/t4-ws"
T4_BOB="${T4_WS}/.bob"

# Seed legacy retired artifacts alongside user-owned assets
mkdir -p "${T4_BOB}/skills/github-cli"
printf -- "---\nname: github-cli\ndescription: Legacy skill\n---\n" > "${T4_BOB}/skills/github-cli/SKILL.md"
mkdir -p "${T4_BOB}/rules-sdd-workflower"
printf -- "# legacy rule\n" > "${T4_BOB}/rules-sdd-workflower/old.md"
mkdir -p "${T4_BOB}/rules-sdd-assistant"
printf -- "# retired rule\n" > "${T4_BOB}/rules-sdd-assistant/01-critical.md"
mkdir -p "${T4_BOB}/agents"
printf -- "---\nname: quick-commit-agent\ndescription: Retired persona\n---\n" > "${T4_BOB}/agents/quick-commit-agent.md"
seed_user_skill "${T4_BOB}/skills"
seed_user_agent "${T4_BOB}/agents"
seed_modes_yaml "${T4_BOB}" 1

if env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T4_WS}" >/dev/null 2>&1; then
    pass "T4: workspace install exited 0"
else
    fail "T4: workspace install failed"
fi

t4_piped_out=""
if t4_piped_out="$(cat "${INSTALL_SH}" | env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    NO_COLOR=1 PATH="${STUB_BIN}:${PATH}" bash -s -- --workspace "${T4_WS}" --uninstall --clean 2>&1)"; then
    pass "T4: piped offline --uninstall --clean exited 0"
else
    fail "T4: piped offline --uninstall --clean failed (${t4_piped_out})"
fi

assert_all_managed_removed "${T4_BOB}/skills" "${T4_BOB}/agents" "T4 uninstall+clean"
assert_absent "${T4_BOB}/skills/github-cli" "T4 uninstall+clean: legacy github-cli removed"
assert_absent "${T4_BOB}/rules-sdd-workflower" "T4 uninstall+clean: legacy rules-sdd-workflower removed"
assert_absent "${T4_BOB}/rules-sdd-assistant/01-critical.md" "T4 uninstall+clean: retired 01-critical.md removed"
assert_absent "${T4_BOB}/rules-sdd-assistant/sdd-rules.md" "T4 uninstall+clean: sdd-rules.md removed"
assert_absent "${T4_BOB}/rules-sdd-assistant" "T4 uninstall+clean: empty rules-sdd-assistant removed"
assert_absent "${T4_BOB}/agents/quick-commit-agent.md" "T4 uninstall+clean: retired quick-commit-agent.md removed"
assert_exists "${T4_BOB}/skills/custom-user-skill/SKILL.md" "T4 uninstall+clean: custom-user-skill survives"
assert_exists "${T4_BOB}/agents/custom-user-agent.md" "T4 uninstall+clean: custom-user-agent.md survives"
assert_yaml_slugs "${T4_BOB}/custom_modes.yaml" "my-custom-mode" "T4 uninstall+clean: custom_modes.yaml retains only my-custom-mode"

# ===========================================================================
# Test 5 — Workspace global fallback rules (dry-run, dual install, idempotency, uninstall)
# ===========================================================================
printf '\n--- Test 5: Workspace global fallback rules ---\n'
T5_HOME="${TMP_ROOT}/t5-home"
T5_WS="${TMP_ROOT}/t5-ws"
T5_WS_RULES="${T5_WS}/.bob/rules-sdd-assistant"
T5_GLOBAL_RULES="${T5_HOME}/.bob/rules-sdd-assistant"
mkdir -p "${T5_HOME}" "${T5_WS}"

t5_dry_out=""
if t5_dry_out="$(env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    HOME="${T5_HOME}" NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T5_WS}" --dry-run 2>&1)"; then
    pass "T5 dry-run: --workspace --dry-run exited 0"
else
    fail "T5 dry-run: --workspace --dry-run failed (${t5_dry_out})"
fi
assert_absent "${T5_WS_RULES}/sdd-rules.md" "T5 dry-run: workspace sdd-rules.md not written"
assert_absent "${T5_GLOBAL_RULES}/sdd-rules.md" "T5 dry-run: global fallback sdd-rules.md not written"

t5_install1_out=""
if t5_install1_out="$(env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    HOME="${T5_HOME}" NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T5_WS}" 2>&1)"; then
    pass "T5 install 1: --workspace exited 0"
else
    fail "T5 install 1: --workspace failed (${t5_install1_out})"
fi
assert_exists "${T5_WS_RULES}/sdd-rules.md" "T5 install 1: workspace sdd-rules.md present"
assert_exists "${T5_GLOBAL_RULES}/sdd-rules.md" "T5 install 1: global fallback sdd-rules.md present"
if printf '%s\n' "${t5_install1_out}" | grep -qF "Rules fallback: ${T5_GLOBAL_RULES}"; then
    pass "T5 install 1: summary prints global fallback path"
else
    fail "T5 install 1: summary missing 'Rules fallback: ${T5_GLOBAL_RULES}'"
fi
if cmp -s "${PROJECT_ROOT}/rules/sdd-rules.md" "${T5_WS_RULES}/sdd-rules.md" \
    && cmp -s "${T5_WS_RULES}/sdd-rules.md" "${T5_GLOBAL_RULES}/sdd-rules.md"; then
    pass "T5 install 1: workspace and global fallback copies match source"
else
    fail "T5 install 1: workspace/global fallback copies differ from source"
fi

# Save snapshots before second install to assert idempotency (T-02)
cp "${T5_WS_RULES}/sdd-rules.md" "${TMP_ROOT}/t5-ws-rules.first"
cp "${T5_GLOBAL_RULES}/sdd-rules.md" "${TMP_ROOT}/t5-global-rules.first"

t5_install2_out=""
if t5_install2_out="$(env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    HOME="${T5_HOME}" NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T5_WS}" 2>&1)"; then
    pass "T5 install 2: idempotent --workspace exited 0"
else
    fail "T5 install 2: idempotent --workspace failed (${t5_install2_out})"
fi
if cmp -s "${TMP_ROOT}/t5-ws-rules.first" "${T5_WS_RULES}/sdd-rules.md" \
    && cmp -s "${TMP_ROOT}/t5-global-rules.first" "${T5_GLOBAL_RULES}/sdd-rules.md"; then
    pass "T5 install 2: workspace and global fallback copies identical after re-run"
else
    fail "T5 install 2: files changed after idempotent re-run"
fi

t5_uninst_out=""
if t5_uninst_out="$(env -u SKILLS_DIR -u AGENTS_DIR -u RULES_DIR -u MODES_DIR \
    HOME="${T5_HOME}" NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T5_WS}" --uninstall 2>&1)"; then
    pass "T5 uninstall: --workspace --uninstall exited 0"
else
    fail "T5 uninstall: --workspace --uninstall failed (${t5_uninst_out})"
fi
assert_absent "${T5_WS_RULES}/sdd-rules.md" "T5 uninstall: workspace sdd-rules.md removed"
assert_absent "${T5_WS_RULES}" "T5 uninstall: empty workspace rules-sdd-assistant removed"
assert_exists "${T5_GLOBAL_RULES}/sdd-rules.md" "T5 uninstall: global fallback sdd-rules.md preserved"
if printf '%s\n' "${t5_uninst_out}" | grep -qF -- "--uninstall"; then
    pass "T5 uninstall: output prints note mentioning global --uninstall"
else
    fail "T5 uninstall: output missing note mentioning global --uninstall"
fi

# ===========================================================================
# Test 6 — Workspace RULES_DIR override suppresses global fallback write
# ===========================================================================
printf '\n--- Test 6: Workspace RULES_DIR override suppresses fallback ---\n'
T6_HOME="${TMP_ROOT}/t6-home"
T6_WS="${TMP_ROOT}/t6-ws"
T6_RULES="${TMP_ROOT}/t6-custom-rules"
mkdir -p "${T6_HOME}" "${T6_WS}"

t6_out=""
if t6_out="$(env -u SKILLS_DIR -u AGENTS_DIR -u MODES_DIR \
    HOME="${T6_HOME}" RULES_DIR="${T6_RULES}" NO_COLOR=1 bash "${INSTALL_SH}" --workspace "${T6_WS}" 2>&1)"; then
    pass "T6 override: --workspace with RULES_DIR exited 0"
else
    fail "T6 override: --workspace with RULES_DIR failed (${t6_out})"
fi
assert_exists "${T6_RULES}/sdd-rules.md" "T6 override: custom RULES_DIR received sdd-rules.md"
assert_absent "${T6_WS}/.bob/rules-sdd-assistant/sdd-rules.md" "T6 override: default workspace rules dir not populated"
assert_absent "${T6_HOME}/.bob/rules-sdd-assistant/sdd-rules.md" "T6 override: global fallback sdd-rules.md not written"
if printf '%s\n' "${t6_out}" | grep -qF "Rules fallback:"; then
    fail "T6 override: summary unexpectedly printed Rules fallback"
else
    pass "T6 override: summary omits Rules fallback"
fi

# ─── Summary ─────────────────────────────────────────────────────────────────
printf '\nResults: %d passed, %d failed\n' "${PASS}" "${FAIL}"
if [ "${FAIL}" -gt 0 ]; then
    exit 1
fi
exit 0
