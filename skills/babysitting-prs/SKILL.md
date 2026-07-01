---
name: babysitting-prs
description: >
  Check the status of all open GitHub pull requests authored by or assigned for review to the user,
  then surface any actions required. Use this skill whenever the user wants a PR status update, asks
  what needs attention on their PRs, says "check my PRs", "babysit my PRs", or wants to monitor PR
  health. Also trigger when the user is running this in a loop to periodically check PR status —
  even if they haven't explicitly named the skill.
---

# PR Status Check

Your job is to give the user a complete, current picture of their open PRs and tell them exactly what — if anything — needs their attention right now. Keep the output tight and useful. This is likely running on a schedule so there's no preamble needed — just the status.

## Step 1: Fetch data

Run both queries in parallel.

**Query 1 — PRs you authored:**

Use the search API rather than `viewer.pullRequests` — the latter only covers orgs your token has direct access to and will silently miss PRs in other orgs.

```bash
gh api graphql -f query='
{
  search(query: "is:open is:pr author:@me", type: ISSUE, first: 50) {
    nodes {
      ... on PullRequest {
        number
        title
        url
        isDraft
        reviewDecision
        mergeStateStatus
        updatedAt
        repository { nameWithOwner }
        statusCheckRollup { state }
        latestReviews(first: 10) {
          nodes { state author { login } }
        }
        reviewRequests(first: 5) {
          nodes { requestedReviewer { ... on User { login } } }
          totalCount
        }
        comments { totalCount }
      }
    }
  }
}'
```

**Query 2 — PRs awaiting your review:**

```bash
gh api graphql -f query='
{
  search(query: "is:open is:pr review-requested:@me", type: ISSUE, first: 30) {
    nodes {
      ... on PullRequest {
        number
        title
        url
        isDraft
        updatedAt
        author { login }
        repository { nameWithOwner }
        statusCheckRollup { state }
      }
    }
  }
}'
```

## Step 2: Classify each PR

**For PRs you authored**, determine the dominant status. Apply the first matching rule:

| Condition | Status label | Action |
|-----------|-------------|--------|
| `isDraft: true` | Draft | None (unless very stale — see below) |
| `statusCheckRollup.state == "FAILURE"` | CI failing | Fix failing checks |
| `reviewDecision == "CHANGES_REQUESTED"` | Changes requested | Address review feedback |
| `reviewDecision == "APPROVED"` and `mergeStateStatus == "MERGEABLE"` | Ready to merge | Merge it |
| `reviewDecision == "REVIEW_REQUIRED"` and no review requests | Needs reviewers | Assign reviewers |
| `mergeStateStatus == "BLOCKED"` | Blocked | Investigate blockage |
| `statusCheckRollup.state == "PENDING"` | Checks running | Wait |
| Otherwise | Waiting for review | None |

**Stale threshold**: If `updatedAt` is more than 7 days ago, flag it regardless of other status.

**For PRs awaiting your review**: these always require action unless they're drafts.

## Step 3: Format the output

Use this structure. Keep it compact — one line per PR where possible, two lines max.

```
PR Status — {date} {time}
───────────────────────────────────────────

My Open PRs ({N} total)

  [{STATUS}] [{repo}#{number} — {title}]({url})
             Updated {relative time} · {extra context if relevant}

  ...

Pending My Review ({N} total)

  [{ACTION}] [{repo}#{number} — {title}]({url}) by @{author}
             Updated {relative time}

  ...

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Actions needed ({N}):

  1. PR #{number} ({repo}): {specific action and why}
  2. ...

Nothing to do — next check in {interval} if running in loop.  ← only show this line if N=0
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

**Status labels to use** (pick the most accurate):
- `READY TO MERGE` — approved, checks green, mergeable
- `CI FAILING` — one or more checks failed
- `CHANGES REQUESTED` — reviewer asked for changes
- `NEEDS REVIEWERS` — no reviewers assigned yet
- `BLOCKED` — blocked for a reason other than the above
- `CHECKS RUNNING` — CI in progress
- `WAITING` — waiting for review (reviewers assigned, no decision yet)
- `DRAFT` — still a draft
- `STALE` — no activity in 7+ days

For the review queue:
- `REVIEW NEEDED` — you've been requested; PR is not a draft

## Step 4: Actions list

Only include PRs that need something from the user right now. Be specific: don't just say "check PR" — say what to do and why. Examples:

- "[PR #1134 (elsevier-health/clinical-data-processing)](url): Fix 2 failing CI checks before requesting review"
- "[PR #88 (org/repo)](url): Address changes requested by @reviewer — they asked about error handling in AuthService"
- "[PR #77 (org/repo)](url): Merge — approved and all checks passed"
- "[PR #201 (org/repo)](url): Review requested by @colleague"

If there are no actions, say so clearly so the user knows the check ran and everything is fine.

## Step 5: Offer to act on simple items inline

After showing the status report, go through any actionable PRs and offer to handle the simple ones right now without the user having to leave the terminal. A "simple" action is one that takes a single command and has no ambiguity.

**Simple actions (offer these inline):**

- **Ready to merge**: Ask "Want me to merge PR #{number}?" If yes, run:
  ```bash
  gh pr merge {number} --repo {owner/repo} --squash --delete-branch
  ```
  Use `--squash` as the default strategy. If the user asks for a different strategy (`--merge` or `--rebase`), use that instead.

- **Open for review** (when you need to review someone's PR): Ask "Want me to open PR #{number} in your browser?" If yes, run:
  ```bash
  gh pr view {number} --repo {owner/repo} --web
  ```

**Complex actions (don't offer inline — just list them):**
- Fix CI failures — requires code changes
- Address review feedback — requires code changes
- Assign reviewers — unclear who without context

**How to offer:**

Present the simple actions as a numbered list after the status report, grouped together so the user can say "yes to 1 and 3" or just "yes" (meaning all of them):

```
Quick actions available:
  [1] Merge PR #77 (org/repo) — approved, all checks passed
  [2] Open PR #201 in browser to review

Which would you like to take? (Enter numbers, "all", or "skip")
```

Wait for the user's response before executing anything. If they say "skip" or don't respond with a number, move on. If running in a loop via /loop, the loop will naturally pause here for their input.

After executing each action, confirm what happened briefly:
```
✓ Merged PR #77 — branch deleted
✓ Opened PR #201 in browser
```

## Notes on loop behavior

When running in a loop, the output is always complete and self-contained — don't suppress sections or abbreviate because "nothing changed." The user wants to glance at the output and get the full picture each time.

The inline action prompts integrate naturally with the loop — the loop pauses waiting for the user's response, they handle what they can right there, and then the loop continues to the next iteration.

If the user hasn't configured a loop interval, don't suggest one — just output the status.
