---
name: setup
description: Install the session-handoff git commands on this machine — copies the wip scripts to a fixed path and adds the global git aliases `git wip` and `git wip-restore`. Run once per machine and again after each plugin update. Started by the user only.
disable-model-invocation: true
allowed-tools: Bash(bash:*) Bash(git config:*) Bash(git --version) Bash(command -v:*)
---

# session-handoff setup

The plugin's skills work as soon as the plugin is installed. Its two git commands need this setup,
because git aliases must point at a fixed path and the plugin's own folder changes with every version.

## Run

The installer lives in the plugin's `scripts/` folder, two levels up from this skill's base directory
(shown when the skill loads): `<base>/../../scripts/install.sh`. Run it:

```bash
bash "<base>/../../scripts/install.sh"
```

It is safe to run again: it overwrites the copies and the aliases with the current version. It:

1. checks that `git` is available;
2. copies `wip-save.sh` and `wip-restore.sh` to `~/.claude/scripts/session-handoff/`;
3. sets `git config --global alias.wip` and `alias.wip-restore` to those copies;
4. prints what it installed.

## Then check the artifact server

`handoff-save` and `handoff-resume` publish and read private artifacts through the `claude-artifacts`
MCP server (tools named `mcp__claude-artifacts__*`). If those tools are not available in this session,
tell the user the handoff skills won't work until it is connected. The git commands work without it.

## Report

What was installed or updated, and the two commands:

- `git wip` — save staged, unstaged and untracked changes to a new `wip/<branch>/<timestamp>` branch and push it
- `git wip-restore` — on a `wip/…` branch: back to the original branch with the changes as they were
