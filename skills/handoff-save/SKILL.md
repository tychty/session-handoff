---
name: handoff-save
description: Write a handoff document for the current conversation and publish it as a private Claude artifact, so the work can be continued in a fresh session on another machine. Started by the user only.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
allowed-tools: Bash(git rev-parse:*) Bash(git status:*) Bash(git ls-remote:*) Bash(git log:*) Bash(date:*) Write mcp__claude-artifacts__publish_files mcp__claude-artifacts__publish_version mcp__claude-artifacts__guide
---

# Handoff save

Write a handoff document that lets a fresh agent, possibly on another machine and without this
conversation, continue the work. Publish it as a private artifact on the user's claude.ai account; the
other machine finds it with `handoff-resume`.

The user usually starts this and walks away, so run it to the end without asking anything. This skill
does not change git: committing and pushing code is the job of `git wip`, which the user runs
separately.

## 1. Collect the git header (read-only)

If the working directory is inside a git repository, collect:

- **repo**: the name of the top-level folder (`git rev-parse --show-toplevel`, last path part)
- **branch**: `git rev-parse --abbrev-ref HEAD`
- **head**: `git rev-parse --short HEAD`, with its subject from `git log -1 --format=%s`
- **uncommitted**: whether `git status --porcelain` prints anything
- **latest wip**: the newest `wip/<branch>/*` on `origin` — `git ls-remote --heads origin "wip/<branch>/*"`,
  the last one by name (names end in a sortable timestamp); "none" if there is none. When the branch
  itself is a `wip/…` branch, report that instead: the code state is that branch.

Outside a git repository, use the current folder's name as **repo** and leave the rest out.

## 2. Write the document

Summarise the conversation for an agent that has never seen it:

- **Goal**: what the user is trying to achieve, and what the next session is for. If the user passed
  arguments, they describe the next session's focus: tailor the document to it.
- **State**: what is done, what is in progress, what is next, in order.
- **Decisions**: what was decided and why, including options that were rejected — the next agent
  must not re-open them by accident.
- **Open questions**: what still needs the user.
- **Pointers**: files, functions, commits, issues, URLs that matter, with paths.
- **Suggested skills**: which skills the next agent should load with the Skill tool, and when.

Refer to what already lives elsewhere (specs, plans, issues, commits, diffs) by path or URL rather
than copying it. Redact secrets and personal data — API keys, passwords, tokens, personal
identifiers — even if they appeared in the conversation: the artifact outlives the session.

## 3. Publish

Fill `assets/template.html` (next to this file): replace each `{{…}}` placeholder, escape `& < > "`
in every value, and render the document's sections as HTML (`<h2>`, `<p>`, `<ul>`, `<pre><code>`).

- Title: `handoff · <repo> · <branch> · <yyyy-mm-dd hh:mm>` (local time, from `date "+%Y-%m-%d %H:%M"`).
  Without git: `handoff · <repo> · <yyyy-mm-dd hh:mm>`. `handoff-resume` finds documents by this
  prefix, so keep the format exactly.
- Write the page to the OS temp directory (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows), never into
  the workspace, and publish it as a **new** artifact with `publish_files` (`as: index.html`), title
  as above and icon `handoff`. If that tool is missing or refuses, use `publish_version` with the
  same content. If the artifact server asks for its guide to be read before the first publish of a
  session, read it.
- New artifacts are private to the user; do not share them.

## 4. Report

End with the artifact's URL, its title, and the git header. If there are uncommitted changes and no
newer `wip/` branch than HEAD, add one line: "Uncommitted changes are not saved — run `git wip` to save
them." If publishing failed, say so plainly and print the document in the reply instead, so it is not
lost.
