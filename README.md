# tclaude

Run Claude Code sessions in named tmux windows, and keep a list of them so you never have to hunt for session IDs again.

```
$ tclaude list
NAME              STATE    ACCOUNT      LAST USED         SESSION ID                            FOLDER
work:api-review   running  claude-work  2026-12-28 17:02  6c1f…                                 ~/dev/work/api
side:website      closed   claude       2026-12-20 10:44  a93e…                                 ~/dev/projects/site
```

## What it does

- Opens each Claude session in its own tmux window, named `<tmux-session>:<window-name>`. The tmux session is created if it doesn't exist yet.
- Saves the session ID, account and folder under that name. After that, `tclaude start <name>` resumes it.
- Picks the ID for a new session up front (`claude --session-id`), so it's saved before you type anything.
- Opens resumed sessions in the folder they started in, because `claude --resume` only finds a session there.
- Supports more than one Claude account through aliases (for example `alias claude-work='CLAUDE_CONFIG_DIR=$HOME/.claude-work claude'`).
- Runs nothing in the background. "Running" just means tmux has the window open and something other than a shell is running in it.

## Install

Requires macOS or Linux, `tmux` and Claude Code.

```bash
git clone https://github.com/baranbartu/tclaude.git ~/dev/tclaude
~/dev/tclaude/install.sh
```

`install.sh` links `tclaude` into `~/.local/bin` or `~/bin` (whichever is on your PATH). To update, run `git pull` in the repo.

## Usage

```bash
tclaude <tmux-session> <window-name> [session-id] [account-command] [folder]
```

The arguments after the window name can come in any order.

```bash
tclaude work api-review 6c1f0e2a-…-…-…-… claude-work   # resume an existing session and save it
tclaude work api-review                               # later: resume the saved session
tclaude side website claude ~/dev/projects/site       # start a new session in that folder and save it
tclaude side scratch                                  # start a new session here, default account
```

| Command | What it does |
|---|---|
| `tclaude list` | Saved sessions: running / open, idle / closed, last used, ID, folder |
| `tclaude start <name>` | Open a saved session. `work:api-review`, or just `api-review` if that's unique |
| `tclaude restore [tmux-session]` | Reopen every saved session that isn't open, for example after a reboot |
| `tclaude stop <name>` | Quit Claude (Ctrl-C twice) and close the window. It stays on the list |
| `tclaude rename <name> <new>` | Rename it, and its window if that's open |
| `tclaude move <name> <folder>` | The project folder was renamed or moved, so file the session's history under the new folder |
| `tclaude forget <name>` | Remove it from the list. Claude's own history is not touched |

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `TCLAUDE_COMMANDS` | `claude claude-work` | Commands or aliases accepted as the account argument |
| `TCLAUDE_REGISTRY` | `~/.config/tclaude/registry.tsv` | Where the list is kept (tab-separated: name, ID, account, folder, date added) |

The list is per machine, because Claude keeps session history locally.

## Notes

- New windows start Claude as the window's own command through an interactive shell. This loads your aliases, and the window stays open when Claude exits. Typing the command into a fresh shell was unreliable, because startup prompts (oh-my-zsh's update question, for example) could swallow keystrokes. oh-my-zsh auto-update is turned off in these windows only.
- Window names are fixed, so tmux won't rename them to whatever is running.
