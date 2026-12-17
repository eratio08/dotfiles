---
name: create-pr
description: Create signed commits and open a pull request using the user's title, body, and approval conventions. Use when asked to create or open a PR.
compatibility: Requires Git and the GitHub CLI.
---

# Create a pull request

Use direct commands for the current step.
Do not amend, rebase, or rewrite history unless the user asks.
Do not remove or modify unrelated worktree changes.

## Inspect the branch

Run repository commands from the repository root.
Use `git rev-parse --show-toplevel` to find the root.
Use `git branch --show-current` to identify the branch.
Inspect the staged, unstaged, and untracked changes.
Inspect the existing commits that the PR will include and the commits that the push will include.

Use these commands when the corresponding information is needed:

- Use `git status --short` to identify staged and unstaged changes.
- Use `git diff --name-only` to list unstaged files.
- Use `git diff --cached --name-only` to list staged files.
- Use `git rev-parse --abbrev-ref --symbolic-full-name '@{u}'` to identify the upstream branch.
- Use `gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'` to find the default base branch.
- Use `gh pr list --head "$(git branch --show-current)" --state open --json url --jq '.[0].url'` to find an existing open PR.

If the branch already has an open PR, stop.
Ask the user whether to update it or use a different branch.

## Choose the title prefix and emoji

Infer the Jira key from the branch name first.
Use an uppercase key and number such as `ABC-123`.
Use the same Jira key for each commit in this run unless the user asks otherwise.
Do not require a Jira key.

Use a literal emoji that matches the change:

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

Use a PR title emoji that summarizes the whole PR.

## Draft and approve the plan

Use the same format for commit titles and the PR title:

```text
ABC-123 ✨ Descriptive title
```

If no Jira key can be determined, omit `ABC-123` from commit and PR titles.

Use this exact structure for the PR body:

```markdown
Jira: ABC-123

## WHY - Problem statement
Explain the motivation or problem statement for the change.

## WHAT
Summarize the implemented changes concisely.
```

If there is no Jira key, omit the `Jira:` line and the blank line after it.
Use a full Jira URL only when the user gives it or repository conventions make it obvious.
Otherwise use the Jira key alone.
Do not add sections.

Group changes by behavior change.
Prefer one commit per logical change.
Choose the PR base branch.
If the base is clear, use the default branch or upstream base branch.

Show the complete plan:

1. List the proposed commit groups in order, with a title and file list for each group.
2. List the existing commits that the PR will include and the commits that the push will include.
3. Show the PR base branch, title, and body.

Mark missing or ambiguous details in the plan.
Ask for approval of the complete plan in one request.
Include any ambiguous Jira key in that request.
Include any missing or ambiguous emoji, grouping, or base branch.
If the user supplies missing values and approves in the same response, use those values without another approval.
Create commits, push, and create the PR only after approval and resolution of all questions.
If the approved plan must change, stop and ask again.

## Create signed commits

Create signed commits only with `git commit -S`.
If signing fails, stop and report the error.
Keep any commit body short and explain why.

Stage only approved files.
Run `git diff --cached` immediately before each commit.
Make sure that the staged changes match the approved commit group.
Leave unrelated worktree changes untouched.

## Push and create the PR

If the branch has no upstream, push with:

```sh
git push -u origin "$(git branch --show-current)"
```

If the branch has an upstream, push with:

```sh
git push
```

Create the PR with `gh pr create` and `--body-file`.
Pass the body through stdin or a file, not an inline multi-line shell argument.
Set `$base`, `$title`, and `$body` to the approved values.

```sh
printf '%s\n' "$body" | gh pr create --base "$base" --title "$title" --body-file -
```

## Final response

Report these items in order:

1. The PR URL.
2. The commits created.
3. Warnings or unresolved assumptions.
