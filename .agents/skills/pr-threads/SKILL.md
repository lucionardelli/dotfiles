---
name: pr-threads
description: Fetch the review threads of a GitHub PR and present them as a status table (comment id, thread, status, priority, complexity, explanation). Use when asked to review PR comments, check for new comments, or give the "table view" of review threads.
---

# PR review threads, table view

Inputs: PR number and repo (default: the PR of the current branch, via `gh pr view --json number,headRepository`).

## Steps

1. Fetch all threads (use `rtk` prefix for shell commands).

   ```bash
   gh api graphql -f query='{repository(owner:"OWNER",name:"REPO"){pullRequest(number:N){reviewThreads(first:100){nodes{id isResolved isOutdated line path comments(first:10){nodes{createdAt author{login} body}}}}}}}'
   ```

2. For each thread:
   - Read the full comment chain, including replies.
   - Read the relevant code in the current checkout.
   - Inspect relevant commits using `git log origin/<branch>`.
   - Check whether the reviewer's concern is addressed by the actual code, not just by commit messages or replies.
   - Compare against the previous report, if available, to identify new threads.

3. Classify each thread:

   - **Resolved on GitHub**: list as ✅ (group them in one row if many).
   - **Open, fixed locally**: verify the fix in the current checkout. Distinguish uncommitted changes from locally committed changes.
   - **Open, fixed and pushed**: verify the fix exists in the PR branch and addresses the reviewer's concern.
   - **Open, valid**: needs a fix.
   - **Open, deferred**: a reply explains the limitation or explicitly defers the issue. Note the reason.
   - **New**: appeared since the previous report. Mark as 🆕.
   - **Outdated**: inspect the current code before deciding whether the issue still applies. Never assume outdated means fixed.
   - **Verification inconclusive**: use when the relevant code or history cannot be inspected sufficiently.

4. Present exactly this table, one row per open/new/deferred thread:

   | Thread id | Thread | Status | Priority | Complexity | Explanation |
   |---|---|---|---|---|---|

   - **Thread id**: Number for the thread to be referenced in replies or resolutions (e.g. t1, t2, etc.).
   - **Thread**: `path:line` plus a short title.
   - **Status**: Open, Fixed locally, Fixed and pushed, Deferred, New, or Verification inconclusive.
   - **Priority**: Low / Medium / High, based on user-visible impact, data integrity, security, regressions, or production risk.
   - **Complexity**: Low / Medium / High, based on the size, dependencies, and risk of the fix.
   - **Explanation**: One or two sentences explaining the issue, proposed fix, and assessment of the comment chain.

   Priority guidelines:

   - **High**: Security vulnerabilities, data corruption, production failures, or critical functionality.
   - **Medium**: Incorrect behavior, significant regressions, or broken functionality in specific scenarios.
   - **Low**: Maintainability, minor UX issues, style, or non-critical improvements.

   Complexity guidelines:

   - **Low**: Small, isolated change with minimal risk.
   - **Medium**: Changes involving multiple files or components, or requiring moderate testing.
   - **High**: Architectural changes, complex dependencies, or changes with significant regression risk.

   Priority and complexity are independent. A high-priority issue can have a low-complexity fix.

   Add the count of resolved threads out of the total beneath the table.

5. For new valid threads, add a short paragraph explaining:
   - What the reviewer is reporting.
   - Whether it is a regression or pre-existing issue.
   - The proposed fix.

6. Present the report in the normal assistant response. If you need the user to decide whether to implement a fix, put only the concise question and its choices in the user ask. Never put the report, status table, or other substantial context in the message.

## Verification requirements

- Never classify a thread as fixed based solely on commit messages, reviewer replies, or outdated status.
- Verify fixes against the actual current code.
- Distinguish between:
  - Fixed locally (uncommitted).
  - Fixed and committed locally.
  - Fixed and pushed to the PR branch.
- An outdated thread must still be inspected to determine whether the underlying issue exists.
- If the previous report is unavailable, don't claim a thread is new without a reliable baseline.
- If the referenced code cannot be inspected, explicitly mark verification as inconclusive.
- Don't assume a reviewer agreeing with a proposed fix means the fix has been implemented.

## Rules

- Never commit, push, reply, or resolve unless asked.
- Before replying, check the thread's comment count; an interrupted call may already have posted.
- Reply: `addPullRequestReviewThreadReply(input:{pullRequestReviewThreadId, body})`.
- Resolve: `resolveReviewThread(input:{threadId})`.
- Keep the output concise.
- End by asking whether to implement the fix. If using `ask_user`, keep its message limited to that question and any necessary choices; do not include the report or table in the form.
