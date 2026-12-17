---
description: Create signed Jira-linked commits and open a PR from the current branch.
---
Create signed commits and open a Jira-linked PR.
Use direct commands below.
Only run commands needed for current step.
Do not amend, rebase, or rewrite history unless I ask.
Do not remove or modify unrelated worktree changes.

## Step 1: Inspect state

Use commands below only when corresponding fact needed.

Use `git rev-parse --show-toplevel` to get repo root.
Need: run repo-scoped commands from correct directory.

Use `git branch --show-current` to get current branch.
Need: infer Jira key, check existing PR, push correct branch.

Use `git status --short` only to see whether worktree has staged or unstaged changes.
Need: decide whether commits still need to be created.

Use `git diff --name-only` only to list unstaged files.
Need: propose commit groups.

Use `git diff --cached --name-only` only to list staged files.
Need: propose commit groups and confirm what is ready to commit.

Inspect the staged, unstaged, and untracked changes.
Inspect the existing commits that the PR will include and the commits that the push will include.

Use `git rev-parse --abbrev-ref --symbolic-full-name '@{u}'` only to detect upstream branch.
Need: decide between `git push` and `git push -u origin <branch>`.

Use `gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'` only to get default base branch.
Need: choose PR base when no clearer base is known.

Use `gh pr list --head "$(git branch --show-current)" --state open --json url --jq '.[0].url'` only to detect existing open PR for current branch.
Need: stop before creating duplicate PR.

If current branch already has open PR, stop and ask whether to update it or use different branch.

## Step 2: Resolve Jira ticket

Infer the Jira key from the branch name first.
Use the uppercase key plus number pattern such as `ABC-123`.
Use the same Jira key for every commit in this run unless I ask otherwise.

## Step 3: Choose gitmoji

Use literal emoji.

| Change type | Emoji |
| --- | --- |
| New feature | `✨` |
| Bug fix | `🐛` |
| Performance | `⚡️` |
| Refactor | `♻️` |
| Documentation | `📝` |
| Tests | `✅` |
| Build or CI | `👷` |
| Dependencies | `⬆️` |
| Configuration | `🔧` |
| Cleanup | `🔥` |

The PR title emoji must summarize the whole PR.

## Step 4: Draft PR

PR title format matches commit title format:

```text
JIRA-123 ✨ Descriptive title
```

PR body must be exactly:

```markdown
Jira: ABC-123

## Why - Problem statement
Explain motivation/problem statement for change.

## WHAT
Summarize implemented changes concisely.
```

Use full Jira URL only when I give it or repo conventions make it obvious.
Otherwise use Jira key only.
Do not add extra sections.

## Step 5: Propose commits and PR

Group changes by behavior change.
Prefer one commit per logical change.
Choose the PR base branch.
If the base branch is clear, use the default branch or upstream base branch.

Show the complete plan:
1. Proposed commit groups in order, with a title and file list for each group.
2. Existing commits that the PR will include and commits that the push will include.
3. PR base branch, title, and body.

If a detail is missing or ambiguous, mark it in the plan.
Ask for approval of the complete plan in one request.
Include any missing or ambiguous Jira key, gitmoji, grouping, or base branch in that request.
If I supply missing values and approve the plan in the same response, use those values without another approval.
Create commits, push, and create the PR only after approval and resolution of all questions.
If the approved plan must change, stop and ask again.

## Step 6: Create commits

Create signed commits only.
Use `git commit -S`.
If signing fails, stop.

Commit title format:

```text
JIRA-123 ✨ Descriptive title
```

If a commit has a body, keep it short and explain why.

Stage only approved files.
Use `git diff --cached` right before the commit.
Make sure that the staged files match the approved commit group.

Leave unrelated worktree changes untouched.
Never amend, rebase, or rewrite history unless I ask.

## Step 7: Push and create PR

If the branch has no upstream, push with:

```sh
git push -u origin "$(git branch --show-current)"
```

Otherwise push with:

```sh
git push
```

Create PR with `gh pr create` and `--body-file`.
Use stdin or file, not inline multi-line shell arg.

Set `$base`, `$title`, and `$body` to the approved values.

```sh
printf '%s\n' "$body" | gh pr create --base "$base" --title "$title" --body-file -
```

Return PR URL.

## Final response

Report in this order:
1. PR URL.
2. Commits created.
3. Warnings or unresolved assumptions.

## Stop conditions

If signed commit setup fails, stop and report the error.
