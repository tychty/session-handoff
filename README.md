# session-handoff

Stop on one machine, continue on another — without the Claude session, which stays behind.

Two independent halves:

| | What it saves | Where |
| --- | --- | --- |
| `git wip` / `git wip-restore` | the working tree: staged, unstaged and untracked changes, unpushed commits | a temporary branch `wip/<branch>/<yyyymmdd-hhmmss>` on `origin` |
| `/session-handoff:handoff-save` / `handoff-resume` | the conversation: goal, state, decisions, next steps | a private artifact on your claude.ai account |

Use either or both. Several conversations can each save a handoff for the same working tree; the code
is saved once.

## Install

In Claude Code:

```
/plugin marketplace add tychty/session-handoff
/plugin install session-handoff@session-handoff
/session-handoff:setup
```

`setup` copies the git scripts to `~/.claude/scripts/session-handoff/` and adds the global aliases
`git wip` and `git wip-restore`. Run it once per machine and again after each update:

```
/plugin marketplace update session-handoff
/session-handoff:setup
```

The handoff skills need the `claude-artifacts` MCP server (Claude's artifacts connector). The git
commands need only git and bash (Git Bash on Windows).

## Use

**Leaving a machine**

1. `git wip` in the repository. It switches to a new branch `wip/<branch>/<timestamp>`, commits the
   staged changes, then everything else (untracked files included) as two temporary commits, and
   pushes the branch. Hooks are skipped and GitLab pipelines are not started (`-o ci.skip`). Your
   original branch is not touched; you stay on the wip branch.
2. `/session-handoff:handoff-save [what the next session is for]` in each conversation you want to
   continue. It publishes a private artifact `handoff · <repo> · <branch> · <date time>` and does not
   touch git.

Both run unattended — start them and walk away.

**On the other machine**

1. Check out the wip branch and run `git wip-restore`. It moves the original branch to the last real
   commit and brings the changes back as they were: staged as staged, unstaged as unstaged,
   untracked as untracked. It deletes nothing — remove the wip branch yourself when done.
2. Ask Claude to continue from the handoff (or `/session-handoff:handoff-resume`). It finds the newest
   handoff for the repository, warns if your branch differs from the one it was written on, renames
   it to `handoff (picked up) · …` and carries on.

`git wip-restore` also undoes a save on the same machine.

**Safety**

- `git wip` refuses on a detached HEAD or on a wip branch; with nothing to save it says so and exits.
- `git wip-restore` refuses — changing nothing — when the tree has changes, when the branch doesn't end
  with the two temporary commits, or when the local original branch has commits the save doesn't
  have.
- Nothing is ever force-pushed, and every save gets a new branch name.
- Line endings follow your git settings: with `core.autocrlf=true` a restored file comes back with
  CRLF, as on any checkout.

## Adding a skill or script

- **Skill**: `skills/<name>/SKILL.md` (files it uses next to it), and its path in the `skills` list of
  `.claude-plugin/plugin.json`.
- **Script**: `scripts/<name>.sh`, LF line endings (`.gitattributes` enforces them). If users run it as a
  command, add it to `scripts/install.sh`: the copy to `~/.claude/scripts/session-handoff/` and its
  `git config --global alias.<name>` line.
- **Release**: bump `version` in both `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`
  — `/plugin marketplace update` only picks up a new version.
- **Test** scripts against a throwaway bare repository, never a real one.

## Credits

`handoff-save` adapts the `handoff` skill from [mattpocock/skills](https://github.com/mattpocock/skills)
(MIT, © Matt Pocock).
