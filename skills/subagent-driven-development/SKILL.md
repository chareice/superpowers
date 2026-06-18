---
name: subagent-driven-development
description: Use when executing implementation plans in the current session with main-thread implementation and one final review before opening a PR
---

# Inline Plan Execution

Execute the plan yourself in the main session. This skill keeps the historical
`subagent-driven-development` name for compatibility with existing plans, but
the workflow is inline execution: no per-task implementer subagents, no
per-task reviewer subagents, and no task-by-task review loop.

**Core principle:** main-thread execution + task-level verification + one final
whole-branch review + PR creation.

**Announce at start:** "I'm using Inline Plan Execution to implement this plan."

**Continuous execution:** Do not pause between tasks to ask whether to continue.
Execute the whole plan unless you are blocked, the plan is ambiguous enough to
prevent safe work, verification repeatedly fails, or all tasks are complete.

## When to Use

Use this when:
- You have a written implementation plan.
- The user asks you to execute the plan in the current session.
- A plan or prompt mentions `superpowers:subagent-driven-development`.

If there is no plan, use `superpowers:brainstorming` or
`superpowers:writing-plans` first.

## The Process

```dot
digraph process {
    rankdir=TB;

    "Read plan and global constraints" [shape=box];
    "Review plan for blockers or contradictions" [shape=box];
    "Create todos for all tasks" [shape=box];
    "Execute next task in main session" [shape=box];
    "Run task verification" [shape=box];
    "Task verification passes?" [shape=diamond];
    "Fix task in main session" [shape=box];
    "More tasks remain?" [shape=diamond];
    "Run final verification" [shape=box];
    "Dispatch one final whole-branch review" [shape=box];
    "Critical or Important findings?" [shape=diamond];
    "Fix findings in main session and re-review if needed" [shape=box];
    "Push branch and create Pull Request" [shape=box];

    "Read plan and global constraints" -> "Review plan for blockers or contradictions";
    "Review plan for blockers or contradictions" -> "Create todos for all tasks";
    "Create todos for all tasks" -> "Execute next task in main session";
    "Execute next task in main session" -> "Run task verification";
    "Run task verification" -> "Task verification passes?";
    "Task verification passes?" -> "Fix task in main session" [label="no"];
    "Fix task in main session" -> "Run task verification";
    "Task verification passes?" -> "More tasks remain?" [label="yes"];
    "More tasks remain?" -> "Execute next task in main session" [label="yes"];
    "More tasks remain?" -> "Run final verification" [label="no"];
    "Run final verification" -> "Dispatch one final whole-branch review";
    "Dispatch one final whole-branch review" -> "Critical or Important findings?";
    "Critical or Important findings?" -> "Fix findings in main session and re-review if needed" [label="yes"];
    "Fix findings in main session and re-review if needed" -> "Run final verification";
    "Critical or Important findings?" -> "Push branch and create Pull Request" [label="no"];
}
```

### Step 1: Load and Review Plan

1. Read the plan file once.
2. Extract global constraints, task list, verification commands, and commit
   expectations.
3. Review critically before editing:
   - tasks that contradict each other
   - missing files or commands that prevent starting
   - requirements that conflict with repo conventions
   - unclear test or release expectations
4. If the plan has blocking ambiguity, ask one batched question before
   starting. If it is workable, create todos and proceed.

### Step 2: Execute Tasks Inline

For each task:
1. Mark the task in progress.
2. Follow the task steps in the main session.
3. Use TDD when the task changes behavior.
4. Run the task's specified verification command.
5. Fix failures immediately in the main session.
6. Commit when the plan asks for a commit.
7. Mark the task complete only after verification passes.

Do not dispatch implementer subagents. Do not dispatch per-task reviewer
subagents. Do not split task implementation across multiple subagents.

### Step 3: Final Verification

After all tasks are complete:
1. Run the broadest practical project verification for the changed area.
2. Confirm the working tree contains only intentional changes.
3. Determine the branch base:

```bash
BASE_SHA=$(git merge-base HEAD origin/main 2>/dev/null || git merge-base HEAD main)
HEAD_SHA=$(git rev-parse HEAD)
```

### Step 4: One Final Review

Dispatch exactly one final whole-branch reviewer subagent using
`superpowers:requesting-code-review`.

The reviewer gets:
- a short description of the completed plan
- the plan or requirements path
- `BASE_SHA`
- `HEAD_SHA`

Handle findings:
- Fix Critical issues before PR.
- Fix Important issues before PR.
- Record Minor issues if they are not worth blocking the PR.
- Push back only with concrete code or test evidence.

If Critical or Important findings required fixes, run verification again. If the
fixes were meaningful, request one follow-up whole-branch review for the fixed
range before opening the PR.

### Step 5: Push and Create PR

When final verification passes and review has no open Critical or Important
findings:

1. Push the current branch.
2. Create a Pull Request.
3. Report the PR URL and the verification commands that passed.

Use `superpowers:finishing-a-development-branch` for the exact finish flow.

## Durable Progress

Track progress in todos. For long plans, also keep a short progress ledger in
the repository's git metadata path so compaction does not cause repeated work:

```bash
mkdir -p "$(git rev-parse --git-path inline-plan)"
printf 'Task N: complete (%s)\n' "$(git rev-parse --short HEAD)" >> "$(git rev-parse --git-path inline-plan)/progress.md"
```

After compaction or resume, trust the ledger, todos, and git log over memory.

## Red Flags

Never:
- Start implementation on main/master without explicit user consent.
- Skip a task's verification command.
- Mark a task complete before verification passes.
- Do not dispatch implementer subagents.
- Do not dispatch per-task reviewer subagents.
- Open a PR with failing tests.
- Open a PR with unresolved Critical or Important review findings.
- Ask "should I continue?" between planned tasks.

Stop and ask when:
- The plan has a contradiction that changes the intended behavior.
- Required credentials, services, or dependencies are missing.
- Verification fails repeatedly and the root cause is unclear.
- Continuing would discard or overwrite user work.

## Integration

**Required workflow skills:**
- **superpowers:using-git-worktrees** - Ensures isolated workspace.
- **superpowers:writing-plans** - Creates the plan this skill executes.
- **superpowers:test-driven-development** - Applies to behavior changes.
- **superpowers:requesting-code-review** - Performs the one final whole-branch review.
- **superpowers:finishing-a-development-branch** - Pushes and creates the PR.
