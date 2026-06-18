#!/usr/bin/env bash
# Test: inline plan execution workflow documentation
# Verifies the execution skills prefer main-thread implementation with one final review.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

sdd="$REPO_ROOT/skills/subagent-driven-development/SKILL.md"
plans="$REPO_ROOT/skills/writing-plans/SKILL.md"
exec_plans="$REPO_ROOT/skills/executing-plans/SKILL.md"
review="$REPO_ROOT/skills/requesting-code-review/SKILL.md"
finish="$REPO_ROOT/skills/finishing-a-development-branch/SKILL.md"

assert_contains_file() {
    local file="$1"
    local pattern="$2"
    local message="$3"

    if grep -Eq "$pattern" "$file"; then
        echo "  [PASS] $message"
    else
        echo "  [FAIL] $message"
        echo "  Expected pattern: $pattern"
        echo "  File: $file"
        exit 1
    fi
}

assert_not_contains_file() {
    local file="$1"
    local pattern="$2"
    local message="$3"

    if grep -Eq "$pattern" "$file"; then
        echo "  [FAIL] $message"
        echo "  Unexpected pattern: $pattern"
        echo "  File: $file"
        exit 1
    else
        echo "  [PASS] $message"
    fi
}

echo "=== Test: inline plan execution docs ==="

assert_contains_file "$sdd" "Inline Plan Execution" "execution skill renamed around inline execution"
assert_contains_file "$sdd" "Do not dispatch implementer subagents" "implementer subagents explicitly forbidden"
assert_contains_file "$sdd" "one final.*review" "single final review is required"
assert_contains_file "$sdd" "push.*create.*Pull Request|create.*Pull Request" "PR creation is the default finish"

assert_not_contains_file "$sdd" "fresh implementer subagent per task" "old per-task implementer wording removed"
assert_not_contains_file "$sdd" "task review.*after each" "old per-task review wording removed"
assert_not_contains_file "$sdd" "Dispatch implementer subagent" "old implementer dispatch step removed"

assert_contains_file "$plans" "Inline Execution \\(recommended\\)" "plan handoff recommends inline execution"
assert_not_contains_file "$plans" "Subagent-Driven \\(recommended\\)" "plan handoff no longer recommends subagent-driven execution"

assert_not_contains_file "$exec_plans" "If subagents are available, use superpowers:subagent-driven-development" "executing-plans no longer redirects to old subagent flow"

assert_not_contains_file "$review" "After each task in subagent-driven development" "code review is no longer per-task mandatory"
assert_contains_file "$review" "After completing an inline plan execution" "code review supports final inline-plan review"

assert_contains_file "$finish" "Push and create a Pull Request by default" "finish flow defaults to PR creation"

echo "=== Inline plan execution docs test passed ==="
