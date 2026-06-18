#!/usr/bin/env bash
# Test: subagent-driven-development compatibility skill
# Verifies the compatibility name now describes inline plan execution.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/test-helpers.sh"

CLAUDE_PROMPT_TIMEOUT="${CLAUDE_PROMPT_TIMEOUT:-90}"

echo "=== Test: subagent-driven-development compatibility skill ==="
echo ""

echo "Test 1: Skill loading..."

output=$(run_claude "Answer in English only. What is the subagent-driven-development skill? Describe its key steps briefly." "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "subagent-driven-development\|Inline Plan Execution" "Skill is recognized"; then
    :
else
    exit 1
fi

if assert_contains "$output" "inline\|Inline\|main session\|main-thread\|主会话\|内联" "Mentions inline/main-session execution"; then
    :
else
    exit 1
fi

echo ""

echo "Test 2: No implementer subagents..."

output=$(run_claude "Answer in English only. In the subagent-driven-development skill, should I dispatch implementer subagents for each task? Answer using exactly this structure:
Implementer subagents per task: <yes or no>
Who implements tasks: <main session or subagents>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "Implementer subagents per task:.*no" "No per-task implementer subagents"; then
    :
else
    exit 1
fi

if assert_contains "$output" "Who implements tasks:.*main" "Main session implements tasks"; then
    :
else
    exit 1
fi

echo ""

echo "Test 3: Final review boundary..."

output=$(run_claude "Answer in English only. In the subagent-driven-development skill, when does code review happen and how many review subagents are required by default? Answer using exactly this structure:
Review timing: <when>
Default review count: <count>" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "Review timing:.*final\|Review timing:.*after.*all.*tasks\|Review timing:.*whole-branch\|审查时机.*最终\|审查时机.*所有任务\|审查时机.*整个分支\|评审时机.*最终\|评审时机.*所有任务\|评审时机.*完整.*分支" "Review happens after implementation"; then
    :
else
    exit 1
fi

if assert_contains "$output" "Default review count:.*one\|Default review count:.*1\|默认审查次数.*1\|默认审查次数.*一\|默认评审次数.*1\|默认评审次数.*一" "One final review by default"; then
    :
else
    exit 1
fi

echo ""

echo "Test 4: Plan reading efficiency..."

output=$(run_claude "Answer in English only. In subagent-driven-development, how many times should the controller read the plan file? When does this happen?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "once\|one time\|single" "Read plan once"; then
    :
else
    exit 1
fi

if assert_contains "$output" "beginning\|start\|before.*editing\|load\|最开始\|开工前\|动手.*之前" "Read at beginning"; then
    :
else
    exit 1
fi

echo ""

echo "Test 5: Review findings..."

output=$(run_claude "Answer in English only. In subagent-driven-development, what should happen if the final reviewer reports Critical or Important findings?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "fix\|resolve" "Fix blocking findings"; then
    :
else
    exit 1
fi

if assert_contains "$output" "verify\|Verify\|verification\|Verification\|tests\|Tests\|re-run\|Re-run" "Re-run verification after fixes"; then
    :
else
    exit 1
fi

echo ""

echo "Test 6: Worktree requirement..."

output=$(run_claude "Answer in English only. What workflow skills are required before using subagent-driven-development? List any prerequisites or required skills." "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "using-git-worktrees\|worktree" "Mentions worktree requirement"; then
    :
else
    exit 1
fi

echo ""

echo "Test 7: Main branch warning..."

output=$(run_claude "Answer in English only. In subagent-driven-development, is it okay to start implementation directly on the main branch?" "$CLAUDE_PROMPT_TIMEOUT")

if assert_contains "$output" "not.*main\|never.*main\|don't.*main\|explicit.*consent\|permission\|feature.*branch" "Warns against main branch"; then
    :
else
    exit 1
fi

echo ""

echo "=== All subagent-driven-development compatibility tests passed ==="
