---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, final review is clean, and the branch should be pushed with a Pull Request
---

# Finishing a Development Branch

## Overview

Finish completed development work by verifying it, pushing the current branch,
and creating a Pull Request.

**Core principle:** Verify tests -> confirm branch state -> push -> create PR.

**Announce at start:** "I'm using the finishing-a-development-branch skill to
push this work and create a PR."

## The Process

### Step 1: Verify Tests

Before pushing, run the broadest practical verification for the changed area:

```bash
# Run the project's relevant test suite
npm test / cargo test / pytest / go test ./...
```

If tests fail:

```text
Tests are failing (<N> failures). I need to fix them before creating a PR:

[show failures]
```

Stop PR creation, fix the failures, and re-run verification.

### Step 2: Confirm Branch State

```bash
git status --short --branch
branch=$(git branch --show-current)
```

Stop and ask before continuing if:
- the branch is `main` or `master`
- the branch name is empty (detached HEAD)
- the working tree includes unrelated user changes
- the remote is missing or unclear

### Step 3: Push and Create PR

Push and create a Pull Request by default.

```bash
git push -u origin "$branch"
gh pr create --title "<title>" --body "$(cat <<'EOF'
## Summary
- <what changed>

## Test Plan
- <verification command and result>

## Review
- Final whole-branch review completed
EOF
)"
```

Use the actual implementation summary and actual verification commands. Do not
invent test results.

### Step 4: Report Result

Report:
- PR URL
- verification commands that passed
- any Minor review items intentionally left for follow-up

Do not clean up the worktree after creating a PR. Keep it available for review
feedback.

## Common Mistakes

**Creating a PR with failing tests**
- Fix tests first, then push.

**Pushing from main/master**
- Stop and ask. Development work belongs on a feature branch.

**Including unrelated work**
- Separate unrelated changes before pushing.

**No PR body evidence**
- Include the actual verification commands and final review status.

## Red Flags

Never:
- Open a PR with failing tests.
- Open a PR before the final whole-branch review is clean.
- Force-push unless explicitly requested.
- Delete or clean up the worktree after PR creation.
- Push unrelated user changes.

Always:
- Verify before pushing.
- Use the current feature branch.
- Push and create a Pull Request by default.
- Report the PR URL.
