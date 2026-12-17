---
name: pi-subagent
description: Start a fresh Pi sub-agent in Herdr. Use when the user requests a sub-agent or a workflow requires one.
compatibility: Requires Pi and a Herdr-managed terminal.
---

# Pi sub-agents

Make sure that this session runs in a Herdr-managed pane before you use Herdr:

```bash
test "${HERDR_ENV:-}" = 1
```

If the check fails, report that Herdr is unavailable and stop.
Do not control another Herdr session as a fallback.

A new Pi session does not receive the parent conversation.
Give the sub-agent its task, relevant context, constraints, and expected result.
The sub-agent shares the working directory and its files with the parent by default.

## Start a session

Use a sibling pane in the current tab unless the user requests another location.
Keep focus in the calling pane unless the user requests a focus change.

For a sibling pane, inspect the calling pane:

```bash
herdr pane layout --current
```

Split a wide pane to the right or a narrow or tall pane down.
Use the direction the user requests when specified.

```bash
herdr pane split --current --direction right --cwd "$PWD" --no-focus
```

Read the new pane ID from `.result.pane.pane_id`.
Replace `right` with `down` when appropriate.

If the user requests a new tab or workspace, create the requested location instead of splitting the pane:

```bash
herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" --no-focus
herdr workspace create --cwd "$PWD" --no-focus
```

Run only the command for the requested location.
Read the new pane ID from `.result.root_pane.pane_id`.

Choose a unique agent name.
Replace the placeholders below with the chosen values.
Pass each value as one shell argument.

```bash
herdr agent start '<name>' --kind pi --pane '<pane-id>' -- --name '<name>'
```

This starts a fresh, saved Pi session with Pi's configured model.
If the user requests a model, pass Pi's `--model` argument after `--`.

If startup fails or is blocked, inspect the agent before continuing.
Ask the user before answering an approval or trust prompt.

## Send work and collect the result

Send the task after the agent is ready:

```bash
herdr agent prompt '<name>' '<task>'
```

For parallel work, send all tasks before waiting.
Assign separate file scopes to agents that can edit files.

For foreground work, wait and read the result:

```bash
herdr agent wait '<name>' --timeout 120000
herdr agent read '<name>' --source recent-unwrapped --lines 120
```

If a wait fails or returns `blocked`, inspect the agent with `herdr agent get '<name>'` and `herdr agent read`.
Ask the user before answering an approval or question.
Do not treat `unknown` as completion.

If the terminal does not retain the complete response, ask the agent to write it to a temporary file.
Read that file for the result.

For background work, report the agent name and pane ID.
Leave the pane open unless the user requests cleanup.
