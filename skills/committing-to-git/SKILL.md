---
name: committing-to-git
description: Create git commits that match the user's preferences — atomic logical commits, subject-line only (no body), no Claude attribution trailer, and a message style that matches the repo's existing convention. Use this skill whenever the user asks to "commit", "save", "check in", "check this in", "make a commit", or any phrasing that means recording changes to git, even if they don't explicitly name git. Also use it when proposing a commit at the end of a task.
---

# Git commit (user preferences)

Follow these preferences exactly. If uncertain, ask instead of guessing.

## Hard rules

1. **No Agent attribution.** Never add `Co-Authored-By: …`, assistant footers, or any assistant mention.
2. **Subject only by default.** Use one concise imperative subject line. No commit body unless the user explicitly asks for one in this turn.
3. **Atomic commits.** Split unrelated work into separate commits; one coherent change per commit.

## Match repo convention (required)

Do not impose a style. Infer and mimic the repo's existing branch-commit style.

Check, in this order:

- **`git log -10 --format=%B`** (primary signal). In squash-merge repos, commit bodies often preserve original feature-branch commit messages. Use the feature branch style if visible, otherwise the main branch style.
- `git log --oneline -20` on current branch.
- `git log --oneline -20 origin/main` (or default branch).
- `CONTRIBUTING.md`, `.gitmessage`, or docs if history is mixed.
- Current branch name for ticket IDs.

### Squash-merge caveat

On squash-merge repos, main-branch subjects may be GitHub-rewritten. Ignore squash artifacts such as trailing PR numbers and merged-PR subjects.

Example artifact (do not copy):

```
CDP-2264: Restrict prod RDS ingress (#1096)
```

Feature-branch form to mimic:

```
CDP-2264: Restrict prod RDS ingress
```

If `%B` shows only a subject with no preserved branch messages, use the visible subject style as convention.

If convention is genuinely mixed or absent, pick the simplest plausible style and state that choice in one short line.

## Workflow

1. **Survey state.** Run `git status` and `git diff` (staged + unstaged) in parallel. Also inspect recent log for style.
2. **Split logically.** Separate unrelated changes (feature vs refactor, formatting vs behavior, etc.). Do not manufacture splits when change is truly cohesive.
3. **Stage precisely.** Use path-specific adds. Do not use `git add -A` or `git add .`.
   - If a file needs hunk-level separation, use user-driven `git add -p`, `git apply --cached` with a crafted patch, or ask user to stage specific hunks.
4. **Write subject.** Match convention, imperative mood, and keep it concise (about <=72 chars when reasonable).
5. **Commit.** Use `git commit -m "..."` with one `-m` only. Do not use `--no-verify`.
   - If hooks fail, fix the issue, re-stage, and create a new commit. Do not amend.
6. **Repeat** for additional logical commits.
7. **Report** created commit subjects. Do not push unless asked.

## Edge cases

- Nothing changed/staged: report nothing to commit; no empty commit.
- Sensitive files (`.env`, credentials, key material, large binaries): stop and confirm before committing.
- Merge/rebase in progress: surface state and ask.
- Detached HEAD or unexpected branch: call it out in report.
- User explicitly requests a commit body this turn: allow it.
