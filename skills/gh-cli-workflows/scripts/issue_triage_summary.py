#!/usr/bin/env python3
"""Read-only GitHub issue triage, DAG dependency, Issue Form, and D-24 budget summarizer.

Uses Python standard library only (zero third-party dependencies) for portability
across Linux/macOS (python3) and Windows (py -3).

Exit codes:
  0  Success (including empty issue sets)
  1  CLI, config, input JSON, or gh execution error
  2  Dependency cycle validation error (structured output is still emitted)
"""

from __future__ import annotations

import argparse
import heapq
import json
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Set, Tuple

GH_ISSUE_FIELDS = "number,title,state,labels,assignees,milestone,updatedAt,body,comments,url"

LEGACY_LABEL_MAP = {
    "in-progress": "status:in-progress",
    "bug": "type:bug",
    "enhancement": "type:enhancement",
}

SUB_ISSUE_RE = re.compile(r"^\s*[-*]\s+\[ \]\s+#(\d+)\b")
CHECKLIST_ITEM_RE = re.compile(r"^\s*[-*]\s+\[ \]\s+(.+?)\s*$")
ISSUE_NUM_PREFIX_RE = re.compile(r"^#\d+\b")
FENCE_RE = re.compile(r"^\s*(`{3,}|~{3,})")

BLOCKER_CLAUSE_RE = re.compile(
    r"\b(?:blocked\s+by|depends\s+on|requires)\s+"
    r"(#\d+(?:\s*(?:,\s*(?:and\s+)?|\s+and\s+)#\d+)*)",
    re.IGNORECASE,
)
ISSUE_REF_RE = re.compile(r"#(\d+)")

HEADING_RE = re.compile(r"^(#{1,3})\s+(.*?)\s*$")
FORM_HEADINGS = {
    "steps to reproduce": "steps_to_reproduce",
    "expected behavior": "expected_behavior",
    "acceptance criteria": "acceptance_criteria",
}

UNSAFE_PATTERNS: Tuple[Tuple[str, re.Pattern[str]], ...] = (
    (
        "rm_rf",
        re.compile(
            r"\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\b|\brm\s+-[a-zA-Z]*f[a-zA-Z]*r[a-zA-Z]*\b",
            re.IGNORECASE,
        ),
    ),
    ("curl_pipe_shell", re.compile(r"\bcurl\b[^|\n]*\|\s*(?:ba)?sh\b", re.IGNORECASE)),
    ("wget_pipe_shell", re.compile(r"\bwget\b[^|\n]*\|\s*(?:ba)?sh\b", re.IGNORECASE)),
    ("sudo", re.compile(r"\bsudo\b", re.IGNORECASE)),
    ("local_path_linux", re.compile(r"/" + r"home/")),
    ("local_path_macos", re.compile(r"/" + r"Users/")),
    ("local_path_windows", re.compile(r"C:\\" + r"Users\\", re.IGNORECASE)),
)

STATUS_SEVERITY = {"PASS": 0, "WARN": 1, "SPLIT": 2}


class CliArgumentParser(argparse.ArgumentParser):
    """ArgumentParser that exits with code 1 on CLI errors per S-19."""

    def error(self, message: str) -> None:  # type: ignore[override]
        sys.stderr.write(f"ERROR: {message}\n")
        sys.exit(1)


def positive_int(raw: str) -> int:
    if not re.fullmatch(r"[1-9][0-9]*", raw):
        raise argparse.ArgumentTypeError(f"expected a positive integer, got {raw!r}")
    return int(raw)


def parse_args(argv: Optional[Sequence[str]] = None) -> argparse.Namespace:
    parser = CliArgumentParser(
        prog="issue_triage_summary.py",
        description=(
            "Read-only GitHub issue triage summarizer with label bucketing, "
            "dependency DAG analysis, Issue Form extraction, and D-24 line-budget projection."
        ),
    )
    parser.add_argument(
        "--input",
        dest="input_path",
        metavar="FILE|-",
        help="Read issue array JSON from file path or '-' for stdin (offline mode; skips gh).",
    )
    parser.add_argument(
        "--repo",
        help="Target GitHub repository in OWNER/REPO format (passed to gh issue list).",
    )
    parser.add_argument(
        "--milestone",
        help="Filter issues by milestone title (passed to gh issue list).",
    )
    parser.add_argument(
        "--label",
        dest="labels",
        action="append",
        default=[],
        metavar="NAME",
        help="Filter issues by label name; repeatable (passed to gh issue list).",
    )
    parser.add_argument(
        "--state",
        choices=("open", "closed", "all"),
        default="open",
        help="Issue state filter (default: open).",
    )
    parser.add_argument(
        "--limit",
        type=positive_int,
        default=100,
        metavar="N",
        help="Maximum number of issues to fetch (positive integer, default: 100).",
    )
    parser.add_argument(
        "--format",
        dest="output_format",
        choices=("markdown", "json"),
        default="markdown",
        help="Output format (default: markdown).",
    )
    return parser.parse_args(argv)


def fail(message: str) -> None:
    sys.stderr.write(f"ERROR: {message}\n")
    sys.exit(1)


def load_issues(args: argparse.Namespace) -> Tuple[List[Dict[str, Any]], str]:
    if args.input_path is not None:
        if args.input_path == "-":
            raw = sys.stdin.read()
            source = "stdin"
        else:
            path = Path(args.input_path)
            if not path.is_file():
                fail(f"Input file not found: {args.input_path}")
            try:
                raw = path.read_text(encoding="utf-8")
            except OSError as exc:
                fail(f"Cannot read input file {args.input_path}: {exc}")
            source = f"file:{args.input_path}"
    else:
        gh_bin = shutil.which("gh")
        if gh_bin is None:
            fail("gh CLI is not installed or not found in PATH")
        cmd = [
            gh_bin,
            "issue",
            "list",
            "--state",
            args.state,
            "--limit",
            str(args.limit),
            "--json",
            GH_ISSUE_FIELDS,
        ]
        if args.repo:
            cmd.extend(["--repo", args.repo])
        if args.milestone:
            cmd.extend(["--milestone", args.milestone])
        for lbl in args.labels:
            cmd.extend(["--label", lbl])
        try:
            proc = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                check=False,
            )
        except OSError as exc:
            fail(f"Failed to invoke gh CLI: {exc}")
        if proc.returncode != 0:
            detail = (proc.stderr or proc.stdout).strip()
            fail(f"gh issue list failed{': ' + detail if detail else ''}")
        raw = proc.stdout
        source = "gh"

    try:
        data = json.loads(raw)
    except json.JSONDecodeError as exc:
        fail(f"Invalid JSON input: {exc}")

    if not isinstance(data, list):
        fail("Expected a JSON array of issue objects")

    issues: List[Dict[str, Any]] = []
    for idx, item in enumerate(data):
        if not isinstance(item, dict):
            fail(f"Issue entry at index {idx} is not a JSON object")
        num = item.get("number")
        if isinstance(num, bool) or not isinstance(num, int):
            fail(f"Issue entry at index {idx} is missing an integer 'number' field")
        issues.append(item)

    return issues, source


def extract_label_names(raw_labels: Any) -> List[str]:
    names: List[str] = []
    if not isinstance(raw_labels, list):
        return names
    for item in raw_labels:
        if isinstance(item, dict):
            name = item.get("name")
            if isinstance(name, str) and name.strip():
                names.append(name.strip())
        elif isinstance(item, str) and item.strip():
            names.append(item.strip())
    return names


def bucket_labels(raw_labels: Any) -> Dict[str, Any]:
    raw_names = extract_label_names(raw_labels)
    status_labels: Set[str] = set()
    type_labels: Set[str] = set()
    other_labels: Set[str] = set()
    legacy_mapped: List[Dict[str, str]] = []
    critical = False

    for name in raw_names:
        lower = name.lower()
        if lower == "critical":
            critical = True
        if lower.startswith("status:"):
            status_labels.add(lower)
        elif lower.startswith("type:"):
            type_labels.add(lower)
        elif lower in LEGACY_LABEL_MAP:
            mapped = LEGACY_LABEL_MAP[lower]
            if mapped.startswith("status:"):
                status_labels.add(mapped)
            elif mapped.startswith("type:"):
                type_labels.add(mapped)
            legacy_mapped.append({"from": name, "to": mapped})
        else:
            other_labels.add(name)

    return {
        "raw": raw_names,
        "status": sorted(status_labels),
        "type": sorted(type_labels),
        "other": sorted(other_labels),
        "critical": critical,
        "legacy_mapped": sorted(legacy_mapped, key=lambda m: (m["from"], m["to"])),
    }


def strip_fenced_code_blocks(text: str) -> str:
    """Replace lines inside fenced code blocks with blank lines to preserve layout."""
    out: List[str] = []
    fence_char: Optional[str] = None
    fence_len = 0
    for line in text.splitlines():
        match = FENCE_RE.match(line)
        if match:
            marker = match.group(1)
            if fence_char is None:
                fence_char = marker[0]
                fence_len = len(marker)
                out.append("")
                continue
            if marker[0] == fence_char and len(marker) >= fence_len:
                fence_char = None
                fence_len = 0
                out.append("")
                continue
        if fence_char is not None:
            out.append("")
        else:
            out.append(line)
    return "\n".join(out)


def extract_sub_issues(body: str) -> List[int]:
    unscoped = strip_fenced_code_blocks(body)
    found: Set[int] = set()
    for line in unscoped.splitlines():
        match = SUB_ISSUE_RE.match(line)
        if match:
            found.add(int(match.group(1)))
    return sorted(found)


def extract_blockers(text: str) -> List[int]:
    unscoped = strip_fenced_code_blocks(text)
    found: Set[int] = set()
    for clause in BLOCKER_CLAUSE_RE.finditer(unscoped):
        for ref in ISSUE_REF_RE.finditer(clause.group(1)):
            found.add(int(ref.group(1)))
    return sorted(found)


def extract_form_sections(body: str) -> Dict[str, str]:
    sections: Dict[str, List[str]] = {}
    current_key: Optional[str] = None
    current_level = 0
    in_fence = False
    fence_char = ""
    fence_len = 0

    for line in body.splitlines():
        fence_match = FENCE_RE.match(line)
        if fence_match:
            marker = fence_match.group(1)
            if not in_fence:
                in_fence = True
                fence_char = marker[0]
                fence_len = len(marker)
            elif marker[0] == fence_char and len(marker) >= fence_len:
                in_fence = False
                fence_char = ""
                fence_len = 0
            if current_key is not None:
                sections[current_key].append(line)
            continue

        if not in_fence:
            heading_match = HEADING_RE.match(line)
            if heading_match:
                level = len(heading_match.group(1))
                title = heading_match.group(2).rstrip(":").strip().lower()
                # Collapse internal whitespace for matching.
                title_norm = re.sub(r"\s+", " ", title)
                if level >= 2 and title_norm in FORM_HEADINGS:
                    current_key = FORM_HEADINGS[title_norm]
                    current_level = level
                    sections.setdefault(current_key, [])
                    continue
                if current_key is not None and level <= current_level:
                    current_key = None
                    current_level = 0

        if current_key is not None:
            sections[current_key].append(line)

    result: Dict[str, str] = {}
    for key in ("steps_to_reproduce", "expected_behavior", "acceptance_criteria"):
        if key in sections:
            result[key] = "\n".join(sections[key]).strip()
    return result


def extract_checklist_items(text: str) -> List[str]:
    unscoped = strip_fenced_code_blocks(text)
    items: List[str] = []
    for line in unscoped.splitlines():
        match = CHECKLIST_ITEM_RE.match(line)
        if not match:
            continue
        item_text = match.group(1).strip()
        if ISSUE_NUM_PREFIX_RE.match(item_text):
            # Exclude sub-issue tasklist references (- [ ] #<N>).
            continue
        if item_text and item_text not in items:
            items.append(item_text)
    return items


def detect_unsafe_flags(fields: Dict[str, str]) -> List[Dict[str, str]]:
    flags: List[Dict[str, str]] = []
    seen: Set[Tuple[str, str]] = set()
    for field_name, content in fields.items():
        if not content:
            continue
        for rule_name, pattern in UNSAFE_PATTERNS:
            if pattern.search(content):
                key = (field_name, rule_name)
                if key not in seen:
                    seen.add(key)
                    flags.append({"field": field_name, "pattern": rule_name})
    return flags


def find_cycles(nodes: Sequence[int], deps: Dict[int, Set[int]]) -> List[List[int]]:
    """Deterministic 3-color DFS detecting cycles in the depends-on graph."""
    # 0 = unvisited, 1 = visiting, 2 = visited
    state: Dict[int, int] = {n: 0 for n in nodes}
    stack: List[int] = []
    index_in_stack: Dict[int, int] = {}
    cycles_set: Set[Tuple[int, ...]] = set()

    def canonicalize(cycle: List[int]) -> Tuple[int, ...]:
        # Rotate cycle so smallest issue number is first, then append start node.
        min_pos = min(range(len(cycle)), key=lambda i: cycle[i])
        rotated = cycle[min_pos:] + cycle[:min_pos]
        return tuple(rotated + [rotated[0]])

    def dfs(u: int) -> None:
        state[u] = 1
        index_in_stack[u] = len(stack)
        stack.append(u)
        for v in sorted(deps.get(u, ())):
            if v not in state:
                continue
            if state[v] == 1:
                cycle = stack[index_in_stack[v] :]
                cycles_set.add(canonicalize(cycle))
            elif state[v] == 0:
                dfs(v)
        stack.pop()
        index_in_stack.pop(u, None)
        state[u] = 2

    for n in sorted(nodes):
        if state[n] == 0:
            dfs(n)

    return [list(c) for c in sorted(cycles_set)]


def topological_sort(
    nodes: Sequence[int], deps: Dict[int, Set[int]]
) -> Tuple[List[int], List[List[int]]]:
    """Deterministic Kahn's algorithm returning flat order and parallel execution tiers.

    If u depends on v (v in deps[u]), then v precedes u in execution order.
    """
    node_set = set(nodes)
    in_degree: Dict[int, int] = {n: 0 for n in nodes}
    dependents: Dict[int, List[int]] = defaultdict(list)

    for u in nodes:
        for v in deps.get(u, ()):
            if v in node_set:
                in_degree[u] += 1
                dependents[v].append(u)

    # Flat deterministic order using min-heap.
    heap = [n for n in sorted(nodes) if in_degree[n] == 0]
    heapq.heapify(heap)
    flat_in = dict(in_degree)
    topo_order: List[int] = []
    while heap:
        cur = heapq.heappop(heap)
        topo_order.append(cur)
        for nxt in sorted(dependents.get(cur, ())):
            flat_in[nxt] -= 1
            if flat_in[nxt] == 0:
                heapq.heappush(heap, nxt)

    # Parallel execution tiers.
    tier_in = dict(in_degree)
    frontier = sorted(n for n in nodes if tier_in[n] == 0)
    tiers: List[List[int]] = []
    while frontier:
        tiers.append(frontier)
        next_frontier: List[int] = []
        for cur in frontier:
            for nxt in sorted(dependents.get(cur, ())):
                tier_in[nxt] -= 1
                if tier_in[nxt] == 0:
                    next_frontier.append(nxt)
        frontier = sorted(next_frontier)

    return topo_order, tiers


def budget_status(lines: int) -> str:
    if lines <= 850:
        return "PASS"
    if lines <= 1000:
        return "WARN"
    return "SPLIT"


def compute_line_budget(issue_count: int) -> Dict[str, Any]:
    plan_est = 110 + 6 * issue_count
    tasks_est = 90 + 30 * issue_count
    plan_st = budget_status(plan_est)
    tasks_st = budget_status(tasks_est)
    overall = plan_st if STATUS_SEVERITY[plan_st] >= STATUS_SEVERITY[tasks_st] else tasks_st
    return {
        "issue_count": issue_count,
        "plan_md_estimate": plan_est,
        "plan_md_status": plan_st,
        "tasks_md_estimate": tasks_est,
        "tasks_md_status": tasks_st,
        "status": overall,
    }


def analyze_issues(
    raw_issues: List[Dict[str, Any]], args: argparse.Namespace, source: str
) -> Dict[str, Any]:
    # Sort issues deterministically by issue number.
    sorted_raw = sorted(raw_issues, key=lambda i: int(i["number"]))
    known_numbers = sorted({int(i["number"]) for i in sorted_raw})
    known_set = set(known_numbers)

    warnings: List[str] = []
    seen_numbers: Set[int] = set()
    deduped_raw: List[Dict[str, Any]] = []
    for item in sorted_raw:
        num = int(item["number"])
        if num in seen_numbers:
            warnings.append(f"Duplicate issue #{num} ignored after first occurrence")
            continue
        seen_numbers.add(num)
        deduped_raw.append(item)

    status_index: Dict[str, List[int]] = defaultdict(list)
    type_index: Dict[str, List[int]] = defaultdict(list)
    other_index: Dict[str, List[int]] = defaultdict(list)
    critical_issues: List[int] = []
    legacy_summary: List[Dict[str, Any]] = []

    umbrella_edges_set: Set[Tuple[int, int]] = set()
    blocker_edges_set: Set[Tuple[int, int, str]] = set()
    missing_refs_set: Set[Tuple[int, int, str]] = set()
    self_refs_set: Set[Tuple[int, str]] = set()
    deps: Dict[int, Set[int]] = defaultdict(set)

    processed_issues: List[Dict[str, Any]] = []

    for item in deduped_raw:
        num = int(item["number"])
        title = str(item.get("title") or "")
        state = str(item.get("state") or "").upper()
        url = str(item.get("url") or "")
        updated_at = str(item.get("updatedAt") or "")
        milestone_obj = item.get("milestone")
        milestone = (
            str(milestone_obj.get("title") or "")
            if isinstance(milestone_obj, dict)
            else str(milestone_obj or "")
        )
        assignees_raw = item.get("assignees") or []
        assignees: List[str] = []
        if isinstance(assignees_raw, list):
            for a in assignees_raw:
                if isinstance(a, dict) and a.get("login"):
                    assignees.append(str(a["login"]))
                elif isinstance(a, str) and a:
                    assignees.append(a)
        assignees = sorted(set(assignees))

        body = str(item.get("body") or "")
        comments_raw = item.get("comments") or []
        comment_texts: List[str] = []
        if isinstance(comments_raw, list):
            for c in comments_raw:
                if isinstance(c, dict) and c.get("body"):
                    comment_texts.append(str(c["body"]))
                elif isinstance(c, str) and c:
                    comment_texts.append(c)

        labels = bucket_labels(item.get("labels"))
        for lbl in labels["status"]:
            status_index[lbl].append(num)
        for lbl in labels["type"]:
            type_index[lbl].append(num)
        for lbl in labels["other"]:
            other_index[lbl].append(num)
        if labels["critical"]:
            critical_issues.append(num)
        for m in labels["legacy_mapped"]:
            legacy_summary.append({"number": num, "from": m["from"], "to": m["to"]})

        # Umbrella tasklist edges: parent depends on unchecked child.
        sub_issues = extract_sub_issues(body)
        issue_deps: Set[int] = set()
        issue_missing: Set[int] = set()

        for child in sub_issues:
            if child == num:
                self_refs_set.add((num, "umbrella"))
                continue
            if child not in known_set:
                missing_refs_set.add((num, child, "umbrella"))
                issue_missing.add(child)
                continue
            umbrella_edges_set.add((num, child))
            deps[num].add(child)
            issue_deps.add(child)

        # Explicit blocker edges in body and comments: issue depends on target.
        for target in extract_blockers(body):
            if target == num:
                self_refs_set.add((num, "body"))
                continue
            if target not in known_set:
                missing_refs_set.add((num, target, "body"))
                issue_missing.add(target)
                continue
            blocker_edges_set.add((num, target, "body"))
            deps[num].add(target)
            issue_deps.add(target)

        for ctext in comment_texts:
            for target in extract_blockers(ctext):
                if target == num:
                    self_refs_set.add((num, "comment"))
                    continue
                if target not in known_set:
                    missing_refs_set.add((num, target, "comment"))
                    issue_missing.add(target)
                    continue
                blocker_edges_set.add((num, target, "comment"))
                deps[num].add(target)
                issue_deps.add(target)

        # Issue Form extraction & safety scan.
        form_sections = extract_form_sections(body)
        ac_section = form_sections.get("acceptance_criteria", "")
        acceptance_criteria = extract_checklist_items(ac_section) if ac_section else []
        checklist_items = extract_checklist_items(body)

        scan_fields: Dict[str, str] = {
            "steps_to_reproduce": form_sections.get("steps_to_reproduce", ""),
            "expected_behavior": form_sections.get("expected_behavior", ""),
            "acceptance_criteria": ac_section,
        }
        if not ac_section and checklist_items:
            scan_fields["checklist_items"] = "\n".join(checklist_items)

        unsafe_flags = detect_unsafe_flags(scan_fields)
        unsafe_manual_review = bool(unsafe_flags)
        if unsafe_manual_review:
            patterns = ", ".join(sorted({f["pattern"] for f in unsafe_flags}))
            warnings.append(f"Issue #{num} flagged unsafe_manual_review ({patterns})")

        processed_issues.append(
            {
                "number": num,
                "title": title,
                "state": state,
                "url": url,
                "updatedAt": updated_at,
                "milestone": milestone,
                "assignees": assignees,
                "labels": labels,
                "sub_issues": sub_issues,
                "depends_on": sorted(issue_deps),
                "missing_references": sorted(issue_missing),
                "form_sections": form_sections,
                "acceptance_criteria": acceptance_criteria,
                "checklist_items": checklist_items,
                "unsafe_manual_review": unsafe_manual_review,
                "unsafe_flags": unsafe_flags,
            }
        )

    umbrella_edges = [
        {"from": src, "to": dst, "source": "umbrella"}
        for src, dst in sorted(umbrella_edges_set)
    ]
    blocker_edges = [
        {"from": src, "to": dst, "source": src_kind}
        for src, dst, src_kind in sorted(blocker_edges_set)
    ]
    missing_references = [
        {"from": src, "missing": dst, "source": src_kind}
        for src, dst, src_kind in sorted(missing_refs_set)
    ]
    self_references = [
        {"number": num, "source": src_kind} for num, src_kind in sorted(self_refs_set)
    ]

    for sr in self_references:
        warnings.append(
            f"Self-reference ignored on issue #{sr['number']} (source: {sr['source']})"
        )
    for mr in missing_references:
        warnings.append(
            f"Issue #{mr['from']} references missing issue #{mr['missing']} (source: {mr['source']})"
        )

    cycles = find_cycles(known_numbers, deps)
    for cycle in cycles:
        chain = " -> ".join(f"#{n}" for n in cycle)
        warnings.append(f"Dependency cycle detected: {chain}")

    topo_order, topo_tiers = topological_sort(known_numbers, deps)
    line_budget = compute_line_budget(len(processed_issues))
    if line_budget["status"] == "WARN":
        warnings.append(
            f"D-24 line budget WARN: tasks.md estimate {line_budget['tasks_md_estimate']} lines (851..1000)"
        )
    elif line_budget["status"] == "SPLIT":
        warnings.append(
            f"D-24 line budget SPLIT: tasks.md estimate {line_budget['tasks_md_estimate']} lines (>1000)"
        )

    label_summary = {
        "status": {k: sorted(v) for k, v in sorted(status_index.items())},
        "type": {k: sorted(v) for k, v in sorted(type_index.items())},
        "other": {k: sorted(v) for k, v in sorted(other_index.items())},
        "counts": {
            "status": {k: len(v) for k, v in sorted(status_index.items())},
            "type": {k: len(v) for k, v in sorted(type_index.items())},
            "other": {k: len(v) for k, v in sorted(other_index.items())},
        },
        "critical_issues": sorted(critical_issues),
        "legacy_mapped": sorted(legacy_summary, key=lambda m: (m["number"], m["from"], m["to"])),
    }

    return {
        "metadata": {
            "repo": args.repo or "",
            "milestone": args.milestone or "",
            "state": args.state,
            "limit": args.limit,
            "label_filters": list(args.labels),
            "source": source,
            "issue_count": len(processed_issues),
        },
        "issues": processed_issues,
        "label_summary": label_summary,
        "dependency_graph": {
            "umbrella_edges": umbrella_edges,
            "blocker_edges": blocker_edges,
            "missing_references": missing_references,
            "self_references": self_references,
            "cycles": cycles,
            "topo_order": topo_order,
            "topo_tiers": topo_tiers,
        },
        "line_budget": line_budget,
        "warnings": warnings,
    }


def md_escape(value: str) -> str:
    return value.replace("|", "\\|").replace("\n", " ").strip()


def render_markdown(report: Dict[str, Any]) -> str:
    meta = report["metadata"]
    labels = report["label_summary"]
    dag = report["dependency_graph"]
    budget = report["line_budget"]
    issues = report["issues"]
    warnings = report["warnings"]

    lines: List[str] = []
    lines.append("# Issue Triage Summary")
    lines.append("")
    lines.append("## Metadata")
    lines.append("")
    lines.append(f"- **Source:** `{meta['source']}`")
    if meta["repo"]:
        lines.append(f"- **Repository:** `{meta['repo']}`")
    if meta["milestone"]:
        lines.append(f"- **Milestone:** `{meta['milestone']}`")
    if meta["label_filters"]:
        filters = ", ".join(f"`{lbl}`" for lbl in meta["label_filters"])
        lines.append(f"- **Label filters:** {filters}")
    lines.append(f"- **State:** `{meta['state']}`")
    lines.append(f"- **Limit:** {meta['limit']}")
    lines.append(f"- **Issue count:** {meta['issue_count']}")
    lines.append("")

    lines.append("## Label Summary")
    lines.append("")
    for bucket in ("status", "type", "other"):
        entries = labels[bucket]
        if entries:
            formatted = ", ".join(
                f"`{k}` ({len(v)}: {', '.join(f'#{n}' for n in v)})"
                for k, v in entries.items()
            )
            lines.append(f"- **{bucket}:** {formatted}")
        else:
            lines.append(f"- **{bucket}:** none")
    if labels["critical_issues"]:
        crit = ", ".join(f"#{n}" for n in labels["critical_issues"])
        lines.append(f"- **critical:** {crit}")
    else:
        lines.append("- **critical:** none")
    if labels["legacy_mapped"]:
        mapped = ", ".join(
            f"#{m['number']} `{m['from']}` -> `{m['to']}`" for m in labels["legacy_mapped"]
        )
        lines.append(f"- **legacy_mapped:** {mapped}")
    else:
        lines.append("- **legacy_mapped:** none")
    lines.append("")

    lines.append("## Dependency Graph & Warnings")
    lines.append("")
    if dag["umbrella_edges"]:
        u_edges = ", ".join(f"#{e['from']} -> #{e['to']}" for e in dag["umbrella_edges"])
        lines.append(f"- **Umbrella edges (parent depends on child):** {u_edges}")
    else:
        lines.append("- **Umbrella edges (parent depends on child):** none")
    if dag["blocker_edges"]:
        b_edges = ", ".join(
            f"#{e['from']} -> #{e['to']} ({e['source']})" for e in dag["blocker_edges"]
        )
        lines.append(f"- **Blocker edges (issue depends on blocker):** {b_edges}")
    else:
        lines.append("- **Blocker edges (issue depends on blocker):** none")
    if dag["topo_order"]:
        order = ", ".join(f"#{n}" for n in dag["topo_order"])
        lines.append(f"- **Topological order:** {order}")
    else:
        lines.append("- **Topological order:** none")
    if dag["topo_tiers"]:
        tiers_str = " | ".join(
            f"Tier {idx}: " + ", ".join(f"#{n}" for n in tier)
            for idx, tier in enumerate(dag["topo_tiers"])
        )
        lines.append(f"- **Execution tiers:** {tiers_str}")
    if dag["missing_references"]:
        miss = ", ".join(
            f"#{m['from']} -> #{m['missing']} ({m['source']})"
            for m in dag["missing_references"]
        )
        lines.append(f"- **Missing references:** {miss}")
    else:
        lines.append("- **Missing references:** none")
    if dag["cycles"]:
        cyc = "; ".join(" -> ".join(f"#{n}" for n in c) for c in dag["cycles"])
        lines.append(f"- **Cycles:** {cyc}")
    else:
        lines.append("- **Cycles:** none")
    if warnings:
        lines.append("")
        lines.append("### Warnings")
        lines.append("")
        for w in warnings:
            lines.append(f"- {w}")
    lines.append("")

    lines.append("## Issues & Form Extraction")
    lines.append("")
    if not issues:
        lines.append("No issues found.")
    else:
        lines.append("| # | Title | State | Critical | Depends On | Criteria | Safety |")
        lines.append("|---|-------|-------|----------|------------|----------|--------|")
        for issue in issues:
            deps_str = (
                ", ".join(f"#{n}" for n in issue["depends_on"])
                if issue["depends_on"]
                else "-"
            )
            crit_str = "yes" if issue["labels"]["critical"] else "no"
            crit_count = len(issue["acceptance_criteria"])
            if issue["unsafe_manual_review"]:
                pats = ", ".join(sorted({f["pattern"] for f in issue["unsafe_flags"]}))
                safety = f"`unsafe_manual_review` ({pats})"
            else:
                safety = "OK"
            lines.append(
                f"| #{issue['number']} | {md_escape(issue['title'])} | "
                f"{issue['state'].lower()} | {crit_str} | {deps_str} | "
                f"{crit_count} | {safety} |"
            )
    lines.append("")

    lines.append("## D-24 Line Budget")
    lines.append("")
    lines.append("| File | Formula | Estimated Lines | Threshold | Status |")
    lines.append("|------|---------|-----------------|-----------|--------|")
    lines.append(
        f"| `plan.md` | `110 + 6 * {budget['issue_count']}` | "
        f"{budget['plan_md_estimate']} | `<=850 PASS / 851-1000 WARN / >1000 SPLIT` | "
        f"**{budget['plan_md_status']}** |"
    )
    lines.append(
        f"| `tasks.md` | `90 + 30 * {budget['issue_count']}` | "
        f"{budget['tasks_md_estimate']} | `<=850 PASS / 851-1000 WARN / >1000 SPLIT` | "
        f"**{budget['tasks_md_status']}** |"
    )
    lines.append(
        f"| **Overall** | worst-of | - | `PASS < WARN < SPLIT` | **{budget['status']}** |"
    )
    lines.append("")
    return "\n".join(lines)


def main(argv: Optional[Sequence[str]] = None) -> int:
    args = parse_args(argv)
    raw_issues, source = load_issues(args)
    report = analyze_issues(raw_issues, args, source)

    if args.output_format == "json":
        sys.stdout.write(json.dumps(report, indent=2, sort_keys=False) + "\n")
    else:
        sys.stdout.write(render_markdown(report))

    if report["dependency_graph"]["cycles"]:
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
